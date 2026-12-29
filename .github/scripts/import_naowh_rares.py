#!/usr/bin/env python3
"""Seltene Gegner, die im Bestand fehlen -> data/rares_nf.lua (1.1.46.0).

    python3 -I .github/scripts/import_naowh_rares.py <NaowhForever_DiscoveryData-Ordner> <QuestieDB-Ordner>

Nur Tatsachen (Nummer, Name, Stufe, Elite, Karte, Lagen), Art `community`.
Quelle: Datentabelle von Naowh Forever 3.3.0 (All rights reserved - nur
Zahlen, keine Texte, kein Code); deutsche Namen aus QuestieDB fuer Forever.
data/rares.lua (ForeverGuide) geht vor: hier steht nur, was dort fehlt. Keine
Wiederkehr - die Quelle nennt keine.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import import_questdb as Q  # noqa: E402

OUT = os.path.join(Q.ROOT, "data", "rares_nf.lua")
MAX_POS = 12


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    with open(os.path.join(sys.argv[1], "Rares.lua"), encoding="utf-8") as f:
        t = f.read()
    a = t.index("D.Rares = {")
    part = t[a:t.index("\n}", a)]
    with open(os.path.join(Q.ROOT, "data", "rares.lua"), encoding="utf-8") as f:
        have = {int(x) for x in re.findall(r'^    \[(\d+)\] = "', f.read(), re.M)}
    rows = {}
    for m in re.finditer(r'^    \[(\d+)\] = \{ "((?:[^"\\]|\\.)*)", (-?\d+), (-?\d+), ([01]), -?\d+, -?\d+, (\d+), \{ ([^}]*) \}', part, re.M):
        npc = int(m.group(1))
        if npc in have:
            continue
        v = m.group(7).replace(" ", "").split(",")
        pos = ["%s,%g,%g" % (m.group(6), float(v[i]), float(v[i + 1])) for i in range(0, min(len(v) - 1, MAX_POS * 2), 2)]
        lo, hi = (int(m.group(3)), int(m.group(4)))
        rows[npc] = (m.group(2).replace('\\"', '"'), lo if lo > 0 else "-", hi if hi > 0 else "-", "e" if m.group(5) == "1" else "", pos)
    st = Q.Store(Q.read_meta(os.path.join(sys.argv[2], "QuestieDB_Forever.toc")))
    nids, _ = st.entity("Npc-", [7], set(rows))
    de = st.german("Npc", nids)
    lines = ["--------------------------------------------------",
             "-- WeintCodex :: Seltene Gegner, Nachtrag",
             "--------------------------------------------------",
             "-- ERZEUGT von .github/scripts/import_naowh_rares.py - nicht von Hand aendern.",
             "-- Nur, was in data/rares.lua fehlt; Form wie dort (f = aus Forever-Daten).",
             "-- Art `community`; Herkunft nur fuer Betreuer: Naowh Forever 3.3.0 (nur",
             "-- Zahlen), Namen QuestieDB. Keine Wiederkehr: sie ist nicht bekannt.",
             "--------------------------------------------------",
             "",
             "local R = WeintCodex.RareData.RAW"]
    for n in sorted(rows):
        name, lo, hi, e, pos = rows[n]
        name = (Q.text(de.get(n)) or name).replace("|", "/")
        lines.append("R[%d] = R[%d] or %s" % (n, n, Q.lua_str("|".join([name, str(lo), str(hi), e + "f", "-", "-", ";".join(pos)]))))
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("%d seltene Gegner neu, %d mit deutschem Namen" % (len(rows), sum(1 for n in rows if Q.text(de.get(n)))))


if __name__ == "__main__":
    main()
