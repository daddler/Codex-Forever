"""Wege durch die Dungeons und NPCs im Dungeon -> data/dungeonroutes.lua (1.0.12.2).

Aufruf (im Wurzelordner des Repos):
    python3 -I .github/scripts/import_dungeonroutes.py <OneForAll-Ordner>

Nur Daten, umgerechnet auf den Lageplan (ui/dungeonmm.lua): OneForAll rechnet
in "Leinwand-Yards"; Lageplan = Leinwand - 17066,67 (geprueft an Alcaz gegen
MapUtils und an den Todesminen gegen unsere Bosspunkte, 12-15 Yards).
  * Wege: OneForAll Data/DungeonRoutes.lua - die eingebauten Wege von
    "Forever Dungeon Routes" (Checkov23, MIT). Neue Forever-Dungeons dort
    "approx" (auf gemalte Karten eingepasst) - hier ebenso markiert.
  * NPCs: OneForAll Data/DungeonMapNPCs.lua (CMaNGOS classic-db, GPL-3.0):
    Questgeber, seltene Gegner, Objekte, die Quests beginnen oder beenden.
Art `community`.
"""
import os, re, sys

C = 17066.67

def main():
    d = os.path.join(sys.argv[1], "Data")
    maps = open(os.path.join(d, "DungeonMaps.lua"), encoding="utf-8").read()
    inst = {m.group(1): int(m.group(2)) for m in re.finditer(r'^  \["([^"]+)"\] = \{ map = (\d+)', maps, re.M)}
    routes = open(os.path.join(d, "DungeonRoutes.lua"), encoding="utf-8").read()
    npcs = open(os.path.join(d, "DungeonMapNPCs.lua"), encoding="utf-8").read()
    R, N = {}, {}
    for m in re.finditer(r'^  \["([^"]+)"\] = \{( approx = true,)?\n(.*?)\n  \},', routes, re.M | re.S):
        i = inst.get(m.group(1))
        if not i: print("ohne Karte:", m.group(1)); continue
        e = R.setdefault(i, {"approx": False, "lines": []})
        if m.group(2): e["approx"] = True
        for line in re.findall(r"\{([\d,]+)\}", m.group(3)):
            v = [int(x) for x in line.split(",")]
            pts = []
            for k in range(1, len(v) - 1, 2):
                pts += [round(v[k] - C), round(v[k + 1] - C)]
            e["lines"].append((v[0], pts))
    for m in re.finditer(r'^  \["([^"]+)"\] = \{\n(.*?)\n  \},', npcs, re.M | re.S):
        i = inst.get(m.group(1))
        if not i: print("ohne Karte:", m.group(1)); continue
        for r in re.finditer(r'\{ (-?\d+), "((?:[^"\\]|\\.)*)", "(\w)", ([\d.]+), ([\d.]+), (\d+), \{([^}]*)\}, \{([^}]*)\}', m.group(2)):
            ids = lambda t: [int(x) for x in re.findall(r"\d+", t)]
            N.setdefault(i, []).append((int(r.group(1)), r.group(2), r.group(3), round(float(r.group(4)) - C, 1),
                                        round(float(r.group(5)) - C, 1), int(r.group(6)), ids(r.group(7)), ids(r.group(8))))
    out = ["-- Erzeugt von .github/scripts/import_dungeonroutes.py - nicht von Hand aendern.",
           "-- Lageplan-Yards (rechts, unten) wie data/dungeonminimap.lua. Herkunft: OneForAll",
           "-- (GPL-3.0, nur Daten); Wege von \"Forever Dungeon Routes\" (Checkov23, MIT), NPCs aus",
           "-- CMaNGOS classic-db. Art `community`.",
           "--   ROUTES[Instanz] = { approx = true|nil, { Art (1 Hauptweg, 2 Nebenweg), x1, y1, x2, y2, ... }, ... }",
           "--   NPCS[Instanz] = { { NPC (negativ: Objekt), Name, Art (q Questgeber, r selten, o Objekt), x, y, Stufe,",
           "--                       { beginnt Quests }, { beendet Quests } }, ... }",
           "WeintCodex = WeintCodex or {}",
           "WeintCodex.DungeonRoutes = {"]
    for i in sorted(R):
        out.append("    [%d] = {%s" % (i, " approx = true," if R[i]["approx"] else ""))
        for kind, pts in R[i]["lines"]:
            out.append("        { %d, %s }," % (kind, ", ".join(str(p) for p in pts)))
        out.append("    },")
    out.append("}")
    out.append("WeintCodex.DungeonMapNpcs = {")
    for i in sorted(N):
        out.append("    [%d] = {" % i)
        for n in N[i]:
            out.append('        { %d, "%s", "%s", %s, %s, %d, { %s }, { %s } },' % (n[0], n[1], n[2], n[3], n[4], n[5],
                       ", ".join(map(str, n[6])), ", ".join(map(str, n[7]))))
        out.append("    },")
    out.append("}")
    open(os.path.join("data", "dungeonroutes.lua"), "w", encoding="utf-8").write("\n".join(out) + "\n")
    print(len(R), "Dungeons mit Wegen,", sum(len(v) for v in N.values()), "NPCs ->", "data/dungeonroutes.lua")

if __name__ == "__main__":
    main()
