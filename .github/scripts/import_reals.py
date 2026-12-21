#!/usr/bin/env python3
"""Undermine Reals -> data/reals.lua (1.1.27.0).

Aufruf:  python3 -I .github/scripts/import_reals.py <Addon-Ordner>
  <Addon-Ordner> enthaelt NaowhForever_Utilities, NaowhForever_DungeonJournal
  und OneForAll (wie das entpackte Archiv einer Update-Runde).

Nur Fakten, kein Code:
  - welche Bosse einmal am Tag einen Real werfen (Encounter- und NPC-Nummer)
    aus Naowh Forever (NaowhForever_Utilities/UndermineReal/Data/Bosses.lua),
  - was der Haendler dafuer verlangt, aus Naowh Forever
    (NaowhForever_DungeonJournal/Data/Reals.lua) und OneForAll
    (Data/RealRewards.lua, GPL-3.0) - nur Preise, in denen beide
    uebereinstimmen oder die nur einer nennt; widersprechen sie sich, kein
    Preis (unbekannt, nicht geraten).
Codex-Schluessel (Dungeon/Boss) ueber data/boss_ids_nf.lua (NPC-Nummer).
Namen nennt das Spiel (Gegenstand, Waehrung), nie diese Datei.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def main():
    src = sys.argv[1]
    nf_bosses = read(os.path.join(src, "NaowhForever_Utilities", "UndermineReal", "Data", "Bosses.lua"))
    nf_costs = read(os.path.join(src, "NaowhForever_DungeonJournal", "Data", "Reals.lua"))
    ofa_path = os.path.join(src, "OneForAll", "Data", "RealRewards.lua")
    ofa = read(ofa_path) if os.path.exists(ofa_path) else ""
    nf_ver = re.search(r"## Version:\s*(\S+)", read(os.path.join(src, "NaowhForever_Utilities", "NaowhForever_Utilities.toc")))
    ofa_toc = os.path.join(src, "OneForAll", "OneForAll.toc")
    ofa_ver = re.search(r"## Version:\s*(\S+)", read(ofa_toc)) if os.path.exists(ofa_toc) else None

    item = int(re.search(r"UR\.ITEM\s*=\s*(\d+)", nf_bosses).group(1))
    currency = int(re.search(r"currency\s*=\s*(\d+)", nf_costs).group(1))
    bosses = [(int(e), int(n)) for e, n in re.findall(r"\[(\d+)\]\s*=\s*(\d+),", nf_bosses)]

    ids = read(os.path.join(ROOT, "data", "boss_ids_nf.lua"))
    npc_map = {int(n): (d, b) for n, d, b in re.findall(r'\[(\d+)\] = \{ "([a-z_]+)", "([a-z_]+)"', ids)}

    costs_nf = {int(i): int(c) for i, c in re.findall(r"\[(\d+)\]\s*=\s*(\d+),", nf_costs.split("costs", 1)[1])}
    costs_ofa = {}
    for m in re.finditer(r'\{(\d+),"[^"]*","\w+",\d+(?:,(\d+))?\}', ofa):
        if m.group(2):
            costs_ofa[int(m.group(1))] = int(m.group(2))

    rows, missing = [], []
    for enc, npc in bosses:
        key = npc_map.get(npc)
        if not key:
            missing.append((enc, npc))
            continue
        rows.append((key[0], key[1], enc, npc))

    costs, conflict = {}, []
    for it in sorted(set(costs_nf) | set(costs_ofa)):
        a, b = costs_nf.get(it), costs_ofa.get(it)
        if a is not None and b is not None and a != b:
            conflict.append((it, a, b))
            continue
        costs[it] = a if a is not None else b

    out = []
    out.append("--------------------------------------------------")
    out.append("-- WeintCodex :: Undermine Reals (1.1.27.0)")
    out.append("--------------------------------------------------")
    out.append("-- ERZEUGT von .github/scripts/import_reals.py - nicht von Hand aendern.")
    out.append("-- HERKUNFT (nur fuer Betreuer): Bossliste aus Naowh Forever %s" % (nf_ver.group(1) if nf_ver else "?"))
    out.append("-- (UndermineReal/Data/Bosses.lua), Preise aus Naowh Forever und OneForAll %s"
               % (ofa_ver.group(1) if ofa_ver else "?"))
    out.append("-- (Data/RealRewards.lua, GPL-3.0, nur Daten) - nur, wo sie sich nicht")
    out.append("-- widersprechen. Art `community`. Wer wirklich einen wirft, ist umstritten")
    out.append("-- (Anleitungen nennen ab Bossstufe 52 oder 55) - im Spiel Gesehenes geht vor")
    out.append("-- (modules/reals.lua). Namen von Gegenstand und Waehrung nennt das Spiel.")
    out.append("--")
    out.append("--   BOSSES = { { Dungeon, Boss, Encounter, NPC }, ... }")
    out.append("--   COSTS[Gegenstand] = Preis in Reals beim Haendler")
    out.append("--------------------------------------------------")
    out.append("")
    out.append("WeintCodex = WeintCodex or {}")
    out.append("WeintCodex.RealsData = {")
    out.append('    SOURCE = { kind = "community" },')
    out.append("    ITEM = %d," % item)
    out.append("    CURRENCY = %d," % currency)
    out.append("    -- Pix Xizzix <Undermine Trader>, Beutebucht (Quest 83934 in data/questdb.lua).")
    out.append("    VENDOR = 227853,")
    out.append("    BOSSES = {")
    for d, b, e, n in rows:
        out.append('        { "%s", "%s", %d, %d },' % (d, b, e, n))
    out.append("    },")
    out.append("    COSTS = {")
    for it, c in costs.items():
        out.append("        [%d] = %d," % (it, c))
    out.append("    },")
    out.append("}")
    with open(os.path.join(ROOT, "data", "reals.lua"), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("%d Bosse, %d ohne Codex-Boss %s, %d Preise, %d widersprechen sich %s -> data/reals.lua"
          % (len(rows), len(missing), missing, len(costs), len(conflict), conflict))


if __name__ == "__main__":
    main()
