#!/usr/bin/env python3
"""Bilder der Flugspiele (ui/flightgames.lua), seit 1.1.16.0.

Alles eigene Zeichnungen, 4-fach gezeichnet und verkleinert:

  suit_heart/diamond/spade/club  Farbsymbole fuer Solitaer und Mahjong,
                                 weiss mit leichter Schattierung (im Spiel
                                 eingefaerbt)
  card_face, card_back           Karte mit runden Ecken (92 x 128 von
                                 128 x 128 genutzt); die Rueckseite grau,
                                 im Spiel im Akzent eingefaerbt
  race_body, race_detail         Wagen von hinten: Karosserie grau (wird
                                 eingefaerbt), Scheiben/Lichter/Reifen fest
  race_coin, race_oil, race_post Muenze, Oelfleck, Leitpfosten
  race_far, race_near            Bergkette und Huegel, waagerecht kachelbar
  feather                        Feder der Huehnerjagd
  rune1..4                       Zeichen der Runenfolge

    pip install pillow
    python3 .github/scripts/make_flightgames_media.py
"""
import math
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "media", "ui")
SS = 4


def canvas(w, h):
    return Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))


def done(img, w, h, name):
    img.resize((w, h), Image.LANCZOS).save(os.path.join(OUT, name + ".tga"))


def vgrad(w, h, top, bottom):
    """Senkrechter Verlauf als Graubild (L) der Groesse w x h."""
    g = Image.new("L", (w, h))
    px = g.load()
    for y in range(h):
        v = int(top + (bottom - top) * y / max(1, h - 1))
        for x in range(w):
            px[x, y] = v
    return g


def shaded(mask, top=255, bottom=200):
    """Weisse Flaeche in der Form von mask, oben heller als unten."""
    w, h = mask.size
    g = vgrad(w, h, top, bottom)
    img = Image.merge("RGBA", (g, g, g, mask))
    return img


# ---------------------------------------------------------------- Farben

def heart(d, cx, cy, r):
    d.ellipse([cx - r, cy - r * 0.9, cx, cy + r * 0.1], fill=255)
    d.ellipse([cx, cy - r * 0.9, cx + r, cy + r * 0.1], fill=255)
    d.polygon([(cx - r * 0.97, cy - r * 0.25), (cx + r * 0.97, cy - r * 0.25), (cx, cy + r * 1.05)], fill=255)
    # Naht zwischen den Boegen schliessen (sonst ein Punkt in der Mitte)
    d.rectangle([cx - r * 0.3, cy - r * 0.55, cx + r * 0.3, cy + r * 0.1], fill=255)


def suits():
    n = 64 * SS
    c, r = n / 2, n * 0.34
    shapes = {}
    m = Image.new("L", (n, n), 0)
    heart(ImageDraw.Draw(m), c, c, r)
    shapes["heart"] = m
    m = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(m)
    pts = []
    for i in range(64):
        a = 2 * math.pi * i / 64
        x, y = math.cos(a), math.sin(a)
        # Raute mit leicht nach innen gebogenen Seiten
        k = 1 / (abs(x) ** 0.85 + abs(y) ** 0.85) ** (1 / 0.85)
        pts.append((c + x * k * r * 0.82, c + y * k * r * 1.12))
    d.polygon(pts, fill=255)
    shapes["diamond"] = m
    m = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(m)
    heart(d, c, c + r * 0.05, r)
    m = m.transpose(Image.FLIP_TOP_BOTTOM)
    d = ImageDraw.Draw(m)
    d.polygon([(c, c + r * 0.3), (c - r * 0.42, c + r * 1.15), (c + r * 0.42, c + r * 1.15)], fill=255)
    shapes["spade"] = m
    m = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(m)
    q = r * 0.5
    d.ellipse([c - q, c - r - 0.0 * q, c + q, c - r + 2 * q], fill=255)
    d.ellipse([c - r * 1.02, c - q * 0.55, c - r * 1.02 + 2 * q, c + q * 1.45], fill=255)
    d.ellipse([c + r * 1.02 - 2 * q, c - q * 0.55, c + r * 1.02, c + q * 1.45], fill=255)
    d.ellipse([c - q * 0.7, c - q * 0.6, c + q * 0.7, c + q * 0.8], fill=255)
    d.polygon([(c, c), (c - r * 0.42, c + r * 1.15), (c + r * 0.42, c + r * 1.15)], fill=255)
    shapes["club"] = m
    for name, mask in shapes.items():
        img = shaded(mask, 255, 205)
        img.resize((64, 64), Image.LANCZOS).save(os.path.join(OUT, "suit_" + name + ".tga"))


# ---------------------------------------------------------------- Karten

def rounded(w, h, x0, y0, x1, y1, rad, fill=255):
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle([x0, y0, x1, y1], radius=rad, fill=fill)
    return m


def cards():
    n = 128 * SS
    cw = 92 * SS
    rad = 9 * SS
    # Vorderseite: fast weiss, oben heller, feiner grauer Rand
    m = rounded(n, n, 0, 0, cw - 1, n - 1, rad)
    face = shaded(m, 255, 236)
    edge = rounded(n, n, 0, 0, cw - 1, n - 1, rad)
    inner = rounded(n, n, SS * 1.5, SS * 1.5, cw - 1 - SS * 1.5, n - 1 - SS * 1.5, rad - SS)
    ring = ImageChops.subtract(edge, inner)
    border = Image.new("RGBA", (n, n), (150, 140, 125, 0))
    border.putalpha(ring)
    face = Image.alpha_composite(face, border)
    face.resize((128, 128), Image.LANCZOS).save(os.path.join(OUT, "card_face.tga"))
    # Rueckseite: grau (im Spiel eingefaerbt), Rahmen innen, Rautengitter
    back = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    base = shaded(m, 150, 105)
    back = Image.alpha_composite(back, base)
    pat = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(pat)
    step = 11 * SS
    for k in range(-n, 2 * n, step):
        d.line([(k, 0), (k + n, n)], fill=255, width=SS)
        d.line([(k, n), (k + n, 0)], fill=255, width=SS)
    frame = rounded(n, n, 7 * SS, 7 * SS, cw - 1 - 7 * SS, n - 1 - 7 * SS, rad - 3 * SS)
    pat = ImageChops.multiply(pat, frame)
    lines = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    lines.putalpha(pat.point(lambda v: v * 70 // 255))
    back = Image.alpha_composite(back, lines)
    fr_out = rounded(n, n, 5 * SS, 5 * SS, cw - 1 - 5 * SS, n - 1 - 5 * SS, rad - 2 * SS)
    fr_in = rounded(n, n, 6.5 * SS, 6.5 * SS, cw - 1 - 6.5 * SS, n - 1 - 6.5 * SS, rad - 3 * SS)
    fr = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    fr.putalpha(ImageChops.subtract(fr_out, fr_in).point(lambda v: v * 150 // 255))
    back = Image.alpha_composite(back, fr)
    # Zeichen in der Mitte: Raute mit Punkt
    em = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(em)
    cx, cy, rr = cw / 2, n / 2, 16 * SS
    d.polygon([(cx, cy - rr), (cx + rr * 0.7, cy), (cx, cy + rr), (cx - rr * 0.7, cy)], fill=200)
    d.polygon([(cx, cy - rr * 0.55), (cx + rr * 0.38, cy), (cx, cy + rr * 0.55), (cx - rr * 0.38, cy)], fill=0)
    d.ellipse([cx - 2.5 * SS, cy - 2.5 * SS, cx + 2.5 * SS, cy + 2.5 * SS], fill=230)
    emi = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    emi.putalpha(em)
    back = Image.alpha_composite(back, emi)
    edge2 = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    edge2.putalpha(ring.point(lambda v: v * 160 // 255))
    back = Image.alpha_composite(back, edge2)
    back.resize((128, 128), Image.LANCZOS).save(os.path.join(OUT, "card_back.tga"))


# ---------------------------------------------------------------- Rennen

def car():
    w, h = 128 * SS, 64 * SS
    s = SS
    body = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(body)
    d.rounded_rectangle([4 * s, 24 * s, 124 * s, 54 * s], radius=10 * s, fill=255)
    d.polygon([(30 * s, 5 * s), (98 * s, 5 * s), (112 * s, 28 * s), (16 * s, 28 * s)], fill=255)
    d.rounded_rectangle([28 * s, 3 * s, 100 * s, 12 * s], radius=5 * s, fill=255)
    shade = vgrad(w, h, 255, 150)
    img = Image.merge("RGBA", (shade, shade, shade, body))
    # Glanzkante oben auf der Karosserie, dunkle Falz unten
    hl = Image.new("RGBA", (w, h), (255, 255, 255, 0))
    hd = ImageDraw.Draw(hl)
    hd.rounded_rectangle([10 * s, 26 * s, 118 * s, 30 * s], radius=2 * s, fill=(255, 255, 255, 90))
    hd.line([(8 * s, 44 * s), (120 * s, 44 * s)], fill=(0, 0, 0, 70), width=2 * s)
    img = Image.alpha_composite(img, hl)
    a = img.getchannel("A")
    img.putalpha(ImageChops.multiply(a, body))
    done(img, 128, 64, "race_body")
    # Fest gefaerbt: Reifen, Scheibe, Lichter, Stossstange, Kennzeichen
    det = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(det)
    d.rounded_rectangle([8 * s, 46 * s, 30 * s, 63 * s], radius=4 * s, fill=(18, 18, 20, 255))
    d.rounded_rectangle([98 * s, 46 * s, 120 * s, 63 * s], radius=4 * s, fill=(18, 18, 20, 255))
    glass = Image.new("L", (w, h), 0)
    ImageDraw.Draw(glass).polygon([(35 * s, 9 * s), (93 * s, 9 * s), (104 * s, 25 * s), (24 * s, 25 * s)], fill=255)
    gg = vgrad(w, h, 70, 25)
    gimg = Image.merge("RGBA", (gg.point(lambda v: v * 6 // 10), gg.point(lambda v: v * 7 // 10), gg, glass))
    det = Image.alpha_composite(det, gimg)
    d = ImageDraw.Draw(det)
    d.polygon([(44 * s, 10 * s), (54 * s, 10 * s), (40 * s, 24 * s), (30 * s, 24 * s)], fill=(255, 255, 255, 40))
    for x0 in (9, 95):
        d.rounded_rectangle([x0 * s, 31 * s, (x0 + 24) * s, 39 * s], radius=3 * s, fill=(150, 20, 20, 255))
        d.rounded_rectangle([(x0 + 3) * s, 33 * s, (x0 + 21) * s, 37 * s], radius=2 * s, fill=(255, 70, 55, 255))
    d.rounded_rectangle([16 * s, 47 * s, 112 * s, 53 * s], radius=3 * s, fill=(28, 28, 32, 230))
    d.rounded_rectangle([52 * s, 39 * s, 76 * s, 45 * s], radius=1 * s, fill=(225, 225, 215, 255))
    done(det, 128, 64, "race_detail")


def coin():
    n = 64 * SS
    c = n / 2
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([2 * SS, 2 * SS, n - 2 * SS, n - 2 * SS], fill=(170, 110, 20, 255))
    d.ellipse([5 * SS, 5 * SS, n - 5 * SS, n - 5 * SS], fill=(250, 200, 60, 255))
    d.ellipse([11 * SS, 11 * SS, n - 11 * SS, n - 11 * SS], fill=(225, 165, 35, 255))
    pts = []
    for i in range(10):
        r = (15 if i % 2 == 0 else 6.5) * SS
        a = -math.pi / 2 + math.pi * i / 5
        pts.append((c + r * math.cos(a), c + r * math.sin(a)))
    d.polygon(pts, fill=(255, 225, 110, 255))
    gl = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(gl).ellipse([14 * SS, 9 * SS, 34 * SS, 20 * SS], fill=(255, 255, 255, 150))
    gl = gl.filter(ImageFilter.GaussianBlur(3 * SS))
    img = Image.alpha_composite(img, gl)
    done(img, 64, 64, "race_coin")


def oil():
    w, h = 128 * SS, 64 * SS
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    for (x, y, rx, ry) in ((64, 32, 50, 20), (36, 30, 26, 15), (92, 36, 28, 14), (70, 22, 24, 12)):
        d.ellipse([(x - rx) * SS, (y - ry) * SS, (x + rx) * SS, (y + ry) * SS], fill=255)
    m = m.filter(ImageFilter.GaussianBlur(2 * SS))
    img = Image.new("RGBA", (w, h), (10, 10, 14, 0))
    img.putalpha(m.point(lambda v: min(255, v * 235 // 255)))
    sheen = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sheen)
    sd.ellipse([40 * SS, 18 * SS, 80 * SS, 28 * SS], fill=(120, 90, 200, 80))
    sd.ellipse([62 * SS, 26 * SS, 100 * SS, 36 * SS], fill=(60, 170, 170, 60))
    sheen = sheen.filter(ImageFilter.GaussianBlur(3 * SS))
    sa = ImageChops.multiply(sheen.getchannel("A"), m)
    sheen.putalpha(sa)
    img = Image.alpha_composite(img, sheen)
    done(img, 128, 64, "race_oil")


def post():
    w, h = 16 * SS, 64 * SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([4 * SS, 6 * SS, 12 * SS, 63 * SS], radius=2 * SS, fill=(235, 235, 230, 255))
    d.rectangle([4 * SS, 6 * SS, 12 * SS, 18 * SS], fill=(30, 30, 32, 255))
    d.rounded_rectangle([5.5 * SS, 9 * SS, 10.5 * SS, 15 * SS], radius=1 * SS, fill=(255, 150, 40, 255))
    d.rectangle([4 * SS, 6 * SS, 6 * SS, 63 * SS], fill=(255, 255, 255, 255))
    done(img, 16, 64, "race_post")


def ridge(w, h, waves, base, peaks=False):
    img = Image.new("L", (w, h), 0)
    px = img.load()
    for x in range(w):
        t = 2 * math.pi * x / w
        y = base
        for (k, amp, ph) in waves:
            if peaks:
                # spitze Gipfel: |sin| umgedreht (kachelbar, ganze Perioden)
                y += amp * (1 - 2 * abs(math.sin(k * t / 2 + ph)))
            else:
                y += amp * math.sin(k * t + ph)
        top = max(0, min(h - 1, int(h - y)))
        for yy in range(top, h):
            px[x, yy] = 255
    return img


def hills():
    w, h = 512 * SS, 128 * SS
    far = ridge(w, h, [(4, 26 * SS, 0.3), (6, 12 * SS, 1.1), (14, 4 * SS, 0.4), (30, 1.5 * SS, 2.1)], 62 * SS, peaks=True)
    g = vgrad(w, h, 255, 200)
    img = Image.merge("RGBA", (g, g, g, far))
    done(img, 512, 128, "race_far")
    near = ridge(w, h, [(3, 8 * SS, 1.1), (7, 5 * SS, 0.2), (13, 2 * SS, 1.4)], 32 * SS)
    img = Image.merge("RGBA", (g, g, g, near))
    done(img, 512, 128, "race_near")


# ---------------------------------------------------------------- Huhn, Runen

def feather():
    n = 64 * SS
    m = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(m)
    pts = []
    for i in range(41):
        t = i / 40
        x = n / 2 + math.sin(t * math.pi) * 11 * SS + (t - 0.5) * 6 * SS
        y = 4 * SS + t * 54 * SS
        pts.append((x, y))
    for i in range(40, -1, -1):
        t = i / 40
        x = n / 2 - math.sin(t * math.pi) * 9 * SS + (t - 0.5) * 6 * SS
        y = 4 * SS + t * 54 * SS
        pts.append((x, y))
    d.polygon(pts, fill=255)
    img = shaded(m, 255, 215)
    dd = ImageDraw.Draw(img)
    dd.line([(n / 2 - 3 * SS, 6 * SS), (n / 2 + 3 * SS, 62 * SS)], fill=(170, 170, 170, 255), width=SS)
    done(img, 64, 64, "feather")


RUNES = [
    [((32, 52), (32, 12)), ((32, 12), (20, 26)), ((32, 12), (44, 26)), ((32, 34), (44, 44))],
    [((22, 10), (40, 28)), ((40, 28), (24, 36)), ((24, 36), (42, 54))],
    [((32, 10), (48, 32)), ((48, 32), (32, 54)), ((32, 54), (16, 32)), ((16, 32), (32, 10)), ((32, 18), (32, 46))],
    [((16, 14), (48, 50)), ((48, 14), (16, 50)), ((14, 32), (50, 32))],
]


def runes():
    n = 64 * SS
    for i, lines in enumerate(RUNES, 1):
        m = Image.new("L", (n, n), 0)
        d = ImageDraw.Draw(m)
        for (a, b) in lines:
            d.line([(a[0] * SS, a[1] * SS), (b[0] * SS, b[1] * SS)], fill=255, width=5 * SS, joint="curve")
            for p in (a, b):
                d.ellipse([p[0] * SS - 2.5 * SS, p[1] * SS - 2.5 * SS, p[0] * SS + 2.5 * SS, p[1] * SS + 2.5 * SS], fill=255)
        glow = m.filter(ImageFilter.GaussianBlur(4 * SS)).point(lambda v: v * 150 // 255)
        a = ImageChops.lighter(m, glow)
        img = Image.new("RGBA", (n, n), (255, 255, 255, 0))
        img.putalpha(a)
        done(img, 64, 64, "rune%d" % i)


def main():
    os.makedirs(OUT, exist_ok=True)
    suits()
    cards()
    car()
    coin()
    oil()
    post()
    hills()
    feather()
    runes()


if __name__ == "__main__":
    main()
