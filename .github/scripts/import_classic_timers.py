#!/usr/bin/env python3
"""Zeiten der Bossfaehigkeiten aus Classic (1.1.1.0).

Aufruf (im Wurzelordner des Repos):

    python3 .github/scripts/import_classic_timers.py <acid_classic.sql> <NaowhForever_DungeonJournal-Ordner>

Schreibt data/boss_timers_classic.lua (erzeugt - nicht von Hand aendern) und
druckt einen Bericht.

Quelle (nur fuer Betreuer): ACID, die Kampfskripte der Gegner fuer
CMaNGOS-Classic (github.com/cmangos/classic-db, ACID/acid_classic.sql,
GPL) - nur Daten, kein Code. Aus `creature_ai_scripts` je Boss:
  * event_type 0 (Zeit im Kampf): erster Einsatz frueh/spaet, Wiederholung
    frueh/spaet (ms -> s);
  * event_type 4 (beim Angriff): Einsatz zum Pull;
  * event_type 2 (Leben): Einsatz unter der Lebensschwelle.
Nur Aktionen "Zauber wirken" (Typ 11). Art `classic`: so liefen die Bosse in
Classic nach dem Emulator - fuer Forever nicht gemessen.

Gegenprobe gegen Forever: Naowh Forever fuehrt je NPC die Faehigkeiten aus
den Clienttabellen (Data/Abilities.lua). Kennt Naowh Faehigkeiten fuer den
Boss und teilt keine einzige mit ACID, ist der Boss umgebaut - er wird
ausgelassen. Zauber, die Naowh fuer diesen Boss nicht kennt, auch.

NPC -> Boss des Codex ueber data/boss_ids_nf.lua.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "boss_timers_classic.lua")
VAL = re.compile(r"'((?:[^'\\]|\\.)*)'")


def npc_map():
    src = open(os.path.join(ROOT, "data", "boss_ids_nf.lua"), encoding="utf-8").read()
    part = src[src.index("NPC = {"):src.index("ENCOUNTER = {")]
    return {int(a): (b, c) for a, b, c in re.findall(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', part)}


def naowh_abilities(nf):
    src = open(os.path.join(nf, "Data", "Abilities.lua"), encoding="utf-8").read()
    out = {}
    for npc, ids in re.findall(r"\[(\d+)\] = \{([^}]*)\}", src):
        out[int(npc)] = {int(x) for x in re.findall(r"\d+", ids)}
    return out


def acid_rows(path):
    for line in open(path, encoding="utf-8", errors="ignore"):
        if not line.startswith("('"):
            continue
        v = VAL.findall(line)
        if len(v) < 25:
            continue
        yield v


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    acid, nf = sys.argv[1], sys.argv[2]
    npcs = npc_map()
    abil = naowh_abilities(nf)
    per = {}       # Schluessel -> {spell: Eintrag}
    dropped = 0
    for v in acid_rows(acid):
        npc, etype, chance = int(v[1]), int(v[2]), int(v[4])
        if npc not in npcs or etype not in (0, 2, 4):
            continue
        p = [int(x) for x in v[6:12]]
        spells = [int(v[13 + 4 * i]) for i in range(3) if v[12 + 4 * i] == "11" and int(v[13 + 4 * i]) > 0]
        key = "%s/%s" % npcs[npc]
        known = abil.get(npc)
        for s in spells:
            if known is not None and s not in known:
                dropped += 1
                continue
            e = per.setdefault(key, {})
            if etype == 0:
                e[s] = (s, p[0] / 1000, p[1] / 1000, p[2] / 1000, p[3] / 1000, chance)
            elif etype == 4:
                e[s] = (s, 0, 0, 0, 0, chance)
            elif etype == 2 and s not in e:
                e[s] = (s, "hp", p[0])
    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Zeiten der Bossfaehigkeiten aus Classic (1.1.1.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_classic_timers.py - nicht von Hand",
        "-- aendern. Quelle (fuer Betreuer): Kampfskripte ACID fuer CMaNGOS-Classic",
        "-- (GPL, nur Daten), gegengeprueft mit den Faehigkeiten je NPC aus den",
        "-- Clienttabellen von Forever (Naowh Forever, Data/Abilities.lua): nur Zauber,",
        "-- die der Boss in Forever noch hat. Art `classic` - fuer Forever ungemessen.",
        "--",
        "--   [\"Dungeon/Boss\"] = {",
        "--       { Zauber, erst_frueh, erst_spaet, wieder_frueh, wieder_spaet, Chance },  -- Sekunden",
        "--       { Zauber, \"hp\", Prozent },                                             -- unter Leben",
        "--   }",
        "-- wieder_frueh = 0: nur einmal. Chance < 100: nicht jedes Mal.",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.BossTimers = {",
    ]

    def num(x):
        return ("%g" % x) if isinstance(x, float) else str(x)

    for key in sorted(per):
        lines.append('    ["%s"] = {' % key)
        for s in sorted(per[key]):
            e = per[key][s]
            if e[1] == "hp":
                lines.append('        { %d, "hp", %d },' % (e[0], e[2]))
            else:
                lines.append("        { %s }," % ", ".join(num(x) for x in e))
        lines.append("    },")
    lines.append("}")
    open(OUT, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    bosses = {"%s/%s" % v for v in npcs.values()}
    timed = [k for k in per if any(e[1] != "hp" for e in per[k].values())]
    print("Bosse im Codex mit Nummer: %d · mit Zeiten aus Classic: %d · nur Lebensschwellen: %d"
          % (len(bosses), len(timed), len(per) - len(timed)))
    print("Zauber verworfen (in Forever nicht mehr am Boss): %d" % dropped)
    return 0


if __name__ == "__main__":
    sys.exit(main())
