#!/usr/bin/env python3
"""Woran man einen Boss erkennt, wenn das Spiel Name und GUID verbirgt (1.1.29.0).

Aufruf (im Wurzelordner des Repos):

    python3 -I .github/scripts/import_boss_sigs.py <Ordner von classic-db>

Schreibt data/boss_sigs.lua (erzeugt - nicht von Hand aendern) und druckt
einen Bericht.

Quelle (nur fuer Betreuer): CMaNGOS classic-db (github.com/cmangos/classic-db,
GPL) - nur Daten, kein Code. Aus Full_DB/*.sql.gz je Gegner einer Instanz:
Stufe, Rang, Art, Klasse (creature_template), Geschlecht (creature_model_info)
und wo er steht (creature, creature_spawn_entry, spawn_group_*); dazu, was
Gegner der Instanz im Kampf herbeirufen (ACID/acid_classic.sql, Aktionen 12
und 32; dbscripts, Befehl 10). Art `classic`.

Die Bosse kommen aus dem Bestand des Codex (NPC-Nummer in data/boss_ids_nf.lua,
data/boss_npcs*.lua). Neue Forever-Dungeons kennt Classic nicht - dort bleibt
die Erkennung ueber die eigene Lage und die Encounter-Nummer.
"""

import collections
import glob
import gzip
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "data", "boss_sigs.lua")

DUMP = r'''
WeintCodex = {}
for l in io.lines("WeintCodex.toc") do
  l = l:gsub("\r", "")
  if l:match("^data[\\/]") then local f = loadfile((l:gsub("\\", "/"))) if f then pcall(f) end end
end
local ids = WeintCodex.BossIds
local seen = {}
for npc, e in pairs(ids.NPC) do seen[npc] = true print("N", npc, e[1], e[2], e[3] and 1 or 0) end
for npc, e in pairs(WeintCodex.BossNpcs or {}) do if not seen[npc] then print("N", npc, e[1], e[2], 0) end end
for i, l in pairs(ids.INSTANCE) do for _, d in ipairs(l) do print("I", i, d) end end
for _, d in ipairs(WeintCodex.DungeonData.AllInstances()) do
  for _, b in ipairs(d.bosses or {}) do print("B", d.id, b.id) end
end
'''


def sql(text):
    """Werte eines INSERT ... VALUES (...),(...); -> Listen von Texten."""
    i, n = 0, len(text)
    while i < n:
        if text[i] != "(":
            i += 1
            continue
        i += 1
        row, cur = [], ""
        while True:
            c = text[i]
            if c == "'":
                i += 1
                s = ""
                while True:
                    if text[i] == "\\":
                        s += text[i + 1]
                        i += 2
                    elif text[i] == "'" and text[i + 1:i + 2] == "'":
                        s += "'"
                        i += 2
                    elif text[i] == "'":
                        i += 1
                        break
                    else:
                        s += text[i]
                        i += 1
                cur = s
            elif c == ",":
                row.append(cur.strip())
                cur = ""
                i += 1
            elif c == ")":
                row.append(cur.strip())
                i += 1
                break
            else:
                cur += c
                i += 1
        yield row


def table(db, name):
    m = re.search(r"CREATE TABLE `%s` \((.*?)\n\)" % name, db, re.S)
    if not m:
        raise SystemExit("Tabelle fehlt: " + name)
    cols = re.findall(r"^\s*`(\w+)`", m.group(1), re.M)
    out = []
    for ins in re.finditer(r"INSERT INTO `%s`[^\n]*? VALUES\s*(.*?);\n" % name, db, re.S):
        out += [dict(zip(cols, r)) for r in sql(ins.group(1))]
    return out


def main():
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    src = sys.argv[1]
    dump = subprocess.run(["lua5.1", "-"], input=DUMP, text=True, capture_output=True, check=True, cwd=ROOT).stdout
    boss_of, inst_of, bosses = {}, {}, []
    for line in dump.splitlines():
        p = line.split("\t")
        if p[0] == "N":
            boss_of[int(p[1])] = (p[2], p[3], p[4] == "1")
        elif p[0] == "I":
            inst_of[p[2]] = int(p[1])
        elif p[0] == "B":
            bosses.append((p[1], p[2]))

    path = sorted(glob.glob(os.path.join(src, "Full_DB", "*.sql.gz")))[-1]
    db = gzip.open(path, "rt", encoding="utf-8", errors="replace").read()
    tmpl = {int(r["Entry"]): r for r in table(db, "creature_template")}
    gender = {int(r["modelid"]): int(r["gender"]) for r in table(db, "creature_model_info")}
    entries = collections.defaultdict(set)
    for r in table(db, "creature_spawn_entry"):
        entries[r["guid"]].add(int(r["entry"]))
    group = collections.defaultdict(set)
    for r in table(db, "spawn_group_entry"):
        group[r["Id"]].add(int(r["Entry"]))
    for r in table(db, "spawn_group_spawn"):
        entries[r["Guid"]] |= group.get(r["Id"], set())
    onmap = collections.defaultdict(set)
    for r in table(db, "creature"):
        onmap[int(r["map"])] |= ({int(r["id"])} if r["id"] != "0" else set()) | entries.get(r["guid"], set())

    # Herbeigerufene: wer in der Instanz steht (oder dort gerufen wird), ruft dorthin.
    calls = collections.defaultdict(set)
    acid = open(os.path.join(src, "ACID", "acid_classic.sql"), encoding="utf-8", errors="replace").read()
    acid = re.sub(r"^--.*$", "", acid, flags=re.M)
    for r in re.findall(r"^\('\d+',.*$", acid, re.M):
        v = next(sql(r))
        for k in (12, 16, 20):
            if len(v) > k + 1 and v[k] in ("12", "32"):
                calls[int(v[1])].add(int(v[k + 1]))
    for t in ("dbscripts_on_creature_death", "dbscripts_on_creature_movement"):
        for r in table(db, t):
            if r["command"] == "10":
                e = int(r["id"])
                calls[e if t.endswith("death") else e // 100].add(int(r["datalong"]))
    for m in inst_of.values():
        todo = list(onmap[m])
        while todo:
            for x in calls.get(todo.pop(), ()):
                if x in tmpl and x not in onmap[m]:
                    onmap[m].add(x)
                    todo.append(x)

    def sig(e):
        r = tmpl[e]
        g = {gender.get(int(r["ModelId%d" % k]), 2) for k in (1, 2, 3, 4) if int(r["ModelId%d" % k])}
        sex = 2 if g == {0} else 3 if g == {1} else 0
        return (int(r["MinLevel"]), int(r["MaxLevel"]), int(r["Rank"]), int(r["CreatureType"]), sex, int(r["UnitClass"]))

    want = collections.defaultdict(set)
    for e, (d, b, part) in boss_of.items():
        if e in tmpl and d in inst_of:
            want[(d, b)].add(sig(e))
    trash, count = {}, 0
    for m in sorted(set(inst_of.values())):
        rows = {sig(e) for e in onmap.get(m, ()) if e in tmpl and e not in boss_of
                and int(tmpl[e]["CreatureType"]) != 8 and not int(tmpl[e]["NpcFlags"]) & 0x6}
        if rows:
            trash[m] = sorted(rows)
            count += len(rows)

    def text(rows):
        return ";".join(",".join(str(v) for v in r) for r in sorted(rows))

    out = ["-" * 50, "-- WeintCodex :: Merkmale der Bosse und Gegner alter Instanzen (1.1.29.0)", "-" * 50,
           "-- ERZEUGT von .github/scripts/import_boss_sigs.py - nicht von Hand aendern.",
           "-- HERKUNFT (nur fuer Betreuer): CMaNGOS classic-db, " + os.path.basename(path) + " (GPL),",
           "-- nur Daten. Art `classic`. Gelesen von ui/bosstarget.lua: im Dungeon verbirgt das",
           "-- Spiel Name und GUID; Stufe, Rang, Art, Geschlecht und Klasse genuegen, wenn sie in",
           "-- dieser Instanz auf genau einen Boss und keinen anderen Gegner passen.",
           "--   BOSS[\"Dungeon/Boss\"], TRASH[Instanz] = \"von,bis,Rang,Art,Geschlecht,Klasse;...\"",
           "--   Rang 0 normal, 1 Elite, 2 seltener Elite, 3 Weltboss, 4 selten; Art = Nummer des",
           "--   Spiels; Geschlecht 2 maennlich, 3 weiblich, 0 keins oder verschieden; Klasse 1",
           "--   Krieger, 2 Paladin, 4 Schurke, 8 Magier.", "-" * 50, "",
           "WeintCodex = WeintCodex or {}", "WeintCodex.BossSigs = {", "    BOSS = {"]
    for (d, b) in sorted(want):
        out.append('        ["%s/%s"] = "%s",' % (d, b, text(want[(d, b)])))
    out += ["    },", "    TRASH = {"]
    for m in sorted(trash):
        out.append('        [%d] = "%s",' % (m, text(trash[m])))
    out += ["    },", "}", ""]
    open(OUT, "w", encoding="utf-8").write("\n".join(out))
    old = {d for d, i in inst_of.items() if i in trash}
    print("Bosse mit Merkmalen: %d, Gegner (verschiedene Merkmale): %d in %d Instanzen" % (len(want), count, len(trash)))
    print("Alte Instanzen, Boss ohne Merkmale:", ", ".join("%s/%s" % x for x in bosses if x[0] in old and x not in want))


main()
