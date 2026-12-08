#!/usr/bin/env python3
"""
Questgegenstaende fuer das Ausmisten (ui/bagtriage.lua) aus
QuestItemCleanerForever, Data/QuestProviders.lua.

    python3 -I .github/scripts/import_questitems.py <QuestItemCleanerForever-Ordner>

Nur diese eine Datei: laut LICENSE des Addons stammt sie aus der
Forever-Datenbank von ALL THE THINGS und steht unter der MIT-Lizenz
(der Rest des Addons ist "All Rights Reserved" - kein Code, keine
anderen Dateien). Uebernommen werden:
  items  Gegenstand -> Quests, zu denen er gehoert
  given  Gegenstand -> Quests, die ihn ausgeben
  keys   Schluessel
"usable" nicht: das Addon selbst traut dieser Liste wenig.
Gelesen wird mit regulaeren Ausdruecken, es laeuft kein Lua des Addons.
Schreibt data/questitems.lua.
"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def section(text, name):
    m = re.search(r"(?:\{|,)%s=\{(.*?)\n\}" % name, text, re.S)
    if not m:
        sys.exit("Abschnitt fehlt: " + name)
    return m.group(1)


def lists(body):
    out = {}
    for item, qs in re.findall(r"\[(\d+)\]=\{([\d,]+)\}", body):
        out[int(item)] = sorted({int(q) for q in qs.split(",") if q})
    return out


def main():
    folder = sys.argv[1]
    text = open(os.path.join(folder, "Data", "QuestProviders.lua"), encoding="utf-8").read()
    rev = re.search(r'revision="([0-9a-f]+)"', text).group(1)
    items, given = lists(section(text, "items")), lists(section(text, "given"))
    keys = sorted(int(k) for k in re.findall(r"\[(\d+)\]=true", section(text, "keys")))
    for d in (items, given):
        for it, qs in d.items():
            assert qs, it
    merged = {}
    for d in (items, given):
        for it, qs in d.items():
            merged.setdefault(it, set()).update(qs)
    toc = open(os.path.join(folder, "QuestItemCleanerForever.toc"), encoding="utf-8").read()
    ver = re.search(r"## Version:\s*(\S+)", toc).group(1)
    out = [
        "--------------------------------------------------",
        "-- WeintCodex :: Questgegenstaende fuer das Ausmisten",
        "-- ERZEUGT von .github/scripts/import_questitems.py - nicht von Hand aendern.",
        "-- Quelle: QuestItemCleanerForever %s, Data/QuestProviders.lua, laut dessen" % ver,
        "-- LICENSE aus der Forever-Datenbank von ALL THE THINGS (Revision %s)," % rev,
        "-- MIT-Lizenz. Nur Daten, `community`.",
        "--   ITEMS[Gegenstand] = { Quest, ... }  gehoert zu / wird ausgegeben von",
        "--   KEYS[Gegenstand]  = true            Schluessel",
        "--------------------------------------------------",
        "",
        "WeintCodex.QuestItems = {",
        '    SOURCE = { kind = "community", label = "Von Spielern gesammelt" },',
        "    ITEMS = {",
    ]
    for it in sorted(merged):
        out.append("        [%d] = { %s }," % (it, ", ".join(str(q) for q in sorted(merged[it]))))
    out += ["    },", "    KEYS = {"]
    for k in keys:
        out.append("        [%d] = true," % k)
    out += ["    },", "}", ""]
    open(os.path.join(ROOT, "data", "questitems.lua"), "w", encoding="utf-8").write("\n".join(out))
    print("%d Gegenstaende, %d Schluessel -> data/questitems.lua" % (len(merged), len(keys)))


if __name__ == "__main__":
    main()
