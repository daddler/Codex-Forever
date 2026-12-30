#!/usr/bin/env python3
"""Eingaenge, Treppen und Zusatzorte der Bosse auf unseren Dungeonkarten (1.1.29.0).

Naowh Forever (NaowhForever_DungeonJournal/Data/Maps.lua, "all rights
reserved") kennt je Karte den Eingang, manche Treppen zwischen Ebenen und
weitere Orte, an denen ein Boss stehen kann. Uebernommen wird NUR DIE
TATSACHE, wo das liegt - umgerechnet auf unsere Ebenen durch denselben
Bildabgleich wie die Bosspunkte (register_naowh_maps.py, S/nfmarks.json).

1.1.49.0: Eingaenge und Treppen aus MapUtils (GPL-3.0, nur Daten; ruft man
das Skript ohne den dritten Pfad auf, bleiben die von Naowh). Naowh kannte Treppen nur
fuer Blackmaw Hold - und eine davon am falschen Ende. Nachgerechnet: Ober-
und Unterende derselben Treppe liegen in Weltkoordinaten beieinander (meist
unter 60 Yards); SKIP nennt, was dabei durchfiel.

    python3 -I .github/scripts/import_dungeonways.py S <Repo> [MapUtils/shared]
"""
import collections, json, os, re, sys

S, REPO = sys.argv[1], sys.argv[2]
MU = sys.argv[3] if len(sys.argv) > 3 else None
# Kartennummer von MapUtils -> (Instanz, unsere Ebene).
MAPS = {213: (389, 1), 291: (36, 1), 292: (36, 2), 279: (43, 1), 225: (34, 1), 301: (47, 1), 300: (129, 1), 280: (349, 1),
        281: (349, 2), 230: (70, 1), 231: (70, 2), 219: (209, 1), 317: (329, 1), 318: (329, 2), 220: (109, 1), 242: (230, 1),
        243: (230, 2), 250007: (229, 7), 3065: (3065, 1), 2999: (2999, 1), 2998: (2998, 1), 2959: (2959, 1), 2959002: (2959, 2),
        900003: (2994, 1), 900003002: (2994, 2), 900005: (3001, 1), 900001: (2970, 1), 900001002: (2970, 2), 900002: (3039, 1),
        900004: (2974, 1)}
for base, inst, count in ((310, 33, 7), (221, 48, 3), (226, 90, 4), (302, 189, 4), (306, 289, 4), (250, 229, 6), (235, 429, 6)):
    MAPS.update({base + k: (inst, k + 1) for k in range(count)})
MAPS.update({900004000 + k: (2974, k) for k in range(2, 7)})
# Scholomance: dort Knoepfe am Kartenrand statt Treppen. Stratholme 2 -> 1
# (0,355/0,390): kein Gegenstueck in der Naehe (341 Yards).
SKIP = lambda inst, fl, to, x, y: inst == 289 or (inst, fl, x) == (329, 2, 0.355)
MIN_CC = 0.80   # darunter passt das Bild nicht (Wailing Caverns 0,84: Bosse auf 0,001 gleich)

npc = {}
for m in re.finditer(r'\[(\d+)\] = \{ "([\w]+)", "([\w]+)"', open(os.path.join(REPO, "data/boss_ids_nf.lua"), encoding="utf-8").read()):
    npc[int(m.group(1))] = (m.group(2), m.group(3))

ent, stairs, also, skipped = (collections.defaultdict(list) for _ in range(4))
for m in json.load(open(os.path.join(S, "nfmarks.json"))):
    if m["cc"] < MIN_CC:
        skipped[m["key"]].append(m["kind"]); continue
    row = (m["floor"], m["x"], m["y"])
    if m["kind"] == "entrance":
        ent[m["inst"]].append(row)
    elif m["kind"] == "stairs" and m["to"]:
        stairs[m["inst"]].append(row + (m["to"], m["item"]))
    elif m["kind"] == "also" and m["item"] in npc:
        also[m["inst"]].append(npc[m["item"]] + row)

if MU:
    keys = [(i, r) for i, l in stairs.items() for r in l if r[4]]   # Schluessel kennt nur Naowh
    ent, stairs, cur = collections.defaultdict(list), collections.defaultdict(list), None
    for line in open(os.path.join(MU, "InstancePins/instance_map_pins.lua"), encoding="utf-8"):
        m = re.match(r"    \[(\d+)\] = \{", line)
        if m:
            cur = MAPS.get(int(m.group(1)))
            continue
        m = re.match(r'\s*\{"(entrance|level)", ([\d.]+), ([\d.]+)(?:, (\d+))?', line)
        if not (m and cur):
            continue
        x, y, to = float(m.group(2)), float(m.group(3)), MAPS.get(int(m.group(4) or 0))
        if m.group(1) == "entrance":
            ent[cur[0]].append((cur[1], x, y))
        elif to and to[0] == cur[0] and not SKIP(cur[0], cur[1], to[1], x, y):
            key = [r[4] for i, r in keys if i == cur[0] and r[0] == cur[1] and r[3] == to[1] and abs(r[1] - x) + abs(r[2] - y) < 0.15]
            stairs[cur[0]].append((cur[1], x, y, to[1], key[0] if key else None))

out = ["""--------------------------------------------------
-- WeintCodex :: Dungeonkarten - Eingaenge, Treppen, Zusatzorte (1.1.29.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_dungeonways.py - nicht von Hand
-- aendern. Herkunft (nur fuer Betreuer): Eingaenge und Treppen aus MapUtils
-- (GPL-3.0, nur Daten; 1.1.49.0), Zusatzorte aus Naowh Forever Dungeon
-- Journal, per Bildabgleich auf unsere Ebenen gerechnet; nur die Tatsache,
-- wo etwas liegt. Art `community`. Eine Instanz, die hier fehlt, hat keinen
-- BEKANNTEN Eingang - nicht "keinen".
--
--   ENTRANCES[Instanz] = { { Ebene, x, y }, ... }           x, y 0..1 ab oben links
--   STAIRS[Instanz]    = { { Ebene, x, y, Zielebene, Schluessel oder nil }, ... }
--   ALSO[Instanz]      = { { Dungeon, Boss, Ebene, x, y }, ... }  Boss kann auch hier stehen
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.DungeonWays = {
    SOURCE = { kind = "community" },"""]


def block(name, d, fmt):
    out.append("    %s = {" % name)
    for inst in sorted(d):
        out.append("        [%d] = {" % inst)
        out.extend("            { %s }," % fmt(r) for r in sorted(d[inst], key=lambda r: tuple(str(v) for v in r)))
        out.append("        },")
    out.append("    },")


block("ENTRANCES", ent, lambda r: "%d, %.4f, %.4f" % r)
block("STAIRS", stairs, lambda r: "%d, %.4f, %.4f, %d" % r[:4] + (", %d" % r[4] if r[4] else ""))
block("ALSO", also, lambda r: '"%s", "%s", %d, %.4f, %.4f' % r)
out.append("}")
open(os.path.join(REPO, "data/dungeonways.lua"), "w", encoding="utf-8").write("\n".join(out) + "\n")
print("Eingaenge", sum(map(len, ent.values())), "Treppen", sum(map(len, stairs.values())), "Zusatzorte", sum(map(len, also.values())), "ausgelassen", dict(skipped))
