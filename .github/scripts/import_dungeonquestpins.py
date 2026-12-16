#!/usr/bin/env python3
"""Quests auf den Dungeonkarten -> data/dungeonquestpins.lua (1.1.19.0).

Wunsch: "im Dungeon Journal ist auf einer Instanzkarte auch eingezeichnet,
wenn man irgendwo Quests machen muss - das waere fuer meine Karten in Codex
auch gut". Das Addon "Dungeon Journal" (Exehn) hat keine Lizenz - daraus ist
nichts uebernommen.

Quelle: Naowh Forever (NaowhForever_DungeonJournal/Data/Maps.lua) - wie bei
den Bosspunkten NUR DIE TATSACHE, wo ein Questgeber oder ein Questobjekt in
der Instanz steht und welche Quests er beginnt, beendet oder fuer welche er
benutzt wird; nie Code oder Bilder. Die Lage kommt ueber denselben
Bildabgleich wie die Bosse (register_naowh_maps.py: jedes Naowh-Bild affin
auf unsere Ebene gelegt), Mindestuebereinstimmung MIN_CC wie dort. Art
`community`.

Aufruf (S = Arbeitsordner wie bei register_naowh_maps.py):
    lua5.1 .github/scripts/dump_naowh_maps.lua <Naowh>/Data/Maps.lua > S/nfmaps.tsv
    python3 -I .github/scripts/register_naowh_maps.py S .
    python3 -I .github/scripts/import_dungeonquestpins.py S
"""
import collections
import json
import os
import sys

MIN_CC = 0.90


def lua_list(items):
    both = [i for f, i in items if f is None]
    a = [i for f, i in items if f == "A"]
    h = [i for f, i in items if f == "H"]
    parts = [str(i) for i in both]
    if a:
        parts.append("a = { %s }" % ", ".join(map(str, a)))
    if h:
        parts.append("h = { %s }" % ", ".join(map(str, h)))
    return "{ %s }" % ", ".join(parts) if parts else "{}"


def parse_ids(text):
    out = []
    for part in filter(None, text.split(",")):
        if ":" in part:
            fac, i = part.split(":")
            out.append((fac, int(i)))
        else:
            out.append((None, int(part)))
    return out


def main():
    s = sys.argv[1]
    quests = collections.defaultdict(list)
    for line in open(os.path.join(s, "nfmaps.tsv"), encoding="utf-8"):
        p = line.rstrip("\n").split("\t")
        if p[0] == "Q":
            quests[(p[1], int(p[2]))].append((p[3], parse_ids(p[4]), parse_ids(p[5]), parse_ids(p[6] if len(p) > 6 else "")))
    pins = {}
    for p in json.load(open(os.path.join(s, "nfpins.json"), encoding="utf-8")):
        pins[(p["key"], p["npc"])] = p
    out = collections.defaultdict(list)
    skipped = []
    for (key, npc), rows in sorted(quests.items()):
        pin = pins.get((key, npc))
        if not pin:
            skipped.append("%s %d: keine Lage" % (key, npc))
            continue
        if pin["cc"] < MIN_CC:
            skipped.append("%s %d: Bild passt nicht (cc %.3f)" % (key, npc, pin["cc"]))
            continue
        if not (0 <= pin["x"] <= 1 and 0 <= pin["y"] <= 1):
            skipped.append("%s %d: ausserhalb der Karte" % (key, npc))
            continue
        for name, st, fi, use in rows:
            if not (st or fi or use):
                continue
            out[pin["inst"]].append((pin["floor"], pin["x"], pin["y"], npc, name, st, fi, use))
    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Quests auf den Dungeonkarten (1.1.19.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_dungeonquestpins.py - nicht von Hand",
        "-- aendern; neu erzeugen.",
        "--",
        "-- HERKUNFT `community` (nur fuer Betreuer: Naowh Forever, nur die Lage",
        "-- und welche Quests dort beginnen, enden oder etwas benutzen; per",
        "-- Bildabgleich auf unsere Ebenen gelegt wie data/dungeonpins.lua).",
        "-- Der Status (offen, im Questlog, abgabebereit, erledigt) kommt nur vom",
        "-- Client (ui/dungeonmap.lua) - der Bestand sagt nur, WO.",
        "--",
        "-- [Instanz] = { { Ebene, x, y, NPC (negativ: Objekt), Name (englisch),",
        "--                 beginnt, beendet, benutzen }, ... }  (x, y: 0..1)",
        "-- Questlisten: Nummern fuer beide Fraktionen, a = { } nur Allianz,",
        "-- h = { } nur Horde.",
        "--------------------------------------------------",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.DungeonQuestPins = {",
    ]
    n = 0
    for inst in sorted(out):
        lines.append("    [%d] = {" % inst)
        for f, x, y, npc, name, st, fi, use in sorted(out[inst], key=lambda r: (r[0], r[3])):
            n += 1
            lines.append('        { %d, %.4f, %.4f, %d, "%s", %s, %s, %s },' % (
                f, x, y, npc, name.replace("\\", "\\\\").replace('"', '\\"'), lua_list(st), lua_list(fi), lua_list(use)))
        lines.append("    },")
    lines.append("}")
    open(os.path.join("data", "dungeonquestpins.lua"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print(n, "Punkte in", len(out), "Instanzen -> data/dungeonquestpins.lua")
    for line in skipped:
        print("  ohne Punkt:", line)


if __name__ == "__main__":
    main()
