#!/usr/bin/env python3
"""Zauber, die man ueber Quests lernt, aus Naowh Forever "Training".

    python3 -I .github/scripts/import_naowh_training.py <NaowhForever_Training-Ordner>

Liest Data/TrainingData.lua (Naowh: aus dem Client-Build, Preise von What's
Training) und schreibt data/trainer_quests.lua: je Klasse die Eintraege mit
`quest = true`, die der Lehrerbestand (data/trainer.lua) NICHT fuehrt.
Nur Daten (Stufe, Zaubernummer, Rassen), kein Code. Naowh traegt keine
Lizenz - uebernommen sind Fakten, keine Texte.
"""
import os, re, sys

NF_VERSION = "1.8.0"
CLASSES = {1: "WARRIOR", 2: "PALADIN", 3: "HUNTER", 4: "ROGUE", 5: "PRIEST",
           7: "SHAMAN", 8: "MAGE", 9: "WARLOCK", 11: "DRUID"}

def main():
    src = os.path.join(sys.argv[1], "Data", "TrainingData.lua")
    root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    known = set(int(x) for x in re.findall(r"\bid = (\d+)", open(os.path.join(root, "data", "trainer.lua"), encoding="utf-8").read()))
    cls, out = None, {}
    for line in open(src, encoding="utf-8"):
        m = re.match(r"^    \[(\d+)\] = \{", line)
        if m:
            cls = CLASSES.get(int(m.group(1)))
            continue
        m = re.match(r"^\s+\{ (\d+), (\d+), \d+,(.*)\},", line)
        if not (m and cls and "quest = true" in m.group(3)):
            continue
        lvl, sid = int(m.group(1)), int(m.group(2))
        if sid in known:
            continue
        races = re.search(r"races = \{ ([\d, ]+) \}", m.group(3))
        out.setdefault(cls, []).append((lvl, sid, races.group(1).replace(" ", "") if races else None))
    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Zauber, die man ueber Quests lernt",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_naowh_training.py aus Naowh Forever",
        "-- " + NF_VERSION + " (Training, Daten aus dem Client-Build 1.60.1.70888) - nicht",
        "-- von Hand aendern. Herkunft `community`: kein Lehrer lehrt sie, eine",
        "-- Quest belohnt sie. Nur Zauber, die data/trainer.lua nicht fuehrt.",
        "-- { Stufe, Zaubernummer, Rassen (ClassicRace) oder nil }",
        "--------------------------------------------------",
        "",
        "local T = WeintCodex.TrainerData",
        "T.QUEST_SPELLS = {",
    ]
    total = 0
    for c in sorted(out):
        lines.append("    %s = {" % c)
        for lvl, sid, races in sorted(out[c]):
            total += 1
            lines.append("        { %d, %d%s }," % (lvl, sid, ", { %s }" % races.replace(",", ", ") if races else ""))
        lines.append("    },")
    lines.append("}")
    # 1.0.16.9 (Naowh 1.8.0, Data/TrainingQuests.lua aus What's Training, MIT):
    # welche Quest den Zauber lehrt, je Volk. Namen aus data/classquests*.lua.
    tq = os.path.join(sys.argv[1], "Data", "TrainingQuests.lua")
    wanted = {sid for lst in out.values() for _, sid, _ in lst}
    names = {}
    for fn in ("classquests.lua", "classquests_ofa.lua"):
        path = os.path.join(root, "data", fn)
        if os.path.exists(path):
            for qid, name in re.findall(r'id = (\d+), name = "((?:[^"\\]|\\.)*)"', open(path, encoding="utf-8").read()):
                names.setdefault(int(qid), name)
    if os.path.exists(tq):
        text = open(tq, encoding="utf-8").read()
        lines += ["", "-- Welche Quest den Zauber lehrt: { Voelker (ClassicRace), Quests }, Namen der Quests",
                  "T.QUEST_OF = {"]
        nq = 0
        for sid, body in re.findall(r"\[(\d+)\] = \{\n(.*?)\n    \},", text, re.S):
            if int(sid) not in wanted:
                continue
            rows = re.findall(r"races = \{ ([\d, ]+) \}.*?quests = \{ ([\d, ]+) \}", body)
            if not rows:
                continue
            nq += 1
            parts = ["{ { %s }, { %s } }" % (r.replace(" ", "").replace(",", ", "), q.replace(" ", "").replace(",", ", "))
                     for r, q in rows]
            lines.append("    [%s] = { %s }," % (sid, ", ".join(parts)))
        lines.append("}")
        lines.append("T.QUEST_NAMES = {")
        used = sorted({int(x) for x in re.findall(r"quests = \{ ([\d, ]+) \}", text) for x in x.split(",")} & set(names))
        for qid in used:
            lines.append('    [%d] = "%s",' % (qid, names[qid]))
        lines.append("}")
        print(nq, "Zauber mit Quest je Volk")
    open(os.path.join(root, "data", "trainer_quests.lua"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print(total, "Zauber ueber Quests")

main()
