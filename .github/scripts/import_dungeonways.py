#!/usr/bin/env python3
"""Eingaenge, Treppen und Zusatzorte der Bosse auf unseren Dungeonkarten (1.1.29.0).

Naowh Forever (NaowhForever_DungeonJournal/Data/Maps.lua, "all rights
reserved") kennt je Karte den Eingang, manche Treppen zwischen Ebenen und
weitere Orte, an denen ein Boss stehen kann. Uebernommen wird NUR DIE
TATSACHE, wo das liegt - umgerechnet auf unsere Ebenen durch denselben
Bildabgleich wie die Bosspunkte (register_naowh_maps.py, S/nfmarks.json).

    python3 -I .github/scripts/import_dungeonways.py S <Repo>
"""
import collections, json, os, re, sys

S, REPO = sys.argv[1], sys.argv[2]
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

out = ["""--------------------------------------------------
-- WeintCodex :: Dungeonkarten - Eingaenge, Treppen, Zusatzorte (1.1.29.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_dungeonways.py - nicht von Hand
-- aendern. Herkunft (nur fuer Betreuer): Lagen aus Naowh Forever Dungeon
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
