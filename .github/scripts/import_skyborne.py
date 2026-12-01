"""Kraftorte der Skyborne -> data/skyborne.lua (1.0.12.1).

Aufruf (im Wurzelordner des Repos):
    python3 -I .github/scripts/import_skyborne.py <OneForAll-Ordner>

Nur Lagen: OneForAll (Data/SkyborneSpots.lua, GPL-3.0), dort aus "Skyborne
Leyline & Convergence Marker" 1.3.0 von tr0tsky (MIT) mit Korrekturen aus
Spielerberichten. Art `community`.
"""
import os, re, sys

def main():
    s = open(os.path.join(sys.argv[1], "Data", "SkyborneSpots.lua"), encoding="utf-8").read()
    out = ["-- Erzeugt von .github/scripts/import_skyborne.py - nicht von Hand aendern.",
           "-- Kraftorte der Skyborne: ley = Leylinien (Hoher Orden, Allianz), conv =",
           "-- Elementarkonvergenzen (Windformer, Horde). Lagen aus OneForAll (GPL-3.0), dort",
           "-- aus \"Skyborne Leyline & Convergence Marker\" (MIT) und Spielerberichten.",
           "-- { Karte, x %, y %, ... } je drei Zahlen. Art `community`.",
           "WeintCodex = WeintCodex or {}",
           "WeintCodex.SkyborneSpots = {"]
    n = 0
    for kind in ("ley", "conv"):
        m = re.search(kind + r" = \{(.*?)\},\n", s, re.S)
        pts = re.findall(r"\{(\d+),([\d.]+),([\d.]+)\}", m.group(1))
        n += len(pts)
        out.append("    %s = { %s }," % (kind, ", ".join("%s, %s, %s" % p for p in pts)))
    out.append("}")
    open(os.path.join("data", "skyborne.lua"), "w", encoding="utf-8").write("\n".join(out) + "\n")
    print(n, "Orte -> data/skyborne.lua")

if __name__ == "__main__":
    main()
