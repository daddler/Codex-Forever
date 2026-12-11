#!/usr/bin/env python3
"""Schloss an gesperrten Eintraegen der Spalte (media/icons/nav_lock.tga), 1.1.5.0.

Wunsch des Besitzers: "Endgame immer da mit einem Schloss, und erst
offen, wenn man 60 ist". Gezeichnet wie die Spaltensymbole (siehe
make_nav_endgame.py): weisse Flaeche mit Alpha, 128 x 128, TGA 32 Bit,
Ursprung unten links - die Farbe setzt der Code. Buegel als halber Ring,
Koerper mit runden Ecken, Schluesselloch ausgespart. Eigenes Bild, kein
Material des Spiels.

    python3 .github/scripts/make_nav_lock.py
"""
import math
import os
import struct

N, SS = 128, 4
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "media", "icons", "nav_lock.tga")


def rounded(x, y, x0, y0, x1, y1, r):
    if not (x0 <= x <= x1 and y0 <= y <= y1):
        return False
    cx = min(max(x, x0 + r), x1 - r)
    cy = min(max(y, y0 + r), y1 - r)
    return (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def inside(x, y):
    # y waechst nach unten (0 oben)
    body = rounded(x, y, 22, 58, 106, 120, 12)
    # Buegel: Ring um (64, 58), aussen 34, innen 21, nur obere Haelfte
    # plus gerade Schenkel bis in den Koerper.
    d = math.hypot(x - 64, y - 58)
    shackle = (21 <= d <= 34 and y <= 58) or ((30 <= x <= 43 or 85 <= x <= 98) and 58 <= y <= 64)
    keyhole = math.hypot(x - 64, y - 82) <= 9 or (59 <= x <= 69 and 82 <= y <= 104)
    return (body and not keyhole) or shackle


def main():
    px = bytearray()
    for row in range(N):
        y_top = N - 1 - row          # TGA: unterste Zeile zuerst
        for x in range(N):
            hit = 0
            for sy in range(SS):
                for sx in range(SS):
                    if inside(x + (sx + 0.5) / SS, y_top + (sy + 0.5) / SS):
                        hit += 1
            a = round(255 * hit / (SS * SS))
            px += bytes((255, 255, 255, a))
    head = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, N, N, 32, 8)
    with open(OUT, "wb") as fh:
        fh.write(head + px)
    print(OUT)


if __name__ == "__main__":
    main()
