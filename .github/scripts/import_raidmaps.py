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

1.1.13.0 (MapUtils 1.10.43): Hyjal Summit zeigt dort jetzt die Zeichnungen
von Santiago Reyes; die Kacheln des Clients stehen seither nur noch in
data/classic/instanceminimap.lua (MM.maps[Schluessel] = { w, h, wx, wy, ps
oder affine, kind, tiles }), und die Bosspunkte gelten fuer die Zeichnung.
Fuer solche Ebenen kommen die Kacheln von dort; ein Bosspunkt nimmt seine
Lage auf der Minikarte (`minimap = {x, y}`), wo MapUtils sie fuehrt, sonst
wird er wie in MapUtils umgerechnet: Zeichnung -> Welt ueber die Grenzen in
shared/InstanceMap/instance_pos_data.lua, Welt -> Kachelbild ueber wx/wy/ps
bzw. affine. Nur Zahlen, kein Code.

1.1.13.0 (Wunsch: die Zeichnungen von Santiago Reyes fuer Hyjal Summit, auf
https://www.sreyesmaps.com/mapas/la-cima-hyjal veroeffentlicht): liegt eine
Ebene der Zeichnung gepackt in media/dungeonmaps/<Schluessel>_a/_b.blp
(make_dungeonmaps.py, Bilder unveraendert aus MapUtils' media/, dort mit
Nennung des Zeichners - wie Atal'Hakkar 1.0.10.8), kommt sie als Ebene VOR
die Kacheln, mit den Bosspunkten so, wie MapUtils sie fuer die Zeichnung
fuehrt (ohne Umrechnung). Ohne gepackte Datei keine Ebene - nie ein Bild,
das der Client nicht findet.

Aufruf:
    python3 -I .github/scripts/import_raidmaps.py <MapUtils-Ordner>
"""
import os
import re
import sys

# 1.1.35.0: deutsche Namen der Ebenen aus den Datentabellen des Live-Clients
# (AreaTable/WMOAreaTable, Build 1.60.1.71619, deDE gegen enUS). Was hier fehlt,
# bleibt englisch stehen - nie selbst uebersetzt.
DE = {
    "Hyjal Summit": "Hyjalgipfel",
    "The Undergrove": "Das Unterholz",
    "Emerald Antechamber": "Die Smaragdgrüne Vorkammer",
    "Dreambound Pinnacle": "Die Traumgebundene Spitze",
    "The Barrow Deeps": "Die Tiefengrabhügel",
    "Vor'danaar Prison": "Das Vor'danaargefängnis",
    "The Shadow Expanse": "Die Schattenweite",
}

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "raidmaps.lua")
DRAWN_DIR = os.path.join(ROOT, "media", "dungeonmaps")
DRAWN_H = 683
CREDIT_DRAWN = "Karte: Santiago Reyes – Atlas de Azeroth: Forever"
CREDIT_TILES = "Gelände aus den Kartenbildern des Spiels"


def has_drawn(key):
    return all(os.path.exists(os.path.join(DRAWN_DIR, "%s_%s.blp" % (key, part))) for part in ("a", "b"))


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def art_key(key):
    """"2981_2" -> 2981002 (so rechnet MapUtils)."""
    if "_" in key:
        a, b = key.split("_")
        return int(a) * 1000 + int(b)
    return int(key)


def read_minimap(src):
    """data/classic/instanceminimap.lua: MM.maps[n] = { ... } -> dict."""
    path = os.path.join(src, "data", "classic", "instanceminimap.lua")
    out = {}
    if not os.path.exists(path):
        return out
    text = open(path, encoding="utf-8").read()
    for m in re.finditer(r'MM\.maps\[(\d+)\] = \{\n(.*?)\n\}', text, re.S):
        body = m.group(2)
        def num(k):
            v = re.search(r'\["%s"\] = (-?[0-9.]+)' % k, body)
            return float(v.group(1)) if v else None
        kind = re.search(r'\["kind"\] = "(\w+)"', body)
        tiles = re.search(r'\["tiles"\] = "([^"]*)"', body)
        aff = re.search(r'\["affine"\] = \{([^}]*)\}', body)
        place = []
        for item in (tiles.group(1) if tiles else "").split(","):
            parts = item.split(":")
            if len(parts) >= 5:
                place.append(tuple(int(float(p)) for p in parts[:5]))
        out[int(m.group(1))] = {
            "w": int(num("w") or 0), "h": int(num("h") or 0),
            "wx": num("wx"), "wy": num("wy"), "ps": num("ps"),
            "affine": [float(v) for v in aff.group(1).split(",")] if aff else None,
            "kind": kind.group(1) if kind else None, "place": place,
        }
    return out


def read_bounds(src):
    """shared/InstanceMap/instance_pos_data.lua: ["2981_2"] = {Instanz, x1, x2, y1, y2[, m]}."""
    path = os.path.join(src, "shared", "InstanceMap", "instance_pos_data.lua")
    out = {}
    if not os.path.exists(path):
        return out
    for m in re.finditer(r'\["(\d+(?:_\d+)?)"\] = \{(\d+), (-?[0-9.]+), (-?[0-9.]+), (-?[0-9.]+), (-?[0-9.]+)(, [^}]*)?\}',
                         open(path, encoding="utf-8").read()):
        if m.group(7):
            continue    # gedrehte/affine Zeichnungen: nicht nachgerechnet, Punkt faellt weg
        out[m.group(1)] = tuple(float(m.group(i)) for i in range(3, 7))
    return out


def project(pb, u, v):
    """Zeichnung (u, v) -> Welt -> Kachelbild (0..1), wie MapUtils' BuildPinProjector."""
    (x1, x2, y1, y2), mm = pb
    wx = x2 - v * (x2 - x1)
    wy = y2 - u * (y2 - y1)
    if mm["affine"]:
        a = mm["affine"]
        return a[0] * wx + a[1] * wy + a[2], a[3] * wx + a[4] * wy + a[5]
    return (mm["wy"] - wy) * mm["ps"] / mm["w"], (mm["wx"] - wx) * mm["ps"] / mm["h"]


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
    # Nur Schlachtzuege (instance = ... in data/raids.lua); Dungeons wie
    # City of Dalaran fuehrt Codex schon mit Zeichnungen.
    raid_insts = {int(n) for n in re.findall(r"^\s+instance = (\d+),",
                  open(os.path.join(ROOT, "data", "raids.lua"), encoding="utf-8").read(), re.M)}
    mini = read_minimap(src)
    bounds = read_bounds(src)
    proj = {}
    alias = {}
    art_of = {}
    mmtext_path = os.path.join(src, "data", "classic", "instanceminimap.lua")
    if os.path.exists(mmtext_path):
        for am in re.finditer(r'MM\.art\["(\d+(?:_\d+)?)"\] = \{(\d+), 0\}', open(mmtext_path, encoding="utf-8").read()):
            art_of[am.group(1)] = int(am.group(2))
    maps = []
    # 1.1.13.0: Zeichnungen (ohne Kacheln) -> Kacheln aus der Minikarte.
    for m in re.finditer(r'data\.art\[(\d+)\] = \{"([^"]+)", \{(.*?)\}\}\n', text):
        inst, iname, body = int(m.group(1)), m.group(2), m.group(3)
        if inst not in raid_insts:
            continue
        floors = []
        drawn = []
        for fm in re.finditer(r'\{(\d+|"\d+_\d+"), "([^"]*)", [A-Z_]+\}', body):
            key = fm.group(1).strip('"')
            pkey = art_key(key)
            if has_drawn(key):
                drawn.append((fm.group(2), 1024, DRAWN_H, False, None, pkey, key))
            mm = mini.get(pkey)
            if not mm or mm["kind"] not in ("adt", "adt180") or not mm["place"]:
                # 1.1.16.0: MapUtils legt manche Ebene nur als Zeichnung an und zeigt
                # als Gelaende die Kacheln einer anderen (MM.art["3052_2"] = {3052, 0}).
                # Dann landen ihre Bosse ueber ihre eigenen Grenzen auf jenen Kacheln.
                tgt = art_of.get(key)
                tmm = mini.get(tgt) if tgt else None
                b = bounds.get(key)
                if tgt and tgt != pkey and tmm and tmm["kind"] in ("adt", "adt180") and tmm["place"] and b:
                    proj[pkey] = (b, tmm)
                    alias.setdefault(tgt, []).append(pkey)
                    print("Ebene ohne eigene Kacheln, Bosse auf %s:" % tgt, key)
                else:
                    print("Ebene ohne Kacheln des Clients:", key)
                continue
            b = bounds.get(key)
            if b:
                proj[pkey] = (b, mm)
            floors.append((fm.group(2), mm["w"], mm["h"], mm["kind"] == "adt180", mm["place"], pkey, None))
        if floors or drawn:
            maps.append((inst, iname, drawn + floors))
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
                floors.append((fname, w, h, kind == "adt180", place, pkey, None))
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
        key = int(m.group(1))
        for b in re.finditer(r'\{"boss", ([0-9.]+), ([0-9.]+), (\d+)(?:, minimap = \{([0-9.]+), ([0-9.]+)\})?\}', m.group(2)):
            u, v = float(b.group(1)), float(b.group(2))
            x, y = u, v
            if b.group(4):
                x, y = float(b.group(4)), float(b.group(5))
            elif key in proj:
                x, y = project(proj[key], x, y)
            rows.append((x, y, int(b.group(3)), u, v))
        pins_by_key[key] = rows
    pins = {}
    unknown = []
    for inst, _, floors in maps:
        for fi, fl in enumerate(floors, 1):
            rows = list(pins_by_key.get(fl[5], []))
            if not fl[6]:
                for other in alias.get(fl[5], []):
                    rows += pins_by_key.get(other, [])
            for x, y, npc, u, v in rows:
                if npc not in npc_of:
                    unknown.append((inst, npc))
                    continue
                # Zeichnung: Lage so, wie MapUtils sie fuer das Bild fuehrt.
                if fl[6]:
                    x, y = u, v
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
    out.append("-- Ebenen mit `files`: Zeichnungen von Santiago Reyes (media/dungeonmaps/,")
    out.append("-- seine Erlaubnis und Bedingungen in data/dungeonmaps_forever.lua; Nennung")
    out.append("-- unter der Karte, Wasserzeichen unveraendert), vor den Kacheln des Clients.")
    out.append("--------------------------------------------------")
    out.append("")
    out.append("WeintCodex = WeintCodex or {}")
    out.append('local PATH = "Interface\\\\AddOns\\\\WeintCodex\\\\media\\\\dungeonmaps\\\\"')
    out.append("WeintCodex.RaidMapData = {")
    out.append('    SOURCE = { kind = "community", label = "Kartenkacheln des Spiels, von Spielern zusammengestellt" },')
    out.append("    MAPS = {")
    for inst, iname, floors in maps:
        out.append("        [%d] = { name = %s, raid = true, floors = {" % (inst, lua_str(DE.get(iname, iname))))
        for fname, w, h, flip, place, _, dkey in floors:
            if dkey:
                out.append('            { name = %s, files = { PATH .. "%s_a", PATH .. "%s_b" }, h = %d, credit = %s },' % (
                    lua_str(DE.get(fname or iname, fname or iname)), dkey, dkey, h, lua_str(CREDIT_DRAWN)))
                continue
            head = "            { name = %s, w = %d, h = %d%s, credit = %s, place = {" % (
                lua_str(DE.get(fname or iname, fname or iname)), w, h, ", flip = true" if flip else "", lua_str(CREDIT_TILES))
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
