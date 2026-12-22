#!/usr/bin/env python3
"""Vorschau eines Fensters als Bild (siehe render.lua).

    python3 .github/preview/render.py <Szene> <Bild.png> [Massstab]

<Szene> = Name einer Datei in .github/preview/scenes/ (ohne .lua) oder ein Pfad.
Braucht lua5.1 und Pillow. Kein Bildschirmfoto: Bilder des Spiels fehlen (grau).
"""
import json, math, os, re, subprocess, sys, tempfile
from functools import lru_cache
from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
FONTS = os.path.join(ROOT, "media", "fonts")
FALLBACK = "IBMPlexSans-Regular.ttf"


def metrics(path):
    chars = list(range(32, 384)) + [0x2013, 0x2014, 0x2018, 0x2019, 0x201A, 0x201C, 0x201D, 0x201E, 0x2022, 0x2026, 0x20AC,
                                    0x2190, 0x2191, 0x2192, 0x2193, 0x25A0, 0x25CF, 0x2713, 0x2212, 0x00D7]
    with open(path, "w", encoding="utf-8") as f:
        f.write("return {\n")
        for name in sorted(os.listdir(FONTS)):
            if name.endswith(".ttf"):
                ft = ImageFont.truetype(os.path.join(FONTS, name), 200, layout_engine=ImageFont.Layout.BASIC)
                f.write('["%s"]={%s},\n' % (name[:-4], ",".join("[%d]=%.4f" % (c, ft.getlength(chr(c)) / 200) for c in chars)))
        f.write("}\n")


@lru_cache(None)
def font(name, px):
    p = os.path.join(FONTS, name)
    return ImageFont.truetype(p if os.path.exists(p) else os.path.join(FONTS, FALLBACK), max(1, round(px * 4) / 4), layout_engine=ImageFont.Layout.BASIC)


@lru_cache(None)
def texture(name):
    """Bild des Addons oder None (Bild des Spiels)."""
    n = name.replace("\\", "/")
    m = re.search(r"AddOns/WeintCodex/(.*)$", n, re.I)
    if m:
        base = os.path.join(ROOT, m.group(1))
        for ext in ("", ".tga", ".blp", ".png"):
            if os.path.isfile(base + ext):
                return Image.open(base + ext).convert("RGBA")
        return "FEHLT"
    # Kacheln des Spiels nur, wenn jemand einen eigenen Ordner nennt (TILES).
    if n.isdigit() and os.environ.get("TILES"):
        f = os.path.join(os.environ["TILES"], n + ".blp")
        if os.path.isfile(f):
            return Image.open(f).convert("RGBA")
    if re.search(r"WHITE8X8", n, re.I):
        return "WHITE"
    return None


def tint(im, c):
    if not c:
        return im
    r, g, b, a = im.split()
    f = lambda ch, k: ch.point(lambda v: min(255, int(v * k)))
    return Image.merge("RGBA", (f(r, c[0]), f(g, c[1]), f(b, c[2]), f(a, c[3])))


def gradient(w, h, g):
    d, lo, hi = g
    n = 64
    s = Image.new("RGBA", (n, 1) if d == "HORIZONTAL" else (1, n))
    for i in range(n):
        t = i / (n - 1)
        c = tuple(int(255 * max(0, min(1, lo[k] + (hi[k] - lo[k]) * t))) for k in range(4))
        s.putpixel((i, 0) if d == "HORIZONTAL" else (0, n - 1 - i), c)
    return s.resize((w, h), Image.BILINEAR)


def sliced(im, m, w, h, k):
    M = max(1, int(m * k)); M = min(M, w // 2, h // 2)
    out = Image.new("RGBA", (w, h)); W, H = im.size
    for sx0, sx1, dx0, dx1 in ((0, m, 0, M), (m, W - m, M, w - M), (W - m, W, w - M, w)):
        for sy0, sy1, dy0, dy1 in ((0, m, 0, M), (m, H - m, M, h - M), (H - m, H, h - M, h)):
            if dx1 > dx0 and dy1 > dy0:
                out.paste(im.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.BILINEAR), (dx0, dy0))
    return out


TOK = re.compile(r"\|c([0-9a-fA-F]{8})|\|cn[\w_]+:|\|r|\|H.*?\|h|\|h|\|T.*?\|t|\|A.*?\|a|\|n|\|\|", re.S)


def runs(text, base):
    """[(Zeichen, Farbe)]"""
    out, col, i = [], base, 0
    for m in TOK.finditer(text):
        out += [(c, col) for c in text[i:m.start()]]
        t = m.group(0)
        if m.group(1):
            col = tuple(int(m.group(1)[k:k + 2], 16) for k in (2, 4, 6)) + (base[3],)
        elif t == "|r":
            col = base
        elif t in ("|n",):
            out.append(("\n", col))
        elif t == "||":
            out.append(("|", col))
        elif t[:2] in ("|T", "|A"):
            out.append((" ", col))
        i = m.end()
    return out + [(c, col) for c in text[i:]]


def draw_text(canvas, row, x, y, w, h, k, alpha, clipbox):
    ft = font(row["font"], row["size"] * k)
    c = row["color"]
    base = tuple(int(255 * min(1, max(0, v))) for v in c[:3]) + (int(255 * c[3] * alpha),)
    rs = runs(row["text"], base)
    lines, cur = [], []
    def width(l): return ft.getlength("".join(ch for ch, _ in l))
    words, word = [], []
    for ch, col in rs + [("\n", base)]:
        if ch in " \n":
            words.append((word, ch)); word = []
        else:
            word.append((ch, col))
    sep = [(" ", base)]
    for wd, end in words:
        t = cur + (sep if cur else []) + wd
        if row["wrap"] and not row.get("nat") and cur and width(t) > w + 1.5:
            lines.append(cur); cur = list(wd)
        else:
            cur = t
        if end == "\n":
            lines.append(cur); cur = []
    lh = row["lh"] * k
    if row.get("nat"):
        w = max([w] + [width(l) for l in lines])
    maxl = max(1, int((h + lh * 0.35) / lh))
    cut = False
    if len(lines) > maxl:
        lines, cut = lines[:maxl], True
    for i, l in enumerate(lines):
        if width(l) > w * 1.03 + 2 or (cut and i == len(lines) - 1):
            while l and width(l + [("…", base)]) > w:
                l.pop()
            l.append(("…", base))
    th = len(lines) * lh
    ty = y if row["jv"] == "TOP" else (y + h - th if row["jv"] == "BOTTOM" else y + (h - th) / 2)
    layer = Image.new("RGBA", canvas.size)
    d = ImageDraw.Draw(layer)
    for l in lines:
        lw = width(l)
        tx = x if row["jh"] == "LEFT" else (x + w - lw if row["jh"] == "RIGHT" else x + (w - lw) / 2)
        j = 0
        while j < len(l):
            e = j
            while e < len(l) and l[e][1] == l[j][1]:
                e += 1
            s = "".join(ch for ch, _ in l[j:e])
            d.text((tx, ty + lh * 0.46), s, font=ft, fill=l[j][1], anchor="lm")
            tx += ft.getlength(s); j = e
        ty += lh
    if clipbox:
        mask = Image.new("L", canvas.size); ImageDraw.Draw(mask).rectangle(clipbox, fill=255)
        layer.putalpha(ImageChops.multiply(layer.getchannel("A"), mask))
    canvas.alpha_composite(layer)


def paint(data, out, k, bg=(24, 26, 30)):
    L, B, W, H = data["root"]
    im = Image.new("RGBA", (round(W * k), round(H * k)), bg + (255,))
    missing, over = set(), []
    for row in sorted(data["rows"], key=lambda r: r["z"]):
        l, b, w, h = row["r"]
        x0, y0 = (l - L) * k, (B + H - b - h) * k
        x1, y1 = x0 + w * k, y0 + h * k
        clip = None
        if "clip" in row:
            cl, cb, cw, ch = row["clip"]
            if cw <= 0 or ch <= 0:
                continue
            clip = [round((cl - L) * k), round((B + H - cb - ch) * k), round((cl - L + cw) * k) - 1, round((B + H - cb) * k) - 1]
        if "text" in row:
            draw_text(im, row, x0, y0, w * k, h * k, k, row["a"], clip)
            continue
        X0, Y0 = round(x0), round(y0)
        pw, ph = max(1, round(x1) - X0), max(1, round(y1) - Y0)
        if pw > 6000 or ph > 6000 or X0 > im.width or Y0 > im.height or X0 + pw < 0 or Y0 + ph < 0:
            continue
        if "fill" in row:
            c = row["fill"]
            t = Image.new("RGBA", (pw, ph), tuple(int(255 * min(1, max(0, v))) for v in c))
        else:
            tex = texture(row.get("tex", "WHITE8X8"))
            if tex == "FEHLT":
                missing.add(row["tex"]); continue
            if tex is None:
                t = Image.new("RGBA", (pw, ph), (58, 60, 68, 255))
                if pw > 8 and ph > 8:
                    ImageDraw.Draw(t).rectangle([0, 0, pw - 1, ph - 1], outline=(84, 88, 98, 255))
            elif tex == "WHITE":
                t = Image.new("RGBA", (pw, ph), (255, 255, 255, 255))
            else:
                src = tex
                tc = row.get("tc")
                if tc and len(tc) == 8:
                    tc = [tc[0], tc[4], tc[1], tc[3]]
                if tc and len(tc) == 4:
                    a0, a1, b0, b1 = tc
                    box = [min(a0, a1) * tex.width, min(b0, b1) * tex.height, max(a0, a1) * tex.width, max(b0, b1) * tex.height]
                    if box[2] - box[0] >= 1 and box[3] - box[1] >= 1:
                        src = tex.crop([round(v) for v in box])
                    if a0 > a1: src = src.transpose(Image.FLIP_LEFT_RIGHT)
                    if b0 > b1: src = src.transpose(Image.FLIP_TOP_BOTTOM)
                if row.get("slice"):
                    t = sliced(src, int(row["slice"]), pw, ph, k)
                else:
                    t = src.resize((pw, ph), Image.LANCZOS)
                if row.get("rot"):
                    t = t.rotate(math.degrees(row["rot"]), Image.BICUBIC)
                if row.get("desat"):
                    a = t.getchannel("A"); t = t.convert("L").convert("RGBA"); t.putalpha(a)
        if "grad" in row:
            t = ImageChops.multiply(t, gradient(pw, ph, row["grad"]))
        t = tint(t, row.get("vc"))
        if row["a"] < 1:
            t.putalpha(t.getchannel("A").point(lambda v: int(v * row["a"])))
        box = (X0, Y0)
        if clip:
            cx0, cy0, cx1, cy1 = max(X0, clip[0]), max(Y0, clip[1]), min(X0 + pw, clip[2] + 1), min(Y0 + ph, clip[3] + 1)
            if cx1 <= cx0 or cy1 <= cy0:
                continue
            t = t.crop((cx0 - X0, cy0 - Y0, cx1 - X0, cy1 - Y0)); box = (cx0, cy0)
        layer = Image.new("RGBA", im.size); layer.paste(t, box)
        if row.get("blend") == "ADD":
            a = layer.getchannel("A")
            add = Image.merge("RGB", [ImageChops.multiply(ch, a) for ch in layer.split()[:3]])
            im = ImageChops.add(im.convert("RGB"), add).convert("RGBA")
        else:
            im.alpha_composite(layer)
    im.convert("RGB").save(out)
    for m in sorted(missing):
        print("  Bild fehlt:", m)


def main():
    scene, out = sys.argv[1], sys.argv[2]
    k = float(sys.argv[3]) if len(sys.argv) > 3 else 1.5
    if not os.path.exists(scene):
        scene = os.path.join(HERE, "scenes", scene + ".lua")
    with tempfile.TemporaryDirectory() as tmp:
        m, j = os.path.join(tmp, "m.lua"), os.path.join(tmp, "o.json")
        metrics(m)
        r = subprocess.run(["lua5.1", os.path.join(HERE, "render.lua"), ROOT, scene, j, m], capture_output=True, text=True)
        print((r.stdout + r.stderr).strip()[-2500:])
        if r.returncode:
            sys.exit(1)
        paint(json.load(open(j, encoding="utf-8", errors="replace")), out, k)


if __name__ == "__main__":
    main()
