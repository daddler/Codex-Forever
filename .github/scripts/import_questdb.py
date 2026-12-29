#!/usr/bin/env python3
"""Questhilfe auf der Weltkarte -> data/questdb.lua (6.30.0.0).

Liest die Questdatenbank fuer Forever (QuestieDB_Forever.toc, "Baked mode":
Base64 + zlib + CBOR in den Metadaten der TOC) und schreibt NUR TATSACHEN
in unser Format: Quests (Name, Stufen, Rassen/Klassen, Geber, Abgabe, Ziele,
Voraussetzungen), dazu die Lagen der beteiligten NPCs und Objekte auf den
Karten des Spiels (uiMapID, 0..1). Kein Code, keine Questtexte - nur Namen
(deutsch, wo vorhanden). Herkunft im Spiel: `community`.

Aufruf:
    python3 -I .github/scripts/import_questdb.py <Pfad zum Ordner QuestieDB> [Ordner Questie]

1.0.0.3: mit dem Ordner des Addons Questie faellt weg, was Questie auf
Forever sperrt (Database/Corrections/QuestieQuestBlacklist.lua, ausgewertet
von questie_blacklist.lua) - ausser Quests der Feste (data/questevents.lua,
die schaltet der Kalender). Dazu je Quest: Beruf (ID, Stufe), Hoechststufe,
Folgequest, Ruf/Zauber noetig.

1.1.47.0: Ruf als Werte (Feld 24, "Fraktion:ab:unter") statt nur "r" - das
Addon vergleicht mit dem Ruf des Charakters. Herkunft, in dieser Reihenfolge:
requiredMinRep/requiredMaxRep, sonst der Questtext selbst ("You must also
have a reputation equal to or greater than Friendly with ..."), dazu REP_GIVER.

Braucht das Paket cbor2. Die Datenbank wird nur gelesen, nie ausgefuehrt.
"""
import base64
import os
import re
import sys
import zlib

import cbor2

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "questdb.lua")

GIVER_SPAWNS = 6       # Lagen je Geber/Abgabe und Karte
TARGET_SPAWNS = 25     # Lagen je Ziel und Karte (gleichmaessig ausgewaehlt; 6.30.7.0: 10 -> 25)
# Questgeber, die mit dem Startruf feindselig sind und dann nicht reden: die
# Baumrindenfurbolgs in ihrem Bau. Startruf laut Client (Faction 2747):
# -3400 = feindselig; Brerufa vor dem Bau gibt die erste Quest (+400, damit
# genau -3000 = unfreundlich), erst danach geht es hinein (von Spielern
# gesammelt, mehrere Anleitungen; Brerufa selbst steht deshalb nicht hier).
REP_GIVER = {n: (2747, -3000) for n in (256626, 256627, 256629, 256646, 256650, 256660, 260661)}

REP_STEP = {"neutral": 0, "friendly": 3000, "honored": 9000, "revered": 21000, "exalted": 42000}
REP_NAME = {"zandalar": 270, "brood of nozdormu": 910, "cenarion circle": 609, "argent dawn": 529,
            "timbermaw": 576}
# Nur Saetze, die etwas VERLANGEN. "Raise your reputation ... to Friendly"
# oder "Gain ..." ist das Ziel der Quest, keine Bedingung.
REP_TEXT = re.compile(r"(?:you (?:must|will) also[^.]*?|requires |unless you are of )"
                      r"(neutral|friendly|honored|revered|exalted)[^.]*?(?=\.|$)", re.I)


def rep_from_text(texts):
    """[(Fraktion, ab)] aus dem Questtext, sonst []."""
    full = " ".join(texts)
    m = REP_TEXT.search(full)
    if not m:
        return []
    for name, fid in REP_NAME.items():
        if name in m.group(0).lower() or (name == "timbermaw" and "Timbermaw will not speak" in full):
            return [(fid, REP_STEP[m.group(1).lower()])]
    raise SystemExit("Ruf im Text ohne bekannte Fraktion: " + m.group(0))


ITEM_SOURCES = 6       # hoechstens so viele Quellen je Gegenstand


def read_meta(toc):
    meta = {}
    with open(toc, encoding="utf-8") as f:
        for line in f:
            m = re.match(r"^## (X-[^:]+): (.*)$", line.rstrip("\n"))
            if m:
                meta[m.group(1)] = m.group(2)
    return meta


class Store:
    def __init__(self, meta):
        self.meta = meta

    def get(self, key):
        v = self.meta.get(key)
        if v is None:
            return None
        m = re.match(r"^~(\d+)~$", v)
        if m:
            return "".join(self.meta[key + "-" + str(i)] for i in range(1, int(m.group(1)) + 1))
        return v

    @staticmethod
    def b64(s):
        return base64.b64decode(s + "=" * (-len(s) % 4))

    def packed(self, key):
        raw = self.b64(self.get(key))
        for w in (15, -15, 31):
            try:
                return cbor2.loads(zlib.decompress(raw, w))
            except zlib.error:
                pass
        raise SystemExit("nicht zu entpacken: " + key)

    def entity(self, prefix, tables, only=None):
        ids = self.packed("X-%sIDS" % prefix)
        out = {}
        for i in ids:
            if only is not None and i not in only:
                continue
            s = self.get("X-%s%d-S" % (prefix, i))
            row = cbor2.loads(self.b64(s)) if s else {}
            rec = {}
            if isinstance(row, dict):
                rec = {k: v for k, v in row.items() if isinstance(k, int)}
            elif isinstance(row, list):
                rec = {k: v for k, v in enumerate(row, 1) if v is not None}
            for f in tables:
                t = self.get("X-%s%d-%d" % (prefix, i, f))
                if t:
                    rec[f] = cbor2.loads(self.b64(t))
            out[i] = rec
        return ids, out

    def german(self, entity, ids):
        key = "X-l10n-deDE-" + entity
        if self.get(key) is None:
            return {}
        block = self.packed(key)
        names = el(block, 0)
        out = {}
        for pos, i in enumerate(ids):
            n = el(names, pos)
            if n:
                out[i] = n
        return out


def text(v):
    if isinstance(v, bytes):
        return v.decode("utf-8", "replace")
    return v


def zone_map(folder):
    path = os.path.join(folder, "support", "Forever", "Zones", "areaIdToUiMapId.lua")
    out = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            m = re.match(r"^\s*\[(\d+)\]\s*=\s*(\d+),", line)
            if m:
                out[int(m.group(1))] = int(m.group(2))
    return out


def el(v, k):
    """Element k (ab 0) einer CBOR-Liste - Listen mit Luecken kommen als
    Tabelle mit Schluesseln ab 1."""
    if isinstance(v, list):
        return v[k] if len(v) > k else None
    if isinstance(v, dict):
        return v.get(k + 1)
    return None


def vals(v):
    if isinstance(v, dict):
        return [v[k] for k in sorted(v)]
    return v or []


def ids(v):
    return [int(x) for x in vals(v) if isinstance(x, int)]


def pick(points, n):
    if len(points) <= n:
        return points
    step = len(points) / n
    return [points[int(i * step)] for i in range(n)]


def spawns_by_map(spawns, zmap, n):
    out = {}
    # 1.0.5.24: eine Lua-Tabelle nur mit Schluessel 1 (Gebiet 1 = Dun Morogh)
    # kommt als CBOR-LISTE an, nicht als Zuordnung - bis dahin fiel damit
    # fast jeder NPC in Dun Morogh weg (Bericht: keine "!" in Dun Morogh).
    if isinstance(spawns, list):
        spawns = {i + 1: v for i, v in enumerate(spawns) if v is not None}
    for area, pts in (spawns.items() if isinstance(spawns, dict) else []):
        ui = zmap.get(int(area))
        if not ui:
            continue
        good = []
        for p in vals(pts):
            x, y = el(p, 0), el(p, 1)
            if isinstance(x, (int, float)) and isinstance(y, (int, float)) and x >= 0 and y >= 0:
                good.append((x, y))
        if good:
            out.setdefault(ui, []).extend(good)
    return {k: pick(v, n) for k, v in out.items()}


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'


def csv(xs):
    return ",".join(str(x) for x in xs)


def num(v):
    s = ("%.3f" % (v / 100.0)).rstrip("0").rstrip(".")
    return s if s else "0"


def later_phase(questie):
    """Quests spaeterer Phasen (Geschmolzener Kern, Zul'Gurub, Naxxramas ...).

    Questie fuehrt je Phase, was noch nicht im Spiel ist, und die laufende
    Phase von Forever. Auskommentierte Zeilen zaehlen nicht.
    """
    base = os.path.join(questie, "Database", "Corrections", "ContentPhases")
    with open(os.path.join(base, "ContentPhases.lua"), encoding="utf-8") as f:
        now = int(re.search(r"activePhases = \{.*?Forever = (\d+)", f.read(), re.S).group(1))
    out, phase = set(), None
    with open(os.path.join(base, "Forever.lua"), encoding="utf-8") as f:
        for line in f:
            m = re.match(r"    \[(\d+)\] = \{", line)
            if m:
                phase = int(m.group(1))
            m = re.match(r"        \[(\d+)\] = true", line)
            if m and phase and phase > now:
                out.add(int(m.group(1)))
    if not out:
        raise SystemExit("Phasenliste nicht gelesen")
    return out


def main():
    if len(sys.argv) not in (2, 3):
        raise SystemExit(__doc__)
    folder = sys.argv[1]
    blocked = set()
    if len(sys.argv) == 3:
        import subprocess
        bl = os.path.join(sys.argv[2], "Database", "Corrections", "QuestieQuestBlacklist.lua")
        out = subprocess.run(["lua5.1", os.path.join(ROOT, ".github", "scripts", "questie_blacklist.lua"), bl],
                             check=True, capture_output=True, text=True).stdout.strip()
        blocked = {int(x) for x in out.split(",") if x}
        with open(os.path.join(ROOT, "data", "questevents.lua"), encoding="utf-8") as f:
            events = {int(x) for x in re.findall(r"\d+", " ".join(re.findall(r"quests = \{([^}]*)\}", f.read())))}
        blocked -= events
        print("gesperrt (Questie):", len(blocked))
    st = Store(read_meta(os.path.join(folder, "QuestieDB_Forever.toc")))
    zmap = zone_map(folder)

    qids, quests = st.entity("Quest-", [2, 3, 8, 10, 11, 12, 13, 16, 18, 19, 20, 21, 22, 23, 24, 25, 27, 28, 30, 31, 32, 33, 34, 35, 36])
    qde = st.german("Quest", qids)

    need_npc, need_obj, need_item = set(), set(), set()
    for q in quests.values():
        sb, fb, ob = q.get(2), q.get(3), q.get(10)
        need_npc.update(ids(el(sb, 0)))
        need_obj.update(ids(el(sb, 1)))
        need_npc.update(ids(el(fb, 0)))
        need_obj.update(ids(el(fb, 1)))
        for grp, target in ((0, need_npc), (1, need_obj), (2, need_item)):
            for e in vals(el(ob, grp)):
                if isinstance(el(e, 0), int):
                    target.add(el(e, 0))
    iids, items = st.entity("Item-", [2, 3], need_item)
    for it in items.values():
        need_npc.update(ids(it.get(2))[:ITEM_SOURCES])
        need_obj.update(ids(it.get(3))[:ITEM_SOURCES])
    nids, npcs = st.entity("Npc-", [7, 13], need_npc)
    oids, objs = st.entity("Object-", [4], need_obj)
    nde, ode = st.german("Npc", nids), st.german("Object", oids)

    givers = set()
    for q in quests.values():
        for v in (q.get(2), q.get(3)):
            givers.update(ids(el(v, 0)))
            givers.update(ids(el(v, 1)))

    lines = [
        "--------------------------------------------------",
        "-- WeintCodex :: Questhilfe - Quests, Geber, Ziele",
        "--------------------------------------------------",
        "-- ERZEUGT von .github/scripts/import_questdb.py - nicht von Hand aendern.",
        "-- Nur Tatsachen ueber das Spiel (Namen, Stufen, Lagen), kein Code, keine",
        "-- Questtexte. Herkunft: Datenbank der Community fuer Forever (`community`).",
        "-- Gelesen von ui/questhelper.lua.",
        "--",
        "-- JE EINTRAG EIN TEXT (6.30.5.0): als Tabellen belegte der Bestand 7 MB",
        "-- Speicher (80 000 kleine Tabellen), als Text gut 1 MB. ui/questhelper.lua",
        "-- liest einen Eintrag erst, wenn die Karte ihn braucht. Felder durch",
        "-- Tabulator getrennt, Listen durch Komma:",
        "-- q[Quest] = Name, Stufe, ab Stufe, Rassen, Klassen, Geber-NPC, Geber-Objekt,",
        "--            Abgabe-NPC, Abgabe-Objekt, Ziel-NPC, Ziel-Objekt, Gegenstand,",
        "--            alle vorher, eine vorher, schliesst aus, Beruf (Fertigkeit-ID),",
        "--            Beruf ab, hoechstens Stufe, weg wenn erledigt/im Log, Sperren (z = Zauber,",
        "--            b = Berufsrang), Elternquest im Log, ab Quest, weg wenn im Log,",
        "--            Ruf (\"Fraktion:ab:unter\", mehrere durch \";\", ab Neutral = 0 gezaehlt)",
        "-- n[NPC] / o[Objekt] = Name, dann je Karte \"Karte:x,y,x,y\" durch \";\" getrennt",
        "-- i[Gegenstand] = NPCs, Objekte   (wer ihn fallen laesst)",
        "-- qi[Gegenstand] = Quests, die ihn brauchen, mitgeben oder mit ihm starten",
        "-- rq = wiederholbare Quests (taeglich, woechentlich, beliebig oft)",
        "-- np = noch nicht im Spiel (spaetere Phase von Forever)",
        "--------------------------------------------------",
        "",
        "WeintCodex = WeintCodex or {}",
        "WeintCodex.QuestDBData = {",
        "    q = {",
    ]
    nq = 0
    stat = {"ruf": 0, "text": 0, "geber": 0}
    uses, repeat = {}, []
    for i in sorted(quests):
        q = quests[i]
        name = text(qde.get(i) or q.get(1))
        if not name or i in blocked:
            continue
        # 1.1.39.0: Platzhalter des Clients ("Not Yet Implemented").
        if "<NYI>" in name:
            continue
        sb, fb, ob = q.get(2), q.get(3), q.get(10)

        def grp(lst, k):
            return ids(el(lst, k))

        def targets(k):
            return [el(e, 0) for e in vals(el(ob, k)) if isinstance(el(e, 0), int)]
        # 1.1.36.0: die ganze Maske. Skyborne stehen in den Bits 32 (Hoher
        # Orden, Allianz) und 33 (Windformer, Horde); bis dahin auf 32 Bit
        # gekappt - eine Quest nur fuer sie wurde 0 = "fuer alle Voelker".
        # Negativ heisst alle Bits gesetzt: alle.
        races = int(q.get(6) or 0)
        if races < 0:
            races = 0
        fields = [name.replace("\t", " "), str(int(q.get(5) or 0)), str(int(q.get(4) or 0)),
                  str(races), str(int(q.get(7) or 0)),
                  csv(grp(sb, 0)), csv(grp(sb, 1)), csv(grp(fb, 0)), csv(grp(fb, 1)),
                  csv(targets(0)), csv(targets(1)), csv(targets(2)),
                  csv(ids(q.get(12))), csv(ids(q.get(13))), csv(ids(q.get(16)))]
        # Feldnummern wie QuestieDB/src/meta/questMeta.lua.
        def one(k):
            v = q.get(k)
            return [v] if isinstance(v, int) and v else ids(v)
        sk = q.get(18) if isinstance(q.get(18), list) else None
        # Ruf: je Fraktion "ab" und "unter" (leer = keine Grenze).
        rep = {}
        for k, pos in ((19, 0), (20, 1)):
            v = q.get(k)
            if v:
                rep.setdefault(int(el(v, 0)), [None, None])[pos] = int(el(v, 1))
        if not rep:
            for fid, low in rep_from_text([text(x) or "" for x in vals(q.get(8))]):
                rep[fid] = [low, None]
                stat["text"] += 1
        gives = {REP_GIVER[n] for n in grp(sb, 0) if n in REP_GIVER}
        for fid, low in gives if len(gives) == 1 and all(n in REP_GIVER for n in grp(sb, 0)) else ():
            if fid not in rep:
                rep[fid] = [low, None]
                stat["geber"] += 1
        reps = ";".join("%d:%s:%s" % (f, "" if v[0] is None else v[0], "" if v[1] is None else v[1])
                        for f, v in sorted(rep.items()))
        if reps:
            stat["ruf"] += 1
        flags = (("z" if q.get(30) else "")
                 + ("b" if q.get(31) or q.get(35) else ""))
        fields += [str(int(el(sk, 0) or 0)) if sk else "0", str(int(el(sk, 1) or 0)) if sk else "0",
                   str(int(q.get(32) or 0)),
                   csv(one(22) + one(27) + one(33)),      # erledigt/im Log -> weg
                   flags,
                   csv(one(25)),                          # muss im Log stehen
                   csv(one(34)),                          # muss erledigt oder im Log sein
                   csv(ids(q.get(28)) + one(36)),         # im Log -> weg
                   reps]                                  # Ruf: Fraktion:ab:unter;...
        lines.append("        [%d] = %s," % (i, lua_str("\t".join(fields)).replace("\t", "\\t")))
        nq += 1
        # 1.0.8.23 (Questgegenstaende in den Taschen): welche Quest welchen
        # Gegenstand braucht oder mitbringt - Ziel, Startgegenstand der Quest
        # (sourceItemId), noetige Gegenstaende (requiredSourceItems), Gegenstand,
        # der die Quest startet (startedBy, dritte Gruppe). Wiederholbar:
        # specialFlags REPEATABLE (1), questFlags DAILY (4096) / WEEKLY (32768).
        for it in set(targets(2) + one(11) + ids(q.get(21)) + grp(sb, 2)):
            if isinstance(it, int) and it > 0:
                uses.setdefault(it, set()).add(i)
        if (int(q.get(24) or 0) & 1) or (int(q.get(23) or 0) & (4096 | 32768)):
            repeat.append(i)
    lines.append("    },")
    # Gegenstand -> Quests (nur Quests im Bestand), wiederholbare Quests.
    lines.append("    qi = {")
    for it in sorted(uses):
        lines.append('        [%d] = "%s",' % (it, csv(sorted(uses[it]))))
    lines.append("    },")
    lines.append('    rq = "%s",' % csv(sorted(repeat)))
    # 1.1.36.0: noch nicht im Spiel (spaetere Phase) - nur, was im Bestand steht.
    later = sorted(i for i in later_phase(sys.argv[2]) if i in quests and i not in blocked) if len(sys.argv) == 3 else []
    lines.append('    np = "%s",' % csv(later))
    print("Ruf: %d Quests, davon aus dem Questtext %d, ueber den Geber %d" % (stat["ruf"], stat["text"], stat["geber"]))
    print("noch nicht im Spiel:", len(later))

    def places(table, names, key, out_name):
        lines.append("    %s = {" % out_name)
        n = 0
        for i in sorted(table):
            rec = table[i]
            name = text(names.get(i) or rec.get(1))
            per = spawns_by_map(rec.get(key), zmap, GIVER_SPAWNS if i in givers else TARGET_SPAWNS)
            if not name or not per:
                continue
            segs = []
            for ui in sorted(per):
                segs.append("%d:%s" % (ui, ",".join(num(x) + "," + num(y) for x, y in per[ui])))
            lines.append("        [%d] = %s," % (i, lua_str(name.replace("\t", " ")) [:-1] + "\\t" + ";".join(segs) + '"'))
            n += 1
        lines.append("    },")
        return n
    nn = places(npcs, nde, 7, "n")
    no = places(objs, ode, 4, "o")
    # 1.0.14.4 (wie Questie, AvailableQuests._AddStarter): ein Questgeber,
    # der nur einer Fraktion freundlich ist, gilt fuer die andere nicht.
    # nf.A = Geber nur der Allianz freundlich, nf.H = nur der Horde.
    fa = {"A": [], "H": []}
    for i in sorted(npcs):
        if i in givers:
            f = text(npcs[i].get(13)) if npcs[i].get(13) else ""
            if f in fa:
                fa[f].append(i)
    lines.append('    nf = { A = "%s", H = "%s" },' % (csv(fa["A"]), csv(fa["H"])))
    print("Geber nur einer Fraktion: Allianz %d, Horde %d" % (len(fa["A"]), len(fa["H"])))
    lines.append("    i = {")
    for i in sorted(items):
        it = items[i]
        a, b = ids(it.get(2))[:ITEM_SOURCES], ids(it.get(3))[:ITEM_SOURCES]
        if a or b:
            lines.append('        [%d] = "%s\\t%s",' % (i, csv(a), csv(b)))
    lines.append("    },")
    lines.append("}")
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("%d Quests, %d NPCs, %d Objekte -> %s (%d KB)" % (
        nq, nn, no, os.path.relpath(OUT, ROOT), os.path.getsize(OUT) // 1024))


if __name__ == "__main__":
    main()
