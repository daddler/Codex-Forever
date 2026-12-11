#!/usr/bin/env python3
"""Faehigkeiten je Boss fuer die Seite "Bosse" des Bossmods (1.1.8.0).

Aufruf (im Wurzelordner des Repos):

    python3 .github/scripts/import_naowh_abilities.py <NaowhForever_DungeonJournal-Ordner>

Schreibt data/boss_abilities.lua (erzeugt - nicht von Hand aendern) und
druckt einen Bericht.

Quelle (nur fuer Betreuer): "Naowh Forever: Dungeon Journal" (MIT),
Data/Abilities.lua - je NPC die Zaubernummern der Faehigkeiten, laut Addon
aus den Clienttabellen von Forever. Nur Nummern, kein Code, Art `community`.
NPC -> Boss des Codex ueber data/boss_ids_nf.lua (Gegner eines Kampfes aus
mehreren - `part` - zaehlen zum selben Boss). Schlachtzuege fuehren ihre
Faehigkeiten selbst (`abilities` in data/raids.lua) und fehlen hier.

Wozu: wie bei BigWigs und DBM steht nach der Wahl des Bosses die Liste
seiner Faehigkeiten da, bevor man ihn je gesehen hat; Namen und Symbole
liefert der Client ueber die Nummer. Keine Zeiten - die kommen aus
boss_timers_*.lua oder der eigenen Messung.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "boss_abilities.lua")


def npc_map():
    src = open(os.path.join(ROOT, "data", "boss_ids_nf.lua"), encoding="utf-8").read()
    part = src[src.index("NPC = {"):src.index("ENCOUNTER = {")]
    return {int(a): (b, c) for a, b, c in re.findall(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', part)}


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    src = open(os.path.join(sys.argv[1], "Data", "Abilities.lua"), encoding="utf-8").read()
    npcs = npc_map()
    out, unmapped = {}, 0
    for npc, ids in re.findall(r"\[(\d+)\] = \{([^}]*)\}", src):
        key = npcs.get(int(npc))
        if not key:
            unmapped += 1
            continue
        k = "%s/%s" % key
        lst = out.setdefault(k, [])
        for x in re.findall(r"\d+", ids):
            if int(x) not in lst:
                lst.append(int(x))
    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Faehigkeiten je Boss (1.1.8.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_naowh_abilities.py - nicht von Hand",
        "-- aendern. Quelle (fuer Betreuer): Naowh Forever, Dungeon Journal (MIT),",
        "-- Data/Abilities.lua - Zaubernummern je NPC aus den Clienttabellen von",
        "-- Forever; NPC -> Boss ueber data/boss_ids_nf.lua. Art `community`.",
        "-- Nur Nummern: Name und Symbol liefert der Client. Keine Zeiten.",
        "--   [\"Dungeon/Boss\"] = { Zauber, ... }",
        "-- %d Bosse, %d Faehigkeiten." % (len(out), sum(len(v) for v in out.values())),
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.BossAbilities = {",
    ]
    for k in sorted(out):
        lines.append('    ["%s"] = { %s },' % (k, ", ".join(str(x) for x in out[k])))
    lines += ["}", ""]
    open(OUT, "w", encoding="utf-8").write("\n".join(lines))
    print("Bosse: %d, Faehigkeiten: %d, NPC ohne Codex-Boss: %d"
          % (len(out), sum(len(v) for v in out.values()), unmapped))


if __name__ == "__main__":
    main()
