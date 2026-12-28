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
Zuordnung zum Codex ueber Encounter-Nummern (data/raids.lua,
data/boss_ids_nf.lua) - fehlt einem Raidboss die Nummer, ueber den Namen
der Begegnung bei Warcraft Logs (Name oder `was`).

Seit 1.1.3.0 ausserdem (Wunsch: „mach 1, 2, 3 und die Markierung“):
  1. Encounter-Nummern, die der Codex nicht kennt, werden gelernt, wenn in
     mindestens 3 Siegen und >= 80 % davon die NPC-Nummer genau eines
     Codex-Bosses ohne Nummer mitkaempft -> data/boss_ids_logs.lua
     (gelesen von modules/bossid.lua nach data/boss_ids_nf.lua).
  2. Bosse ohne Encounter-Nummer: ueber ihre NPC-Nummer in den Abschnitten
     ohne Encounter; Kampfbeginn = Beginn des Abschnitts, Ende = Tod des
     Bosses (ohne Tod kein Kampf).
  3. Weitere Berichte ueber Besitzer und Gilden bekannter Berichte
     (hoechstens --scan neue).
  4. Bosse mit genug Kaempfen, aber ohne Zauber mit fester Zeit, stehen mit
     `{ n = Kaempfe }` im Bestand: gemessen, keine Uhr - nicht dasselbe
     wie ungemessen.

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

1.1.30.0 (Spieler, Baronin Anastari: "hier geht der Bossmod nicht weiter"):
Dungeonbosse bekommen solche Zauber als WEITES Fenster (`loose = true`) -
"Stille: erst nach 8-35 s, dann alle 16-29 s" ist wahr und nuetzt, "keine
feste Zeit" war es nicht. Grenzen: LOOSE_FIRST, LOOSE_REPEAT, LOOSE_RATIO.
Dazu `sync` je Zauber: "cast" (mit Zauberleiste) oder "instant" - in Dungeons
ist der Name geheim, die Art des Ereignisses nicht. Wirkt der Boss oft andere
Zauber derselben Art (FILLER), faengt das Fenster nichts (`sync = false`).

--offline: nur der Zwischenspeicher, keine Abfrage (neu auswerten).
"""
import argparse
import base64
import glob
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
OUT_IDS = os.path.join(ROOT, "data", "boss_ids_logs.lua")
TOKEN_URL = "https://forever.warcraftlogs.com/oauth/token"
API_URL = "https://www.warcraftlogs.com/api/v2/client"
EXPANSION = 3001          # "Forever" bei Warcraft Logs
DUNGEON_ZONE = 3000
MAX_SPELLS = 6
MAX_RAID = 8              # Raidkaempfe dauern laenger und haben mehr feste Zeiten
ENOUGH = 5                # so oft gesehen, dass kurze Kaempfe nicht mehr dagegen zaehlen
FIRST_SPREAD = 20         # erster Einsatz streut mehr: keine Uhr, ausgelassen
REPEAT_SPREAD = 15        # Wiederholung streut mehr: nur der erste Einsatz
LOOSE_FIRST = 45          # weites Fenster: erster Einsatz
LOOSE_REPEAT = 30         # weites Fenster: Wiederholung streut hoechstens so weit
LOOSE_GAPS = 5            # weites Fenster: so viele Abstaende mindestens
LOOSE_RATIO = 4           # ... und spaet <= 4 x frueh
FILLER = 0.25             # Anteil fremder Zauber derselben Art, ab dem sync = false gilt
raid_npcs = {}            # Encounter -> {NPC-Nummer aus data/raids.lua}


# -------------------------------------------------- Zugang, Abfragen

class Denied(RuntimeError):
    """Privater Bericht - der Schnittstelle nach nicht sichtbar."""


def code_of(variables):
    return str(variables.get("c") or variables.get("i") or "")


class Api:
    def __init__(self, cache):
        self.cache = cache
        self.offline = False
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

    def q(self, query, variables=None, cached=True, listing=False):
        """listing=True (1.1.13.0): Listen von Berichten und Ranglisten
        aendern sich mit jedem hochgeladenen Kampf - sie liegen in einem
        Unterordner je Tag (lists-JJJJMMTT), damit ein neuer Lauf neue
        Berichte findet. Inhalte eines Berichts bleiben im Cache."""
        variables = variables or {}
        key = hashlib.sha1((query + json.dumps(variables, sort_keys=True)).encode()).hexdigest()
        folder = self.cache
        if listing:
            folder = os.path.join(self.cache, "lists-" + time.strftime("%Y%m%d"))
            os.makedirs(folder, exist_ok=True)
        path = os.path.join(folder, key + ".json")
        if cached and os.path.exists(path):
            data = json.load(open(path))
            if data.get("__denied__"):
                raise Denied(code_of(variables))
            return data
        if self.offline:
            raise Denied(code_of(variables))
        body = json.dumps({"query": query, "variables": variables}).encode()
        attempt, waits = 0, 0
        while True:
            req = urllib.request.Request(API_URL, data=body, headers={
                "Authorization": "Bearer " + self._token(),
                "Content-Type": "application/json", "Accept": "application/json"})
            try:
                with urllib.request.urlopen(req, timeout=120) as r:
                    data = json.load(r)
                break
            except urllib.error.HTTPError as e:
                # 1.1.13.0: die Grenze gilt je Stunde - bis zu zwei Stunden warten,
                # ohne dabei Versuche fuer echte Fehler zu verbrauchen (vorher brach
                # der Lauf nach fuenf Wartezeiten mit einem Fehler ab).
                if e.code == 429 and waits < 12:
                    waits += 1
                    print("  Grenze der Schnittstelle erreicht - warte 10 min", file=sys.stderr)
                    time.sleep(600)
                    continue
                if e.code in (409, 500, 502, 503, 504) and attempt < 4:
                    attempt += 1
                    time.sleep(15 * attempt)      # Server ueberlastet: kurz warten
                    continue
                raise
            except (urllib.error.URLError, TimeoutError):
                if attempt < 4:
                    attempt += 1
                    time.sleep(15 * attempt)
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

    def q_lists(self, query, variables=None):
        """Eine Liste frisch (listing=True) UND jede frueher gespeicherte
        Antwort derselben Frage (Cache ohne Tag, fruehere Tage) - neue
        Berichte kommen dazu, alte gehen nicht verloren. Ohne das fielen am
        13.12.2026 Wailing Caverns und Jergosh weg: wer jetzt spielt, levelt
        dort kaum noch, die frische Liste nennt ihre Berichte nicht mehr."""
        variables = variables or {}
        out = [] if self.offline else [self.q(query, variables, listing=True)]
        key = hashlib.sha1((query + json.dumps(variables, sort_keys=True)).encode()).hexdigest() + ".json"
        today = os.path.join(self.cache, "lists-" + time.strftime("%Y%m%d"), key)
        older = [os.path.join(self.cache, key)]
        older += sorted(glob.glob(os.path.join(self.cache, "lists-*", key)), reverse=True)
        for path in older:
            if path == today or not os.path.exists(path):
                continue
            try:
                data = json.load(open(path))
            except (OSError, ValueError):
                continue
            if not data.get("__denied__"):
                out.append(data)
        return out

    def cached_report_codes(self, zone):
        """Dungeonberichte, die fruehere Laeufe schon in Listen gefunden haben
        (Spieler, Besitzer, Gilden, Liste der Zone) - ohne eine Abfrage. Die
        Auswahl der Spieler haengt an den Raidberichten und ist begrenzt; ohne
        das verlor ein Lauf mit anderen Raidberichten alte Dungeonberichte."""
        out = []
        paths = glob.glob(os.path.join(self.cache, "*.json")) + glob.glob(os.path.join(self.cache, "lists-*", "*.json"))
        for path in sorted(paths):
            try:
                with open(path) as fh:
                    head = fh.read(40)
                    if not (head.startswith('{"characterData"') or head.startswith('{"reportData": {"reports"')):
                        continue
                    fh.seek(0)
                    data = json.load(fh)
            except (OSError, ValueError):
                continue
            rows = []
            if "characterData" in data:
                c = (data["characterData"] or {}).get("character") or {}
                rows = ((c.get("recentReports") or {}).get("data")) or []
                rows = [x for x in rows if (x.get("zone") or {}).get("id") == zone]
            else:
                rows = ((data["reportData"] or {}).get("reports") or {}).get("data") or []
                # Listen der Zone, der Besitzer und Gilden fragen nur die Dungeonzone ab;
                # traegt eine Zeile ihre Zone, muss sie stimmen.
                rows = [x for x in rows if "zone" not in x or (x.get("zone") or {}).get("id") == zone]
            for x in rows:
                if x.get("code") and x["code"] not in out:
                    out.append(x["code"])
        return out

    def has(self, query, variables):
        key = hashlib.sha1((query + json.dumps(variables, sort_keys=True)).encode()).hexdigest()
        return os.path.exists(os.path.join(self.cache, key + ".json"))

    def stand(self):
        """Tag der juengsten Listen im Zwischenspeicher (fuer --offline)."""
        days = sorted(re.findall(r"lists-(\d{8})", " ".join(os.listdir(self.cache))))
        d = days[-1] if self.offline and days else time.strftime("%Y%m%d")
        return f"{d[6:8]}.{d[4:6]}.{d[:4]}"

    def budget(self):
        if self.offline:
            return 0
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
    by_key, npc_key = {}, {}
    for a, b, c in re.findall(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', npart):
        by_key.setdefault(f"{b}/{c}", set()).add(int(a))
        npc_key[int(a)] = f"{b}/{c}"
    return enc, {e: by_key.get(k, set()) for e, k in enc.items()}, npc_key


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
                more = False
                rows_seen = False
                for ans in api.q_lists("query($e:Int,$p:Int){ worldData { encounter(id:$e) { characterRankings(metric:dps, page:$p) } } }",
                                       {"e": rid, "p": page}):
                    d = ans["worldData"]["encounter"]
                    cr = d and d["characterRankings"]
                    if not cr or not isinstance(cr, dict) or not cr.get("rankings"):
                        continue
                    rows_seen = True
                    for r in cr["rankings"]:
                        f = (r["report"]["code"], r["report"]["fightID"])
                        if f not in fights:
                            fights.append(f)
                    more = more or bool(cr.get("hasMorePages"))
                if not rows_seen or not more:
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
                answers = api.q_lists("query($i:Int){ characterData { character(id:$i) { recentReports(limit:100) { data { code zone { id } } } } } }",
                                      {"i": ch["id"]})
            except Denied:
                continue
            for d in answers:
                c = (d["characterData"] or {}).get("character")
                for x in ((c or {}).get("recentReports") or {}).get("data") or []:
                    if (x.get("zone") or {}).get("id") == DUNGEON_ZONE and x["code"] not in known:
                        known.add(x["code"])
                        yield x["code"]
            if enough and enough():
                return
    print(f"  Spieler durchsucht: {len(seen_chars)}")


def rep_of(api, code):
    try:
        return report(api, code)
    except Denied:
        return None


def learn_encounters(api, codes, enc, npc_key, min_kills=3, share=0.8):
    """Encounter-Nummern, die der Codex nicht kennt: in jedem Sieg die Codex-
    Bosse ohne Nummer, deren NPC mitkaempft. Gelernt, wenn ein Boss in
    >= share der Siege dabei ist und kein zweiter auch."""
    have = set(enc.values())
    stats = {}
    for code in codes:
        rep = rep_of(api, code)
        if not rep:
            continue
        actors = {a["id"]: a for a in rep["masterData"]["actors"]}
        for f in rep["fights"]:
            for p in f.get("dungeonPulls") or []:
                e = (p.get("encounterID") or 0) % 50000
                if not e or e in enc or not p.get("kill"):
                    continue
                keys = {npc_key.get(actors[n["id"]]["gameID"]) for n in p.get("enemyNPCs") or [] if n["id"] in actors}
                keys = {k for k in keys if k and k not in have}
                st = stats.setdefault(e, [0, {}])
                st[0] += 1
                for k in keys:
                    st[1][k] = st[1].get(k, 0) + 1
    learned = {}
    for e, (n, c) in sorted(stats.items()):
        top = sorted(c.items(), key=lambda x: -x[1])
        if n >= min_kills and top and top[0][1] >= share * n and (len(top) == 1 or top[1][1] < share * n):
            learned[e] = top[0][0]
            print(f"  Encounter {e} gelernt: {top[0][0]} ({top[0][1]} von {n} Siegen)")
        elif n >= min_kills:
            print(f"  Encounter {e}: {n} Siege, keinem Codex-Boss eindeutig zuzuordnen")
    return learned


DEATHS_Q = """query($c:String,$f:[Int],$s:Float,$e:Float){ reportData { report(code:$c) {
  events(fightIDs:$f, startTime:$s, endTime:$e, dataType:Deaths, hostilityType:Enemies, limit:10000) { data } } } }"""


def npc_segments(api, code, rep, keys_npc, want):
    """Bosse ohne Encounter-Nummer: Abschnitte ohne bekannte Encounter, in
    denen ein NPC des Bosses mitkaempft und stirbt. Beginn = Beginn des
    Abschnitts, Ende = Tod des Bosses (der letzte, bei mehreren NPCs)."""
    actors = {a["id"]: a for a in rep["masterData"]["actors"]}
    segs = []
    for f in rep["fights"]:
        for p in f.get("dungeonPulls") or []:
            e = (p.get("encounterID") or 0) % 50000
            if e in want:
                continue
            by_key = {}
            for n in p.get("enemyNPCs") or []:
                a = actors.get(n["id"])
                if a and a["gameID"] in keys_npc:
                    by_key.setdefault(keys_npc[a["gameID"]], set()).add(n["id"])
            if not by_key:
                continue
            try:
                d = api.q(DEATHS_Q, {"c": code, "f": [f["id"]], "s": p["startTime"], "e": p["endTime"]})
            except (urllib.error.URLError, TimeoutError, Denied):
                continue
            died = {}
            for x in d["reportData"]["report"]["events"]["data"]:
                if x.get("type") == "death" and x.get("targetID") is not None:
                    died[x["targetID"]] = max(died.get(x["targetID"], 0), x["timestamp"])
            for k, ids in by_key.items():
                if not all(i in died for i in ids):
                    continue                      # Boss lebt noch: kein Sieg
                end = max(died[i] for i in ids)
                if end - p["startTime"] < 5000:
                    continue
                segs.append({"key": k, "code": code, "fight": f["id"], "enc": None,
                             "start": p["startTime"], "end": end, "boss": sorted(ids)})
    return segs


OWNER_Q = "query($c:String){ reportData { report(code:$c) { owner { id } guild { id } } } }"
BY_USER_Q = "query($u:Int,$z:Int){ reportData { reports(userID:$u, zoneID:$z, limit:100) { data { code } } } }"
BY_GUILD_Q = "query($g:Int,$z:Int){ reportData { reports(guildID:$g, zoneID:$z, limit:100) { data { code } } } }"


def owner_guild_reports(api, start, known, cap):
    """Weitere Dungeonberichte: Besitzer und Gilden bekannter Berichte, und
    deren Berichte wieder (Breitensuche), hoechstens `cap` neue."""
    queue, seen_u, seen_g, found = list(start), set(), set(), 0
    i = 0
    while i < len(queue) and found < cap:
        code = queue[i]
        i += 1
        try:
            r = (api.q(OWNER_Q, {"c": code})["reportData"]["report"]) or {}
        except (Denied, RuntimeError, urllib.error.URLError, TimeoutError):
            continue
        lists = []
        u, g = (r.get("owner") or {}).get("id"), (r.get("guild") or {}).get("id")
        if u and u not in seen_u:
            seen_u.add(u)
            lists.append((BY_USER_Q, {"u": u, "z": DUNGEON_ZONE}))
        if g and g not in seen_g:
            seen_g.add(g)
            lists.append((BY_GUILD_Q, {"g": g, "z": DUNGEON_ZONE}))
        for qq, v in lists:
            try:
                d = [x for ans in api.q_lists(qq, v) for x in ans["reportData"]["reports"]["data"]]
            except (Denied, RuntimeError, urllib.error.URLError, TimeoutError):
                continue
            for x in d:
                if x["code"] not in known and found < cap:
                    known.add(x["code"])
                    queue.append(x["code"])
                    found += 1
                    yield x["code"]
    print(f"  Besitzer {len(seen_u)}, Gilden {len(seen_g)} durchsucht")


def dungeon_reports(api):
    codes, page = [], 1
    while True:
        more = False
        for ans in api.q_lists("query($z:Int,$p:Int){ reportData { reports(zoneID:$z, limit:100, page:$p) { data { code } has_more_pages } } }",
                               {"z": DUNGEON_ZONE, "p": page}):
            d = ans["reportData"]["reports"]
            codes += [r["code"] for r in d["data"] if r["code"] not in codes]
            more = more or bool(d["has_more_pages"])
        if not more:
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


def sync_of(spells, listed, s):
    """Welches geheime Ereignis dieses Zaubers Fenster fangen darf."""
    bc = spells[s]["bc"]
    same = [x for x, e in spells.items() if e["bc"] == bc]
    total = sum(len(t) for x in same for t in spells[x]["times"])
    other = sum(len(t) for x in same if x not in listed for t in spells[x]["times"])
    if total and other / total > FILLER:
        return "false"
    return '"cast"' if bc else '"instant"'


def analyse(fights, loose=False):
    """fights: Liste von (Dauer s, {Zauber: ([Zeiten], begincast?)})."""
    n = len(fights)
    spells = {}
    for i, (dur, per) in enumerate(fights):
        for s, (t, bc) in per.items():
            e = spells.setdefault(s, {"times": [], "bc": False, "by": {}})
            e["times"].append(t)
            e["by"][i] = t
            e["bc"] = e["bc"] or bc
    cand = []
    for s, e in spells.items():
        total = sum(len(t) for t in e["times"])
        # 1.1.39.3: gezaehlt gegen die Kaempfe, die lang genug waren. Vorher
        # flog eine sichere Faehigkeit bei 90 s raus, sobald die meisten Siege
        # kuerzer sind. Ab 5 Kaempfen mit dem Zauber, sonst wie bisher.
        pres = len(e["times"]) / n
        if len(e["times"]) >= ENOUGH:
            early = pct([t[0] for t in e["times"]], 0.1, 0.9)[0]
            pres = min(1.0, len(e["times"]) / max(1, sum(1 for dur, _ in fights if dur >= early)))
        gaps = [b - a for t in e["times"] for a, b in zip(t, t[1:])]
        if pres < 0.5 or total < 3:
            continue
        if gaps and statistics.median(gaps) < 5:
            continue
        cand.append((not e["bc"], -pres, -total, s))
    cand.sort()
    kept, dropped = [], []
    for _, _, _, s in cand:
        # 1.1.30.0: je Kampf vergleichen. Vorher standen die Zeiten aller Kaempfe
        # in einem Topf - bei 30 Kaempfen liegt dort fast immer irgendein
        # Einsatz binnen 0,6 s, und echte Faehigkeiten galten als Begleitzauber.
        mine = spells[s]["by"]
        count = sum(len(t) for t in mine.values())
        near = 0
        for k in kept:
            other = spells[k]["by"]
            near = max(near, sum(1 for i, t in mine.items() for x in t
                                 if any(abs(x - y) <= 0.6 for y in other.get(i, ()))))
        if count and near / count >= 0.8:
            dropped.append(s)
            continue
        kept.append(s)
    rows = []
    for s in kept:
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
        wide = False
        if fhi - flo > FIRST_SPREAD:
            if not loose or fhi - flo > LOOSE_FIRST:
                continue                 # Beginn haengt an Phase/Leben - keine Uhr
            wide = True
        # Viele Dungeonkaempfe sind vorbei, bevor ein Zauber zum zweiten Mal
        # kommt. Dauert einer laenger, gilt, was die laengeren gezeigt haben
        # (mindestens LOOSE_GAPS Abstaende) - als weites Fenster.
        # Selten ist sie nur, wenn sie auch dort ausblieb, wo noch Zeit war.
        rare = multi < len(ts) / 2
        if rare and len(gaps) >= ENOUGH:
            mid = statistics.median(gaps)
            room = sum(1 for i, t in spells[s]["by"].items() if fights[i][0] - t[0] >= mid)
            rare = multi < room / 2
        if gaps and (not rare or (loose and len(gaps) >= LOOSE_GAPS)):
            wide = wide or rare
            rlo, rhi = pct(gaps, 0.1, 0.9)
            if rhi > 3 * rlo or rhi - rlo > REPEAT_SPREAD:
                if loose and rlo > 0 and rhi <= LOOSE_RATIO * rlo and rhi - rlo <= LOOSE_REPEAT:
                    wide = True
                else:
                    rlo = rhi = 0
                    note = "Wiederholung unregelmaessig"
        rows.append((s, round(flo, 1), round(fhi, 1), round(rlo, 1), round(rhi, 1), chance,
                     len(ts), len(gaps), note, wide))
    # Zuerst, was eine feste Zeit hat (Reihenfolge wie bisher), dann die weiten Fenster.
    rows.sort(key=lambda r: r[9])
    rows = rows[:MAX_SPELLS if loose else MAX_RAID]
    listed = {r[0] for r in rows}
    rows = [r + (sync_of(spells, listed, r[0]),) for r in rows]
    rows.sort(key=lambda r: r[1])
    return rows, dropped


def old_rows():
    """Die gemessenen Zeilen der bestehenden Datei: Boss -> {Zauber: Zeile}."""
    out, key = {}, None
    if not os.path.exists(OUT):
        return out
    for line in open(OUT, encoding="utf-8").read().splitlines():
        m = re.match(r'    \["([^"]+)"\] = \{', line)
        if m:
            key = m.group(1)
            continue
        m = re.match(r"        \{ (\d+), ([\d.]+), ([\d.]+), ([\d.]+), ([\d.]+), (\d+), sync = (\S+?)(, loose = true)? \}", line)
        if m and key:
            v = [float(m.group(i)) for i in range(2, 6)]
            out.setdefault(key, {})[int(m.group(1))] = (int(m.group(1)), *v, int(m.group(6)), m.group(7), bool(m.group(8)))
    return out


def carry(old, rows, fights):
    """1.1.39.3: nicht gemessen ist nicht "gibt es nicht". Dauern die Kaempfe
    dieses Laufs nicht lang genug, um einen Zauber oder seine Wiederholung zu
    sehen (weniger als ENOUGH Gelegenheiten), bleibt die fruehere Messung
    stehen. Was genug Gelegenheit hatte und anders kam, ersetzt sie."""
    kept, out, have = 0, [], set()
    for r in rows:
        have.add(r[0])
        o = old.get(r[0])
        if o and not o[7] and o[3] > 0 and r[3] == 0 and not r[8]:
            room = sum(1 for dur, per in fights if r[0] in per and dur - per[r[0]][0][0] >= o[3])
            if room < ENOUGH:
                r = r[:3] + (o[3], o[4]) + r[5:8] + ("Wiederholung aus frueherem Lauf",) + r[9:]
                kept += 1
        out.append(r)
    for sid, o in old.items():
        if sid in have or o[7]:
            continue
        if sum(1 for dur, _ in fights if dur >= o[1]) < ENOUGH:
            out.append((sid, o[1], o[2], o[3], o[4], o[5], 0, 0, "aus frueherem Lauf", False, o[6]))
            kept += 1
    out.sort(key=lambda r: r[1])
    return out, kept


def old_raids(raid_ids):
    """Die Raidbloecke der bestehenden Datei, Zeile fuer Zeile (fuer --offline)."""
    out, key = {}, None
    for line in open(OUT, encoding="utf-8").read().splitlines():
        m = re.match(r'    \["([^"/]+)/[^"]+"\] = \{', line)
        if m:
            key = line.split('"')[1] if m.group(1) in raid_ids else None
        if key:
            out.setdefault(key, []).append(line)
        if line == "    }," or line == "}":
            key = None
    return out


def fmt(x):
    return ("%.1f" % x).rstrip("0").rstrip(".") if x != int(x) else str(int(x))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cache", default=os.path.join(os.path.expanduser("~"), ".cache", "wcl_timers"))
    ap.add_argument("--fights", type=int, default=20, help="hoechstens so viele Kaempfe je Boss")
    ap.add_argument("--min", type=int, default=3, help="mindestens so viele Kaempfe je Boss")
    ap.add_argument("--players", type=int, default=600, help="hoechstens so viele Spieler nach Dungeonberichten fragen")
    ap.add_argument("--report", action="append", default=[], help="zusaetzlicher Bericht (Code)")
    ap.add_argument("--scan", type=int, default=1500, help="hoechstens so viele neue Berichte ueber Besitzer und Gilden")
    ap.add_argument("--offline", action="store_true", help="nur der Zwischenspeicher, keine Abfrage")
    a = ap.parse_args()
    api = Api(a.cache)
    api.offline = a.offline
    print(f"Punkte frei in dieser Stunde: {api.budget():.0f}")

    rows = codex_raids()
    raid_found, raid_keys = raid_fights(api, rows, a.fights)
    dkeys, dnpcs, npc_key = codex_dungeon_encounters()

    segs = {}                                        # Codex-Schluessel -> Abschnitte
    # 1.1.13.0: derselbe Kampf steht oft in vielen Berichten (mehrfach
    # hochgeladen, im Raid von mehreren Spielern; ein Bericht wiederholte
    # denselben Abschnitt dutzendfach ohne einen Zauber). Gleicher Boss und
    # gleiche Dauer auf 0,1 s = ein Kampf. Vorher fuellte so ein einziger Kampf
    # die ganze Stichprobe eines Bosses, und leere Kopien rechneten feste
    # Zeiten weg (Minloth).
    seen_fp = set()
    dupes = [0]

    def fresh(k, sg):
        fp = (k, round((sg["end"] - sg["start"]) / 100.0))
        if fp in seen_fp:
            dupes[0] += 1
            return False
        seen_fp.add(fp)
        return True

    for enc, fl in raid_found.items():
        for code, fid in fl:
            for s in segments_for(api, code, {enc}, raid_npcs):
                if s["fight"] == fid and fresh(raid_keys[enc], s):
                    segs.setdefault(raid_keys[enc], []).append(s)
    for enc in raid_keys:
        if not raid_found.get(enc):
            print(f"  ohne Sieg in den Ranglisten: {raid_keys[enc]}")

    # Berichte sammeln: Liste der Zone, Spieler der Raidberichte, dann
    # Besitzer und Gilden aller bekannten Berichte.
    codes = dungeon_reports(api) + a.report
    known = set(codes)
    raid_codes = []
    for fl in raid_found.values():
        for code, _ in fl:
            if code not in raid_codes:
                raid_codes.append(code)
    by_players = [] if a.offline else list(more_dungeon_reports(api, raid_codes, known, None, a.players))
    codes += by_players
    by_owner = [] if a.offline else list(owner_guild_reports(api, list(codes), known, a.scan))
    codes += by_owner
    by_cache = [c for c in api.cached_report_codes(DUNGEON_ZONE) if c not in known]
    known.update(by_cache)
    codes += by_cache
    print(f"Dungeonberichte: {len(codes)} ({len(by_players)} ueber Spieler, {len(by_owner)} ueber Besitzer/Gilden, "
          f"{len(by_cache)} aus frueheren Laeufen)")

    # 1. Encounter-Nummern lernen, die der Codex nicht kennt.
    learned = learn_encounters(api, codes, dkeys, npc_key)
    for e, k in learned.items():
        dkeys[e] = k
        dnpcs[e] = {n for n, kk in npc_key.items() if kk == k}
    want = set(dkeys)
    with_enc = set(dkeys.values())
    keys_npc = {n: k for n, k in npc_key.items() if k not in with_enc}

    seen_seg = set()

    def add(k, sg):
        if a.offline and not api.has(EVENTS_Q, {"c": sg["code"], "f": [sg["fight"]], "s": sg["start"], "e": sg["end"]}):
            return
        sid = (sg["code"], sg["fight"], sg["start"])
        if sid not in seen_seg and len(segs.get(k, [])) < a.fights and fresh(k, sg):
            seen_seg.add(sid)
            segs.setdefault(k, []).append(sg)

    for code in codes:
        for sg in segments_for(api, code, want, dnpcs):
            add(dkeys[sg["enc"]], sg)
    # 2. Bosse ohne Encounter-Nummer ueber die NPC-Nummer.
    for code in codes:
        if all(len(segs.get(k, [])) >= a.fights for k in set(keys_npc.values())):
            break
        rep = rep_of(api, code)
        if not rep:
            continue
        if not any(n.get("gameID") in keys_npc for f in rep["fights"] for n in f.get("enemyNPCs") or []):
            continue
        for sg in npc_segments(api, code, rep, keys_npc, want):
            if len(segs.get(sg["key"], [])) < a.fights:
                add(sg["key"], sg)
    print(f"  doppelte Kaempfe verworfen: {dupes[0]}")
    have = {k.split("/")[0] for k in segs}
    all_keys = set(dkeys.values()) | set(npc_key.values())
    for d in sorted({k.split("/")[0] for k in all_keys} - have):
        print(f"  ohne jeden Kampf: {d}")
    for k in sorted(set(npc_key.values()) - set(segs)):
        print(f"  ohne Sieg in den Berichten: {k}")

    raid_ids = {r[0] for r in rows}
    result, report_lines, before, carried = {}, [], old_rows(), 0
    for k in sorted(segs):
        if a.offline and k.split("/")[0] in raid_ids:
            continue                     # ohne Ranglisten: der alte Stand bleibt (old_raids)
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
        rows_, dropped = analyse(data, loose=k.split("/")[0] not in raid_ids)
        rows_, more = carry(before.get(k, {}), rows_, data)
        carried += more
        if not rows_:
            report_lines.append(f"  {k}: {len(data)} Kaempfe, kein Zauber mit fester Zeit")
            result[k] = (len(data), [])
            continue
        result[k] = (len(data), rows_)
        report_lines.append(f"  {k}: {len(data)} Kaempfe, {len(rows_)} Zauber"
                            + (f" (Begleitzauber weg: {dropped})" if dropped else ""))
        for r in rows_:
            report_lines.append(f"      {r[0]}: erst {r[1]}-{r[2]}, wieder {r[3]}-{r[4]}, {r[5]} %, "
                                f"{r[6]} Kaempfe/{r[7]} Abstaende {r[8]}{' weites Fenster' if r[9] else ''} sync={r[10]}")

    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Zeiten der Bossfaehigkeiten aus dem Live-Spiel, gemessen (1.1.3.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_wcl_timers.py - nicht von Hand",
        "-- aendern. Quelle (fuer Betreuer): Warcraft Logs Forever, oeffentliche",
        "-- Berichte (Stand " + api.stand() + "), nur Zahlen: Encounter, Zauber, Zeitpunkte.",
        "-- Art `community` - von Spielern im Live-Spiel aufgezeichnet.",
        "--",
        "--   [\"Instanz/Boss\"] = {  -- Kaempfe",
        "--       { Zauber, erst_frueh, erst_spaet, wieder_frueh, wieder_spaet, Chance },  -- Sekunden",
        "--   }",
        "--   [\"Instanz/Boss\"] = { n = Kaempfe },  -- gemessen, kein Zauber mit fester Zeit",
        "-- loose = true: weites Fenster (streut stark) - \"fruehestens nach\", keine Uhr.",
        "-- sync: welches geheime Ereignis die Uhr stellt (\"cast\" mit Zauberleiste,",
        "-- \"instant\" ohne, false = keins). Raidbosse: immer false.",
        "-- Bosse ohne Encounter-Nummer: Kampfbeginn = Beginn des Abschnitts bei",
        "-- Warcraft Logs, Ende = Tod des Bosses.",
        "-- Zeit = Beginn des Wirkens ab Kampfbeginn. wieder_frueh = 0: nur der erste",
        "-- Einsatz hat eine Uhr. Gelesen von ui/bosstimers.lua (nach",
        "-- data/boss_timers_live.lua, vor data/boss_timers_classic.lua).",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.BossTimersLogs = {",
    ]
    old = old_raids(raid_ids) if a.offline else {}
    for k in sorted(set(result) | set(old)):
        if k in old:
            lines += old[k]
            continue
        n, rws = result[k]
        if not rws:
            lines.append(f'    ["{k}"] = {{ n = {n} }},  -- gemessen, keine feste Zeit')
            continue
        lines.append(f'    ["{k}"] = {{  -- {n} Kaempfe')
        # Raidbosse wirken viele Zauber mit geheimem Namen: dort faengt ein
        # offenes Fenster keinen geheimen Zauber (sync = false), sonst setzte
        # jeder Schlag die Uhr zurueck. In Dungeons wie der Classic-Bestand.
        raid = k.split("/")[0] in raid_ids
        for r in rws:
            sync = ", sync = " + ("false" if raid else r[10]) + (", loose = true" if r[9] else "")
            lines.append(f"        {{ {r[0]}, {fmt(r[1])}, {fmt(r[2])}, {fmt(r[3])}, {fmt(r[4])}, {r[5]}{sync} }},")
        lines.append("    },")
    lines.append("}")
    open(OUT, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    ids = [
        "--------------------------------------------------",
        "-- WeintCodex :: Encounter-Nummern aus Kampfaufzeichnungen (1.1.3.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_wcl_timers.py - nicht von Hand",
        "-- aendern. Quelle (fuer Betreuer): Warcraft Logs Forever, oeffentliche",
        "-- Berichte (Stand " + api.stand() + "). Eine Nummer steht hier, wenn",
        "-- data/boss_ids_nf.lua sie nicht kennt und in >= 3 Siegen (>= 80 %) die",
        "-- NPC-Nummer genau eines Codex-Bosses mitkaempfte. Art `community`.",
        "--   ENCOUNTER[id] = { Dungeon, Boss }   (ENCOUNTER_START des Spiels)",
        "-- Gelesen von modules/bossid.lua nach data/boss_ids_nf.lua.",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.BossIdsLogs = {",
        "    ENCOUNTER = {",
    ]
    for e in sorted(learned):
        d, b = learned[e].split("/")
        ids.append(f'        [{e}] = {{ "{d}", "{b}" }},')
    ids += ["    },", "}"]
    open(OUT_IDS, "w", encoding="utf-8").write("\n".join(ids) + "\n")
    print("\n".join(report_lines))
    print(f"{carried} Angaben aus dem frueheren Lauf behalten (Kaempfe zu kurz, um sie zu messen)")
    print(f"{sum(1 for v in result.values() if v[1])} Bosse mit Zeiten, "
          f"{sum(1 for v in result.values() if not v[1])} ohne feste Zeit nach {os.path.relpath(OUT, ROOT)}; "
          f"{len(learned)} Encounter nach {os.path.relpath(OUT_IDS, ROOT)}")
    print(f"Punkte frei: {api.budget():.0f}")


if __name__ == "__main__":
    main()
