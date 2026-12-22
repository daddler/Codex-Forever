#!/usr/bin/env python3
"""Kartennummern je Ebene der Dungeonkarte -> data/dungeonmapids.lua (1.1.28.0).

Wunsch: "die Karte aufmachen und sehen, wo ich spezielle Questitems einsammeln
kann". Keine unserer Sammlungen kennt Questobjekte IN den Dungeons (QuestieDB
fuehrt sie mit -1,-1). Was bleibt: das Spiel selbst fragen
(C_QuestLog.GetQuestsOnMap / GetNextWaypointForMap) - dafuer braucht es die
Kartennummer (UiMapID) jeder Ebene unserer Dungeonkarte.

Quelle: die Tabellen des Spiels UiMapXMapArt + UiMapArtTile (wago.tools,
Classic zuerst, dann die aktuelle Fassung): eine Ebene in data/dungeonmaps.lua
gehoert zu der Kartennummer, deren Kartengrafik aus genau denselben
Bilddateien besteht (wie import_mappins.py). Herkunft `classic`.

Aufruf:
    for t in UiMapXMapArt UiMapArtTile; do for p in wow_classic wow; do
      curl -s "https://wago.tools/db2/$t/csv?product=$p" -o "$DIR/${t}_$p.csv"; done; done
    python3 -I .github/scripts/import_dungeonmapids.py "$DIR"
"""
import collections
import csv
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MAPS = os.path.join(ROOT, "data", "dungeonmaps.lua")
OUT = os.path.join(ROOT, "data", "dungeonmapids.lua")


def floors_of(text):
    out, inst, fi = [], None, 0
    for line in text.splitlines():
        m = re.match(r'\s*\[(\d+)\]\s*=\s*\{\s*name\s*=', line)
        if m:
            inst, fi = int(m.group(1)), 0
            continue
        m = re.search(r'tiles\s*=\s*\{([\d,\s]+)\}', line)
        if m and inst is not None:
            fi += 1
            out.append((inst, fi, frozenset(int(x) for x in m.group(1).replace(" ", "").split(",") if x)))
    return out


def main():
    src = sys.argv[1]
    floors = floors_of(open(MAPS, encoding="utf-8").read())

    def rd(name):
        return list(csv.DictReader(open(os.path.join(src, name), encoding="utf-8")))

    ids = {}
    for prod in ("wow_classic", "wow"):
        art = collections.defaultdict(set)
        for r in rd("UiMapArtTile_%s.csv" % prod):
            if r["LayerIndex"] == "0":
                art[int(r["UiMapArtID"])].add(int(r["FileDataID"]))
        x = collections.defaultdict(set)
        for r in rd("UiMapXMapArt_%s.csv" % prod):
            x[int(r["UiMapArtID"])].add(int(r["UiMapID"]))
        for (i, fi, tiles) in floors:
            if (i, fi) in ids:
                continue
            got = set()
            for a, t in art.items():
                if t == tiles:
                    got |= x[a]
            if got:
                ids[(i, fi)] = sorted(got)

    by_inst = collections.defaultdict(dict)
    for (i, fi), u in ids.items():
        by_inst[i][fi] = u
    w = [
        "--------------------------------------------------",
        "-- WeintCodex :: Kartennummern je Ebene der Dungeonkarte (1.1.28.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_dungeonmapids.py - nicht von Hand",
        "-- aendern; neu erzeugen.",
        "--",
        "-- HERKUNFT `classic`: die Tabellen UiMapXMapArt und UiMapArtTile des Spiels",
        "-- (Classic, sonst aktuelle Fassung; ueber wago.tools). Eine Ebene gehoert zu",
        "-- der Kartennummer, deren Grafik aus genau denselben Bildern besteht. Damit",
        "-- fragt ui/dungeonmap.lua das Spiel nach Questorten auf dieser Ebene.",
        "--",
        "-- [Instanz] = { [Ebene in data/dungeonmaps.lua] = { UiMapID, ... } }",
        "--------------------------------------------------",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.DungeonMapIds = {",
    ]
    for i in sorted(by_inst):
        parts = ["[%d] = { %s }" % (fi, ", ".join(map(str, by_inst[i][fi]))) for fi in sorted(by_inst[i])]
        w.append("    [%d] = { %s }," % (i, ", ".join(parts)))
    w.append("}")
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write("\n".join(w) + "\n")
    total = sum(1 for (i, fi, _) in floors)
    print("%d von %d Ebenen mit Kartennummer, %d Instanzen" % (len(ids), total, len(by_inst)))
    missing = [(i, fi) for (i, fi, _) in floors if (i, fi) not in ids]
    if missing:
        print("ohne:", missing)


if __name__ == "__main__":
    main()
