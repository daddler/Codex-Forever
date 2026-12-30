#!/usr/bin/env python3
"""Schaedliche Bodeneffekte fuer "Raus da!" (1.1.49.0).

Aufruf (im Wurzelordner des Repos), je Fassung des Clients ein Ordner mit
SpellEffect.csv, SpellMisc.csv und SpellName.csv (wago.tools/db2, "wowf"):

    python3 -I .github/scripts/import_groundeffects.py <ordner> [<ordner> ...]

Schreibt data/groundeffects.lua (erzeugt - nicht von Hand aendern).

Woran ein Bodeneffekt zu erkennen ist - nur Bauart, keine fremde Liste:

1. Der Zauber legt eine Flaeche (Effekt 27, "Persistent Area Aura"), deren
   Wirkung regelmaessiger Schaden ist: Blizzard, Feuerregen, Giftwolke.
2. Oder er legt einen Effekt OHNE ENDE (Dauer -1) mit regelmaessigem Schaden
   auf ein fremdes Ziel. So baut Forever seine Pfuetzen: der Effekt haengt an
   einem, solange man drinsteht, und faellt beim Verlassen ab. Ein normaler
   Schaden ueber Zeit (Gift, Fluch) hat immer ein Ende.

Gegenprobe: 19 der 21 Pfuetzen, die zwei Bossaddons fuer Forever einzeln
fuehren, erfuellen die Regel; die zwei uebrigen stehen in EXTRA.
"""
import csv
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DAMAGE = {"3", "53", "64", "89"}        # regelmaessiger Schaden, Aussaugen, Mana entziehen, % vom Leben
APPLY = {"6", "35", "65", "119", "128", "129", "143", "174"}
AREA = "27"
FOREVER = "21"                          # Zeile von SpellDuration mit -1

# Ziel "ich selbst": meist Fluch oder Szene, keine Pfuetze - bis auf diese.
SELF_OK = {461140, 462272, 1231000, 1293449}
# Schaden ueber ein Skript oder ohne Schaden, aber Pfuetzen (Tatsache aus
# Bossaddons fuer Forever): Ueberfliessendes Mana, Arkane Schwaeche; dazu
# Pfuetzen, deren Schaden ein ausgeloester Zauber macht.
EXTRA = {1297904, 1335345, 1269573, 1298627, 1326146}
# Unendlicher Schaden, aus dem man nicht herausgehen kann.
NOT = {1278910, 1293874, 1307882, 1230228, 1247252, 1271351, 1271352, 1219243}


def rows(folder, name):
    with open(os.path.join(folder, name + ".csv"), encoding="utf-8") as f:
        yield from csv.DictReader(f)


def ground(folder):
    names = {int(r["ID"]): r["Name_lang"] for r in rows(folder, "SpellName")}
    misc = {int(r["SpellID"]): r for r in rows(folder, "SpellMisc")}
    out = {}
    for r in rows(folder, "SpellEffect"):
        spell = int(r["SpellID"])
        name, m = names.get(spell, ""), misc.get(spell)
        if not m or not name or spell in NOT or "DNT" in name or "Test" in name or "DND" in name:
            continue
        if spell in EXTRA:
            out[spell] = name
        elif r["EffectAura"] not in DAMAGE:
            continue
        elif r["Effect"] == AREA:
            out[spell] = name
        elif r["Effect"] in APPLY and m["DurationIndex"] == FOREVER and not int(m["Attributes_0"]) & 0x40 \
                and (r["ImplicitTarget_0"] != "1" or spell in SELF_OK):
            out[spell] = name
    return out


def main():
    found = {}
    for folder in sys.argv[1:]:
        found.update(ground(folder))
    if len(found) < 100:
        sys.exit("Zu wenig gefunden - falsche Tabellen?")
    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: schaedliche Bodeneffekte (1.1.49.0)",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_groundeffects.py - nicht von Hand",
        "-- aendern. Zauber des Forever-Clients, deren Bauart sagt: du nimmst",
        "-- Schaden, solange du darin stehst. Gelesen von ui/firealarm.lua.",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "",
        "WeintCodex.GroundEffects = {",
    ]
    lines += [f"    {spell},  -- {name}" for spell, name in sorted(found.items())]
    lines += ["}", ""]
    with open(os.path.join(ROOT, "data", "groundeffects.lua"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print(len(found), "Bodeneffekte")


main()
