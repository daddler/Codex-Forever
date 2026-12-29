#!/usr/bin/env python3
"""Wo farmt man was -> data/farmspots.lua (1.1.46.0).

    python3 -I .github/scripts/import_farmspots.py <QuestieDB-Ordner> <NaowhForever_MarketData-Ordner> \\
        <NaowhForever_Market-Ordner> <Ordner mit wago-Tabellen>

Wunsch (29.12.2026): "Berufe, Wege, Raid Ruf, wo am besten farmen." Bis dahin
sagte die Merkliste: "Stoff und Fleisch fallen von Gegnern - wo genau, weiss
WeintCodex nicht."

NUR TATSACHEN (Nummern, Namen, Lagen, Chancen), Art `community`:
  * Lagen von Kraeutern, Adern und Gegnern, Stufen, deutsche Namen: QuestieDB
    fuer Forever (GPL-3.0), "Baked mode" wie in import_questdb.py.
  * Chance, dass ein Gegner etwas fallen laesst: dort beigelegte Tabelle
    (support/Forever/DropTables/classicItemDrops.lua) - gemessen in Classic.
  * Was sich kuerschnern laesst und wie oft Leder dabei ist, und was je
    Gebiet an der Angel haengt: Zahlen aus den Datentabellen von Naowh Forever 3.3.0 (All rights reserved - nur Zahlen).
  * Groesse der Gebiete (UiMapAssignment) und Art eines Gegenstands (Item):
    Tabellen des Clients von wago.tools, vorher geladen:
      for t in UiMapAssignment Item; do
        curl -sL "https://wago.tools/db2/$t/csv?product=wowf" -o "$DIR/$t.csv"; done

BESTE STELLE: der Kreis mit R Metern, in dem beim einmaligen Leerraeumen am
meisten zu erwarten ist (Summe aus Lagen x Chance x Menge). Die Lagen sagen,
wo etwas stehen KANN, nicht wie schnell es wiederkommt - das steht auf der
Seite dabei. Dungeons, Schlachtzuege und seltene Gegner bleiben draussen.
"AH" bei freundlich heisst neutral (gelbe Krabben), nicht unangreifbar.
"""
import collections
import csv
import math
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import import_questdb as Q  # noqa: E402

ROOT = Q.ROOT
OUT = os.path.join(ROOT, "data", "farmspots.lua")
R = 150.0           # Meter: "eine Stelle"
MIN_CHANCE = 1.0    # % - darunter ist es Zufall, kein Farmen
MIN_YIELD = 0.3     # weniger ist an der besten Stelle nicht zu erwarten: kein Farmen
MAX_ZONES = 8
MAX_POINTS = 40
MAX_MOBS = 4
CELL = 25.0         # Meter: Lagen desselben Gegners in einer Zelle zaehlen einmal
ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+-"

# Felder: NPC 4/5 Stufe, 6 Rang, 7 Lagen, 13 freundlich zu; Objekt 4 Lagen;
# Gegenstand 2 Gegner, 3 Objekte.
RANK_ELITE = 1
# Silber, Gold und Echtsilber stehen dort, wo sonst Zinn, Eisen oder Mithril steht.
RARE_VEINS = {"Silver Vein", "Gold Vein", "Truesilver Deposit", "Ooze Covered Silver Vein",
              "Ooze Covered Gold Vein", "Ooze Covered Truesilver Deposit"}


def pack(x, y):
    a = max(0, min(4095, int(round(x * 40.95))))
    b = max(0, min(4095, int(round(y * 40.95))))
    return ALPHA[a >> 6] + ALPHA[a & 63] + ALPHA[b >> 6] + ALPHA[b & 63]


def reagents():
    """Reagenz -> Berufe, die es brauchen."""
    out = collections.defaultdict(set)
    for name in ("professions.lua", "professions_nf.lua"):
        with open(os.path.join(ROOT, "data", name), encoding="utf-8") as f:
            prof = None
            for line in f:
                m = re.match(r"^\s*(?:RAW|NF_ADD)?\.?\[?\"?([\w-]+)\"?\]?\s*=\s*\[\[", line)
                if m:
                    prof = m.group(1)
                m = re.match(r"^\d+ \d+ \d+ \d+ \d+ \d+ \w \S+ \d+ \S+\|([\d:,]*)\|", line)
                m = m or re.match(r"^\d+ \d+ .*?\|([\d:,]+)\|", line)
                if m:
                    for part in m.group(1).split(","):
                        if ":" in part:
                            out[int(part.split(":")[0])].add(prof)
    return out


def nodes_known():
    with open(os.path.join(ROOT, "data", "professions_nf.lua"), encoding="utf-8") as f:
        t = f.read()
    i = t.index("NF_NODES = {")
    out = {}
    for m in re.finditer(r'\["([^"]+)"\] = \{ "(\w+)", (\d+), (\d+)', t[i:t.index("\n}", i)]):
        out[m.group(1)] = (m.group(2), int(m.group(3)), int(m.group(4)))
    return out


def drop_chances(folder):
    """item -> { npc: % }"""
    out, item = collections.defaultdict(dict), None
    path = os.path.join(folder, "support", "Forever", "DropTables", "classicItemDrops.lua")
    with open(path, encoding="utf-8") as f:
        for line in f:
            m = re.match(r"^    \[(\d+)\] = \{", line)
            if m:
                item = int(m.group(1))
                continue
            m = re.match(r"^        \[(\d+)\] = ([\d.]+),", line)
            if m and item:
                out[item][int(m.group(1))] = float(m.group(2))
    return out


def skinning(folder):
    """item -> { npc: Stueck je Gegner }"""
    with open(os.path.join(folder, "Skinning.lua"), encoding="utf-8") as f:
        t = f.read()
    a, b = t.index("SKIN_CREATURES = {"), t.index("SKIN_LOOT = {")
    first, second = (a, b) if a < b else (b, a)
    creatures = t[a:second] if a == first else t[a:]
    loot = t[b:second] if b == first else t[b:]
    table = {}
    for m in re.finditer(r"^    \[(\d+)\] = \{ ([^}]*) \}", loot, re.M):
        v = [float(x) for x in m.group(2).split(",")]
        table[int(m.group(1))] = [v[i:i + 4] for i in range(0, len(v) - 3, 4)]
    out = collections.defaultdict(dict)
    for m in re.finditer(r"^    \[(\d+)\] = \{ (\d+), (\d+), (\d+),", creatures, re.M):
        for item, pct, lo, hi in table.get(int(m.group(4)), []):
            out[int(item)][int(m.group(1))] = pct * (lo + hi) / 2
    return out


def catches(folder):
    """item -> [(Karte, Anteil % je Wurf)]"""
    with open(os.path.join(folder, "Data", "Fishing.lua"), encoding="utf-8") as f:
        t = f.read()
    a = t.index("FISH_CATCHES = {")
    out = collections.defaultdict(list)
    for m in re.finditer(r"^    \[(\d+)\] = \{ ([^}]*) \}", t[a:t.index("\n}", a)], re.M):
        v = [float(x) for x in m.group(2).split(",")]
        for i in range(0, len(v) - 1, 2):
            if v[i + 1] >= MIN_CHANCE:
                out[int(v[i])].append((int(m.group(1)), v[i + 1]))
    return out


def zone_sizes(folder):
    """uiMapID -> (Breite, Hoehe) in Metern des Spiels"""
    out = {}
    with open(os.path.join(folder, "UiMapAssignment.csv"), encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f):
            if (row["UiMin_0"], row["UiMin_1"], row["UiMax_0"], row["UiMax_1"]) != ("0", "0", "1", "1"):
                continue
            h = float(row["Region_3"]) - float(row["Region_0"])
            w = float(row["Region_4"]) - float(row["Region_1"])
            if w > 0 and h > 0:
                out.setdefault(int(row["UiMapID"]), (w, h))
    return out


def subclasses(folder):
    out = {}
    with open(os.path.join(folder, "Item.csv"), encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f):
            out[int(row["ID"])] = (int(row["ClassID"]), int(row["SubclassID"]))
    return out


# Art eines Gegenstands: Klasse 7 (Handwerkswaren) nach Unterklasse des Clients.
SUB = {5: "cloth", 6: "leather", 7: "ore", 8: "food", 9: "herb", 10: "elem", 4: "gem"}


def category(item, cls, profs, skin):
    c = cls.get(item)
    if c and c[0] == 7 and c[1] in SUB:
        return SUB[c[1]]
    if c and c[0] == 3:
        return "gem"
    if item in skin:
        return "leather"
    if profs == {"cooking"}:
        return "food"
    return "misc"


def best_spot(points, size):
    """Mittelpunkt, Zahl und Ertrag des ergiebigsten Kreises (R Meter)."""
    w, h = size
    rx, ry = R / w * 100, R / h * 100
    grid = collections.defaultdict(list)
    for p in points:
        grid[(int(p[0] / rx), int(p[1] / ry))].append(p)
    best = None
    for x, y, _, _ in points:
        gx, gy = int(x / rx), int(y / ry)
        near = [p for i in (-1, 0, 1) for j in (-1, 0, 1) for p in grid.get((gx + i, gy + j), ())
                if ((p[0] - x) / rx) ** 2 + ((p[1] - y) / ry) ** 2 <= 1]
        s = sum(p[2] for p in near)
        if best is None or s > best[0]:
            best = (s, sum(p[0] for p in near) / len(near), sum(p[1] for p in near) / len(near), len(near))
    return best


def thin(pts, size):
    """Je Zelle eine Lage. Fuer manche Gegner stehen in der Datenbank nicht
    Startplaetze, sondern gesehene Lagen (Schattenpanther: 489) - ungezaehmt
    gewaenne das Gebiet, in dem am meisten geschaut wurde."""
    w, h = size
    out = {}
    for x, y in pts:
        out.setdefault((int(x / 100 * w / CELL), int(y / 100 * h / CELL)), (x, y))
    return list(out.values())


def main():
    if len(sys.argv) != 5:
        raise SystemExit(__doc__)
    folder, market, fishing, wago = sys.argv[1:5]
    st = Q.Store(Q.read_meta(os.path.join(folder, "QuestieDB_Forever.toc")))
    zmap = Q.zone_map(folder)
    size, cls = zone_sizes(wago), subclasses(wago)
    need, known = reagents(), nodes_known()
    chances, skin = drop_chances(folder), skinning(market)

    # Nur, was ein Rezept braucht: Questpflanzen und die Vorkommen aus der
    # Season of Discovery (Dreamroot, Cold Iron ...) farmt hier niemand.
    known = {n: k for n, k in known.items() if k[2] in need}

    # 1. Kraeuter und Adern: alle Lagen je Karte.
    oids, objs = st.entity("Object-", [4])
    ode = st.german("Object", oids)
    kinds, german = sorted(known), {}
    index = {n: i + 1 for i, n in enumerate(kinds)}
    per = collections.defaultdict(lambda: collections.defaultdict(set))
    for o, r in objs.items():
        n = Q.text(r.get(1))
        if n not in known:
            continue
        de = Q.text(ode.get(o))
        spawns = Q.spawns_by_map(r.get(4) or {}, zmap, 10 ** 6)
        if de and de != n:
            german.setdefault(n, collections.Counter())[de] += sum(map(len, spawns.values())) + 1
        for m, pts in spawns.items():
            if m in size:
                per[m][n].update(pack(x, y) for x, y in pts)

    # 2. Gegner: was sie fallen lassen und was der Kuerschner bekommt.
    _, items = st.entity("Item-", [2, 3], set(need))
    # Steine, Edelsteine und Beifang (Pyrit, Rosenkappe, Flitzdistel ...):
    # aus welchen Adern und Kraeutern sie kommen.
    origin = {}
    for item in need:
        names = {Q.text(objs[o].get(1)) for o in Q.ids(items.get(item, {}).get(3)) if o in objs}
        got = sorted(index[n] for n in names if n in known and known[n][2] != item)
        if got and not any(k[2] == item for k in known.values()):
            origin[item] = got
    want = {}
    for item in need:
        rates = {n: c for n, c in chances.get(item, {}).items() if c >= MIN_CHANCE}
        listed = Q.ids(items.get(item, {}).get(2))
        # Gegner ohne Zahl (neu in Forever oder nie gemessen): nur bei
        # Gegenstaenden, die nicht ueberall fallen; Chance bleibt unbekannt.
        extra = [n for n in listed if n not in chances.get(item, {})]
        if len(listed) <= (60 if chances.get(item) else 200):
            for n in extra:
                rates[n] = None
        way = {n: (c, "d") for n, c in rates.items()}
        for n, c in skin.get(item, {}).items():
            if c >= MIN_CHANCE and n not in way:
                way[n] = (c, "s")
        if way:
            want[item] = way
    all_npc = {n for w in want.values() for n in w}
    nids, npcs = st.entity("Npc-", [7], all_npc)
    nde = st.german("Npc", nids)
    # 13 (freundlich zu) steht im gemeinsamen Satz.
    place = {}
    for n, r in npcs.items():
        rank = int(r.get(6) or 0)
        if rank not in (0, RANK_ELITE):
            continue
        sp = {m: thin(p, size[m]) for m, p in Q.spawns_by_map(r.get(7) or {}, zmap, 10 ** 6).items() if m in size}
        if sp:
            place[n] = sp

    rows, used = {}, set()
    for item, way in sorted(want.items()):
        # Ohne Zahl zaehlt der Median der bekannten Chancen - nur fuer die Reihenfolge.
        have = sorted(c for c, _ in way.values() if c is not None)
        mid = have[len(have) // 2] if have else 20.0
        zones = collections.defaultdict(list)
        for n, (c, how) in way.items():
            for m, pts in place.get(n, {}).items():
                for x, y in pts:
                    zones[m].append((x, y, (mid if c is None else c) / 100.0, n))
        ranked = []
        for m, pts in zones.items():
            s, x, y, k = best_spot(pts, size[m])
            ranked.append((s, m, x, y, k, pts))
        ranked.sort(key=lambda e: (-e[0], e[1]))
        out = []
        for s, m, x, y, k, pts in ranked[:MAX_ZONES]:
            by = collections.Counter()
            for p in pts:
                by[p[3]] += p[2]
            count = collections.Counter(p[3] for p in pts)
            mobs = []
            for n, _ in by.most_common(MAX_MOBS):
                c, how = way[n]
                mobs.append("%d*%d*%s*%s" % (n, count[n], "?" if c is None else ("%.1f" % c).rstrip("0").rstrip("."), how))
                used.add(n)
            w, h = size[m]
            pts.sort(key=lambda p: ((p[0] - x) * w) ** 2 + ((p[1] - y) * h) ** 2)
            seen = []
            for p in pts:
                q = pack(p[0], p[1])
                if q not in seen:
                    seen.append(q)
                if len(seen) >= MAX_POINTS:
                    break
            out.append("%d,%.1f,%.1f,%.1f,%d,%s,%s" % (m, s, x, y, k, "/".join(mobs), "".join(seen)))
        cat = category(item, cls, need[item], skin)
        top = max((c for c, _ in way.values() if c is not None), default=100)
        # Barren, Traenke, Schrauben: fallen auch mal, aber niemand farmt sie so.
        if out and ranked[0][0] >= MIN_YIELD and not (cat in ("misc", "ore", "gem", "herb") and top < 5) and item not in origin:
            rows[item] = (cat, out)

    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Wo farmt man was",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_farmspots.py - nicht von Hand aendern.",
        "-- Nur Tatsachen (Nummern, Namen, Lagen, Chancen), Art `community`:",
        "-- \"von Spielern gesammelt\". Herkunft (nur fuer Betreuer): QuestieDB fuer",
        "-- Forever (GPL-3.0) samt Tabelle der Beutechancen aus Classic; Zahlen zum",
        "-- Kuerschnern und Angeln aus Naowh Forever; Groesse der Gebiete aus dem Client.",
        "-- Gelesen von modules/farming.lua, je Eintrag erst, wenn er gebraucht wird.",
        "--",
        "-- kinds[i]  = { Art, Fertigkeit, Gegenstand, Name, selten }   Kraut oder Ader",
        "-- zones[Karte] = { Breite, Hoehe (Meter), \"i:Lagen;i:Lagen\" }  Lage = 4 Zeichen",
        "-- items[Gegenstand] = \"Art|Karte,Ertrag,x,y,Zahl,Gegner,Lagen|...\"  beste Stelle zuerst;",
        "--     Ertrag = zu erwartende Stueck, wenn der Kreis (%d m) einmal leer ist;" % R,
        "--     Gegner = npc*Lagen im Gebiet*Chance in %*d (Beute) oder s (Kuerschnern)",
        "-- from[Gegenstand] = \"i,i\"  faellt beim Abbauen dieser kinds an",
        "-- fish[Gegenstand] = \"Karte,Anteil in %|...\"  Fang im offenen Wasser",
        "-- mobs[npc] = \"Name<TAB>Stufe von<TAB>bis<TAB>e (Elite)<TAB>A/H (freundlich zu)\"",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.FarmSpots = {",
        "    kinds = {",
    ]
    for n in kinds:
        kind, skill, item = known[n]
        de = german[n].most_common(1)[0][0] if n in german else n
        lines.append("        { %s, %d, %d, %s%s }," % (Q.lua_str(kind), skill, item, Q.lua_str(de),
                                                       ", true" if n in RARE_VEINS else ""))
    lines += ["    },", "    zones = {"]
    total = 0
    for m in sorted(per):
        parts = []
        for n in kinds:
            pts = per[m].get(n)
            if pts:
                total += len(pts)
                parts.append("%d:%s" % (index[n], "".join(sorted(pts))))
        w, h = size[m]
        lines.append("        [%d] = { %d, %d, %s }," % (m, round(w), round(h), Q.lua_str(";".join(parts))))
    lines += ["    },", "    items = {"]
    for item in sorted(rows):
        cat, out = rows[item]
        lines.append("        [%d] = %s," % (item, Q.lua_str(cat + "|" + "|".join(out))))
    lines += ["    },", "    from = {"]
    for item in sorted(origin):
        lines.append("        [%d] = %s," % (item, Q.lua_str(Q.csv(origin[item]))))
    lines += ["    },", "    fish = {"]
    fish = catches(fishing)
    nfish = 0
    for item in sorted(fish):
        if item not in need:
            continue
        nfish += 1
        zones = sorted(fish[item], key=lambda e: (-e[1], e[0]))[:12]
        lines.append("        [%d] = %s," % (item, Q.lua_str("|".join("%d,%g" % z for z in zones))))
    lines += ["    },", "    mobs = {"]
    for n in sorted(used):
        r = npcs[n]
        lo, hi = int(r.get(4) or 0), int(r.get(5) or r.get(4) or 0)
        name = Q.text(nde.get(n) or r.get(1)) or "?"
        side = Q.text(r.get(13)) or ""
        side = "" if side == "AH" else side
        lines.append("        [%d] = %s," % (n, Q.lua_str("\t".join(
            [name, str(lo), str(hi), "e" if int(r.get(6) or 0) == RANK_ELITE else "", side])).replace("\t", "\\t")))
    lines += ["    },", "}", ""]
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print("%d Karten mit %d Fundstellen, %d Materialien von Gegnern, %d aus Adern/Kraeutern, %d Fische, %d Gegner -> data/farmspots.lua (%d KB)"
          % (len(per), total, len(rows), len(origin), nfish, len(used), os.path.getsize(OUT) // 1024))
    print(collections.Counter(c for c, _ in rows.values()))


if __name__ == "__main__":
    main()
