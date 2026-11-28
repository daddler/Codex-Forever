#!/usr/bin/env python3
"""Draufsicht-Karten aller Dungeons aus den Dateien des Spiels -> data/dungeonminimap.lua (1.0.11.0).

Wunsch: "Bau die Karten fuer alle Dungeons. Das soll so aussehen wie das
Addon, was ich dir geschickt habe" (DungeonNav - keine Lizenz, darum nichts
daraus uebernommen: weder Code noch Daten; nur die Idee, die Minikarten-
Bilder des Spiels zusammenzusetzen).

QUELLE: allein der Forever-Client (Produkt `wowf`, Build BUILD), gelesen
ueber wago.tools:
  * Tabellen Map (WDT je Instanz) und WMOMinimapTexture (Bild je Teil und
    Block eines Gebaeudemodells),
  * Dateien: WDT (MAID: Gelaendekacheln mit ihrem Minikartenbild; MODF:
    Gebaeude der reinen Gebaeude-Karten), ADT _obj0 (MODF: eingesetzte
    Gebaeude mit Lage und Drehung), WMO-Wurzel (MOHD: WMO-Nummer, MOGI:
    Grenzen je Teil), BLP-Kopf (Groesse des Bildes).
Das Addon liefert KEIN Bild aus - nur Dateinummern; die Bilder liegen im
Client (wie bei data/dungeonmaps.lua).

RECHNUNG (geprueft gegen die Grenzen des Spiels, MODF-Extents: Fehler 0):
  Welt x (Norden) / y (Westen). Bildschirm der Karte: rechts = -y, unten = -x
  (Norden oben), in Yards.
  Gelaendekachel (ty, tx): Welt x = C - ty*533,33 ... ; 533,33 Yards.
  Gebaeude in einer ADT: T = (C - pos.z, C - pos.x), Drehung th = rot.y;
  Welt = T - R(th) * lokal; in einer reinen Gebaeude-Karte T = 0, th = 0.
  Bild eines Teils: Block (bx, by) liegt bei lokal x = gx0 + bx*128,
  y = gy0 + by*128, Bild um 90 Grad im Uhrzeigersinn gedreht gezeichnet
  (Breite des Bildes = lokal x = unten).

AUSGABE je Instanz (flache Zahlenlisten, Speicher):
  t = { fd, mitte rechts, mitte unten, ... }            Gelaende, 533,33 gross
  g = { fd, mitte rechts, mitte unten, breite, hoehe, drehung, zmin, zmax, ebene, ... }
  levels = { { zmin, zmax }, ... } (Ebenen nach Luecken in der Hoehe)

Aufruf:
    python3 -I .github/scripts/import_dungeonminimap.py <Cache-Ordner>
"""
import csv
import io
import math
import os
import struct
import subprocess
import sys
import urllib.parse

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "dungeonminimap.lua")
BUILD = "1.60.1.71139"
PRODUCT = "wowf"
C = 17066.666666
TILE = 533.333333
GAP = 9          # Yards Luecke in der Hoehe trennt zwei Ebenen
MAX_LEVELS = 6
BIG = 8          # so viele Bilder hat ein Gebaeude des Dungeons mindestens
MARGIN = 40      # Yards Rand
INSTANCES = [33, 34, 36, 43, 47, 48, 70, 90, 109, 129, 189, 209, 229, 230, 289, 329, 349, 389, 429,
             2959, 2970, 2974, 2994, 2998, 2999, 3001, 3039, 3065]

CACHE = None


def fetch(url, path):
    if os.path.exists(path):
        return open(path, "rb").read()
    for _ in range(4):
        r = subprocess.run(["curl", "-sfL", "-m", "90", "-o", path + ".part", url])
        if r.returncode == 0:
            os.replace(path + ".part", path)
            return open(path, "rb").read()
    raise SystemExit("Download fehlgeschlagen: " + url)


def get(fdid):
    return fetch(f"https://wago.tools/api/casc/{fdid}?version={BUILD}", os.path.join(CACHE, str(fdid)))


def table(name):
    data = fetch(f"https://wago.tools/db2/{name}/csv?product={PRODUCT}", os.path.join(CACHE, name + ".csv"))
    return list(csv.DictReader(io.StringIO(data.decode("utf-8"))))


def chunks(d):
    i = 0
    while i + 8 <= len(d):
        mg = d[i:i + 4][::-1].decode("latin1")
        sz = struct.unpack_from("<I", d, i + 4)[0]
        yield mg, d[i + 8:i + 8 + sz]
        i += 8 + sz


def modf(b):
    return [struct.unpack_from("<2I3f3f6f4H", b, i * 64) for i in range(len(b) // 64)]


def wdt(fd):
    tiles, places = [], []
    for m, b in chunks(get(fd)):
        if m == "MAID":
            for i in range(4096):
                v = struct.unpack_from("<8I", b, i * 32)
                if v[0] or v[7]:
                    tiles.append((i // 64, i % 64, v))
        if m == "MODF":
            places += [("wdt", e) for e in modf(b)]
    return tiles, places


def wmo(fd):
    wid, groups = None, None
    for m, b in chunks(get(fd)):
        if m == "MOHD":
            wid = struct.unpack_from("<I", b, 0x20)[0]
        if m == "MOGI":
            groups = [struct.unpack_from("<I6fi", b, i * 32) for i in range(len(b) // 32)]
    return wid, groups


def blp_size(fd):
    d = get(fd)
    if d[:4] != b"BLP2":
        return None
    return struct.unpack_from("<II", d, 12)


def blank(fd):
    """Platzhalter (einfarbig, z. B. graues Gelaende um eine Hoehle)? Braucht Pillow."""
    try:
        from PIL import Image, ImageStat
    except ImportError:
        return False
    try:
        im = Image.open(io.BytesIO(get(fd))).convert("L").resize((32, 32))
    except Exception:
        return False
    return ImageStat.Stat(im).stddev[0] < 6


def levels(gs):
    """Ebenen: Teile nach mittlerer Hoehe, getrennt an Luecken >= GAP."""
    if not gs:
        return [], []
    mids = sorted(set(round((g["zmin"] + g["zmax"]) / 2, 1) for g in gs))
    cuts = []
    for a, b in zip(mids, mids[1:]):
        if b - a >= GAP:
            cuts.append((b - a, (a + b) / 2))
    cuts = sorted(c for _, c in sorted(cuts, reverse=True)[:MAX_LEVELS - 1])
    lv = []
    for g in gs:
        mid = (g["zmin"] + g["zmax"]) / 2
        g["lv"] = 1 + sum(1 for c in cuts if mid > c)
    for k in range(1, len(cuts) + 2):
        part = [g for g in gs if g["lv"] == k]
        lv.append((min(g["zmin"] for g in part), max(g["zmax"] for g in part)) if part else (0, 0))
    return lv, cuts


def build(inst, maps, mini):
    m = maps[str(inst)]
    tiles, places = wdt(int(m["WdtFileDataID"]))
    terrain = []
    for ty, tx, v in tiles:
        if v[7] and not blank(v[7]):
            terrain.append((v[7], -(C - tx * TILE) + TILE / 2, -(C - ty * TILE) + TILE / 2))
        if v[1]:
            for mg, b in chunks(get(v[1])):
                if mg == "MODF":
                    places += [("adt", e) for e in modf(b)]
    seen, gs = set(), []
    for kind, e in places:
        if (e[0], e[1]) in seen or not (e[14] & 8):
            continue
        seen.add((e[0], e[1]))
        wid, groups = wmo(e[0])
        if not groups or wid not in mini:
            continue
        if kind == "wdt":
            T, th, z0 = (0.0, 0.0), 0.0, 0.0
        else:
            T, th, z0 = (C - e[4], C - e[2]), math.radians(e[6]), e[3]
        c, s = math.cos(th), math.sin(th)
        for gn, bx, by, fd in mini[wid]:
            if gn >= len(groups):
                continue
            size = blp_size(fd)
            if not size:
                continue
            W, H = size
            g = groups[gn]
            lx, ly = g[1] + bx * 128 + W / 4, g[2] + by * 128 + H / 4
            rx, ry = lx * c - ly * s, lx * s + ly * c
            gs.append({"fd": fd, "sx": ry - T[1], "sy": rx - T[0], "w": H / 2, "h": W / 2, "rot": th,
                       "zmin": g[3] + z0, "zmax": g[6] + z0, "wmo": (e[0], e[1]), "parts": len(mini[wid])})
    lv, _ = levels(gs)
    # Ausschnitt: nur um die grossen Gebaeude (>= BIG Bilder) - kleine
    # verstreute Bauten der Umgebung (Burg Schattenfang, Krol'dok) machten
    # den Dungeon sonst winzig. Gezeichnet wird trotzdem alles.
    # Neue Forever-Dungeons (Nummer >= 2900) liegen im Freien aus vielen
    # kleinen Bauten (Krol'dok: die grossen Gebaeude sind nur eine Hoehle) -
    # dort zaehlen alle.
    big = ([g for g in gs if g["parts"] >= BIG] if inst < 2900 else gs) or gs
    ext = None
    if big:
        xs0 = [g["sx"] - math.hypot(g["w"], g["h"]) / 2 for g in big]
        xs1 = [g["sx"] + math.hypot(g["w"], g["h"]) / 2 for g in big]
        ys0 = [g["sy"] - math.hypot(g["w"], g["h"]) / 2 for g in big]
        ys1 = [g["sy"] + math.hypot(g["w"], g["h"]) / 2 for g in big]
        ext = (min(xs0) - MARGIN, min(ys0) - MARGIN, max(xs1) + MARGIN, max(ys1) + MARGIN)
    # Forever-Dungeons im Freien: auch das (nicht leere) Gelaende gehoert dazu.
    if inst >= 2900 and terrain:
        tx0 = min(t[1] for t in terrain) - TILE / 2
        ty0 = min(t[2] for t in terrain) - TILE / 2
        tx1 = max(t[1] for t in terrain) + TILE / 2
        ty1 = max(t[2] for t in terrain) + TILE / 2
        ext = (min(ext[0], tx0), min(ext[1], ty0), max(ext[2], tx1), max(ext[3], ty1)) if ext else (tx0, ty0, tx1, ty1)
    return {"name": m["MapName_lang"], "t": terrain, "g": gs, "levels": lv, "ext": ext}


def num(v):
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s


def main():
    global CACHE
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    CACHE = sys.argv[1]
    os.makedirs(CACHE, exist_ok=True)
    maps = {r["ID"]: r for r in table("Map")}
    mini = {}
    for r in table("WMOMinimapTexture"):
        mini.setdefault(int(r["WMOID"]), []).append((int(r["GroupNum"]), int(r["BlockX"]), int(r["BlockY"]), int(r["FileDataID"])))
    out = [
        "--------------------------------------------------",
        "-- WeintCodex :: Draufsicht-Karten der Dungeons (Minikarten-Bilder des Spiels)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_dungeonminimap.py - nicht von Hand aendern.",
        f"-- HERKUNFT (nur fuer Betreuer): Dateien und Tabellen des Forever-Clients {BUILD}",
        "-- (wago.tools, Produkt wowf). Nur Dateinummern und Lagen; die Bilder liegen im",
        "-- Client. Gelesen von ui/dungeonmm.lua.",
        "--   t = { Datei, mitte rechts, mitte unten, ... } (Gelaende, 533,33 Yards)",
        "--   g = { Datei, mitte rechts, mitte unten, Breite, Hoehe, Drehung, zmin, zmax, Ebene, ... }",
        "--   ext = { links, oben, rechts, unten } Ausschnitt (um die grossen Gebaeude)",
        "--   Bildschirm: rechts = -Welt y, unten = -Welt x, in Yards; Drehung gegen den Uhrzeigersinn",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.DungeonMinimap = {",
        '    SOURCE = { kind = "release", label = "Karte aus den Bildern des Spiels" },',
        f'    BUILD = "{BUILD}",',
        "    MAPS = {",
    ]
    total = 0
    for inst in INSTANCES:
        d = build(inst, maps, mini)
        total += len(d["t"]) + len(d["g"])
        t = ", ".join(f"{fd}, {num(x)}, {num(y)}" for fd, x, y in d["t"])
        g = ", ".join(f"{x['fd']}, {num(x['sx'])}, {num(x['sy'])}, {num(x['w'])}, {num(x['h'])}, {x['rot']:.4f}, "
                      f"{num(x['zmin'])}, {num(x['zmax'])}, {x['lv']}" for x in sorted(d["g"], key=lambda q: q["zmin"]))
        lv = ", ".join(f"{{ {num(a)}, {num(b)} }}" for a, b in d["levels"])
        out.append(f'        [{inst}] = {{ name = "{d["name"]}",')
        out.append(f"            t = {{ {t} }},")
        out.append(f"            g = {{ {g} }},")
        ext = (f"            ext = {{ {', '.join(num(v) for v in d['ext'])} }},") if d["ext"] else None
        if ext:
            out.append(ext)
        out.append(f"            levels = {{ {lv} }} }},")
        print(inst, d["name"], len(d["t"]), len(d["g"]), len(d["levels"]), "Ebenen", flush=True)
    out += ["    },", "}"]
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(total, "Bilder ->", OUT)


if __name__ == "__main__":
    main()
