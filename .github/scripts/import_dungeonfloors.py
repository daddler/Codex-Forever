#!/usr/bin/env python3
"""Unterzonen je Ebene der Dungeonkarte (1.1.30.0).

Aufruf (im Wurzelordner des Repos):

    python3 -I .github/scripts/import_dungeonfloors.py wmoarea_enUS.csv wmoarea_deDE.csv

Schreibt data/dungeonfloors.lua (erzeugt - nicht von Hand aendern).

Quelle (nur fuer Betreuer): Tabelle WMOAreaTable des Forever-Clients
(wago.tools, Build 1.60.1.70862), englisch und deutsch - dieselben Namen, die
das Spiel an der Minikarte zeigt (GetMinimapZoneText). Welche Ebene wie heisst,
steht in data/dungeonmaps.lua; hier wird nur derselbe Name in der Tabelle
gesucht und die deutsche Zeile gleicher Nummer dazu genommen.

Stratholme hat zwei Seiten mit je mehreren Unterzonen (EXTRA): welche Strasse
auf welcher Seite liegt, zeigen die beiden Kartenbilder.
Ebenen, deren Name in der Tabelle nicht vorkommt, stehen nicht drin - dort
weiss WeintCodex die Ebene nicht aus der Unterzone (unbekannt, nicht geraten).
"""
import csv
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXTRA = {
    # 1.1.46.0: die siebte Karte der Spitze traegt im Client keinen Namen; dass
    # sie das Stadion zeigt, nennt MapUtils (nur diese Tatsache uebernommen).
    229: {7: ["Blackrock Stadium"]},
    329: {1: ["Main Gate", "Crusaders' Square", "King's Square", "Market Row", "Festival Lane",
              "The Scarlet Bastion", "The Hall of Lights", "The Crimson Throne", "The Hoard"],
          2: ["Service Entrance", "Elders' Square", "The Gauntlet", "Slaughter Square", "The Slaughter House"]},
}
# So nennt der Codex die Eingaenge (data/dungeon_journal_fg.lua) - der Client
# sagt "Bediensteteneingang".
LABEL = {329: {1: "Haupttor", 2: "Dienstboteneingang"}}
LUA = r'''
WeintCodex = {}
dofile(arg[1])
for id, m in pairs(WeintCodex.DungeonMapData.MAPS) do
    if #m.floors > 1 then for i, f in ipairs(m.floors) do
        if type(f.name) == "string" and f.name ~= m.name and f.name ~= "The " .. tostring(m.name) then print(id, i, f.name) end
    end end
end
'''


def norm(s):
    return re.sub(r"[^a-z0-9]", "", re.sub(r"^the ", "", s.strip().lower()))


def main():
    en = list(csv.DictReader(open(sys.argv[1], encoding="utf-8")))
    de = {r["ID"]: r["AreaName_lang"].strip() for r in csv.DictReader(open(sys.argv[2], encoding="utf-8"))}
    by = {}
    for r in en:
        n = r["AreaName_lang"].strip()
        if n:
            by.setdefault(norm(n), []).append((n, de.get(r["ID"], "")))
    out = subprocess.run(["lua5.1", "-", os.path.join(ROOT, "data", "dungeonmaps.lua")],
                         input=LUA, text=True, capture_output=True, check=True).stdout
    want = {}
    for line in out.splitlines():
        i, f, n = line.split("\t")
        want.setdefault(int(i), {}).setdefault(int(f), []).append(n)
    for i, fl in EXTRA.items():
        for f, l in fl.items():
            want.setdefault(i, {}).setdefault(f, []).extend(l)
    lines = ["--------------------------------------------------",
             "-- WeintCodex :: Unterzonen je Ebene der Dungeonkarte (1.1.30.0)",
             "--------------------------------------------------",
             "-- ERZEUGT von .github/scripts/import_dungeonfloors.py - nicht von Hand",
             "-- aendern. Namen aus dem Client (Art `classic`): was das Spiel an der",
             "-- Minikarte anzeigt, englisch und deutsch, klein geschrieben ohne",
             "-- Artikel davor. Fehlt eine Ebene, sagt die Unterzone nichts ueber sie.",
             "--   [Instanz] = { [Ebene] = { de = Name der Ebene, \"name\", ... } }",
             "-- Gelesen von ui/dungeonfloor.lua.",
             "--------------------------------------------------",
             "", "WeintCodex = WeintCodex or {}", "WeintCodex.DungeonFloors = {"]
    missing = []
    for i in sorted(want):
        rows, owner = {}, {}
        for f in sorted(want[i]):
            names, title = [], None
            for w in want[i][f]:
                hit = by.get(norm(w))
                if not hit:
                    missing.append(f"{i}/{f} {w}")
                    continue
                for pair in hit:
                    for n in pair:
                        if n and n not in names:
                            names.append(n)
                title = title or next((d for _, d in hit if d), None)
            if names:
                rows[f] = (title, names)
                for n in names:
                    owner.setdefault(key(n), set()).add(f)
        # Ein Name, der zu zwei Ebenen gehoert, sagt nichts.
        rows = {f: (t, sorted({key(n) for n in ns if len(owner[key(n)]) == 1})) for f, (t, ns) in rows.items()}
        rows = {f: v for f, v in rows.items() if v[1]}
        if not rows:
            continue
        lines.append(f"    [{i}] = {{")
        for f in sorted(rows):
            t, ns = rows[f]
            t = LABEL.get(i, {}).get(f, t)
            q = ", ".join('"' + n.replace('"', '\\"') + '"' for n in ns)
            lines.append(f'        [{f}] = {{ de = "{t}", {q} }},' if t else f"        [{f}] = {{ {q} }},")
        lines.append("    },")
    lines.append("}")
    open(os.path.join(ROOT, "data", "dungeonfloors.lua"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("nicht in der Tabelle:", "; ".join(missing))


def key(n):
    """Wie ui/dungeonfloor.lua (DF.Key): ohne Artikel, ASCII klein."""
    n = "".join(c.lower() if "A" <= c <= "Z" else c for c in n.strip())
    return re.sub(r"^(der|die|das|the) ", "", n)


main()
