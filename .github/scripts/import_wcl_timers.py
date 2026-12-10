#!/usr/bin/env python3
"""Zeiten der Bossfaehigkeiten aus Kampfaufzeichnungen von Forever (1.1.3.0).

Aufruf (im Wurzelordner des Repos):

    python3 .github/scripts/import_wcl_timers.py [--cache ORDNER] [--fights N]

Schreibt data/boss_timers_logs.lua (erzeugt - nicht von Hand aendern) und
druckt einen Bericht.

Quelle (nur fuer Betreuer): Warcraft Logs Forever, oeffentliche Berichte,
ueber die GraphQL-Schnittstelle v2 (www.warcraftlogs.com/api/v2/client; das
Token gibt forever.warcraftlogs.com/oauth/token heraus). Zugang: Client-ID und
-Secret eines v2-Clients - entweder in WCL_CLIENT_ID/WCL_CLIENT_SECRET oder
vom Netzwerk-Proxy der Umgebung eingesetzt (dann NUR fuer
forever.warcraftlogs.com eintragen: an www ersetzt er sonst das Token).
Uebernommen werden nur Zahlen: Encounter, Zauber, Zeitpunkte. Art
`community` (von Spielern im Live-Spiel aufgezeichnet).

Welche Kaempfe:
  * Schlachtzuege: je Boss die Kaempfe aus den Ranglisten (nur Siege).
  * Dungeons: alle oeffentlichen Berichte der Zone "Dungeons"; je Boss die
    Abschnitte (dungeonPulls) mit Encounter-Nummer und Sieg.
Zuordnung zum Codex nur ueber Encounter-Nummern (data/raids.lua,
data/boss_ids_nf.lua) - fehlt einem Raidboss die Nummer, ueber den Namen
der Begegnung bei Warcraft Logs (Name oder `was`).

Was gemessen wird, je Zauber eines Bosses (Zauberer mit Untertyp "Boss"):
  * Zeitpunkt = Beginn des Wirkens (begincast), sonst der Einsatz (cast),
    in Sekunden ab Kampfbeginn (ENCOUNTER_START);
  * erster Einsatz frueh/spaet = 10./90. Perzentil (unter 5 Kaempfen
    kleinster/groesster Wert), Wiederholung ebenso ueber alle Abstaende;
  * Chance = Anteil der Kaempfe, in denen er kam (unter denen, die lang
    genug dauerten).
Ausgelassen: Nahkampf (1), Zauber in weniger als der Haelfte der Kaempfe,
weniger als 3 Einsaetze insgesamt, Abstand im Mittel unter 5 s, und
Begleitzauber (>= 80 % der Einsaetze binnen 0,6 s nach einem behaltenen).
Streut der erste Einsatz um mehr als 20 s, faellt der Zauber weg. Schwankt
die Wiederholung zu stark (spaet > 3 x frueh oder um mehr als 15 s), gilt
nur der erste Einsatz - der Rest haengt dann an Phasen oder Leben, das misst
keine Uhr.
"""
import argparse
import base64
import hashlib
import json
import os
import re
import statistics
import subprocess
import sys
import time
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "boss_timers_logs.lua")
TOKEN_URL = "https://forever.warcraftlogs.com/oauth/token"
API_URL = "https://www.warcraftlogs.com/api/v2/client"
EXPANSION = 3001          # "Forever" bei Warcraft Logs
DUNGEON_ZONE = 3000
MAX_SPELLS = 6
FIRST_SPREAD = 20         # erster Einsatz streut mehr: keine Uhr, ausgelassen
REPEAT_SPREAD = 15        # Wiederholung streut mehr: nur der erste Einsatz
raid_npcs = {}            # Encounter -> {NPC-Nummer aus data/raids.lua}


# -------------------------------------------------- Zugang, Abfragen

class Denied(RuntimeError):
    """Privater Bericht - der Schnittstelle nach nicht sichtbar."""


def code_of(variables):
    return str(variables.get("c") or variables.get("i") or "")


class Api:
    def __init__(self, cache):
        self.cache = cache
        os.makedirs(cache, exist_ok=True)
        self.token = None
        self.spent = 0

    def _token(self):
        if self.token:
            return self.token
        headers = {"Content-Type": "application/x-www-form-urlencoded"}
        cid, sec = os.environ.get("WCL_CLIENT_ID"), os.environ.get("WCL_CLIENT_SECRET")
        if cid and sec:
            headers["Authorization"] = "Basic " + base64.b64encode(f"{cid}:{sec}".encode()).decode()
        req = urllib.request.Request(TOKEN_URL, data=b"grant_type=client_credentials", headers=headers)
        with urllib.request.urlopen(req, timeout=60) as r:
            self.token = json.load(r)["access_token"]
        return self.token

    def q(self, query, variables=None, cached=True):
        variables = variables or {}
        key = hashlib.sha1((query + json.dumps(variables, sort_keys=True)).encode()).hexdigest()
        path = os.path.join(self.cache, key + ".json")
        if cached and os.path.exists(path):
            data = json.load(open(path))
            if data.get("__denied__"):
                raise Denied(code_of(variables))
            return data
        body = json.dumps({"query": query, "variables": variables}).encode()
        for attempt in range(5):
            req = urllib.request.Request(API_URL, data=body, headers={
                "Authorization": "Bearer " + self._token(),
                "Content-Type": "application/json", "Accept": "application/json"})
            try:
                with urllib.request.urlopen(req, timeout=120) as r:
                    data = json.load(r)
                break
            except urllib.error.HTTPError as e:
                if e.code == 429:
                    print("  Grenze der Schnittstelle erreicht - warte 10 min", file=sys.stderr)
                    time.sleep(600)
                    continue
                if e.code in (409, 500, 502, 503, 504) and attempt < 4:
                    time.sleep(15 * (attempt + 1))      # Server ueberlastet: kurz warten
                    continue
                raise
            except (urllib.error.URLError, TimeoutError):
                if attempt < 4:
                    time.sleep(15 * (attempt + 1))
                    continue
                raise
        if data.get("errors"):
            if all("permission" in (e.get("message") or "") for e in data["errors"]):
                if cached:                       # privater Bericht: merken, nicht wieder fragen
                    json.dump({"__denied__": True}, open(path, "w"))
                raise Denied(code_of(variables))
            raise RuntimeError(json.dumps(data["errors"])[:500])
        data = data["data"]
        if cached:
            json.dump(data, open(path, "w"))
        return data

    def budget(self):
        d = self.q("{ rateLimitData { limitPerHour pointsSpentThisHour } }", cached=False)["rateLimitData"]
        return d["limitPerHour"] - d["pointsSpentThisHour"]


# -------------------------------------------------- Codex

def codex_raids():
    lua = ('WeintCodex={} dofile("data/sources.lua") dofile("data/raids.lua") '
           'for _,r in ipairs(WeintCodex.RaidData.All()) do for _,b in ipairs(r.bosses or {}) do '
           'print(r.id.."\\t"..b.id.."\\t"..(b.encounter or "").."\\t"..b.name.."\\t"..(b.was or "").."\\t"..(b.npc or "")) end end')
    out = subprocess.run(["lua5.1", "-e", lua], cwd=ROOT, capture_output=True, text=True, check=True).stdout
    rows = []
    for line in out.splitlines():
        raid, boss, enc, name, was, npc = line.split("\t")
        rows.append((raid, boss, int(enc) if enc else None, name, was, int(npc) if npc else None))
    return rows


def codex_dungeon_encounters():
    """Encounter -> "Dungeon/Boss" und Encounter -> {NPC-Nummern dieses Bosses}."""
    src = open(os.path.join(ROOT, "data", "boss_ids_nf.lua"), encoding="utf-8").read()
    part = src[src.index("ENCOUNTER = {"):]
    part = part[:part.index("\n    },")]
    enc = {int(a): f"{b}/{c}" for a, b, c in re.findall(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', part)}
    npart = src[src.index("NPC = {"):src.index("ENCOUNTER = {")]
    by_key = {}
    for a, b, c in re.findall(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', npart):
        by_key.setdefault(f"{b}/{c}", set()).add(int(a))
    return enc, {e: by_key.get(k, set()) for e, k in enc.items()}


def norm(s):
    return re.sub(r"[^a-z]", "", (s or "").lower())


# -------------------------------------------------- Kaempfe sammeln

def raid_fights(api, rows, per_boss):
    zones = api.q("query($e:Int){ worldData { expansion(id:$e) { zones { id name encounters { id name } } } } }",
                  {"e": EXPANSION})["worldData"]["expansion"]["zones"]
    wcl = {}                       # Encounter-Nummer (Spiel) -> Ranglisten-Nummer bei WCL
    names = {}                     # Name -> Spiel-Nummer
    for z in zones:
        if z["id"] == DUNGEON_ZONE:
            continue
        for e in z["encounters"]:
            # WCL fuehrt dieselbe Begegnung in mehreren Zonen: 3491 und 53491,
            # Onyxia 251084 und 301084 - die Nummer des Spiels ist der Rest
            # modulo 50000. Ab 30000: "ganzer Schlachtzug", kein Boss.
            game = e["id"] % 50000
            if game >= 30000:
                continue
            wcl.setdefault(game, []).append(e["id"])
            names[norm(e["name"])] = game
    found, keys = {}, {}
    global raid_npcs
    for raid, boss, enc, name, was, npc in rows:
        if enc is None:
            enc = names.get(norm(name)) or names.get(norm(was))
            if enc:
                print(f"  Nummer aus den Aufzeichnungen: {raid}/{boss} = {enc}")
        if not enc:
            print(f"  ohne Nummer: {raid}/{boss}")
            continue
        keys[enc] = f"{raid}/{boss}"
        raid_npcs[enc] = {npc} if npc else set()
        fights = []
        for rid in wcl.get(enc, [enc]):
            page = 1
            while len(fights) < per_boss:
                d = api.q("query($e:Int,$p:Int){ worldData { encounter(id:$e) { characterRankings(metric:dps, page:$p) } } }",
                          {"e": rid, "p": page})["worldData"]["encounter"]
                cr = d and d["characterRankings"]
                if not cr or not isinstance(cr, dict) or not cr.get("rankings"):
                    break
                for r in cr["rankings"]:
                    f = (r["report"]["code"], r["report"]["fightID"])
                    if f not in fights:
                        fights.append(f)
                if not cr.get("hasMorePages"):
                    break
                page += 1
        found[enc] = fights[:per_boss]
    return found, keys


REPORT_Q = """query($c:String){ reportData { report(code:$c) {
  masterData { actors(type:"NPC") { id gameID name subType } }
  fights { id encounterID kill startTime endTime enemyNPCs { id gameID }
    dungeonPulls { id encounterID kill startTime endTime enemyNPCs { id gameID } } } } } }"""


def report(api, code):
    return api.q(REPORT_Q, {"c": code})["reportData"]["report"]


def segments_for(api, code, want, npcs=None):
    """Alle Abschnitte eines Berichts, deren Encounter in `want` liegt: Siege.
    Boss = Gegner mit Untertyp "Boss" - oder, wo WCL ihn nicht so fuehrt,
    mit einer NPC-Nummer des Codex fuer diesen Kampf (`npcs`: enc -> {npc})."""
    try:
        rep = report(api, code)
    except Denied:
        return []
    if not rep:
        return []
    actors = {a["id"]: a for a in rep["masterData"]["actors"]}
    segs = []
    for f in rep["fights"]:
        parts = [f] + (f.get("dungeonPulls") or [])
        for p in parts:
            enc = (p.get("encounterID") or 0) % 50000      # Onyxia: 251084 -> 1084
            if enc in want and p.get("kill"):
                mine = (npcs or {}).get(enc, set())
                ids = {n["id"] for n in (p.get("enemyNPCs") or [])
                       if n["id"] in actors and (actors[n["id"]]["subType"] == "Boss"
                                                 or actors[n["id"]]["gameID"] in mine)}
                if ids:
                    segs.append({"code": code, "fight": f["id"], "enc": enc,
                                 "start": p["startTime"], "end": p["endTime"], "boss": sorted(ids)})
    return segs


def more_dungeon_reports(api, raid_codes, known, enough, max_chars):
    """Weitere Dungeonberichte: die Spieler der Raidberichte und ihre zuletzt
    hochgeladenen Berichte (die Liste der Zone gibt nur einen Bruchteil her).
    `enough()` sagt, wann jeder Boss genug Kaempfe hat."""
    seen_chars = set()
    for code in raid_codes:
        try:
            r = api.q("query($c:String){ reportData { report(code:$c) { rankedCharacters { id } } } }", {"c": code})
        except Denied:
            continue
        for ch in (r["reportData"]["report"] or {}).get("rankedCharacters") or []:
            if ch["id"] in seen_chars or len(seen_chars) >= max_chars:
                continue
            seen_chars.add(ch["id"])
            try:
                d = api.q("query($i:Int){ characterData { character(id:$i) { recentReports(limit:100) { data { code zone { id } } } } } }",
                          {"i": ch["id"]})
            except Denied:
                continue
            c = (d["characterData"] or {}).get("character")
            for x in ((c or {}).get("recentReports") or {}).get("data") or []:
                if (x.get("zone") or {}).get("id") == DUNGEON_ZONE and x["code"] not in known:
                    known.add(x["code"])
                    yield x["code"]
            if enough():
                return
    print(f"  Spieler durchsucht: {len(seen_chars)}")


def dungeon_reports(api):
    codes, page = [], 1
    while True:
        d = api.q("query($z:Int,$p:Int){ reportData { reports(zoneID:$z, limit:100, page:$p) { data { code } has_more_pages } } }",
                  {"z": DUNGEON_ZONE, "p": page})["reportData"]["reports"]
        codes += [r["code"] for r in d["data"]]
        if not d["has_more_pages"]:
            return codes
        page += 1


EVENTS_Q = """query($c:String,$f:[Int],$s:Float,$e:Float){ reportData { report(code:$c) {
  events(fightIDs:$f, startTime:$s, endTime:$e, dataType:Casts, hostilityType:Enemies, limit:10000) { data nextPageTimestamp } } } }"""


def casts(api, seg):
    """{Zauber: [Sekunden ab Kampfbeginn]} des Bosses in diesem Abschnitt."""
    evs, st = [], seg["start"]
    while st is not None:
        e = api.q(EVENTS_Q, {"c": seg["code"], "f": [seg["fight"]], "s": st, "e": seg["end"]})
        e = e["reportData"]["report"]["events"]
        evs += e["data"]
        st = e["nextPageTimestamp"]
    boss = set(seg["boss"])
    per = {}                                     # (spell, caster) -> {"begincast": [], "cast": []}
    for x in evs:
        if x.get("sourceID") not in boss or x.get("abilityGameID") in (None, 0, 1):
            continue
        if x["type"] not in ("begincast", "cast"):
            continue
        per.setdefault((x["abilityGameID"], x["sourceID"]), {"begincast": [], "cast": []})[x["type"]].append(
            round((x["timestamp"] - seg["start"]) / 1000.0, 1))
    out = {}
    for (spell, _src), d in per.items():
        t = d["begincast"] or d["cast"]
        if len(t) > len(out.get(spell, ([], False))[0]):   # der Zauberer mit den meisten Einsaetzen
            out[spell] = (sorted(t), bool(d["begincast"]))
    return out


# -------------------------------------------------- Auswerten

def pct(vals, lo, hi):
    v = sorted(vals)
    if len(v) < 5:
        return v[0], v[-1]
    def p(x):
        k = (len(v) - 1) * x
        a = int(k)
        b = min(a + 1, len(v) - 1)
        return v[a] + (v[b] - v[a]) * (k - a)
    return p(lo), p(hi)


def analyse(fights):
    """fights: Liste von (Dauer s, {Zauber: ([Zeiten], begincast?)})."""
    n = len(fights)
    spells = {}
    for dur, per in fights:
        for s, (t, bc) in per.items():
            e = spells.setdefault(s, {"times": [], "bc": False})
            e["times"].append(t)
            e["bc"] = e["bc"] or bc
    cand = []
    for s, e in spells.items():
        total = sum(len(t) for t in e["times"])
        pres = len(e["times"]) / n
        gaps = [b - a for t in e["times"] for a, b in zip(t, t[1:])]
        if pres < 0.5 or total < 3:
            continue
        if gaps and statistics.median(gaps) < 5:
            continue
        cand.append((not e["bc"], -pres, -total, s))
    cand.sort()
    kept, dropped = [], []
    for _, _, _, s in cand:
        mine = [x for t in spells[s]["times"] for x in t]
        near = 0
        for k in kept:
            other = [x for t in spells[k]["times"] for x in t]
            near = max(near, sum(1 for x in mine if any(0 <= x - y <= 0.6 or 0 <= y - x <= 0.6 for y in other)))
        if mine and near / len(mine) >= 0.8:
            dropped.append(s)
            continue
        kept.append(s)
    rows = []
    for s in kept:
        if len(rows) >= MAX_SPELLS:
            break
        ts = spells[s]["times"]
        first = [t[0] for t in ts]
        flo, fhi = pct(first, 0.1, 0.9)
        long_enough = sum(1 for dur, _ in fights if dur >= flo)
        chance = round(100 * len(ts) / max(long_enough, 1))
        chance = 100 if chance >= 90 else min(chance, 100)
        gaps = [b - a for t in ts for a, b in zip(t, t[1:])]
        multi = sum(1 for t in ts if len(t) >= 2)
        rlo = rhi = 0
        note = ""
        if fhi - flo > FIRST_SPREAD:
            continue                     # Beginn haengt an Phase/Leben - keine Uhr
        if gaps and multi >= len(ts) / 2:
            rlo, rhi = pct(gaps, 0.1, 0.9)
            if rhi > 3 * rlo or rhi - rlo > REPEAT_SPREAD:
                rlo = rhi = 0
                note = "Wiederholung unregelmaessig"
        rows.append((s, round(flo, 1), round(fhi, 1), round(rlo, 1), round(rhi, 1), chance,
                     len(ts), len(gaps), note))
    rows.sort(key=lambda r: r[1])
    return rows, dropped


def fmt(x):
    return ("%.1f" % x).rstrip("0").rstrip(".") if x != int(x) else str(int(x))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cache", default=os.path.join(os.path.expanduser("~"), ".cache", "wcl_timers"))
    ap.add_argument("--fights", type=int, default=20, help="hoechstens so viele Kaempfe je Boss")
    ap.add_argument("--min", type=int, default=3, help="mindestens so viele Kaempfe je Boss")
    ap.add_argument("--players", type=int, default=600, help="hoechstens so viele Spieler nach Dungeonberichten fragen")
    ap.add_argument("--report", action="append", default=[], help="zusaetzlicher Bericht (Code)")
    a = ap.parse_args()
    api = Api(a.cache)
    print(f"Punkte frei in dieser Stunde: {api.budget():.0f}")

    rows = codex_raids()
    raid_found, raid_keys = raid_fights(api, rows, a.fights)
    dkeys, dnpcs = codex_dungeon_encounters()

    segs = {}                                        # Codex-Schluessel -> Abschnitte
    for enc, fl in raid_found.items():
        for code, fid in fl:
            for s in segments_for(api, code, {enc}, raid_npcs):
                if s["fight"] == fid:
                    segs.setdefault(raid_keys[enc], []).append(s)
    for enc in raid_keys:
        if not raid_found.get(enc):
            print(f"  ohne Sieg in den Ranglisten: {raid_keys[enc]}")

    want = set(dkeys)
    seen_seg = set()

    def take(code):
        for sg in segments_for(api, code, want, dnpcs):
            k = dkeys[sg["enc"]]
            sid = (sg["code"], sg["fight"], sg["start"])
            if sid not in seen_seg and len(segs.get(k, [])) < a.fights:
                seen_seg.add(sid)
                segs.setdefault(k, []).append(sg)

    def enough():
        return all(len(segs.get(k, [])) >= a.fights for k in set(dkeys.values()))

    codes = dungeon_reports(api) + a.report
    known = set(codes)
    for code in codes:
        take(code)
    raid_codes = []
    for fl in raid_found.values():
        for code, _ in fl:
            if code not in raid_codes:
                raid_codes.append(code)
    extra = 0
    for code in more_dungeon_reports(api, raid_codes, known, enough, a.players):
        take(code)
        extra += 1
    print(f"Dungeonberichte: {len(codes)} aus der Liste, {extra} ueber die Spieler")
    have = {k.split("/")[0] for k in segs}
    for d in sorted({k.split("/")[0] for k in dkeys.values()} - have):
        print(f"  ohne jeden Kampf: {d}")

    raid_ids = {r[0] for r in rows}
    result, report_lines = {}, []
    for k in sorted(segs):
        fl = segs[k]
        if len(fl) < a.min:
            report_lines.append(f"  {k}: nur {len(fl)} Kaempfe - ausgelassen")
            continue
        data = []
        for s in fl:
            try:
                data.append(((s["end"] - s["start"]) / 1000.0, casts(api, s)))
            except (urllib.error.URLError, TimeoutError, Denied) as e:
                print(f"  {k}: Kampf {s['code']}#{s['fight']} uebersprungen ({e})", file=sys.stderr)
        if len(data) < a.min:
            report_lines.append(f"  {k}: nur {len(data)} lesbare Kaempfe - ausgelassen")
            continue
        rows_, dropped = analyse(data)
        if not rows_:
            report_lines.append(f"  {k}: {len(data)} Kaempfe, kein Zauber mit fester Zeit")
            continue
        result[k] = (len(data), rows_)
        report_lines.append(f"  {k}: {len(data)} Kaempfe, {len(rows_)} Zauber"
                            + (f" (Begleitzauber weg: {dropped})" if dropped else ""))
        for r in rows_:
            report_lines.append(f"      {r[0]}: erst {r[1]}-{r[2]}, wieder {r[3]}-{r[4]}, {r[5]} %, "
                                f"{r[6]} Kaempfe/{r[7]} Abstaende {r[8]}")

    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Zeiten der Bossfaehigkeiten aus dem Live-Spiel, gemessen (1.1.3.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_wcl_timers.py - nicht von Hand",
        "-- aendern. Quelle (fuer Betreuer): Warcraft Logs Forever, oeffentliche",
        "-- Berichte (Stand " + time.strftime("%d.%m.%Y") + "), nur Zahlen: Encounter, Zauber, Zeitpunkte.",
        "-- Art `community` - von Spielern im Live-Spiel aufgezeichnet.",
        "--",
        "--   [\"Instanz/Boss\"] = {  -- Kaempfe",
        "--       { Zauber, erst_frueh, erst_spaet, wieder_frueh, wieder_spaet, Chance },  -- Sekunden",
        "--   }",
        "-- Raidbosse: sync = false (geheime Zauber stellen die Uhr nicht).",
        "-- Zeit = Beginn des Wirkens ab Kampfbeginn. wieder_frueh = 0: nur der erste",
        "-- Einsatz hat eine Uhr. Gelesen von ui/bosstimers.lua (nach",
        "-- data/boss_timers_live.lua, vor data/boss_timers_classic.lua).",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.BossTimersLogs = {",
    ]
    for k in sorted(result):
        n, rws = result[k]
        lines.append(f'    ["{k}"] = {{  -- {n} Kaempfe')
        # Raidbosse wirken viele Zauber mit geheimem Namen: dort faengt ein
        # offenes Fenster keinen geheimen Zauber (sync = false), sonst setzte
        # jeder Schlag die Uhr zurueck. In Dungeons wie der Classic-Bestand.
        sync = ", sync = false" if k.split("/")[0] in raid_ids else ""
        for r in rws:
            lines.append(f"        {{ {r[0]}, {fmt(r[1])}, {fmt(r[2])}, {fmt(r[3])}, {fmt(r[4])}, {r[5]}{sync} }},")
        lines.append("    },")
    lines.append("}")
    open(OUT, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("\n".join(report_lines))
    print(f"{len(result)} Bosse geschrieben nach {os.path.relpath(OUT, ROOT)}")
    print(f"Punkte frei: {api.budget():.0f}")


if __name__ == "__main__":
    main()
