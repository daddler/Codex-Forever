#!/usr/bin/env python3
"""Gemessene Bosspositionen fuer die Dungeonkarten -> data/bosspositions.lua (1.1.49.0).

Wunsch: "die Markierungen in einigen Dungeons fuer die Bosse sind echt
schlecht ... das soll fuer alle Dungeons gelten". data/dungeonpins.lua stammt
aus dem Kompendium des Spiels (andere Fassungen als Forever) und kennt fuer
rund 50 Bosse keinen Ort; bei rund 25 steht der Boss in Forever woanders.

Zwei Quellen, unabhaengig voneinander:

M  bosspositions.json (daneben): wo der Boss am Kampfbeginn stand, aus
   oeffentlichen Berichten von Warcraft Logs Forever (Ereignisse mit
   includeResources; Welt x = y/100, Welt y = -x/100). Je Boss
   [Kaempfe, Streuung in Yards, Welt x, Welt y] - der beobachtete Punkt mit
   dem kleinsten Abstand zu allen anderen, nie ein Mittelwert (bei Bossen auf
   Streife laege der in der Wand). Doppelt hochgeladene Kaempfe zaehlen einmal.
U  MapUtils (GPL-3.0, NUR DATEN): Lage auf der Karte, und fuer die
   Zeichnungen die Umrechnung Welt -> Karte (instance_pos_data.lua).

CHOICE ist von Hand entschieden, nachdem beide Quellen ueber den Karten
angesehen wurden: ein Punkt wird nur ersetzt, wo M und U uebereinstimmen (oder M mit
mindestens vier Kaempfen eng beieinander liegt). Eine Messung kennt nur x und
y; die EBENE steht deshalb hier. Nicht uebernommen: Alcaz und Dalaran aus M
(Zeichnungen nicht massstabsgetreu). Ohne belegten Ort bleiben und werden im
Spiel als "Ort nicht bekannt" gefuehrt: UNKNOWN.

    python3 -I .github/scripts/import_bosspositions.py <MapUtils/shared> <Repo>
"""
import json
import os
import re
import sys

MU, REPO = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))

# Instanz: { Dungeon/Boss: (Ebene, Quelle) }; Quelle "M", "U" oder (x, y) von U abgelesen.
CHOICE = {
    33: {"shadowfang_keep/razorclaw": (2, "M"), "shadowfang_keep/baron_silverlaine": (2, "M"),
         "shadowfang_keep/commander_springvale": (1, "M"), "shadowfang_keep/deathsworn_captain": (7, "M"),
         "shadowfang_keep/odo": (7, "U"), "shadowfang_keep/arugals_voidwalker": (4, "M"),
         "shadowfang_keep/archmage_arugal": (6, "M")},
    36: {"the_deadmines/mr_smite": (2, "M")},
    43: {"wailing_caverns/deviate_faerie_dragon": (1, "U"), "wailing_caverns/lord_pythas": (1, "M"),
         "wailing_caverns/skum": (1, "M")},
    47: {"razorfen_kraul/agathelos": (1, "M"), "razorfen_kraul/charlga_razorflank": (1, "M"),
         "razorfen_kraul/roogug": (1, "M")},
    70: {"uldaman/obsidian_sentinel": (1, "M")},
    90: {"gnomeregan/dark_iron_ambassador": (4, "M")},
    209: {"zulfarrak/antusul": (1, "M"), "zulfarrak/hydromancer_velratha": (1, "M")},
    229: {"lower_blackrock_spire/mor_grayhoof": (1, "M"), "lower_blackrock_spire/mother_smolderweb": (2, "M"),
          "upper_blackrock_spire/jed_runewatcher": (7, "M"), "upper_blackrock_spire/lord_valthalak": (7, "M"),
          "upper_blackrock_spire/solakar_flamewreath": (6, "M")},
    230: {"blackrock_depths/hurley_blackbreath": (2, "M"), "blackrock_depths/phalanx": (2, "M"),
          "blackrock_depths/plugger_spazzring": (2, "M"), "blackrock_depths/watchman_doomgrip": (2, "M"),
          # Der Kampf im Ring: derselbe Ort wie Theldren (data/dungeonpins.lua).
          "blackrock_depths/ring_of_law": (1, "blackrock_depths/theldren")},
    289: {"scholomance/kirtonos": (2, "M"), "scholomance/marduk_blackpool": (2, "M"), "scholomance/vectus": (2, "M"),
          "scholomance/jandice_barov": (3, "M"), "scholomance/rattlegore": (3, "U"), "scholomance/darkreaver": (3, "M@rattlegore"),
          "scholomance/lorekeeper_polkelt": (3, "M"), "scholomance/theolen_krastinov": (3, "M"),
          "scholomance/instructor_malicia": (3, "M"), "scholomance/lady_illucia_barov": (4, "M"),
          "scholomance/lord_alexei_barov": (4, "M"), "scholomance/the_ravenian": (4, "M"),
          "scholomance/ras_frostwhisper": (4, "M"), "scholomance/darkmaster_gandling": (4, "M")},
    329: {"stratholme/fras_siabi": (1, "M"), "stratholme/crimson_hammersmith": (1, "M"),
          "stratholme/black_guard_swordsmith": (2, "M"), "stratholme/timmy_the_cruel": (1, "M"), "stratholme/skul": (1, "M")},
    349: {"maraudon/tinkerer_gizlock": (2, "M")},
    389: {"ragefire_chasm/oggleflint": (1, "M")},
    429: {"dire_maul/isalien": (6, "M"), "dire_maul/lethtendris": (5, "M"), "dire_maul/lord_helnurath": (4, "M")},
    2959: {"city_of_dalaran/arcanic_enigma": (1, "U"), "city_of_dalaran/mana_devourer": (1, "U")},
    2970: {"drowned_city/umbra": (1, "M")},
    2974: {"blackmaw_hold/impaan_the_imprisoner": (1, "U"), "blackmaw_hold/bonesnout_the_unbroken": (1, "M"),
           "blackmaw_hold/moontouched_wanderer": (1, "M"), "blackmaw_hold/withermaw": (2, "M"),
           "blackmaw_hold/unbound_spirit": (3, "U"), "blackmaw_hold/elder_shaman_bloodmane": (4, "U"),
           "blackmaw_hold/blackmaw_behemoth": (5, "M"), "blackmaw_hold/varrox_bleakhoof": (6, "M")},
    3001: {"shapers_terrace/titanosaur": (1, "M"), "shapers_terrace/venomridge": (1, "M"),
           "shapers_terrace/thunderhoof": (1, "M"), "shapers_terrace/direhorn_matriarch": (1, "M"),
           "shapers_terrace/vitrix": (1, "M"), "shapers_terrace/izharel_and_torrel": (1, "U")},
    3039: {"kroldok_stronghold/overlord_mugg": (1, "M")},
}
# Der Boss steht in einem Teil, den die Karte des Spiels nicht zeichnet
# (die Karte stammt aus einer spaeteren Fassung des Dungeons).
OFFMAP = {"wailing_caverns/lord_pythas", "wailing_caverns/skum"}
UNKNOWN = ["city_of_dalaran/mana_wraith", "drowned_city/gill", "drowned_city/pyromancer_braxton",
           "scholomance/blood_steward", "stratholme/jarien_and_sothos"]

# Kartennummer von MapUtils -> (Instanz, Ebene in data/dungeonmaps*.lua).
MAPS = {213: (389, 1), 291: (36, 1), 292: (36, 2), 279: (43, 1), 301: (47, 1), 280: (349, 1), 281: (349, 2),
        230: (70, 1), 231: (70, 2), 219: (209, 1), 317: (329, 1), 318: (329, 2), 242: (230, 1), 243: (230, 2),
        250007: (229, 7), 2959: (2959, 1), 900005: (3001, 1), 900001: (2970, 1), 900002: (3039, 1), 900004: (2974, 1)}
MAPS.update({310 + k: (33, k + 1) for k in range(7)})
MAPS.update({226 + k: (90, k + 1) for k in range(4)})
MAPS.update({306 + k: (289, k + 1) for k in range(4)})
MAPS.update({250 + k: (229, k + 1) for k in range(6)})
MAPS.update({235 + k: (429, k + 1) for k in range(6)})
MAPS.update({900004000 + k: (2974, k) for k in range(2, 7)})
# Zeichnungen: Schluessel der Umrechnung Welt -> Karte.
DRAWN = {"900001": (2970, 1), "900002": (3039, 1), "900005": (3001, 1), "900004": (2974, 1)}
DRAWN.update({"900004_%d" % k: (2974, k) for k in range(2, 7)})


def read(*p):
    return open(os.path.join(*p), encoding="utf-8").read()


npc = {}
for m in re.finditer(r'\[(\d+)\] = \{ "(\w+)", "(\w+)"', read(REPO, "data/boss_ids_nf.lua")):
    npc[m[1]] = m[2] + "/" + m[3]

seen, cur = {}, None
for line in read(MU, "InstancePins/instance_map_pins.lua").splitlines():
    m = re.match(r"    \[(\d+)\] = \{", line)
    if m:
        cur = MAPS.get(int(m[1]))
        continue
    m = re.match(r'\s*\{"(?:boss|npc)", ([\d.]+), ([\d.]+), (\d+)', line)
    if m and cur and m[3] in npc:
        seen.setdefault((npc[m[3]], cur[1]), (float(m[1]), float(m[2])))

box = {}
for m in re.finditer(r"\n        \[(\d+)\] = \{(.*)\},", read(REPO, "data/dungeonpos.lua").split("FLOORS = {")[1]):
    for f in re.finditer(r"\[(\d+)\] = \{ ([^}]*) \}", m[2]):
        box[(int(m[1]), int(f[1]))] = [float(x) for x in f[2].split(",")]
aff = {}
for m in re.finditer(r'\["([\d_]+)"\] = \{\d+, ([-\d., ]+?)(?:, \{([^{}]*)\})?\},', read(MU, "InstanceMap/instance_pos_data.lua")):
    if m[1] in DRAWN and m[3]:
        aff[DRAWN[m[1]]] = [float(x) for x in m[3].split(",")]
    elif m[1] in DRAWN:   # im Rahmen ohne Drehung
        box[DRAWN[m[1]]] = [float(x) for x in m[2].split(",")][:4]

pins, inst = {}, None
for line in read(REPO, "data/dungeonpins.lua").splitlines():
    m = re.match(r'        \{ "(\w+)", "(\w+)", (\d+), ([\d.]+), ([\d.]+)', line)
    if m:
        pins[m[1] + "/" + m[2]] = (float(m[4]), float(m[5]))
meas = json.loads(read(HERE, "bosspositions.json"))


def to_map(k, wx, wy):
    if k in aff:
        a = aff[k]
        return a[0] * wx + a[1] * wy + a[2], a[3] * wx + a[4] * wy + a[5]
    b = box[k]
    return (b[3] - wy) / (b[3] - b[2]), (b[1] - wx) / (b[1] - b[0])


def to_world(k, u, v):
    if k in aff:
        a = aff[k]
        d, x, y = a[0] * a[4] - a[1] * a[3], u - a[2], v - a[5]
        return (a[4] * x - a[1] * y) / d, (a[0] * y - a[3] * x) / d
    b = box.get(k)
    return b and (b[1] - v * (b[1] - b[0]), b[3] - u * (b[3] - b[2]))


rows, fights = {}, 0
for i, c in CHOICE.items():
    for b, (fl, how) in c.items():
        k, w = (i, fl), None
        if how == "U":
            u, v = seen[(b, fl)]
        elif "/" in how:
            u, v = pins[how]
        elif "@" in how:   # nur ein Kampf, aber derselbe Raum wie der genannte Boss
            u, v = seen[(b.split("/")[0] + "/" + how.split("@")[1], fl)]
            u += 0.03
        else:
            n, spread, wx, wy = meas[b]
            u, v = to_map(k, wx, wy)
            w, fights = (wx, wy), fights + n
        assert 0 < u < 1 and 0 < v < 1, (b, u, v)
        w = w or to_world(k, u, v)
        rows.setdefault(i, []).append(b.split("/") + [fl, u, v, "m" if how == "M" else "n", w, b in OFFMAP])

out = ["""--------------------------------------------------
-- WeintCodex :: Gemessene Bosspositionen fuer die Dungeonkarten (1.1.49.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_bosspositions.py - nicht von Hand
-- aendern. Ergaenzt und berichtigt data/dungeonpins.lua (dort das
-- Kompendium des Spiels). Herkunft (nur fuer Betreuer), Art `community`:
--   "m" = wo der Boss am Kampfbeginn stand, aus oeffentlichen
--         Kampfaufzeichnungen (Warcraft Logs Forever)
--   "n" = Lage von Spielern gesammelt (MapUtils, GPL-3.0, nur Daten)
-- Ohne belegten Ort (keine Zeile, die Karte sagt "Ort nicht bekannt"):
--   """ + ", ".join(UNKNOWN) + """
--
-- [Instanz] = { { Dungeon, Boss, Ebene, x, y, Quelle, Welt x, Welt y, ausserhalb }, ... }
--   x, y: 0..1 ab oben links; ausserhalb = true: in einem Teil, den die Karte
--   des Spiels nicht zeichnet.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossPositions = {"""]
n = 0
for i in sorted(rows):
    out.append("    [%d] = {" % i)
    for d, b, fl, u, v, s, w, off in rows[i]:
        n += 1
        out.append('        { "%s", "%s", %d, %.4f, %.4f, "%s", %s%s },' % (
            d, b, fl, u, v, s, "%.1f, %.1f" % w if w else "false, false", ", true" if off else ""))
    out.append("    },")
out.append("""}

-- In den Bestand einsetzen: gleicher Boss = ersetzt, sonst dazu.
do
    local pins = WeintCodex.DungeonPins or {}
    WeintCodex.DungeonPins = pins
    for inst, list in pairs(WeintCodex.BossPositions) do
        local have = pins[inst] or {}
        pins[inst] = have
        for _, p in ipairs(list) do
            local at = #have + 1
            for i, q in ipairs(have) do
                if q[1] == p[1] and q[2] == p[2] then at = i break end
            end
            have[at] = p
        end
    end
end""")
open(os.path.join(REPO, "data/bosspositions.lua"), "w", encoding="utf-8").write("\n".join(out) + "\n")
print(n, "Punkte aus", fights, "Kaempfen; ersetzt", sum(1 for i in rows for r in rows[i] if r[0] + "/" + r[1] in pins))
