#!/usr/bin/env python3
"""Herkunft der Rezepte aus "What's Training? - Recipe Sources" (MIT), Teil
Camelot (= Forever). 1.1.2.0, Update_10_12.

    python3 -I .github/scripts/import_wt_recipesources.py <WhatsTraining_RecipeSources-Ordner>

Schreibt data/professions_wt.lua (erzeugt - nicht von Hand aendern): P.WT_SRC
im Zeilenformat von P.NF_SRC (data/professions_nf.lua), NUR fuer Rezepte des
eigenen Bestands, zu denen der Abgleich mit Naowh keine Herkunft kennt -
eine dritte Stimme fuer Luecken, nie ein Ersatz. Lehrer bleiben aussen vor
(die kennt der Bestand selbst), ebenso "hergestellt"/"Weltobjekt" ohne Namen.
Nur Daten (Nummern, Namen, Lagen); gelesen ueber wt_rs_dump.lua in leerer
Umgebung. Art `community`.
"""
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "data", "professions_wt.lua")
FAC = {"Alliance": "A", "Horde": "H"}


def ours():
    spells = set()
    for fn in ("professions.lua", "professions_su.lua", "professions_ofa.lua", "professions_nf.lua"):
        path = os.path.join(ROOT, "data", fn)
        if not os.path.exists(path):
            continue
        for m in re.finditer(r"^(\d+) \d+ ", open(path, encoding="utf-8").read(), re.M):
            spells.add(int(m.group(1)))
    return spells


def nf_src():
    src = open(os.path.join(ROOT, "data", "professions_nf.lua"), encoding="utf-8").read()
    block = src[src.index("P.NF_SRC = {"):src.index("P.NF_RANKS")]
    have = {}
    for m in re.finditer(r'\[(\d+)\] = "(.*)",', block):
        kinds = {line.split("\\t")[0] for line in m.group(2).split("\\n")}
        have[int(m.group(1))] = kinds
    return have


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    cam = os.path.join(sys.argv[1], "Camelot")
    raw = subprocess.run(["lua5.1", os.path.join(ROOT, ".github", "scripts", "wt_rs_dump.lua"), cam],
                         check=True, capture_output=True, text=True).stdout
    S, rec = {}, {}
    for line in raw.splitlines():
        f = line.split("\t")
        if f[0] == "S":
            S[int(f[1])] = f
        else:
            rec.setdefault(int(f[1]), []).append(f)
    mine, have = ours(), nf_src()
    out, kinds = {}, {}
    for sp in sorted(rec):
        if sp not in mine:
            continue
        # Naowh kennt eine Herkunft (mehr als nur Kosten beim Lehrer): bleibt.
        if have.get(sp, set()) - {"k"}:
            continue
        lines, world = [], False
        for f in rec[sp]:
            if f[0] == "V":
                for i in f[2].split(","):
                    s = S.get(int(i)) if i else None
                    if s and s[2] == "npc":
                        lines.append("v\t%s\t%s\t%s\t%s\t%s\t%s\t" % (s[3], s[4], FAC.get(s[5], ""), s[6], s[7], s[8]))
            elif f[0] == "D":
                cat, ids = f[2], [int(i) for i in f[3].split(",") if i]
                if cat in ("world", "zone"):
                    world = True
                elif cat in ("object", "container"):
                    if "c" not in lines:
                        lines.append("c")
                for i in ids:
                    s = S.get(i)
                    if not s or s[2] != "npc":
                        continue
                    lines.append(("b\t%s" % s[4]) if cat == "boss" else ("d\t%s\t%s\t\t\t" % (s[4], s[3])))
            elif f[0] == "Q":
                g = S.get(int(f[6])) if f[6] else None
                giver = ("\t%s\t%s\t%s\t%s\t%s" % (g[4], FAC.get(g[5], ""), g[6], g[7], g[8])) if g and g[2] == "npc" else ""
                lines.append("q\t%s\t%s\t%s\t%s\t%s%s" % (f[2], f[3], f[4], FAC.get(f[5], ""), g[3] if giver else "", giver))
        if world:
            lines.append("w\t")
        seen, uniq = set(), []
        for ln in lines:
            if ln not in seen:
                seen.add(ln)
                uniq.append(ln)
        if uniq:
            out[sp] = uniq
            for ln in uniq:
                kinds[ln[0]] = kinds.get(ln[0], 0) + 1
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write("--------------------------------------------------\n")
        fh.write("-- WeintCodex :: Berufe - Herkunft aus einer dritten Sammlung (1.1.2.0)\n")
        fh.write("--------------------------------------------------\n")
        fh.write("-- ERZEUGT von .github/scripts/import_wt_recipesources.py - nicht von Hand\n")
        fh.write("-- aendern. Herkunft (nur fuer Betreuer): What's Training? - Recipe Sources\n")
        fh.write("-- 12.0.0, Teil Camelot (Forever), MIT, nur Daten. Art `community`.\n")
        fh.write("-- Nur Rezepte des Bestands, zu denen data/professions_nf.lua keine Herkunft\n")
        fh.write("-- kennt. Zeilen wie P.NF_SRC (Haendler ohne Preis, Gegner ohne Chance).\n")
        fh.write("-- Gelesen von modules/professions.lua (PRO.NFSources, nach Naowh).\n")
        fh.write("--------------------------------------------------\n\n")
        fh.write("local P = WeintCodex.ProfessionData\nif not P then return end\n\nP.WT_SRC = {\n")
        for sp in sorted(out):
            body = "\\n".join(ln.replace("\\", "\\\\").replace('"', '\\"') for ln in out[sp]).replace("\t", "\\t")
            fh.write('    [%d] = "%s",\n' % (sp, body))
        fh.write("}\n")
    print("%d Rezepte mit Herkunft, die Naowh nicht kennt: %s -> %s" % (len(out), kinds, os.path.relpath(OUT, ROOT)))


if __name__ == "__main__":
    main()
