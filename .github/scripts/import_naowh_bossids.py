#!/usr/bin/env python3
"""Bosse erkennen: NPC- und Encounter-Nummern, Instanzen, Clientnamen (1.1.1.0).

Aufruf (im Wurzelordner des Repos):

    python3 .github/scripts/import_naowh_bossids.py <NaowhForever_DungeonJournal-Ordner>

Schreibt data/boss_ids_nf.lua (erzeugt - nicht von Hand aendern) und druckt
einen Bericht. Quelle (nur fuer Betreuer): "Naowh Forever: Dungeon Journal",
Data/Dungeons/*.lua (npc, encounters, with, instance - laut Addon aus den
Clienttabellen von Forever, Build 1.60.1.x) und Data/Names/deDE.lua (Namen,
wie sie der deutsche Client fuehrt). Nur Nummern und Namen, kein Code.
Art `community`.

Zuordnung Boss des Addons -> Boss des Codex wie in import_naowh.py
(DUNGEON_MAP, BOSS_ALIAS, Namensvergleich ohne Satzzeichen); was dort nicht
passt, ueber die NPC-Nummer in data/boss_npcs.lua (gleiche Beute). Gegner
mit `with` (zweiter Gegner desselben Kampfes) gehoeren zum Boss, dessen
Kampf sie teilen.
"""

import os
import re
import runpy
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "data", "boss_ids_nf.lua")
NF = runpy.run_path(os.path.join(HERE, "import_naowh.py"))
DUNGEON_MAP, BOSS_ALIAS, norm, as_list, run_dump = (NF["DUNGEON_MAP"], NF["BOSS_ALIAS"], NF["norm"],
                                                     NF["as_list"], NF["run_dump"])
NF_VERSION = NF["NF_VERSION"]

# Gegner, die das Addon nur als Truhe oder gar nicht fuehrt, deren Kampf
# Codex aber als einen Boss kennt. Nummern aus Classic (Kreaturtabelle,
# wowhead.com/classic/npc=...), Art `classic`. Die Sieben: Anger'rel,
# Seeth'rel, Dope'rel, Gloom'rel, Vile'rel, Hate'rel, Doom'rel.
EXTRA_PARTS = {
    9035: ("blackrock_depths", "the_seven"), 9038: ("blackrock_depths", "the_seven"),
    9040: ("blackrock_depths", "the_seven"), 9037: ("blackrock_depths", "the_seven"),
    9036: ("blackrock_depths", "the_seven"), 9034: ("blackrock_depths", "the_seven"),
    9039: ("blackrock_depths", "the_seven"),
    # Bosse des Codex, die das Addon nicht mit Nummer fuehrt (Classic):
    9476: ("blackrock_depths", "watchman_doomgrip"),
    14861: ("scholomance", "blood_steward"),
    16101: ("stratholme", "jarien_and_sothos"), 16102: ("stratholme", "jarien_and_sothos"),
    # Das Addon nennt 11058 in Stratholme "Ezra Grimm"; in Classic ist es Fras Siabi.
    11058: ("stratholme", "fras_siabi"),
    # Wie TIP_ALIAS in import_naowh.py: Verek gehoert zu Waerter Stilgiss, Gyth zu Rend.
    9042: ("blackrock_depths", "warder_stilgiss"), 10339: ("upper_blackrock_spire", "warchief_rend_blackhand"),
}
# Diese sind eigene Bosse, keine Teile eines Kampfes.
EXTRA_MAIN = {9476, 14861, 11058}

report = []


def say(line=""):
    report.append(line)


def lua_str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def load_names(data_dir):
    """Data/Names/deDE.lua: npcs = { [Nummer] = "Name", ... }."""
    path = os.path.join(data_dir, "Names", "deDE.lua")
    if not os.path.exists(path):
        say("  Keine deutschen Namen (Names/deDE.lua fehlt)")
        return {}
    text = open(path, encoding="utf-8").read()
    m = re.search(r"npcs = \{(.*?)\n    \}", text, re.S)
    out = {}
    for n, s in re.findall(r'\[(\d+)\] = "((?:[^"\\]|\\.)*)"', m.group(1) if m else ""):
        # Lua-Escapes \ddd (UTF-8 Bytes) zurueck in Text.
        raw = re.sub(r"\\(\d{1,3})", lambda x: chr(int(x.group(1))), s).replace('\\"', '"').replace("\\\\", "\\")
        out[int(n)] = raw.encode("latin-1").decode("utf-8")
    return out


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    data_dir = os.path.join(sys.argv[1], "Data")
    nf = run_dump(".github/scripts/nf_dump.lua", data_dir)
    cx = run_dump(".github/scripts/journal_dump.lua")
    de = load_names(data_dir)
    codex = {d["id"]: d for d in cx["dungeons"]}
    bn = open(os.path.join(ROOT, "data", "boss_npcs.lua"), encoding="utf-8").read()
    known = {int(n): (d, b) for n, d, b in re.findall(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', bn)}

    npcs, encs, inst = {}, {}, {}
    names = {}
    missing = []
    for d in nf["dungeons"]:
        did = DUNGEON_MAP.get(d["key"])
        if not did or did not in codex:
            continue
        if d.get("instance"):
            inst.setdefault(int(d["instance"]), [])
            if did not in inst[int(d["instance"])]:
                inst[int(d["instance"])].append(did)
        cd = codex[did]
        bosses = {norm(b["name"]): b["id"] for b in cd["bosses"]}
        bosses.update({norm(b["alt"]): b["id"] for b in cd["bosses"] if b.get("alt")})
        rows = []
        for wing in as_list(d.get("wings")):
            for b in as_list(wing.get("bosses")):
                if b.get("trash"):
                    continue
                alias = BOSS_ALIAS.get((did, b["name"]))
                bid = alias[0] if alias else bosses.get(norm(b["name"]))
                if not bid and b.get("npc") in known and known[b["npc"]][0] == did:
                    bid = known[b["npc"]][1]
                rows.append((b, bid))
        by_name = {b["name"]: bid for b, bid in rows if bid}
        for b, bid in rows:
            part = alias_part(did, b["name"])
            if not bid and b.get("with"):
                bid, part = by_name.get(b["with"]), True
            if not bid:
                if b.get("npc") and not b.get("rare") and not b.get("chest"):
                    missing.append(f"{did}: {b['name']} ({b.get('npc')})")
                continue
            npc = b.get("npc")
            if npc:
                npcs[int(npc)] = (did, bid, part)
                if int(npc) in de:
                    names[int(npc)] = de[int(npc)]
            for e in as_list(b.get("encounters")):
                encs.setdefault(int(e), (did, bid))
    for npc, (did, bid) in EXTRA_PARTS.items():
        cur = npcs.get(npc)
        if not cur or cur[:2] != (did, bid):
            npcs[npc] = (did, bid, npc not in EXTRA_MAIN)

    say(f"Naowh Forever Dungeon Journal {NF_VERSION}, Daten vom {nf['date']} (Build {nf['build']})")
    say(f"  NPC-Nummern: {len(npcs)} ({sum(1 for v in npcs.values() if v[2])} als Teil eines Kampfes)")
    say(f"  Encounter-Nummern: {len(encs)}")
    say(f"  Instanzen: {len(inst)}")
    say(f"  Deutsche Clientnamen: {len(names)}")
    have = {(d, b) for d, b, _ in npcs.values()}
    for did, cd in sorted(codex.items()):
        for b in cd["bosses"]:
            if (did, b["id"]) not in have:
                say(f"  ohne NPC-Nummer: {did}/{b['id']} ({b['name']})")
    for m in missing:
        say(f"  ohne Codex-Boss: {m}")

    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Bosse erkennen - NPC- und Encounter-Nummern (1.1.1.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_naowh_bossids.py - nicht von Hand",
        "-- aendern; neu erzeugen. Herkunft (nur fuer Betreuer): Naowh Forever",
        f"-- Dungeon Journal {NF_VERSION} (Daten vom {nf['date']}, Build {nf['build']}),",
        "-- Bosse mit NPC- und Encounter-Nummern aus den Clienttabellen, deutsche",
        "-- Namen aus Data/Names/deDE.lua; die Sieben der Blackrocktiefen aus Classic.",
        "-- Art `community`. Gelesen von modules/bossid.lua.",
        "--",
        "--   NPC[npc]        = { Dungeon, Boss[, true = Teil eines Kampfes] }",
        "--   ENCOUNTER[id]   = { Dungeon, Boss }   (ENCOUNTER_START des Spiels)",
        "--   INSTANCE[id]    = { Dungeon, ... }    (8. Wert von GetInstanceInfo)",
        "--   NAME_DE[npc]    = Name im deutschen Client",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.BossIds = {",
        "    NPC = {",
    ]
    for npc in sorted(npcs):
        d, b, part = npcs[npc]
        lines.append(f'        [{npc}] = {{ "{d}", "{b}"' + (", true" if part else "") + " },")
    lines += ["    },", "    ENCOUNTER = {"]
    for e in sorted(encs):
        d, b = encs[e]
        lines.append(f'        [{e}] = {{ "{d}", "{b}" }},')
    lines += ["    },", "    INSTANCE = {"]
    for i in sorted(inst):
        lines.append(f"        [{i}] = {{ " + ", ".join(lua_str(x) for x in inst[i]) + " },")
    lines += ["    },", "    NAME_DE = {"]
    for npc in sorted(names):
        lines.append(f"        [{npc}] = {lua_str(names[npc])},")
    lines += ["    },", "}", ""]
    open(OUT, "w", encoding="utf-8").write("\n".join(lines))
    print("\n".join(report))


def alias_part(did, name):
    a = BOSS_ALIAS.get((did, name))
    return bool(a and a[1])


if __name__ == "__main__":
    main()
