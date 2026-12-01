"""Kisten fuer die Haendlergunst (Waylaid Crates) -> data/favorcrates.lua.

Aufruf (im Wurzelordner des Repos):
    python3 -I .github/scripts/import_favorcrates.py <Ordner mit NaowhForever_QoL und OneForAll>

Nur Daten, kein Code:
  * Fuellungen je Kiste aus Naowh Forever (NaowhForever_QoL/Loot/WaylaidCratesData.lua,
    nach eigener Angabe aus dem Client erzeugt) - die Mengen stimmen mit dem
    Zauber "Stock Crate" der Kiste im Client ueberein (wago.tools, SpellEffect).
  * Gunst je Kiste aus OneForAll (Data/FavorCrates.lua, GPL-3.0, "players'
    reports") - Art `community`, im Spiel "von Spielern gesammelt".
Stufe und Art (gesammelt/hergestellt) aus dem Namen der Kiste.
"""
import os, re, sys

def main():
    root = sys.argv[1]
    nf = open(os.path.join(root, "NaowhForever_QoL", "Loot", "WaylaidCratesData.lua"), encoding="utf-8").read()
    ofa = open(os.path.join(root, "OneForAll", "Data", "FavorCrates.lua"), encoding="utf-8").read()
    fills = {}
    for m in re.finditer(r"\[(\d+)\] = \{ (.*?) \},?\n", nf):
        fills[int(m.group(1))] = [(int(a), int(b)) for a, b in re.findall(r"\{ (\d+), (\d+) \}", m.group(2))]
    meta = {}
    for m in re.finditer(r"\{ id = (\d+), tier = (\d), kind = \"(\w)\", favor = (\d+),.*?-- Waylaid Crate: (.+)", ofa):
        meta[int(m.group(1))] = (int(m.group(2)), m.group(3), int(m.group(4)), m.group(5).strip())
    out = ["-- Erzeugt von .github/scripts/import_favorcrates.py - nicht von Hand aendern.",
           "-- Kisten fuer die Haendlergunst: Fuellungen aus Naowh Forever (Client), Gunst",
           "-- aus OneForAll (von Spielern gemeldet, `community`). Eine Fuellung reicht.",
           "-- { Kiste, Stufe 1-4, g(esammelt)/c(hergestellt), Gunst, Name, { {Gegenstand, Anzahl}, ... } }",
           "WeintCodex = WeintCodex or {}",
           "WeintCodex.FavorCrates = {",
           "    CURRENCY = 3402,",
           "    SOURCE = { kind = \"community\", label = \"Gunst je Kiste: von Spielern gesammelt\" },"]
    n = 0
    for cid in sorted(fills):
        if cid not in meta:
            print("ohne Gunst:", cid); continue
        t, k, fav, name = meta[cid]
        b = ", ".join("{ %d, %d }" % x for x in fills[cid])
        out.append('    { %d, %d, "%s", %d, "%s", { %s } },' % (cid, t, k, fav, name.replace('"', ''), b))
        n += 1
    out.append("}")
    open(os.path.join("data", "favorcrates.lua"), "w", encoding="utf-8").write("\n".join(out) + "\n")
    print(n, "Kisten -> data/favorcrates.lua")

if __name__ == "__main__":
    main()
