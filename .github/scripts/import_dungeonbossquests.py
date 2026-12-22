#!/usr/bin/env python3
"""Welche Quest braucht welchen Boss? -> data/dungeonbossquests.lua (1.1.28.0).

Wunsch: "wenn man eine Quest fuer den Dungeon hat, dann auf der Karte
erkennen, wo man die Quest machen muss - wie im DungeonJournal".

Zwei Quellen, nur Tatsachen, nie Code:
  * data/questdb.lua (erzeugt, `community`): Ziel-NPCs einer Quest (Feld 10)
    und die Gegenstaende, die sie verlangt (Feld 12), mit den NPCs, die sie
    fallen lassen (Abschnitt i).
  * Naowh Forever, NaowhForever_DungeonJournal/Data/BossQuests.lua: NPC ->
    Quests, die diesen Boss brauchen (fuer Forever-Quests, die questdb nicht
    oder ohne Ziel kennt). Nur die Zuordnung.
Boss = ein NPC aus data/boss_ids_nf.lua (NPC -> Dungeon, Boss).

Aufruf:
    python3 -I .github/scripts/import_dungeonbossquests.py <Naowh-Journal-Ordner> .

Ausgabe je Boss: { Quest, Art, Gegenstand, Fraktion, Klassen, ab Stufe }
  Art: "k" = Ziel (toeten/ansprechen), "i" = laesst den Gegenstand fallen,
       "n" = nur laut Naowh gebraucht (wie, sagt die Quelle nicht).
  Fraktion: "a", "h" oder "" (beide/unbekannt) aus der Rassenmaske.
  Klassen: Klassenmaske des Spiels (0 = alle).
"""
import collections
import os
import re
import sys

ALLIANCE = 1 | 4 | 8 | 64       # Mensch, Zwerg, Nachtelf, Gnom
HORDE = 2 | 16 | 32 | 128       # Orc, Untoter, Tauren, Troll

ENTRY = re.compile(r'^\s*\[(\d+)\] = "(.*)",\s*$')


def sections(path):
    """Abschnitte q, i aus questdb.lua als {Nummer: Text}."""
    out = collections.defaultdict(dict)
    cur = None
    for line in open(path, encoding="utf-8"):
        m = re.match(r"^    (\w+) = \{\s*$", line)
        if m:
            cur = m.group(1)
            continue
        if cur in ("q", "i"):
            e = ENTRY.match(line)
            if e:
                out[cur][int(e.group(1))] = e.group(2).replace('\\"', '"')
    return out


def ids(text):
    return [int(x) for x in text.split(",") if x.strip().isdigit()]


def faction(mask):
    if not mask:
        return ""
    if mask & HORDE == 0:
        return "a"
    if mask & ALLIANCE == 0:
        return "h"
    return ""


def boss_npcs(path):
    out = {}
    inside = False
    for line in open(path, encoding="utf-8"):
        if line.startswith("    NPC = {"):
            inside = True
            continue
        if inside and line.startswith("    },"):
            break
        if inside:
            m = re.match(r'^\s*\[(\d+)\] = \{ "([a-z0-9_]+)", "([a-z0-9_]+)"', line)
            if m:
                out[int(m.group(1))] = (m.group(2), m.group(3))
    return out


def naowh(path):
    out = collections.defaultdict(list)
    for line in open(path, encoding="utf-8"):
        m = re.match(r"^\s*\[(\d+)\] = \{([\d,\s]*)\},", line)
        if m:
            out[int(m.group(1))] = ids(m.group(2))
    return out


def main():
    journal, root = sys.argv[1], sys.argv[2]
    db = sections(os.path.join(root, "data", "questdb.lua"))
    bosses = boss_npcs(os.path.join(root, "data", "boss_ids_nf.lua"))
    nf = naowh(os.path.join(journal, "Data", "BossQuests.lua"))

    droppers = {}
    for item, text in db["i"].items():
        npcs = text.split("\\t")[0]
        droppers[item] = set(ids(npcs))

    links = collections.defaultdict(dict)   # (dungeon, boss) -> {quest: entry}
    meta = {}
    for qid, text in db["q"].items():
        f = text.split("\\t")
        if len(f) < 13:
            continue
        races = int(f[3]) if f[3].isdigit() else 0
        classes = int(f[4]) if f[4].isdigit() else 0
        req = int(f[2]) if f[2].isdigit() else 0
        meta[qid] = (faction(races), classes, req)
        for npc in ids(f[9]):
            if npc in bosses:
                links[bosses[npc]].setdefault(qid, ("k", 0))
        for item in ids(f[11]):
            for npc in droppers.get(item, ()):
                if npc in bosses:
                    links[bosses[npc]].setdefault(qid, ("i", item))

    only_nf = 0
    for npc, qs in nf.items():
        if npc not in bosses:
            continue
        for qid in qs:
            if qid not in links[bosses[npc]]:
                links[bosses[npc]][qid] = ("n", 0)
                only_nf += 1

    by_dungeon = collections.defaultdict(dict)
    for (did, bid), qs in links.items():
        if qs:
            by_dungeon[did][bid] = qs

    w = []
    w.append("--------------------------------------------------")
    w.append("-- WeintCodex :: Welche Quest braucht welchen Boss (1.1.28.0)")
    w.append("--------------------------------------------------")
    w.append("-- ERZEUGT von .github/scripts/import_dungeonbossquests.py - nicht von")
    w.append("-- Hand aendern; neu erzeugen.")
    w.append("--")
    w.append("-- HERKUNFT `community` (nur fuer Betreuer): Ziele und Gegenstaende aus")
    w.append("-- data/questdb.lua, dazu Naowh Forever (Data/BossQuests.lua, nur die")
    w.append("-- Zuordnung). Boss = NPC aus data/boss_ids_nf.lua. Ob die Quest gerade")
    w.append("-- ansteht, sagt nur der Client (ui/dungeonmap.lua).")
    w.append("--")
    w.append("-- [Dungeon] = { [Boss] = { { Quest, Art, Gegenstand, Fraktion, Klassen,")
    w.append("--                            ab Stufe }, ... } }")
    w.append("--   Art: \"k\" Ziel, \"i\" laesst den Gegenstand fallen, \"n\" gebraucht (wie: unbekannt)")
    w.append("--   Fraktion: \"a\", \"h\", \"\" = beide; Klassen: Maske des Spiels, 0 = alle")
    w.append("--------------------------------------------------")
    w.append("WeintCodex = WeintCodex or {}")
    w.append("WeintCodex.DungeonBossQuests = {")
    total = 0
    for did in sorted(by_dungeon):
        w.append(f"    {did} = {{")
        for bid in sorted(by_dungeon[did]):
            rows = []
            for qid in sorted(by_dungeon[did][bid]):
                how, item = by_dungeon[did][bid][qid]
                fac, cls, req = meta.get(qid, ("", 0, 0))
                rows.append(f'{{ {qid}, "{how}", {item}, "{fac}", {cls}, {req} }}')
                total += 1
            w.append(f"        {bid} = {{ {', '.join(rows)} }},")
        w.append("    },")
    w.append("}")
    out = os.path.join(root, "data", "dungeonbossquests.lua")
    with open(out, "w", encoding="utf-8") as fh:
        fh.write("\n".join(w) + "\n")
    print(f"{len(by_dungeon)} Dungeons, {sum(len(v) for v in by_dungeon.values())} Bosse, "
          f"{total} Verknuepfungen, davon {only_nf} nur aus Naowh")


if __name__ == "__main__":
    main()
