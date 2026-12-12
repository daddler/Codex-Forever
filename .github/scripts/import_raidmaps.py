#!/usr/bin/env python3
"""Karten der Forever-Schlachtzuege -> data/raidmaps.lua (1.1.10.0).

Wunsch: "bau die Raidkarten aus MapUtils ein" (Hyjal Summit mit vier
Ebenen, Barrow Deeps). Der Forever-Client zeigt in diesen Instanzen keine
Karte; die Bilder dazu (Gelaende-Kacheln der Minikarte) liegen aber in ihm.
MapUtils (GPL-3.0) hat aus den Tabellen des Clients zusammengestellt, welche
Kacheln an welcher Stelle eine Ebene ergeben.

Liest NUR DATEN aus MapUtils, nie Code:
  data/forever/instances.lua   data.art[Instanz] = { Name, { { Ebene, Name,
                               Zeichner, { w, h, kind = "adt"|"adt180",
                               tiles = "Bildnummer:x:y:Breite:Hoehe:0,..." } } } }
Uebernommen werden nur Ebenen der Art "adt"/"adt180" (Bildnummern des
Clients). Die Ebenen mit Zeichnungen (Santiago Reyes) fuehrt Codex schon
selbst (data/dungeonmaps_forever.lua, mit seiner Erlaubnis) - die bleiben
unberuehrt. "adt180": die Kacheln liegen gedreht im Client und werden um
180 Grad gedreht gezeichnet (Norden oben); die Lage x/y gilt schon gedreht.
Die Datei wird mit regulaeren Ausdruecken gelesen, nie ausgefuehrt.

Aufruf:
    python3 -I .github/scripts/import_raidmaps.py <MapUtils-Ordner>
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "raidmaps.lua")


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    src = sys.argv[1]
    path = os.path.join(src, "data", "forever", "instances.lua")
    text = open(path, encoding="utf-8").read()
    toc = ""
    for name in os.listdir(src):
        if name.endswith(".toc"):
            m = re.search(r"## Version:\s*(\S+)", open(os.path.join(src, name), encoding="utf-8").read())
            if m:
                toc = m.group(1)
                break
    maps = []
    for m in re.finditer(r'data\.art\[(\d+)\] = \{\n\t"([^"]+)",\n\t\{\n(.*?)\n\t\},\n\}', text, re.S):
        inst, iname, body = int(m.group(1)), m.group(2), m.group(3)
        floors = []
        for fm in re.finditer(r'\{(\d+|"\d+_\d+"), (?:"([^"]*)"|nil), (?:"[^"]*"|nil), \{\["w"\] = (\d+), \["h"\] = (\d+), '
                              r'\["kind"\] = "(adt|adt180)", \["tiles"\] = "([^"]*)"\}\}', body):
            key = fm.group(1).strip('"')
            fname, w, h, kind, tiles = fm.group(2), int(fm.group(3)), int(fm.group(4)), fm.group(5), fm.group(6)
            place = []
            for item in tiles.split(","):
                parts = item.split(":")
                if len(parts) < 5:
                    continue
                fid, x, y, tw, th = (int(float(p)) for p in parts[:5])
                place.append((fid, x, y, tw, th))
            if place:
                # Schluessel der Bosspunkte: "2981_2" -> 2981002 (so rechnet MapUtils).
                if "_" in key:
                    a, b = key.split("_")
                    pkey = int(a) * 1000 + int(b)
                else:
                    pkey = int(key)
                floors.append((fname, w, h, kind == "adt180", place, pkey))
        if floors:
            maps.append((inst, iname, floors))
    if not maps:
        raise SystemExit("keine Ebenen der Art adt gefunden")

    # Bosse: NPC-Nummer -> (Schlachtzug, Boss) aus data/raids.lua.
    npc_of = {}
    raid = None
    for line in open(os.path.join(ROOT, "data", "raids.lua"), encoding="utf-8"):
        m = re.match(r'^        id\s*=\s*"(\w+)"', line)
        if m:
            raid = m.group(1)
            continue
        mp = re.search(r'\{ id = "(\w+)".*?parts = \{([\d, ]+)\}', line)
        if mp:
            for n in re.findall(r"\d+", mp.group(2)):
                npc_of[int(n)] = (raid, mp.group(1))
        m = re.search(r'\{ id = "(\w+)".*?npc = (\d+)', line)
        if m and raid:
            npc_of[int(m.group(2))] = (raid, m.group(1))
    ptext = open(os.path.join(src, "shared", "InstancePins", "instance_map_pins.lua"), encoding="utf-8").read()
    pins_by_key = {}
    for m in re.finditer(r'\n    \[(\d+)\] = \{\n(.*?)\n    \},', ptext, re.S):
        rows = []
        for b in re.finditer(r'\{"boss", ([0-9.]+), ([0-9.]+), (\d+)\}', m.group(2)):
            rows.append((float(b.group(1)), float(b.group(2)), int(b.group(3))))
        pins_by_key[int(m.group(1))] = rows
    pins = {}
    unknown = []
    for inst, _, floors in maps:
        for fi, fl in enumerate(floors, 1):
            for x, y, npc in pins_by_key.get(fl[5], []):
                if npc not in npc_of:
                    unknown.append((inst, npc))
                    continue
                pins.setdefault(inst, []).append((npc_of[npc][0], npc_of[npc][1], fi, x, y))
    if unknown:
        print("Bosspunkte ohne Boss in data/raids.lua (weggelassen):", unknown)

    out = []
    out.append("--------------------------------------------------")
    out.append("-- WeintCodex :: Karten der Forever-Schlachtzuege (Bildnummern des Clients)")
    out.append("--------------------------------------------------")
    out.append("-- ERZEUGT von .github/scripts/import_raidmaps.py - nicht von Hand aendern.")
    out.append("-- HERKUNFT (nur fuer Betreuer): MapUtils " + (toc or "?") + " (GPL-3.0),")
    out.append("-- data/forever/instances.lua - nur Zahlen: welche Kachel des Clients an")
    out.append("-- welcher Stelle einer Ebene liegt. Art `community`. Die Bilder liegen im")
    out.append("-- Client; WeintCodex liefert keines aus. Laesst sich eine Kachel nicht")
    out.append("-- setzen, zeigt ui/dungeonmap.lua keine Karte (nie ein gruenes Rechteck).")
    out.append("--   MAPS[Instanz] = { name, floors = { { name, w, h, flip = 180 Grad,")
    out.append("--       place = { { Bildnummer, x, y, Breite, Hoehe }, ... } } } }")
    out.append("-- Ergaenzt WeintCodex.DungeonMapData.MAPS, ersetzt dort nichts.")
    out.append("-- Bosspunkte aus shared/InstancePins/instance_map_pins.lua derselben")
    out.append("-- Fassung (nur Lage + NPC-Nummer, ueber die NPC-Nummer in data/raids.lua")
    out.append("-- dem Boss zugeordnet; Lage `community`, im Spiel nicht geprueft):")
    out.append("--   WeintCodex.RaidPins[Instanz] = { { Schlachtzug, Boss, Ebene, x, y, \"n\" }, ... }")
    out.append("-- Getrennt von WeintCodex.DungeonPins: dort ist Feld 1 ein Dungeon.")
    out.append("--------------------------------------------------")
    out.append("")
    out.append("WeintCodex = WeintCodex or {}")
    out.append("WeintCodex.RaidMapData = {")
    out.append('    SOURCE = { kind = "community", label = "Kartenkacheln des Spiels, von Spielern zusammengestellt" },')
    out.append("    MAPS = {")
    for inst, iname, floors in maps:
        out.append("        [%d] = { name = %s, raid = true, floors = {" % (inst, lua_str(iname)))
        for fname, w, h, flip, place, _ in floors:
            head = "            { name = %s, w = %d, h = %d%s, place = {" % (
                lua_str(fname or iname), w, h, ", flip = true" if flip else "")
            out.append(head)
            for fid, x, y, tw, th in place:
                out.append("                { %d, %d, %d, %d, %d }," % (fid, x, y, tw, th))
            out.append("            } },")
        out.append("        } },")
    out.append("    },")
    out.append("}")
    out.append("")
    out.append("WeintCodex.RaidPins = {")
    for inst in sorted(pins):
        out.append("    [%d] = {" % inst)
        for rid, bid, fi, x, y in pins[inst]:
            out.append('        { "%s", "%s", %d, %.3f, %.3f, "n" },' % (rid, bid, fi, x, y))
        out.append("    },")
    out.append("}")
    out.append("")
    out.append("-- In den Bestand der Dungeonkarten einhaengen (nur, wo noch keine Karte steht).")
    out.append("do")
    out.append("    local D = WeintCodex.DungeonMapData")
    out.append("    if type(D) == \"table\" and type(D.MAPS) == \"table\" then")
    out.append("        for id, m in pairs(WeintCodex.RaidMapData.MAPS) do")
    out.append("            if not D.MAPS[id] then D.MAPS[id] = m end")
    out.append("        end")
    out.append("    end")
    out.append("end")
    open(OUT, "w", encoding="utf-8").write("\n".join(out) + "\n")
    n = sum(len(f) for _, _, f in maps)
    print("Karten: %d Instanzen, %d Ebenen, %d Bosspunkte -> %s" % (len(maps), n, sum(len(v) for v in pins.values()), OUT))


if __name__ == "__main__":
    main()
