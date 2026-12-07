#!/usr/bin/env python3
"""Fahrplan der Boote, Zeppeline und der Tiefenbahn aus OneForAll.

Aufruf:  python3 -I .github/scripts/import_transporttimes.py <OneForAll>

Liest Data/TransportTimes.lua (OneForAll, dort aus Azeroth Tripview, GPL-3.0,
erzeugt aus der Tabelle TaxiPathNode des Clients) - nur Daten, kein Code.
Jede Bahn folgt dem Millisekundenzaehler des Servers (Unixzeit, 32 Bit, laeuft
alle 49,7 Tage ueber); ihr Platz im Umlauf ist die Zeit seit dem letzten
Ueberlauf modulo Umlauf. Zugeordnet wird jede Linie einer Linie aus
data/travel.lua ueber Umlauf (+-2 s) und Abfahrtszeiten der Anleger (+-2 s);
was nicht eindeutig passt, bleibt draussen. Schreibt data/transport_times.lua.
"""
import os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "data", "transport_times.lua")


def ofa_routes(path):
    src = open(path, encoding="utf-8").read()
    ver = ""
    m = re.search(r"Tripview ([0-9.]+)", src)
    if m: ver = m.group(1)
    out = {}
    for m in re.finditer(r"(\w+) = \{ period = ([0-9.]+), q = (\d+), (.*?) \},\n", src):
        docks = [(float(a), float(b)) for a, b in re.findall(r"\{ ([0-9.]+), ([0-9.]+) \}", m.group(4))]
        out[m.group(1)] = (float(m.group(2)), int(m.group(3)), docks)
    return out, ver


def codex_routes():
    src = open(os.path.join(ROOT, "data", "travel.lua"), encoding="utf-8").read()
    out = {}
    for m in re.finditer(r'\[(\d+)\] = \{ "(\w+)", \d+, (\d+), \{ ([0-9, ]+) \}', src):
        nums = [int(x) for x in m.group(4).replace(" ", "").split(",") if x]
        departs = [nums[i + 2] / 1000.0 for i in range(0, len(nums), 3)]
        out[int(m.group(1))] = (m.group(2), int(m.group(3)) / 1000.0, departs)
    return out


def close(a, b, period, tol=2.0):
    d = abs(a - b) % period
    return min(d, period - d) <= tol


def main():
    ofa = sys.argv[1]
    trip, ver = ofa_routes(os.path.join(ofa, "Data", "TransportTimes.lua"))
    codex = codex_routes()
    match, used = {}, set()
    for key, (period, q, docks) in sorted(trip.items()):
        hits = []
        for rid, (kind, cp, departs) in codex.items():
            if kind not in ("boat", "zeppelin", "tram") or abs(cp - period) > 2: continue
            if len(departs) != len(docks): continue
            if all(any(close(d[1], c, period) for c in departs) for d in docks):
                hits.append(rid)
        hits = [h for h in hits if h not in used]
        if len(hits) == 1:
            match[hits[0]] = (key, period, q); used.add(hits[0])
        elif key.startswith("TRAM") and hits:
            # Beide Gleise der Tiefenbahn haben denselben Fahrplan.
            for h in hits:
                match[h] = (key, period, q); used.add(h)
        else:
            print("ohne eindeutige Linie:", key, hits)
    lines = [
        "-- WeintCodex :: Fahrplan der Boote, Zeppeline und der Tiefenbahn",
        "--",
        "-- ERZEUGT von .github/scripts/import_transporttimes.py - nicht von Hand aendern.",
        "-- Herkunft: OneForAll Data/TransportTimes.lua, dort aus Azeroth Tripview %s" % ver,
        "-- (GPL-3.0, nur Daten; erzeugt aus TaxiPathNode des Clients). Art: community.",
        "-- Je Linie aus data/travel.lua: p = Umlauf in s (genauer als der Bestand),",
        "-- q = so viele s kann der Plan danebenliegen. Platz im Umlauf = Zeit seit dem",
        "-- letzten Ueberlauf der Unixzeit (2^32 ms) modulo p. Gelesen von ui/route.lua.",
        "",
        "WeintCodex.TransportTimes = {",
    ]
    for rid in sorted(match):
        key, period, q = match[rid]
        lines.append("    [%d] = { p = %.5f, q = %d }, -- %s" % (rid, period, q, key))
    lines.append("}")
    open(OUT, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("%d Linien -> data/transport_times.lua" % len(match))


if __name__ == "__main__":
    main()
