#!/usr/bin/env python3
"""Abgleich mit dem Addon "Naowh Forever: Dungeon Journal" (1.4.0.0).

Aufruf (im Wurzelordner des Repos):

    python3 .github/scripts/import_naowh.py <NaowhForever_DungeonJournal-Ordner>

Schreibt data/dungeon_journal_nf.lua (erzeugt - nicht von Hand aendern) und
druckt einen Bericht: was uebernommen ist, was nicht, und warum.

UEBERNOMMEN WERDEN NUR FAKTEN - Gegenstandsnummern je Boss, Dropchancen,
Stufen der Bosse, Eingaenge, welche Gegenstaende der Server (noch) nicht
kennt. Keine Texte (die Tipps des Addons sind seine eigenen Saetze und
bleiben dort), kein Code, keine Grafik. Das Addon nennt keine Lizenz.

Woher das Addon seine Daten hat (nur fuer Betreuer, im Spiel steht nur die
Art `community`): Beute und Dropchancen von Wowhead Forever und wowsrc.com
(Beute in Forever), Bosse mit NPC- und Encounter-Nummern aus den
Clienttabellen (wago.tools, Build 1.60.1.x), "noch nicht im Spiel" aus
ItemSparse plus dem, was der Server tatsaechlich schickt.

DROPCHANCEN: bei Bossen, die es schon in Classic gab, zaehlt Wowhead die
Kills aus Classic Era und Forever zusammen - die Zahl ist eine Mischung.
Unter 10 Kills nennt das Addon keine (bei uns: keine Zahl, nie 0 %).

Gelesen wird ueber .github/scripts/nf_dump.lua (Datendateien in leerer
Umgebung) und .github/scripts/journal_dump.lua (der eigene Bestand vor
diesem Abgleich).
"""

import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "dungeon_journal_nf.lua")
NF_VERSION = "1.2.33"

# Schluessel des Addons -> Dungeon des Codex (Fluegel zusammengefasst).
# Schlachtzuege (Barrow Deeps, Hyjal Summit, Onyxias Hort) fehlen mit
# Absicht: ihre Listen kommen aus dem Beta-Client (data/raids.lua), die
# Reihenfolge des Addons ist nach eigener Angabe die eines Erfolgs, und
# Beute nennt es dort keine.
DUNGEON_MAP = {
    "AlcazPrison": "alcaz_island_prison", "BlackfathomDeeps": "blackfathom_deeps",
    "BlackmawHold": "blackmaw_hold", "BlackrockDepths": "blackrock_depths",
    "Dalaran": "city_of_dalaran", "Deadmines": "the_deadmines", "DireMaul": "dire_maul", "DireMaulEast": "dire_maul", "DireMaulWest": "dire_maul", "DireMaulNorth": "dire_maul",
    "DrownedCity": "drowned_city", "ExcavationSite": "excavation_site",
    "Gnomeregan": "gnomeregan", "HallOfThanes": "hall_of_thanes",
    "Kroldok": "kroldok_stronghold", "LowerBlackrockSpire": "lower_blackrock_spire",
    "Maraudon": "maraudon", "RagefireChasm": "ragefire_chasm",
    "RazorfenDowns": "razorfen_downs", "RazorfenKraul": "razorfen_kraul",
    "RuinsOfLordaeron": "ruins_of_lordaeron", "ScarletMonasteryArmory": "scarlet_monastery",
    "ScarletMonasteryCathedral": "scarlet_monastery",
    "ScarletMonasteryGraveyard": "scarlet_monastery",
    "ScarletMonasteryLibrary": "scarlet_monastery", "Scholomance": "scholomance",
    "ShadowfangKeep": "shadowfang_keep", "ShapersTerrace": "shapers_terrace",
    "Stockade": "the_stockade", "Stratholme": "stratholme", "SunkenTemple": "sunken_temple",
    "Uldaman": "uldaman", "UpperBlackrockSpire": "upper_blackrock_spire",
    "WailingCaverns": "wailing_caverns", "ZulFarrak": "zulfarrak",
}

# Gegner des Addons, die im Codex Teil eines Kampfes sind: (Dungeon, Name)
# -> (Boss, `from`). `from` steht vor der Zeile, wie im Journal.
BOSS_ALIAS = {
    ("the_deadmines", "Sneed"): ("sneeds_shredder", "Sneed"),
    ("stratholme", "Balnazzar"): ("balnazzar", None),
    ("uldaman", 'Eric "The Swift"'): ("the_lost_dwarves", None),
    ("uldaman", "Olaf"): ("the_lost_dwarves", None),
    ("blackrock_depths", "Chest of The Seven"): ("the_seven", None),
    ("blackrock_depths", "Anub'shiah"): ("ring_of_law", "Anub'shiah"),
    ("blackrock_depths", "Eviscerator"): ("ring_of_law", "Eviscerator"),
    ("blackrock_depths", "Gorosh the Dervish"): ("ring_of_law", "Gorosh"),
    ("blackrock_depths", "Grizzle"): ("ring_of_law", "Grizzle"),
    ("blackrock_depths", "Hedrum the Creeper"): ("ring_of_law", "Hedrum"),
    ("blackrock_depths", "Ok'thor the Breaker"): ("ring_of_law", "Ok'thor"),
}

TRASH = "Gegner unterwegs"

# Gegenstandsart aus Classic-Tabellen (nur fuer "noch nicht im Spiel").
WEAPON = {0: "Axt", 1: "Axt", 2: "Bogen", 3: "Schusswaffe", 4: "Streitkolben",
          5: "Streitkolben", 6: "Stangenwaffe", 7: "Schwert", 8: "Schwert", 10: "Stab",
          13: "Faustwaffe", 15: "Dolch", 16: "Wurfwaffe", 18: "Armbrust", 19: "Zauberstab"}
ARMOR = {1: "Stoff", 2: "Leder", 3: "Schwere Rüstung", 4: "Platte", 6: "Schild"}

report = []


def say(line=""):
    report.append(line)


def lua_str(s):
    s = str(s)
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'


def norm(name):
    s = name.lower()
    s = re.sub(r"^the ", "", s)
    return re.sub(r"[^a-z0-9]", "", s)


def as_list(v):
    if v is None:
        return []
    if isinstance(v, list):
        return v
    return [v[k] for k in sorted(v, key=int)]


# 1.0.17.0: Tipps zu Gegnern, die Codex anders fuehrt (NPC -> Dungeon, Boss,
# Name davor oder None). Seltene Gegner ohne eigenen Eintrag und Onyxia
# (Hort ohne Bossliste) bleiben draussen.
TIP_ALIAS = {
    642: ("the_deadmines", "sneeds_shredder", None),
    9042: ("blackrock_depths", "warder_stilgiss", "Verek"),
    10339: ("upper_blackrock_spire", "warchief_rend_blackhand", "Gyth"),
    9027: ("blackrock_depths", "ring_of_law", "Gorosh the Dervish"),
    9031: ("blackrock_depths", "ring_of_law", "Anub'shiah"),
    9032: ("blackrock_depths", "ring_of_law", "Hedrum the Creeper"),
    9029: ("blackrock_depths", "ring_of_law", "Eviscerator"),
    9028: ("blackrock_depths", "ring_of_law", "Grizzle"),
    9030: ("blackrock_depths", "ring_of_law", "Ok'thor the Breaker"),
}


def run_dump(script, *args):
    out = subprocess.run(["lua5.1", script, *args], cwd=ROOT, capture_output=True, text=True, check=True)
    return json.loads(out.stdout)


def build(nf, cx):
    names = {e["id"]: e for e in cx["items"]}
    not_yet = {int(k): v for k, v in nf["notYet"].items()}
    # Ein Eintrag mit Luecke (nil mitten in der Liste) kommt aus dem Dump als
    # Objekt mit den Schluesseln "1", "2", ... statt als Liste.
    def row(v):
        return [v.get("1", 0), v.get("2", 0)] if isinstance(v, dict) else v
    info = {int(k): row(v) for k, v in nf["bossInfo"].items()}
    abil = {int(k): as_list(v) for k, v in (nf.get("abilities") or {}).items()}
    tips = {int(k): v for k, v in (nf.get("tips") or {}).items() if isinstance(v, str) and v.strip()}
    # 1.0.17.0: deutsche Fassung (.github/scripts/boss_tips_de.py), nur solange
    # der englische Text derselbe ist, aus dem uebersetzt wurde.
    import runpy
    de = runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), "boss_tips_de.py"))
    stale = [n for n, t in tips.items() if not (de["DE"].get(n) and de["TIPS_EN"].get(n) == t)]
    for n in tips:
        if n not in stale:
            tips[n] = de["DE"][n]
    if stale:
        say(f"  Tipps ohne aktuelle Uebersetzung (englisch gelassen, boss_tips_de.py nachziehen): {sorted(stale)}")
    codex = {d["id"]: d for d in cx["dungeons"]}

    # Namen, Platz und Qualitaet der letzten Fassung dieser Datei: was Naowh
    # frueher als "noch nicht im Spiel" mit Namen fuehrte und jetzt nicht mehr,
    # verloere sonst seinen Namen (der Gegenstand ist derselbe geblieben).
    before = {}
    if os.path.exists(OUT):
        for m in re.finditer(r'\{ (\d+), ("(?:[^"\\]|\\.)*"|nil), ("(?:[^"\\]|\\.)*"|nil), (\d+|nil)',
                             open(OUT, encoding="utf-8").read()):
            unq = lambda t: None if t == "nil" else t[1:-1].replace('\\"', '"').replace("\\\\", "\\")
            if m.group(2) != "nil":
                before[int(m.group(1))] = (unq(m.group(2)), unq(m.group(3)),
                                           None if m.group(4) == "nil" else int(m.group(4)))

    def item(i, chance, prefix=None):
        e = names.get(i, {})
        n, s, q = e.get("n"), e.get("s"), e.get("q")
        old = before.get(i)
        if old:
            n = n or old[0]
            s = s if s is not None else old[1]
            q = q if q is not None else old[2]
        ny = not_yet.get(i)
        if ny:
            n = n or ny[6]
            q = q if q is not None else ny[4]
            if s is None:
                s = WEAPON.get(ny[1]) if ny[0] == 2 else ARMOR.get(ny[1]) if ny[0] == 4 else None
        return {"id": i, "n": n, "s": s, "q": q, "c": chance if chance and chance > 0 else None,
                "from": prefix}

    out = {"loot": {}, "others": {}, "levels": {}, "entrances": {}, "notyet": {}, "abilities": {}, "tips": {}}
    stats = {"chance": 0, "items": 0, "unnamed": 0}
    for d in nf["dungeons"]:
        did = DUNGEON_MAP.get(d["key"])
        if not did:
            say(f"  - {d['name']}: kein Dungeon im Codex (Schlachtzug) - uebersprungen")
            continue
        cd = codex[did]
        bosses = {norm(b["name"]): b["id"] for b in cd["bosses"]}
        bosses.update({norm(b["alt"]): b["id"] for b in cd["bosses"] if b.get("alt")})
        if not cd["entrance"] and d.get("entrance") and did not in out["entrances"]:
            e = d["entrance"]
            out["entrances"][did] = (e["map"], round(e["x"] / 100, 3), round(e["y"] / 100, 3))
        for wing in as_list(d.get("wings")):
            for b in as_list(wing.get("bosses")):
                ids = as_list(b.get("loot"))
                chances = as_list(b.get("chance"))
                alias = BOSS_ALIAS.get((did, b["name"]))
                bid, prefix = alias if alias else (bosses.get(norm(b["name"])), None)
                if bid and b.get("npc") and info.get(b["npc"]):
                    lo, hi = info[b["npc"]][0], info[b["npc"]][1]
                    if lo > 0 and hi > 0:
                        have = out["levels"].setdefault(did, {}).get(bid)
                        out["levels"][did][bid] = (min(lo, have[0]), max(hi, have[1])) if have else (lo, hi)
                if bid and b.get("npc") and abil.get(b["npc"]):
                    have = out["abilities"].setdefault(did, {}).setdefault(bid, [])
                    have.extend(x for x in abil[b["npc"]] if x not in have)
                if bid and b.get("npc") and tips.get(b["npc"]) and b["npc"] not in TIP_ALIAS:
                    out["tips"].setdefault(did, {})[bid] = tips[b["npc"]]
                if not ids:
                    continue
                rows = [item(i, chances[k] if k < len(chances) else None, prefix) for k, i in enumerate(ids)]
                stats["items"] += len(rows)
                stats["chance"] += sum(1 for r in rows if r["c"])
                stats["unnamed"] += sum(1 for r in rows if not r["n"])
                for r in rows:
                    if r["id"] in not_yet:
                        out["notyet"][r["id"]] = r
                if b.get("trash"):
                    group, kind = TRASH, None
                elif bid:
                    lst = out["loot"].setdefault(did, {}).setdefault(bid, [])
                    seen = {r["id"] for r in lst}
                    lst.extend(r for r in rows if r["id"] not in seen)
                    continue
                else:
                    group = b["name"]
                    kind = "Seltener Gegner" if b.get("rare") else None
                groups = out["others"].setdefault(did, [])
                g = next((x for x in groups if x["name"] == group), None)
                if not g:
                    g = {"name": group, "note": kind, "items": []}
                    groups.append(g)
                seen = {r["id"] for r in g["items"]}
                g["items"].extend(r for r in rows if r["id"] not in seen)
    say(f"  Beute: {stats['items']} Zeilen, {stats['chance']} mit Dropchance, "
        f"{stats['unnamed']} ohne Namen im Bestand (der Client nennt ihn)")
    say(f"  Noch nicht im Spiel: {len(out['notyet'])} der gelisteten Gegenstaende")
    say(f"  Stufen: {sum(len(v) for v in out['levels'].values())} Bosse")
    # Tipps, deren Boss ueber die Fluegel nicht zu finden war: ueber die
    # NPC-Nummern aus data/boss_npcs.lua (gleiche Beute).
    bn = open(os.path.join(ROOT, "data", "boss_npcs.lua"), encoding="utf-8").read()
    for npc, did, bid in re.findall(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', bn):
        t = tips.get(int(npc))
        if t and int(npc) not in TIP_ALIAS and bid not in out["tips"].get(did, {}):
            out["tips"].setdefault(did, {})[bid] = t
    # Gegner, die bei Codex in einem Eintrag stecken: Tipp mit Namen davor,
    # mehrere hintereinander (Arena der Blackrocktiefen).
    for npc, (did, bid, who) in TIP_ALIAS.items():
        t = tips.get(npc)
        if not t:
            continue
        cur = out["tips"].setdefault(did, {}).get(bid)
        line = f"{who}: {t}" if who else t
        if not cur:
            out["tips"][did][bid] = line
        elif line not in cur:
            out["tips"][did][bid] = cur + "\n" + line
    say(f"  Tipps: {sum(len(v) for v in out['tips'].values())} Bosse von {len(tips)}")
    say(f"  Faehigkeiten: {sum(len(v) for v in out['abilities'].values())} Bosse")
    say(f"  Eingaenge ergaenzt: {', '.join(sorted(out['entrances'])) or 'keine'}")
    return out


# QUESTS (1.0.6.8): die Liste des Addons sagt, WELCHE Quests zu einem Dungeon
# gehoeren; Stufe, Geber und Abgabe kommen aus dem eigenen Questbestand
# (data/questdb.lua, erzeugt). Aufgenommen wird nur, was dem Dungeon noch
# fehlt - nach Nummer, und nach Name (gleiche Quest in mehreren Schritten).
QUEST_DUNGEON = {
    "excavationsitewetlands": "excavation_site", "scarletmonasterygraveyard": "scarlet_monastery",
    "scarletmonasterylibrary": "scarlet_monastery", "scarletmonasteryarmory": "scarlet_monastery",
    "scarletmonasterycathedral": "scarlet_monastery", "sunkentemple": "sunken_temple",
    "alcazprison": "alcaz_island_prison",
    "diremauleast": "dire_maul", "diremaulwest": "dire_maul", "diremaulnorth": "dire_maul",
}
FACTION = {"A": "alliance", "H": "horde", "B": "both"}


def load_questdb():
    sec, db = None, {"q": {}, "n": {}, "o": {}, "i": {}}
    with open(os.path.join(ROOT, "data", "questdb.lua"), encoding="utf-8") as f:
        for line in f:
            m = re.match(r"\s+([a-z]) = \{", line)
            if m:
                sec = m.group(1)
                continue
            m = re.match(r'\s+\[(\d+)\] = "(.*)",\s*$', line)
            if m and sec:
                db[sec][int(m.group(1))] = m.group(2).replace('\\"', '"').split("\\t")
    return db


def build_quests(nf, cx):
    db = load_questdb()
    codex = {d["id"]: d for d in cx["dungeons"]}
    by_name = {norm(d["name"]): d["id"] for d in cx["dungeons"]}
    turnins = {int(k): as_list(v) for k, v in (nf.get("questTurnIns") or {}).items()}

    def cell(row, i):
        if isinstance(row, dict):
            return row.get(str(i))
        return row[i - 1] if len(row) >= i else None

    def place(did, ids, table):
        for i in ids:
            row = db[table].get(i)
            if not row or not row[0]:
                continue
            out = {"name": row[0]}
            first = (row[1] if len(row) > 1 else "").split(";")[0]
            m = re.match(r"(\d+):([\d.]+),([\d.]+)", first)
            if m:
                mp, x, y = int(m.group(1)), float(m.group(2)), float(m.group(3))
                # Die Datenbank legt, wer IM Dungeon steht, auf den Eingang.
                for e in as_list(codex[did].get("entrances")):
                    if e.get("map") == mp and abs(e["x"] - x) < 0.02 and abs(e["y"] - y) < 0.02:
                        out["inside"] = True
                if not out.get("inside") and 0 < x < 1 and 0 < y < 1:
                    out.update(map=mp, x=round(x, 3), y=round(y, 3))
            return out
        return None

    def ids(text):
        return [int(x) for x in (text or "").split(",") if x.isdigit()]

    out, stats = {}, {"new": 0, "db": 0, "giver": 0, "turnin": 0, "named": 0}
    for d in nf.get("questData") or []:
        k = norm(d["name"])
        did = by_name.get(k) or QUEST_DUNGEON.get(k)
        if not did:
            continue
        have = {q["id"] for q in codex[did]["quests"]}
        have_names = {norm(q["name"]) for q in codex[did]["quests"]}
        rows = []
        for row in as_list(d.get("quests")):
            rows.append((cell(row, 1), cell(row, 2), cell(row, 3), cell(row, 4), row))
            # `alt`: dieselbe Quest der anderen Seite - nur, wenn der Bestand sie kennt.
            for alt in as_list(row.get("alt")) if isinstance(row, dict) else []:
                if alt in db["q"]:
                    rows.append((alt, cell(row, 2), cell(row, 3), cell(row, 4), row))
        for qid, name, low, side, row in rows:
            if qid in have or any(q["id"] == qid for q in out.get(did, [])):
                continue
            if norm(name) in have_names and qid == cell(row, 1):
                stats["named"] += 1
                continue
            q = {"id": qid, "name": name, "faction": FACTION.get(side, "both")}
            r = db["q"].get(qid)
            # Kurze Datensaetze (ohne Stufe/Mindeststufe) gelten als unbekannt.
            if r and (len(r) < 3 or not str(r[1]).lstrip("-").isdigit() or not str(r[2]).lstrip("-").isdigit()):
                r = None
            level, req = (int(r[1]), int(r[2])) if r else (0, 0)
            if r:
                stats["db"] += 1
                # Die Voelker des Bestands sagen die Seite genauer als "beide".
                # Seit QuestieDB 1.1.17 stehen die Himmelsgeborenen (Bit 33/34)
                # mit drin - die Seite sagen die unteren acht Bit.
                low8 = str(int(r[3]) & 0xFF) if str(r[3]).isdigit() else ""
                q["faction"] = {"77": "alliance", "178": "horde"}.get(low8, q["faction"])
            q["level"] = level if level >= low else low
            req = req if req > 0 else low
            q["requires"] = min(req, q["level"])
            cls = isinstance(row, dict) and row.get("class")
            if cls:
                q["classes"] = [cls]
            if r:
                both = [i for i in ids(r[5]) if i in ids(r[7])]
                giver = place(did, both or ids(r[5]), "n") or place(did, ids(r[6]), "o")
                turnin = place(did, ids(r[7]), "n") or place(did, ids(r[8]), "o")
            else:
                giver = turnin = None
            t = turnins.get(qid)
            if not turnin and t and len(t) >= 4:
                turnin = {"name": t[3].split(",")[0].strip(), "map": t[0],
                          "x": round(t[1] / 100, 3), "y": round(t[2] / 100, 3)}
            if giver:
                q["giverNpc"] = giver
                stats["giver"] += 1
            if turnin:
                q["turninNpc"] = turnin
                stats["turnin"] += 1
            out.setdefault(did, []).append(q)
            stats["new"] += 1
    say(f"  Quests: {stats['new']} neu in {len(out)} Dungeons ({stats['db']} im Questbestand, "
        f"{stats['giver']} mit Geber, {stats['turnin']} mit Abgabe); {stats['named']} dem Namen nach schon da")
    for did in sorted(out):
        say(f"    {did}: " + ", ".join(str(q["id"]) for q in out[did]))
    return out


def lua_npc(n):
    if n.get("inside"):
        return f"{{ name = {lua_str(n['name'])}, inside = true }}"
    if "map" in n:
        return f"{{ name = {lua_str(n['name'])}, map = {n['map']}, x = {n['x']}, y = {n['y']} }}"
    return f"{{ name = {lua_str(n['name'])} }}"


def lua_row(r):
    s = f"{{ {r['id']}, {lua_str(r['n']) if r['n'] else 'nil'}, {lua_str(r['s']) if r['s'] else 'nil'}, " \
        f"{r['q'] if r['q'] is not None else 'nil'}"
    if r["c"]:
        s += f", chance = {r['c']}"
    if r.get("from"):
        s += f", from = {lua_str(r['from'])}"
    return s + " }"


def write(nf, dd):
    L = []
    w = L.append
    w("--------------------------------------------------")
    w(f"-- WeintCodex :: Dungeon-Journal, Abgleich mit Naowh Forever {NF_VERSION}")
    w("--------------------------------------------------")
    w("-- ERZEUGT von .github/scripts/import_naowh.py - nicht von Hand aendern;")
    w("-- neu erzeugen. Ergaenzt data/dungeon_journal.lua und den Abgleich mit")
    w("-- ForeverGuide (data/dungeon_journal_fg.lua) ueber J.MergeNaowh().")
    w("--")
    w(f"-- Stand: Daten des Addons vom {nf['date']}, Client-Build {nf['build']}.")
    w("-- HERKUNFT (nur fuer Betreuer): Beute und Dropchancen von Wowhead Forever")
    w("-- und wowsrc.com, Bosse und Stufen aus den Clienttabellen, \"noch nicht im")
    w("-- Spiel\" aus ItemSparse und dem, was der Server schickt. Im Spiel steht nur")
    w("-- die Art: `community`.")
    w("--")
    w("--   NF_LOOT[Dungeon][Boss]  Beute { Nummer, Name, Platz, Qualitaet,")
    w("--                           chance = % (fehlt: unbekannt, nie 0), from }")
    w("--   NF_OTHERS[Dungeon]      weitere Beute: Gegner unterwegs, seltene")
    w("--                           Gegner, Truhen ohne eigenen Boss")
    w("--   BOSS_LEVEL[Dungeon][Boss] { von, bis }")
    w("--   NOT_YET[Nummer]         der Server kennt den Gegenstand (noch) nicht -")
    w("--                           der Client zeigte ewig \"lädt …\"")
    w("--   NF_ENTRANCES            Eingaenge, wo noch keiner bekannt war")
    w("--   NF_QUESTS[Dungeon]      Quests, die dem Dungeon noch fehlten: welche")
    w("--                           dazugehoeren, sagt das Addon; Stufe, Geber und")
    w("--                           Abgabe der eigene Questbestand. Keine Texte.")
    w("--")
    w("-- DROPCHANCEN alter Bosse zaehlen Kills aus Classic und Forever zusammen.")
    w("--------------------------------------------------")
    w("")
    w("local J = WeintCodex.DungeonJournal")
    w("")
    w("J.NF_SOURCE = {")
    w('    kind  = "community",')
    w('    date  = "13.11.2026",')
    w('    label = "Beute im Spiel gezählt, mit Dropchancen (alte Bosse zusammen mit Classic)",')
    w("}")
    w("")
    w("J.NF_LOOT = {")
    for did in sorted(dd["loot"]):
        w(f"    {did} = {{")
        for bid in sorted(dd["loot"][did]):
            w(f"        {bid} = {{")
            for r in dd["loot"][did][bid]:
                w(f"            {lua_row(r)},")
            w("        },")
        w("    },")
    w("}")
    w("")
    w("J.NF_OTHERS = {")
    for did in sorted(dd["others"]):
        w(f"    {did} = {{")
        for g in dd["others"][did]:
            note = f", note = {lua_str(g['note'])}" if g["note"] else ""
            w(f"        {{ name = {lua_str(g['name'])}{note}, items = {{")
            for r in g["items"]:
                w(f"            {lua_row(r)},")
            w("        } },")
        w("    },")
    w("}")
    w("")
    w("J.BOSS_LEVEL = {")
    for did in sorted(dd["levels"]):
        parts = ", ".join(f"{bid} = {{ {lo}, {hi} }}" for bid, (lo, hi) in sorted(dd["levels"][did].items()))
        w(f"    {did} = {{ {parts} }},")
    w("}")
    w("")
    w("-- Faehigkeiten je Boss als Zaubernummern (Clienttabellen). Name und")
    w("-- Beschreibung nennt der Client; nennt er keine, steht die Faehigkeit nicht da.")
    w("J.BOSS_ABILITIES = {")
    for did in sorted(dd["abilities"]):
        parts = ", ".join(f"{bid} = {{ {', '.join(str(x) for x in ids)} }}" for bid, ids in sorted(dd["abilities"][did].items()))
        w(f"    {did} = {{ {parts} }},")
    w("}")
    w("")
    w("-- Tipps je Boss, von Spielern gesammelt, deutsch (boss_tips_de.py), Art community.")
    w("J.BOSS_TIPS = {")
    for did in sorted(dd["tips"]):
        w(f"    {did} = {{")
        for bid, t in sorted(dd["tips"][did].items()):
            w(f"        {bid} = {json.dumps(t, ensure_ascii=False)},")
        w("    },")
    w("}")
    w("")
    w("J.NOT_YET = {")
    for i in sorted(dd["notyet"]):
        w(f"    [{i}] = true,")
    w("}")
    w("")
    w("J.NF_QUESTS = {")
    for did in sorted(dd["quests"]):
        w(f"    {did} = {{")
        for q in dd["quests"][did]:
            parts = [f"id = {q['id']}", f"name = {lua_str(q['name'])}", f"level = {q['level']}",
                     f"requires = {q['requires']}", f"faction = \"{q['faction']}\""]
            if q.get("classes"):
                parts.append("classes = { " + ", ".join(f'"{c}"' for c in q["classes"]) + " }")
            for k in ("giverNpc", "turninNpc"):
                if q.get(k):
                    parts.append(f"{k} = {lua_npc(q[k])}")
            w("        { " + ", ".join(parts) + " },")
        w("    },")
    w("}")
    w("")
    w("J.NF_ENTRANCES = {")
    for did in sorted(dd["entrances"]):
        m, x, y = dd["entrances"][did]
        w(f"    {did} = {{ {{ map = {m}, x = {x}, y = {y} }} }},")
    w("}")
    w("")
    w("J.MergeNaowh()")
    path = os.path.join(ROOT, "data", "dungeon_journal_nf.lua")
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")
    say(f"  -> {os.path.relpath(path, ROOT)} ({os.path.getsize(path) // 1024} KB)")


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    nf = run_dump(".github/scripts/nf_dump.lua", os.path.join(sys.argv[1], "Data"))
    cx = run_dump(".github/scripts/journal_dump.lua")
    say(f"Naowh Forever Dungeon Journal {NF_VERSION}, Daten vom {nf['date']} (Build {nf['build']})")
    dd = build(nf, cx)
    dd["quests"] = build_quests(nf, cx)
    write(nf, dd)
    print("\n".join(report))


if __name__ == "__main__":
    main()
