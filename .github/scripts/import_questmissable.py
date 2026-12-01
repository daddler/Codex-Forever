"""Verpassbare Dungeonquests -> data/questmissable.lua (1.0.12.1).

Aufruf (im Wurzelordner des Repos):
    python3 -I .github/scripts/import_questmissable.py <OneForAll-Ordner>

Nur Daten: OneForAll (Data/QuestMissable.lua, GPL-3.0), dort aus QuestieDB
Forever (Vorquests und exclusiveTo). Art `community`.
"""
import os, re, sys

def main():
    src = open(os.path.join(sys.argv[1], "Data", "QuestMissable.lua"), encoding="utf-8").read()
    head = re.search(r"-- (QuestieDB [^\n]*)", src)
    rows = re.findall(r"\[(\d+)\] = \"([\d/]+)\"", src)
    out = ["-- Erzeugt von .github/scripts/import_questmissable.py - nicht von Hand aendern.",
           "-- Dungeonquests, die sich schliessen, sobald eine andere erledigt ist (Vorquest",
           "-- der anderen oder sich gegenseitig ausschliessend). OneForAll (GPL-3.0, nur",
           "-- Daten), dort aus " + (head.group(1) if head else "QuestieDB Forever") + ". Art `community`.",
           "-- [Quest] = { schliessende Quest, ... }",
           "WeintCodex = WeintCodex or {}",
           "WeintCodex.QuestMissable = {"]
    for q, cl in sorted(rows, key=lambda r: int(r[0])):
        out.append("    [%s] = { %s }," % (q, ", ".join(cl.split("/"))))
    out.append("}")
    open(os.path.join("data", "questmissable.lua"), "w", encoding="utf-8").write("\n".join(out) + "\n")
    print(len(rows), "Quests -> data/questmissable.lua")

if __name__ == "__main__":
    main()
