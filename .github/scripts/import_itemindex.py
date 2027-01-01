#!/usr/bin/env python3
"""Verzeichnis aller Gegenstaende -> data/itemindex.lua (Seite "Beute").

    python3 -I .github/scripts/import_itemindex.py <QuestieDB-Ordner> <CSV-Ordner>

<CSV-Ordner>: ItemSparse.deDE.csv und Item.deDE.csv des Forever-Clients (von
wago.tools, Build steht in BUILD). Daraus Name, Qualitaet, Stufe, Art, Platz
und Klassenmaske - nichts uebersetzt, nichts geraten. Wer ihn verkauft,
fallen laesst oder gibt, steht in der Datenbank der Community fuer Forever
(QuestieDB, GPL-3.0, nur Daten); was Berufe herstellen, in
data/professions.lua. Testgegenstaende des Clients bleiben weg.

Rund 2500 Gegenstaende (Vendetta, die Ringe der Defias ...) stehen nur in
Item, nicht in ItemSparse - der Server liefert sie nach. Ihren deutschen
Namen und die Stufen nennt die QuestieDB, Qualitaet und Klassen die
Datenbank von wowsims/forever (MIT, <CSV-Ordner>/db.json), sonst dieselbe
Tabelle von Classic Era (ItemSparse.era.csv). Nennt sie keine, bleibt die
Qualitaet leer, bis der Client antwortet.
"""
import csv
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import import_questdb as Q  # noqa: E402

ROOT = Q.ROOT
OUT = os.path.join(ROOT, "data", "itemindex.lua")
BUILD = "1.60.1.71619"
WORLD = 8      # mehr Gegner als das: Weltbeute
MAX_SRC = 3    # je Art hoechstens so viele Namen
CLASSES = 0x5DF  # Krieger .. Druide (Bits der Klassennummern 1-5, 7-9, 11)
I_DROPS, I_OBJ, I_BOX, I_QUEST, I_VENDOR = 2, 3, 4, 6, 14
I_ILVL, I_REQ = 9, 10
N_SPAWNS, N_FRIENDLY = 7, 13

JUNK = re.compile(
    r"^Monster\s?-|\bTest\b|\bTEST|Deprecated|DEPRECATED|\[PH\]|^PH |^OLD|\bOLD\b|DEBUG|\bDNT\b|\bDND\b|\bQA|^zz|^ZZ|"
    r"Veraltet|UNUSED|Unused|\bNPC\b|Level \d+ |^\d+ |Martin|\(TEMP\)|^TEMP|^\[|\[DO NOT|DO NOT USE|QAE|QR |^Blizzard |GM |\bLockBox\b|\(test\)|Critical Testing|DEP$|Skill Testing")


def rows(path):
    csv.field_size_limit(10 ** 7)
    with open(path, encoding="utf-8", newline="") as fh:
        return list(csv.DictReader(fh))


def crafted():
    out, prof = {}, None
    with open(os.path.join(ROOT, "data", "professions.lua"), encoding="utf-8") as fh:
        for line in fh:
            m = re.match(r'^    \["(\w+)"\] = \[\[', line)
            if m:
                prof = m.group(1)
            m = re.match(r"^\d+ (\d+) \d+ \d+ \d+ \d+ \w \S+ \d+ ", line)
            if m and prof and int(m.group(1)) > 0:
                out.setdefault(int(m.group(1)), prof)
    return out


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    folder, tables = sys.argv[1], sys.argv[2]
    sparse = rows(os.path.join(tables, "ItemSparse.deDE.csv"))
    kind = {r["ID"]: r for r in rows(os.path.join(tables, "Item.deDE.csv"))}
    made = crafted()
    items, junk = {}, 0
    for r in sparse:
        name = re.sub(r"\s+", " ", r["Display_lang"]).strip()
        if not name or JUNK.search(name):
            junk += 1
            continue
        k = kind.get(r["ID"], {})
        mask = int(r["AllowableClass"]) & CLASSES
        items[int(r["ID"])] = [name, r["OverallQualityID"], r["RequiredLevel"], r["ItemLevel"],
                               k.get("ClassID", ""), k.get("SubclassID", ""), r["InventoryType"],
                               "" if mask in (CLASSES, 0) else str(mask)]

    sim = {}
    for name in ("leftover_db.json", "db.json"):
        with open(os.path.join(tables, name), encoding="utf-8") as fh:
            for x in json.load(fh).get("items") or []:
                sim[x["id"]] = x

    era = {int(r["ID"]): r for r in rows(os.path.join(tables, "ItemSparse.era.csv"))}

    st = Q.Store(Q.read_meta(os.path.join(folder, "QuestieDB_Forever.toc")))
    zmap = Q.zone_map(folder)
    keys = [I_DROPS, I_OBJ, I_BOX, I_QUEST, I_ILVL, I_REQ, I_VENDOR]
    iids, src = st.entity("Item-", keys, {int(k) for k in kind})
    ide, late = st.german("Item", iids), 0
    have = {int(r["ID"]) for r in sparse}
    for i, it in sorted(src.items()):
        name = Q.text(ide.get(i) or it.get(1) or "")
        if i in have or not name or JUNK.search(name) or str(i) not in kind:
            continue
        k, x = kind[str(i)], sim.get(i, {})
        mask = sum(1 << (c - 1) for c in x.get("classAllowlist") or [])
        quality = x.get("quality")
        old = era.get(i)
        if old and quality is None:
            quality = old["OverallQualityID"]
        if old and not mask:
            mask = int(old["AllowableClass"]) & CLASSES
            mask = 0 if mask == CLASSES else mask
        items[i] = [re.sub(r"\s+", " ", name).strip(), "" if quality is None else str(quality),
                    str(int(it.get(I_REQ) or 0)), str(int(it.get(I_ILVL) or 0)),
                    k["ClassID"], k["SubclassID"], k["InventoryType"], str(mask) if mask else ""]
        late += 1
    names = {i: v[0] for i, v in items.items()}
    need_npc, need_obj, need_q, need_box, text = set(), set(), set(), set(), {}
    for i in items:
        it = src.get(i, {})
        v, d = Q.ids(it.get(I_VENDOR)), Q.ids(it.get(I_DROPS))
        o, q = Q.ids(it.get(I_OBJ)), Q.ids(it.get(I_QUEST))
        part = []

        def put(tag, xs, need):
            if not xs:
                return
            need.update(xs[:MAX_SRC])
            part.append(tag + Q.csv(xs[:MAX_SRC]) + ("+%d" % (len(xs) - MAX_SRC) if len(xs) > MAX_SRC else ""))
        put("q", q, need_q)
        put("v", v, need_npc)
        if i in made:
            part.append("c" + made[i])
        if len(d) > WORLD:
            part.append("w%d" % len(d))
        else:
            put("d", d, need_npc)
        put("o", o, need_obj)
        put("b", [x for x in Q.ids(it.get(I_BOX)) if x in names], need_box)
        text[i] = ";".join(part)
    # "Ausgedient..." heissen die abgeloesten Gegenstaende (englisch "OLD").
    for i in [i for i in items if not text[i] and items[i][0].startswith("Ausgedient")]:
        del items[i], text[i]
        junk += 1

    nids, npcs = st.entity("Npc-", [N_SPAWNS, N_FRIENDLY], need_npc)
    oids, objs = st.entity("Object-", [4], need_obj)
    qids, quests = st.entity("Quest-", [], need_q)
    nde, ode, qde = st.german("Npc", nids), st.german("Object", oids), st.german("Quest", qids)

    def place(spawns):
        by = Q.spawns_by_map(spawns, zmap, 1)
        for ui in sorted(by):
            x, y = by[ui][0]
            return "%d\t%s\t%s" % (ui, Q.num(x * 100), Q.num(y * 100))
        return "\t\t"

    def fr(n):
        f = Q.text(n.get(N_FRIENDLY)) or ""
        return f if isinstance(f, str) else ""
    out = ["--------------------------------------------------",
           "-- WeintCodex :: Verzeichnis aller Gegenstaende",
           "--------------------------------------------------",
           "-- ERZEUGT von .github/scripts/import_itemindex.py - nicht von Hand",
           "-- aendern. Namen, Qualitaet, Stufe, Art, Platz und Klassen: die Tabellen",
           "-- des Forever-Clients (Build %s). Haendler, Gegner, Objekte und" % BUILD,
           "-- Quests: Datenbank der Community fuer Forever (`community`).",
           "-- Dass ein Gegenstand im Client liegt, heisst nicht, dass man ihn schon",
           "-- bekommt: ohne Fundort sagt die Seite genau das.",
           "--",
           "-- %d Gegenstaende (%d Testgegenstaende weggelassen), %d mit Fundort;" % (
               len(items), junk, sum(1 for i in items if text[i])),
           "-- %d davon liefert der Server nach (Name und Stufe aus der Datenbank der" % late,
           "-- Community, Qualitaet und Klassen aus wowsims, MIT, sonst Classic Era;",
           "-- leer = unbekannt).",
           "-- EIN TEXT je Liste, gelesen erst bei der ersten Suche. Felder mit",
           "-- Tabulator:",
           "--   items = Nummer, Name, Qualitaet, ab Stufe, Gegenstandsstufe, Art,",
           "--           Unterart, Platz, Klassenmaske (leer = alle), Fundorte",
           "--   Fundorte = q Quests, v Haendler, c Beruf, d Gegner, w Weltbeute",
           "--              (Zahl der Gegner), o Objekte, b Behaelter; \"+n\" = n weitere",
           "--   npcs = Nummer, Name, Karte, x, y (0..100), Fraktion (A/H/AH)",
           "--   objects, quests = Nummer, Name",
           "--------------------------------------------------", "",
           "WeintCodex = WeintCodex or {}", "WeintCodex.ItemIndexData = {",
           '    build = "%s", count = %d,' % (BUILD, len(items)), "    items = [["]
    for i in sorted(items):
        out.append("\t".join([str(i)] + items[i] + [text[i]]).replace("]]", "] ]"))
    out += ["]],", "    npcs = [["]
    for i in sorted(need_npc):
        n = npcs.get(i, {})
        out.append("\t".join([str(i), Q.text(nde.get(i) or Q.text(n.get(1)) or "?"), place(n.get(N_SPAWNS)), fr(n)]))
    out += ["]],", "    objects = [["]
    for i in sorted(need_obj):
        out.append("%d\t%s" % (i, Q.text(ode.get(i) or objs.get(i, {}).get(1) or "?")))
    out += ["]],", "    quests = [["]
    for i in sorted(need_q):
        out.append("%d\t%s" % (i, Q.text(qde.get(i) or quests.get(i, {}).get(1) or "?")))
    out += ["]],", "}"]
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write("\n".join(out) + "\n")
    print(len(items), "Gegenstaende,", junk, "weg,", len(need_npc), "NPCs,", len(need_obj), "Objekte,", len(need_q), "Quests")


if __name__ == "__main__":
    main()
