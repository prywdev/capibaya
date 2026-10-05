"""Genera la decoracion de los cuartos y los iconos de la comida especial.

Uso:  python tools/gen_decor.py
Salida: assets/ui/decor/<id>.png  (tira horizontal de N cuadros, ver Catalog.DECOR)
        assets/ui/icons/{v220,chocolate,jabon,batido,paint}.png  (16x16)

En el juego cada adorno se dibuja al doble de tamano, como el capibara.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

from gen_assets import (BROWN, BROWN_D, BROWN_DD, BROWN_L, SAND, CREAM, RED, RED_D, PINK, PINK_D,
                        BLUE, BLUE_D, PURPLE, YELLOW, GOLD, GOLD_D, ORANGE, GREEN, GREEN_D, GREEN_L,
                        GRAY, GRAY_D, GRAY_L, PLAT, NIGHT, WHITE, new, outline, px)

ROOT = Path(__file__).resolve().parent.parent
DECOR = ROOT / "assets" / "ui" / "decor"
ICONS = ROOT / "assets" / "ui" / "icons"
CLEAR = (0, 0, 0, 0)
GLOW = (0xFF, 0xF0, 0xA0, 255)
CYAN = (0x7F, 0xF0, 0xFF, 255)


def strip(w, h, frames, draw):
    """Llama draw(d, img, f) por cada cuadro y arma la tira con contorno."""
    out = Image.new("RGBA", (w * frames, h), CLEAR)
    for f in range(frames):
        im = Image.new("RGBA", (w, h), CLEAR)
        draw(ImageDraw.Draw(im), im, f)
        out.alpha_composite(outline(im), (f * w, 0))
    return out


# ---------------------------------------------------------------- cuarto

def cuadro(d, im, f):
    d.rectangle((0, 0, 21, 17), fill=GOLD_D)
    d.rectangle((2, 2, 19, 15), fill=(0xB8, 0xE0, 0xFF, 255))
    d.rectangle((2, 11, 19, 15), fill=GREEN_L)
    # capibara pequeno
    d.ellipse((6, 7, 15, 13), fill=BROWN)
    d.rectangle((13, 6, 16, 10), fill=BROWN)
    d.point((15, 7), fill=NIGHT)
    d.point((12, 6), fill=BROWN_D)
    # brillo que recorre el marco
    x = 3 if f == 0 else 14
    d.line((x, 2, x + 3, 2), fill=WHITE)
    d.point((1 if f == 0 else 20, 1 if f == 0 else 16), fill=GLOW)


def lampara(d, im, f):
    if f == 1:
        d.ellipse((0, 0, 17, 14), fill=(0xFF, 0xF0, 0xA0, 90))
    d.polygon([(4, 2), (13, 2), (15, 10), (2, 10)], fill=PINK if f == 0 else (0xFF, 0xB0, 0xC8, 255))
    d.line((3, 9, 14, 9), fill=PINK_D)
    d.rectangle((8, 11, 9, 27), fill=GOLD_D)
    d.rectangle((4, 27, 13, 29), fill=GOLD_D)


def florero(d, im, f):
    for x, y, c in ((3, 3, PINK), (9, 1, GOLD), (14, 4, RED), (6, 0, WHITE)):
        d.line((x + 1, y + 3, 8, 11), fill=GREEN_D)
        d.ellipse((x - 1, y - 1, x + 3, y + 3), fill=c)
        d.point((x + 1, y + 1), fill=GOLD_D)
    d.polygon([(5, 11), (12, 11), (14, 18), (11, 21), (6, 21), (3, 18)], fill=BLUE)
    d.line((5, 15, 12, 15), fill=WHITE)


def reloj(d, im, f):
    d.rectangle((1, 0, 14, 33), fill=BROWN_D)
    d.rectangle((3, 2, 12, 11), fill=CREAM)
    d.line((7, 6, 7, 3), fill=NIGHT)
    d.line((7, 6, 10, 6), fill=NIGHT)
    d.rectangle((4, 14, 11, 29), fill=(0x4A, 0x30, 0x1E, 255))
    ang = [-0.45, 0.0, 0.45, 0.0][f]
    ex, ey = 7.5 + math.sin(ang) * 10, 15 + math.cos(ang) * 10
    d.line((7, 15, ex, ey), fill=GOLD_D)
    d.ellipse((ex - 2, ey - 2, ex + 2, ey + 2), fill=GOLD)
    d.rectangle((0, 32, 15, 33), fill=BROWN_DD)


def alfombra(d, im, f):
    d.ellipse((0, 0, 79, 13), fill=BLUE_D)
    d.ellipse((4, 2, 75, 11), fill=BLUE)
    d.ellipse((14, 4, 65, 9), fill=CREAM)
    for i in range(6):
        x = 8 + i * 13 + (6 if f else 0)
        if 6 < x < 72:
            d.point((x, 3), fill=GOLD)
            d.point((x, 10), fill=GOLD)


# ---------------------------------------------------------------- jardin / playa

def girasol(d, im, f):
    d.line((8, 12, 8, 31), fill=GREEN_D, width=2)
    d.ellipse((9, 18, 15, 22), fill=GREEN)
    d.ellipse((1, 22, 7, 26), fill=GREEN)
    for a in range(0, 360, 45):
        x, y = 8 + math.cos(math.radians(a)) * 5, 7 + math.sin(math.radians(a)) * 5
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=YELLOW)
    d.ellipse((5, 4, 11, 10), fill=BROWN_D)
    d.point((7, 6), fill=BROWN_L)


def fuente(d, im, f):
    d.ellipse((0, 18, 31, 27), fill=GRAY)
    d.ellipse((2, 19, 29, 25), fill=BLUE)
    d.rectangle((13, 8, 18, 22), fill=GRAY_L)
    d.ellipse((8, 6, 23, 11), fill=GRAY_L)
    d.ellipse((10, 7, 21, 9), fill=BLUE)
    # chorros que suben y caen
    h = [0, 2, 1][f]
    d.line((15, 6 - h, 15, 1 - h if h else 2), fill=CYAN)
    for side, k in ((-1, f), (1, (f + 1) % 3)):
        x = 15 + side * (8 + k * 2)
        d.arc((min(15, x), 3 - h, max(15, x) + 4, 17), 180 if side < 0 else 270, 270 if side < 0 else 360,
              fill=CYAN)
        d.point((x, 20), fill=WHITE)


def mariposas(d, im, f):
    for (x, y, c) in ((6, 9, PINK), (21, 4, GOLD), (27, 12, BLUE)):
        if f == 0:
            d.ellipse((x - 4, y - 3, x - 1, y + 1), fill=c)
            d.ellipse((x + 1, y - 3, x + 4, y + 1), fill=c)
        else:
            d.ellipse((x - 2, y - 2, x - 1, y + 1), fill=c)
            d.ellipse((x + 1, y - 2, x + 2, y + 1), fill=c)
        d.line((x, y - 2, x, y + 2), fill=NIGHT)


def farol(d, im, f):
    d.rectangle((4, 9, 6, 31), fill=GRAY_D)
    d.rectangle((1, 30, 9, 31), fill=GRAY_D)
    d.rectangle((1, 1, 9, 9), fill=GRAY_D)
    d.rectangle((2, 2, 8, 8), fill=GLOW if f == 0 else GOLD)
    d.point((4, 4), fill=WHITE)
    d.polygon([(0, 1), (10, 1), (5, -3)], fill=GRAY_D)


def mantel(d, im, f):
    d.polygon([(6, 0), (58, 0), (64, 11), (0, 11)], fill=WHITE)
    for i in range(0, 64, 8):
        d.polygon([(6 + i * 52 // 64, 0), (6 + (i + 4) * 52 // 64, 0), (i + 4, 11), (i, 11)], fill=RED)
    d.ellipse((24, 2, 32, 6), fill=GOLD_D)
    d.rectangle((38, 2, 42, 6), fill=PINK)


def palmera(d, im, f):
    for i in range(10):
        x = 14 + int(math.sin(i / 3) * 3)
        d.rectangle((x, 16 + i * 3, x + 4, 18 + i * 3), fill=BROWN if i % 2 else BROWN_D)
    for a, ln in ((200, 15), (235, 14), (270, 10), (305, 14), (340, 15)):
        ex, ey = 16 + math.cos(math.radians(a)) * ln, 14 + math.sin(math.radians(a)) * ln * 0.7
        d.line((16, 14, ex, ey + 6), fill=GREEN, width=3)
    d.ellipse((13, 13, 17, 17), fill=BROWN_DD)
    d.ellipse((17, 15, 21, 19), fill=BROWN_DD)


def castillo(d, im, f):
    d.rectangle((2, 10, 21, 21), fill=SAND)
    d.rectangle((0, 6, 6, 21), fill=SAND)
    d.rectangle((17, 6, 23, 21), fill=SAND)
    for x in (0, 4, 17, 21):
        d.rectangle((x, 4, x + 1, 6), fill=SAND)
    d.rectangle((9, 15, 14, 21), fill=BROWN_L)
    d.line((20, 4, 20, -1 + 2), fill=BROWN_D)
    if f == 0:
        d.polygon([(20, 1), (24, 2), (20, 4)], fill=RED)
    else:
        d.polygon([(20, 1), (23, 3), (20, 4)], fill=RED)


def cometa(d, im, f):
    d.polygon([(9, 0), (17, 8), (9, 18), (1, 8)], fill=RED)
    d.polygon([(9, 0), (17, 8), (9, 8)], fill=GOLD)
    d.polygon([(1, 8), (9, 18), (9, 8)], fill=GOLD)
    for i in range(5):
        x = 9 + (int(math.sin(i + f * 1.5) * 2))
        d.point((x, 20 + i * 2), fill=BLUE)
        d.point((x + 1, 20 + i * 2), fill=PINK)


def toalla(d, im, f):
    d.rectangle((0, 0, 49, 11), fill=WHITE)
    for i, c in enumerate((BLUE, PINK, GOLD, BLUE, PINK)):
        d.rectangle((4 + i * 9, 0, 7 + i * 9, 11), fill=c)


# ---------------------------------------------------------------- termas

def linterna(d, im, f):
    d.line((6, 0, 6, 2), fill=NIGHT)
    d.ellipse((0, 2, 12, 17), fill=RED if f == 0 else (0xF0, 0x5A, 0x5A, 255))
    d.line((1, 7, 11, 7), fill=RED_D)
    d.line((1, 12, 11, 12), fill=RED_D)
    d.rectangle((3, 2, 9, 3), fill=NIGHT)
    d.rectangle((3, 16, 9, 17), fill=NIGHT)
    if f == 1:
        d.point((4, 9), fill=GLOW)


def bambu(d, im, f):
    for x, top in ((2, 4), (8, 0), (13, 8)):
        d.rectangle((x, top, x + 2, 39), fill=GREEN)
        for y in range(top + 6, 39, 8):
            d.line((x, y, x + 2, y), fill=GREEN_D)
        d.line((x + 3, top + 3, x + 6, top), fill=GREEN_L, width=2)


def bonsai(d, im, f):
    d.rectangle((3, 17, 18, 21), fill=BLUE_D)
    d.line((4, 21, 17, 21), fill=NIGHT)
    d.line((10, 17, 9, 11), fill=BROWN_D, width=2)
    d.line((9, 12, 14, 8), fill=BROWN_D)
    d.ellipse((1, 4, 11, 11), fill=GREEN)
    d.ellipse((10, 2, 19, 9), fill=GREEN)
    d.ellipse((4, 3, 8, 6), fill=GREEN_L)


def patito_agua(d, im, f):
    d.ellipse((0, 5, 13, 12), fill=YELLOW)
    d.ellipse((7, 0, 13, 6), fill=YELLOW)
    d.polygon([(13, 3), (16, 4), (13, 5)], fill=ORANGE)
    d.point((11, 2), fill=NIGHT)
    d.line((2, 8, 6, 8), fill=GOLD_D)


# ---------------------------------------------------------------- disco

def bola_espejos(d, im, f):
    d.line((10, 0, 10, 5), fill=GRAY_L)
    d.ellipse((1, 5, 20, 24), fill=GRAY_L)
    for y in range(7, 24, 4):
        d.line((2, y, 19, y), fill=GRAY)
    for x in range(3 + f, 20, 4):
        d.line((x, 6, x, 23), fill=GRAY)
    sx = 4 + f * 4
    d.rectangle((sx, 9, sx + 2, 11), fill=WHITE)
    d.point((sx + 6 if sx < 12 else sx - 8, 17), fill=CYAN)


def neon(d, im, f):
    d.rectangle((0, 0, 37, 15), fill=NIGHT)
    on = f == 0
    c1 = PINK if on else PINK_D
    c2 = CYAN if on else BLUE_D
    # corazon
    d.ellipse((3, 3, 8, 8), outline=c1)
    d.ellipse((7, 3, 12, 8), outline=c1)
    d.line((3, 7, 7, 12), fill=c1)
    d.line((12, 7, 8, 12), fill=c1)
    # nota musical
    d.line((20, 3, 20, 10), fill=c2)
    d.line((20, 3, 30, 2), fill=c2)
    d.line((30, 2, 30, 9), fill=c2)
    d.ellipse((17, 9, 21, 12), outline=c2)
    d.ellipse((27, 8, 31, 11), outline=c2)


def parlante(d, im, f):
    d.rectangle((0, 0, 15, 25), fill=(0x30, 0x2C, 0x48, 255))
    d.ellipse((3, 3, 12, 12), fill=GRAY_D)
    d.ellipse((6, 6, 9, 9), fill=PURPLE)
    d.ellipse((4, 15, 11, 22), fill=GRAY_D)
    d.ellipse((6, 17, 9, 20), fill=PURPLE)


def luces(d, im, f):
    d.line((8, 4, 8, 29), fill=GRAY_D)
    d.rectangle((3, 28, 13, 29), fill=GRAY_D)
    cols = [RED, GOLD, BLUE, GREEN_L, PINK]
    pts = [(2, 6), (8, 2), (14, 6), (3, 12), (13, 12)]
    for i, (x, y) in enumerate(pts):
        lit = (i + f) % 3 == 0
        c = cols[i]
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=c if lit else tuple(v // 2 for v in c[:3]) + (255,))
        if lit:
            d.point((x - 1, y - 1), fill=WHITE)
    d.line((2, 6, 8, 2), fill=NIGHT)
    d.line((8, 2, 14, 6), fill=NIGHT)


def pista(d, im, f):
    cols = [PINK, BLUE, GOLD, GREEN_L, PURPLE]
    for i in range(10):
        for j in range(2):
            c = cols[(i + j + f * 2) % len(cols)]
            d.rectangle((i * 7, j * 7, i * 7 + 6, j * 7 + 6), fill=c)
    d.rectangle((0, 0, 69, 13), outline=NIGHT)


DECOR_ART = {
    # id: (ancho, alto, cuadros, funcion) -- los cuadros deben coincidir con Catalog.DECOR
    "cuadro": (22, 18, 2, cuadro), "lampara": (18, 30, 2, lampara), "florero": (18, 22, 1, florero),
    "reloj": (16, 34, 4, reloj), "alfombra": (80, 14, 2, alfombra), "girasol": (16, 32, 1, girasol),
    "fuente": (32, 28, 3, fuente), "mariposas": (32, 16, 2, mariposas), "farol": (11, 32, 2, farol),
    "mantel": (65, 12, 1, mantel), "palmera": (34, 46, 1, palmera), "castillo": (25, 22, 2, castillo),
    "cometa": (19, 30, 2, cometa), "toalla": (50, 12, 1, toalla), "linterna": (13, 18, 2, linterna),
    "bambu": (20, 40, 1, bambu), "bonsai": (21, 22, 1, bonsai), "patito_agua": (17, 13, 1, patito_agua),
    "bola_espejos": (22, 25, 4, bola_espejos), "neon": (38, 16, 2, neon), "parlante": (16, 26, 1, parlante),
    "luces": (17, 30, 3, luces), "pista": (70, 14, 2, pista),
}


# ---------------------------------------------------------------- iconos 16x16

def icon_v220():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((4, 2, 11, 14), fill=BLUE_D)
    d.rectangle((4, 2, 11, 3), fill=GRAY_L)
    d.rectangle((4, 13, 11, 14), fill=GRAY_L)
    d.polygon([(8, 4), (10, 4), (8, 8), (10, 8), (6, 12), (7, 9), (5, 9)], fill=YELLOW)
    px(im, [(5, 5), (5, 6), (5, 7)], BLUE)
    return outline(im)


def icon_chocolate():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((2, 3, 13, 12), fill=BROWN_DD)
    for x in (2, 6, 10):
        for y in (3, 8):
            d.rectangle((x + 1, y + 1, x + 2, y + 2), fill=BROWN_D)
    d.polygon([(2, 9), (13, 6), (13, 12), (2, 12)], fill=RED)
    d.line((2, 10, 13, 7), fill=GOLD)
    return outline(im)


def icon_jabon():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((4, 6, 11, 14), fill=PINK)
    d.rectangle((6, 3, 9, 5), fill=WHITE)
    d.line((9, 3, 12, 3), fill=WHITE)
    d.rectangle((5, 9, 10, 11), fill=CREAM)
    d.ellipse((10, 0, 14, 4), outline=BLUE)
    d.ellipse((1, 2, 4, 5), outline=BLUE)
    return outline(im)


def icon_batido():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(3, 5), (12, 5), (10, 14), (5, 14)], fill=PINK)
    d.ellipse((3, 2, 12, 7), fill=CREAM)
    d.line((9, 4, 12, 0), fill=RED)
    d.point((6, 3), fill=RED)
    px(im, [(5, 7), (5, 8)], WHITE)
    return outline(im)


def icon_paint():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((2, 2, 11, 6), fill=PINK)
    d.line((2, 3, 11, 3), fill=WHITE)
    d.rectangle((12, 3, 13, 8), fill=GRAY_D)
    d.line((13, 8, 7, 9), fill=GRAY_D)
    d.rectangle((6, 9, 8, 14), fill=BROWN_D)
    return outline(im)


def main():
    DECOR.mkdir(parents=True, exist_ok=True)
    for name, (w, h, frames, fn) in DECOR_ART.items():
        strip(w, h, frames, fn).save(DECOR / f"{name}.png")
    for name, fn in {"v220": icon_v220, "chocolate": icon_chocolate, "jabon": icon_jabon,
                     "batido": icon_batido, "paint": icon_paint}.items():
        fn().save(ICONS / f"{name}.png")
    print(f"{len(DECOR_ART)} adornos generados en", DECOR)


if __name__ == "__main__":
    main()
