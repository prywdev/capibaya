"""Genera los assets pixel art de UI que no vienen en references/.

Uso:  python tools/gen_assets.py
Salida: assets/ui/icons/*.png (16x16), assets/ui/fx/*.png (8x8),
        assets/ui/box_*.png (64x64), assets/ui/bg/*.png (480x270).

Todo se dibuja con la paleta del capibara y se le agrega el contorno
oscuro (#3b2417) automaticamente, igual que los sprites originales.
Los archivos se pueden reemplazar por arte hecho en Aseprite manteniendo
nombre y tamano.
"""
from pathlib import Path
import math
import random

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
UI = ROOT / "assets" / "ui"

# Paleta (extraida de capibara_sheet.png / capibara_items.png)
K = (0x3B, 0x24, 0x17, 255)  # contorno
BROWN = (0xA8, 0x6B, 0x3C, 255)
BROWN_D = (0x8A, 0x55, 0x30, 255)
BROWN_DD = (0x6E, 0x41, 0x26, 255)
BROWN_L = (0xC4, 0x8A, 0x52, 255)
SAND = (0xDC, 0xAE, 0x78, 255)
CREAM = (0xFF, 0xF3, 0xD6, 255)
RED = (0xD6, 0x3C, 0x3C, 255)
RED_D = (0x9E, 0x2A, 0x2A, 255)
PINK = (0xFF, 0x7F, 0xA8, 255)
PINK_D = (0xD0, 0x4F, 0x7F, 255)
BLUE = (0x6F, 0xB7, 0xFF, 255)
BLUE_D = (0x3A, 0x78, 0xC8, 255)
PURPLE = (0x6A, 0x4A, 0xB0, 255)
YELLOW = (0xFF, 0xC9, 0x3C, 255)
GOLD = (0xFF, 0xD2, 0x3F, 255)
GOLD_D = (0xE0, 0x9A, 0x1F, 255)
ORANGE = (0xF2, 0x95, 0x2E, 255)
GREEN = (0x5B, 0xB0, 0x4A, 255)
GREEN_D = (0x3A, 0x7A, 0x32, 255)
GREEN_L = (0xA8, 0xE0, 0x7A, 255)
GRAY = (0x9A, 0x9A, 0xA8, 255)
GRAY_D = (0x6A, 0x6A, 0x7A, 255)
GRAY_L = (0xD0, 0xD0, 0xDC, 255)
PLAT = (0xCF, 0xE8, 0xFF, 255)
PLAT_D = (0x8F, 0xB8, 0xE0, 255)
NIGHT = (0x22, 0x20, 0x34, 255)
WHITE = (0xFF, 0xFF, 0xFF, 255)


def new(w=16, h=16):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def outline(img, color=K):
    """Agrega un contorno de 1px (4-vecindad) alrededor de los pixeles opacos."""
    w, h = img.size
    src = img.load()
    out = img.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] != 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] != 0 and src[nx, ny] != color:
                    dst[x, y] = color
                    break
    return out


def px(img, pts, color):
    for p in pts:
        img.putpixel(p, color)


def save(img, rel):
    path = UI / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)


# ---------------------------------------------------------------- iconos 16x16

def icon_heart(fill=RED, shine=CREAM):
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((2, 3, 8, 9), fill=fill)
    d.ellipse((7, 3, 13, 9), fill=fill)
    d.polygon([(2, 7), (13, 7), (8, 13), (7, 13)], fill=fill)
    px(im, [(4, 5), (4, 6), (5, 5)], shine)
    return outline(im)


def icon_bolt():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(8, 1), (12, 1), (9, 6), (12, 6), (5, 15), (6, 9), (3, 9)], fill=YELLOW)
    px(im, [(8, 2), (7, 4)], CREAM)
    return outline(im)


def icon_drop():
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((3, 6, 12, 14), fill=BLUE)
    d.polygon([(7, 1), (8, 1), (12, 9), (3, 9)], fill=BLUE)
    d.arc((3, 6, 12, 14), 20, 120, fill=BLUE_D)
    px(im, [(5, 8), (5, 9), (5, 10), (6, 7)], CREAM)
    return outline(im)


def icon_moon():
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((2, 2, 13, 13), fill=GOLD)
    d.ellipse((6, 0, 15, 10), fill=(0, 0, 0, 0))
    px(im, [(4, 8), (5, 10)], CREAM)
    im = outline(im)
    # "z" pequena
    px(im, [(11, 10), (12, 10), (13, 10), (12, 11), (11, 12), (12, 12), (13, 12)], BLUE)
    return im


def icon_note():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((6, 2, 13, 3), fill=PURPLE)
    d.rectangle((6, 2, 7, 11), fill=PURPLE)
    d.rectangle((12, 2, 13, 10), fill=PURPLE)
    d.ellipse((2, 9, 7, 13), fill=PURPLE)
    d.ellipse((8, 8, 13, 12), fill=PURPLE)
    px(im, [(3, 10), (9, 9)], (0xB0, 0x98, 0xF0, 255))
    return outline(im)


def icon_bubbles():
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((1, 5, 10, 14), fill=BLUE)
    d.ellipse((9, 2, 14, 7), fill=BLUE)
    d.ellipse((10, 10, 13, 13), fill=BLUE)
    d.ellipse((2, 6, 9, 13), fill=(0xB8, 0xDC, 0xFF, 255))
    px(im, [(3, 8), (4, 7), (10, 3), (11, 11)], WHITE)
    return outline(im)


def icon_bag():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((2, 6, 13, 14), fill=ORANGE)
    d.rectangle((2, 6, 13, 7), fill=GOLD_D)
    d.arc((4, 1, 11, 10), 180, 360, fill=K)
    d.arc((5, 2, 10, 9), 180, 360, fill=K)
    px(im, [(7, 10), (8, 10), (7, 11), (8, 11)], CREAM)
    return outline(im)


def icon_shirt():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(4, 2), (6, 2), (8, 4), (9, 2), (11, 2), (15, 6), (13, 8), (12, 7),
               (12, 14), (3, 14), (3, 7), (2, 8), (0, 6)], fill=PINK)
    d.line((7, 3, 8, 4), fill=PINK_D)
    px(im, [(5, 6), (5, 7)], CREAM)
    return outline(im)


def icon_gamepad():
    im = new()
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((1, 4, 14, 12), radius=3, fill=GRAY_L)
    d.rectangle((3, 7, 6, 8), fill=K)
    d.rectangle((4, 6, 5, 9), fill=K)
    px(im, [(10, 6), (11, 6)], RED)
    px(im, [(12, 8), (13, 8)], BLUE_D)
    return outline(im)


def icon_coin():
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((2, 2, 13, 13), fill=GOLD)
    d.ellipse((4, 4, 11, 11), outline=GOLD_D)
    d.rectangle((7, 5, 8, 10), fill=GOLD_D)
    px(im, [(4, 6), (5, 4)], CREAM)
    return outline(im)


def icon_trophy(main=PLAT, shade=PLAT_D):
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((4, 2, 11, 7), fill=main)
    d.ellipse((4, 4, 11, 10), fill=main)
    d.arc((1, 3, 6, 8), 90, 270, fill=shade)
    d.arc((9, 3, 14, 8), 270, 90, fill=shade)
    d.rectangle((7, 10, 8, 12), fill=shade)
    d.rectangle((4, 12, 11, 14), fill=shade)
    px(im, [(5, 3), (5, 4), (5, 5)], WHITE)
    return outline(im)


def icon_star(fill=GOLD):
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(7, 1), (8, 1), (10, 6), (15, 6), (11, 9), (13, 14), (8, 11), (7, 11),
               (2, 14), (4, 9), (0, 6), (5, 6)], fill=fill)
    return outline(im)


def icon_arrow(direction, fill):
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(7, 1), (8, 1), (14, 7), (14, 8), (10, 8), (10, 14), (5, 14), (5, 8), (1, 8), (1, 7)],
              fill=fill)
    px(im, [(7, 3), (6, 4), (6, 9), (6, 10)], CREAM)
    im = outline(im)
    rot = {"up": 0, "left": 90, "down": 180, "right": 270}[direction]
    return im.rotate(rot)


def icon_lock():
    im = new()
    d = ImageDraw.Draw(im)
    d.arc((4, 1, 11, 10), 180, 360, fill=GRAY_D, width=2)
    d.rectangle((4, 5, 5, 7), fill=GRAY_D)
    d.rectangle((10, 5, 11, 7), fill=GRAY_D)
    d.rectangle((2, 7, 13, 14), fill=GOLD)
    d.rectangle((7, 9, 8, 12), fill=K)
    return outline(im)


def icon_check():
    im = new()
    d = ImageDraw.Draw(im)
    d.line((2, 8, 6, 12), fill=GREEN, width=3)
    d.line((6, 12, 13, 3), fill=GREEN, width=3)
    return outline(im)


def icon_cross():
    im = new()
    d = ImageDraw.Draw(im)
    d.line((3, 3, 12, 12), fill=RED, width=3)
    d.line((3, 12, 12, 3), fill=RED, width=3)
    return outline(im)


def icon_back():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(1, 7), (7, 1), (7, 5), (14, 5), (14, 10), (7, 10), (7, 14)], fill=SAND)
    return outline(im)


def icon_sun():
    im = new()
    d = ImageDraw.Draw(im)
    for a, b in (((7, 0), (8, 15)), ((0, 7), (15, 8))):
        d.rectangle((*a, *b), fill=ORANGE)
    d.line((2, 2, 13, 13), fill=ORANGE, width=2)
    d.line((2, 13, 13, 2), fill=ORANGE, width=2)
    d.ellipse((3, 3, 12, 12), fill=GOLD)
    return outline(im)


def icon_rock():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(3, 6), (6, 3), (11, 3), (14, 7), (13, 12), (9, 14), (4, 13), (2, 10)], fill=GRAY)
    d.polygon([(9, 14), (13, 12), (14, 9), (10, 11)], fill=GRAY_D)
    px(im, [(6, 5), (5, 6)], GRAY_L)
    return outline(im)


def icon_duck():
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((1, 7, 13, 14), fill=YELLOW)
    d.ellipse((7, 2, 13, 8), fill=YELLOW)
    d.rectangle((13, 5, 15, 6), fill=ORANGE)
    d.arc((3, 8, 9, 12), 0, 180, fill=GOLD_D)
    px(im, [(11, 4)], K)
    px(im, [(9, 3)], CREAM)
    return outline(im)


def icon_balloon():
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((3, 0, 12, 10), fill=BLUE)
    d.polygon([(7, 10), (8, 10), (9, 12), (6, 12)], fill=BLUE_D)
    px(im, [(5, 2), (5, 3), (6, 2)], WHITE)
    im = outline(im)
    px(im, [(8, 13), (7, 14), (8, 15)], K)
    return im


def icon_yarn():
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((1, 2, 13, 14), fill=PINK)
    d.arc((2, 3, 10, 13), 280, 80, fill=PINK_D)
    d.arc((4, 2, 14, 12), 120, 230, fill=PINK_D)
    d.line((4, 5, 10, 11), fill=PINK_D)
    im = outline(im)
    px(im, [(13, 12), (14, 13), (15, 13)], PINK_D)
    return im


def icon_zzz():
    im = new()
    for ox, oy, s in ((1, 8, 5), (7, 4, 4), (11, 1, 3)):
        for i in range(s):
            im.putpixel((ox + i, oy), BLUE)
            im.putpixel((ox + i, oy + s - 1), BLUE)
            im.putpixel((ox + s - 1 - i, oy + i), BLUE)
    return outline(im)


def icon_hourglass():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((3, 1, 12, 2), fill=BROWN)
    d.rectangle((3, 13, 12, 14), fill=BROWN)
    d.polygon([(4, 3), (11, 3), (8, 8), (7, 8)], fill=CREAM)
    d.polygon([(7, 8), (8, 8), (11, 12), (4, 12)], fill=CREAM)
    d.polygon([(6, 10), (9, 10), (11, 12), (4, 12)], fill=GOLD)
    return outline(im)


def mood_face(kind):
    fills = {
        "muy_feliz": GREEN_L,
        "feliz": GOLD,
        "normal": SAND,
        "incomodo": ORANGE,
        "muy_incomodo": RED,
    }
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((1, 1, 14, 14), fill=fills[kind])
    im = outline(im)
    d = ImageDraw.Draw(im)
    px(im, [(4, 4), (5, 4)], CREAM)  # brillo
    if kind == "muy_feliz":
        px(im, [(4, 6), (5, 5), (6, 6), (9, 6), (10, 5), (11, 6)], K)
        d.rectangle((5, 9, 10, 9), fill=K)
        d.rectangle((5, 10, 10, 11), fill=RED_D)
        px(im, [(5, 11), (10, 11)], K)
        d.rectangle((6, 12, 9, 12), fill=K)
        px(im, [(3, 8), (12, 8)], PINK)
    elif kind == "feliz":
        px(im, [(5, 5), (5, 6), (10, 5), (10, 6)], K)
        px(im, [(4, 9), (11, 9)], K)
        d.rectangle((5, 10, 10, 10), fill=K)
        px(im, [(3, 8), (12, 8)], PINK)
    elif kind == "normal":
        px(im, [(5, 5), (5, 6), (10, 5), (10, 6)], K)
        d.rectangle((5, 10, 10, 10), fill=K)
    elif kind == "incomodo":
        px(im, [(4, 4), (5, 5), (11, 4), (10, 5)], K)  # cejas
        px(im, [(5, 6), (5, 7), (10, 6), (10, 7)], K)
        d.rectangle((6, 10, 9, 10), fill=K)
        px(im, [(5, 11), (10, 11)], K)
    else:
        px(im, [(4, 5), (6, 7), (4, 7), (6, 5), (5, 6)], K)  # ojos X
        px(im, [(9, 5), (11, 7), (9, 7), (11, 5), (10, 6)], K)
        px(im, [(5, 11), (6, 10), (7, 11), (8, 10), (9, 11), (10, 10)], K)
        px(im, [(3, 8), (3, 9)], BLUE)
    return im


# ------------------------------------------------------------------- fx 8x8

def fx_heart():
    im = new(8, 8)
    d = ImageDraw.Draw(im)
    d.rectangle((1, 1, 2, 2), fill=PINK)
    d.rectangle((4, 1, 5, 2), fill=PINK)
    d.polygon([(1, 3), (6, 3), (4, 5), (3, 5)], fill=PINK)
    d.rectangle((0, 2, 6, 3), fill=PINK)
    return outline(im)


def fx_star():
    im = new(8, 8)
    px(im, [(3, 0), (3, 1), (3, 2), (3, 4), (3, 5), (3, 6), (0, 3), (1, 3), (2, 3), (4, 3), (5, 3),
            (6, 3)], GOLD)
    px(im, [(3, 3)], WHITE)
    return im


def fx_bubble():
    im = new(8, 8)
    d = ImageDraw.Draw(im)
    d.ellipse((1, 1, 6, 6), outline=BLUE)
    px(im, [(3, 2)], WHITE)
    return im


def fx_note():
    im = new(8, 8)
    d = ImageDraw.Draw(im)
    d.rectangle((4, 0, 4, 5), fill=PURPLE)
    d.rectangle((5, 0, 6, 1), fill=PURPLE)
    d.ellipse((1, 4, 4, 7), fill=PURPLE)
    return im


def fx_dust():
    im = new(8, 8)
    d = ImageDraw.Draw(im)
    d.ellipse((1, 2, 6, 6), fill=CREAM)
    return im


# ----------------------------------------------------------------- caja 64x64

def box(open_=False):
    im = new(64, 64)
    d = ImageDraw.Draw(im)
    # sombra
    d.ellipse((10, 56, 54, 62), fill=(0, 0, 0, 60))
    body = new(64, 64)
    bd = ImageDraw.Draw(body)
    # frente
    bd.rectangle((12, 30, 51, 57), fill=BROWN_L)
    bd.rectangle((12, 30, 51, 32), fill=BROWN)
    bd.rectangle((46, 30, 51, 57), fill=BROWN)
    # agujeros de respiracion
    for x, y in ((18, 40), (24, 40), (18, 46)):
        bd.ellipse((x, y, x + 2, y + 2), fill=K)
    # cinta / mono
    bd.rectangle((30, 30, 33, 57), fill=PINK)
    bd.rectangle((32, 30, 33, 57), fill=PINK_D)
    if not open_:
        # tapa cerrada
        bd.rectangle((10, 24, 53, 31), fill=SAND)
        bd.rectangle((10, 29, 53, 31), fill=BROWN_L)
        bd.rectangle((30, 24, 33, 31), fill=PINK)
        # mono
        bd.polygon([(31, 23), (24, 17), (23, 23)], fill=PINK)
        bd.polygon([(32, 23), (39, 17), (40, 23)], fill=PINK)
        bd.rectangle((30, 21, 33, 24), fill=PINK_D)
        # signo ?
        q = [(39, 39), (40, 38), (41, 38), (42, 38), (43, 39), (43, 40), (42, 41), (41, 42), (41, 43),
             (41, 45)]
        px(body, q, CREAM)
    else:
        # solapas abiertas
        bd.polygon([(12, 30), (2, 20), (6, 17), (16, 28)], fill=SAND)
        bd.polygon([(51, 30), (61, 20), (57, 17), (47, 28)], fill=SAND)
        bd.rectangle((14, 28, 49, 30), fill=BROWN_DD)
    body = outline(body)
    im.alpha_composite(body)
    return im


# ------------------------------------------------------------ fondos 640x640
# Los fondos son cuadrados y se alinean abajo-centro: en horizontal (480x270)
# se ve la franja inferior y en vertical (270x480+) se ve mas pared/cielo.
# El "suelo" donde pisa el capibara queda a 56 px del borde inferior.
BW, BH = 640, 640
OX, OY = (BW - 480) // 2, BH - 270  # origen del diseno 480x270 original


def _o(*pts):
    """Desplaza coordenadas del diseno 480x270 al lienzo 640x640."""
    return tuple(v + (OX if i % 2 == 0 else OY) for i, v in enumerate(pts))


def bg_room():
    im = Image.new("RGBA", (BW, BH), (0xE8, 0xC9, 0xA0, 255))
    d = ImageDraw.Draw(im)
    for x in range(0, BW, 16):
        d.rectangle((x, 0, x + 7, OY + 190), fill=(0xE0, 0xBE, 0x92, 255))
    d.rectangle((0, OY - 160, BW, OY - 154), fill=BROWN_L)
    d.line((BW // 2, 0, BW // 2, OY - 60), fill=K)
    d.polygon([(BW // 2 - 20, OY - 40), (BW // 2 + 20, OY - 40), (BW // 2 + 10, OY - 60),
               (BW // 2 - 10, OY - 60)], fill=GOLD)
    d.rectangle(_o(48, 44, 143, 123), fill=CREAM)
    d.rectangle(_o(54, 50, 137, 117), fill=BLUE)
    d.rectangle(_o(54, 96, 137, 117), fill=(0x9F, 0xD0, 0xFF, 255))
    d.ellipse(_o(60, 58, 76, 66), fill=WHITE)
    d.ellipse(_o(70, 55, 88, 66), fill=WHITE)
    d.rectangle(_o(94, 50, 97, 117), fill=CREAM)
    d.rectangle(_o(54, 82, 137, 85), fill=CREAM)
    d.rectangle(_o(42, 122, 149, 127), fill=BROWN)
    d.rectangle(_o(356, 50, 411, 95), fill=BROWN)
    d.rectangle(_o(361, 55, 406, 90), fill=GREEN_L)
    d.polygon([_o(370, 82), _o(395, 62), _o(398, 66)], fill=ORANGE)
    d.rectangle(_o(394, 58, 398, 61), fill=GREEN)
    d.rectangle(_o(300, 112, 440, 116), fill=BROWN_D)
    d.rectangle(_o(312, 100, 323, 111), fill=RED_D)
    d.ellipse(_o(306, 84, 330, 102), fill=GREEN)
    d.ellipse(_o(312, 80, 324, 92), fill=GREEN_L)
    d.rectangle(_o(420, 96, 432, 111), fill=BLUE_D)
    d.rectangle(_o(400, 102, 414, 111), fill=GOLD)
    d.ellipse(_o(220, -70, 260, -30), fill=CREAM, outline=K, width=2)
    d.line(_o(240, -50, 240, -64), fill=K, width=2)
    d.line(_o(240, -50, 250, -50), fill=K, width=2)
    d.rectangle((0, OY + 186, BW, OY + 193), fill=BROWN_D)
    d.rectangle((0, OY + 194, BW, BH), fill=BROWN)
    for y in range(OY + 194, BH, 10):
        d.line((0, y, BW, y), fill=BROWN_D)
        off = 40 if (y // 10) % 2 else 0
        for x in range(off, BW, 80):
            d.line((x, y, x, y + 9), fill=BROWN_D)
    d.ellipse(_o(150, 206, 330, 248), fill=PINK_D)
    d.ellipse(_o(158, 210, 322, 244), fill=PINK)
    return im


def _sky(im):
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, BW, BH), fill=BLUE)
    bands = [(0x9F, 0xD0, 0xFF, 255), (0xB8, 0xDC, 0xFF, 255), (0xD4, 0xEA, 0xFF, 255)]
    for i, c in enumerate(bands):
        d.rectangle((0, OY + i * 40 - 20, BW, OY + 200), fill=c)
    rnd = random.Random(3)
    for _ in range(9):
        x, y = rnd.randrange(0, BW), rnd.randrange(20, OY + 90)
        d.ellipse((x, y, x + 40, y + 12), fill=WHITE)
        d.ellipse((x + 10, y - 6, x + 30, y + 8), fill=WHITE)
    return d


def bg_outdoor(flowers=False):
    im = Image.new("RGBA", (BW, BH), BLUE)
    d = _sky(im)
    d.ellipse(_o(-160, 160, 220, 320), fill=GREEN_L)
    d.ellipse(_o(180, 170, 640, 340), fill=(0x8F, 0xCC, 0x66, 255))
    for x in (40, 420):
        d.rectangle(_o(x + 12, 170, x + 20, 220), fill=BROWN_D)
        d.ellipse(_o(x - 6, 130, x + 38, 180), fill=GREEN)
        d.ellipse(_o(x + 2, 128, x + 26, 150), fill=GREEN_L)
    if flowers:
        for x in range(0, BW, 20):
            d.rectangle((x, OY + 178, x + 6, OY + 214), fill=CREAM)
        d.rectangle((0, OY + 186, BW, OY + 189), fill=CREAM)
        d.rectangle((0, OY + 202, BW, OY + 205), fill=CREAM)
    d.rectangle((0, OY + 214, BW, BH), fill=GREEN)
    for x in range(0, BW, 6):
        d.line((x, OY + 214, x + 2, OY + 210), fill=GREEN)
    d.rectangle((0, OY + 222, BW, BH), fill=(0x4E, 0x99, 0x40, 255) if flowers else GREEN_D)
    if flowers:
        rnd = random.Random(5)
        for _ in range(40):
            x, y = rnd.randrange(0, BW), rnd.randrange(OY + 224, BH - 4)
            c = rnd.choice([PINK, GOLD, WHITE, RED])
            d.rectangle((x - 1, y, x + 1, y + 2), fill=c)
            d.point((x, y + 1), fill=GOLD_D)
    return im


def bg_stage():
    im = Image.new("RGBA", (BW, BH), NIGHT)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, BW, OY + 24), fill=RED_D)
    for x in range(0, BW, 40):
        d.line((x + 20, 0, x + 20, OY + 20), fill=(0x7E, 0x20, 0x20, 255), width=3)
    for x in range(0, BW, 24):
        d.polygon([(x, OY + 24), (x + 24, OY + 24), (x + 12, OY + 34)], fill=RED_D)
    for x, c in ((OX + 80, PINK), (OX + 240, BLUE), (OX + 400, GOLD)):
        layer = Image.new("RGBA", (BW, BH), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon([(x - 6, OY + 30), (x + 6, OY + 30), (x + 70, OY + 214),
                                       (x - 70, OY + 214)], fill=(c[0], c[1], c[2], 40))
        im.alpha_composite(layer)
        d = ImageDraw.Draw(im)
        d.rectangle((x - 8, OY + 26, x + 8, OY + 34), fill=GRAY_D)
    d.rectangle((0, OY + 214, BW, BH), fill=PURPLE)
    for x in range(0, BW, 32):
        d.rectangle((x, OY + 214, x + 15, OY + 221), fill=(0x8A, 0x6A, 0xD0, 255))
    d.rectangle((0, OY + 222, BW, BH), fill=(0x4A, 0x32, 0x80, 255))
    return im


def bg_disco():
    im = Image.new("RGBA", (BW, BH), NIGHT)
    d = ImageDraw.Draw(im)
    rnd = random.Random(9)
    for _ in range(80):
        d.point((rnd.randrange(0, BW), rnd.randrange(0, OY + 180)), fill=rnd.choice([PINK, BLUE, GOLD, WHITE]))
    cx, cy = BW // 2, OY + 10
    d.line((cx, 0, cx, cy - 24), fill=GRAY_L)
    d.ellipse((cx - 24, cy - 24, cx + 24, cy + 24), fill=GRAY_L)
    for yy in range(cy - 24, cy + 24, 6):
        d.line((cx - 24, yy, cx + 24, yy), fill=GRAY)
    for xx in range(cx - 24, cx + 24, 6):
        d.line((xx, cy - 24, xx, cy + 24), fill=GRAY)
    d.rectangle((cx - 14, cy - 14, cx - 9, cy - 9), fill=WHITE)
    for x in (OX + 10, OX + 420):
        d.rectangle((x, OY + 130, x + 50, OY + 214), fill=(0x30, 0x2C, 0x48, 255))
        d.ellipse((x + 10, OY + 140, x + 40, OY + 170), fill=GRAY_D)
        d.ellipse((x + 15, OY + 178, x + 35, OY + 198), fill=GRAY_D)
    cols = [PINK, BLUE, GOLD, GREEN_L, PURPLE]
    for i, y in enumerate(range(OY + 214, BH, 18)):
        for j, x in enumerate(range(0, BW, 32)):
            d.rectangle((x, y, x + 31, y + 17), fill=cols[(i + j) % len(cols)])
            d.line((x, y, x + 31, y), fill=K)
            d.line((x, y, x, y + 17), fill=K)
    return im


def bg_beach():
    im = Image.new("RGBA", (BW, BH), BLUE)
    d = _sky(im)
    d.ellipse(_o(380, -60, 440, 0), fill=GOLD)
    d.rectangle((0, OY + 150, BW, OY + 200), fill=BLUE_D)
    for y in range(OY + 154, OY + 200, 8):
        for x in range((y // 8) % 2 * 12, BW, 24):
            d.line((x, y, x + 8, y), fill=BLUE)
    d.rectangle((0, OY + 202, BW, BH), fill=SAND)
    for x in range(0, BW, 16):
        d.ellipse((x, OY + 196, x + 18, OY + 206), fill=WHITE)
    rnd = random.Random(4)
    for _ in range(120):
        d.point((rnd.randrange(0, BW), rnd.randrange(OY + 208, BH)), fill=BROWN_L)
    x = OX + 400
    d.line((x, OY + 120, x + 6, OY + 214), fill=BROWN_D, width=3)
    d.pieslice((x - 50, OY + 96, x + 56, OY + 150), 180, 360, fill=RED)
    for a in range(180, 360, 36):
        d.pieslice((x - 50, OY + 96, x + 56, OY + 150), a, a + 18, fill=WHITE)
    d.rectangle(_o(40, 196, 70, 216), fill=GOLD_D)
    d.rectangle(_o(48, 186, 62, 196), fill=GOLD_D)
    return im


def bg_onsen():
    im = Image.new("RGBA", (BW, BH), (0x2E, 0x3A, 0x5C, 255))
    d = ImageDraw.Draw(im)
    sky = [(0x2E, 0x3A, 0x5C), (0x4A, 0x4A, 0x7A), (0x8A, 0x5A, 0x8A), (0xD0, 0x7A, 0x7A), (0xF2, 0xA0, 0x6A)]
    for i, c in enumerate(sky):
        d.rectangle((0, i * (OY + 130) // 5, BW, (i + 1) * (OY + 130) // 5), fill=(*c, 255))
    d.polygon([(0, OY + 130), (140, OY + 20), (300, OY + 130)], fill=(0x5A, 0x4A, 0x6A, 255))
    d.polygon([(220, OY + 130), (420, OY - 10), (640, OY + 130)], fill=(0x4A, 0x3A, 0x5A, 255))
    d.polygon([(380, OY + 22), (420, OY - 10), (460, OY + 22)], fill=WHITE)
    for x in (OX - 60, OX + 20, OX + 440, OX + 500):
        d.rectangle((x, OY - 40, x + 8, OY + 214), fill=GREEN)
        for y in range(OY - 40, OY + 214, 30):
            d.line((x, y, x + 8, y), fill=GREEN_D)
    d.rectangle((0, OY + 130, BW, BH), fill=GRAY_D)
    rnd = random.Random(2)
    for _ in range(80):
        x, y = rnd.randrange(0, BW), rnd.randrange(OY + 130, BH)
        d.ellipse((x, y, x + rnd.randrange(8, 20), y + rnd.randrange(5, 10)), fill=GRAY)
    cx = BW // 2
    d.ellipse((cx - 150, OY + 150, cx + 150, OY + 250), fill=GRAY)
    d.ellipse((cx - 138, OY + 158, cx + 138, OY + 244), fill=(0x6F, 0xC7, 0xE0, 255))
    d.ellipse((cx - 120, OY + 166, cx + 120, OY + 236), fill=(0x9F, 0xDF, 0xF0, 255))
    d.rectangle(_o(60, 150, 70, 214), fill=GRAY_L)
    d.rectangle(_o(52, 130, 78, 150), fill=GOLD)
    return im



def bg_river():
    """Rio para el minijuego del cocodrilo: orilla arriba, agua ancha y orilla abajo."""
    im = Image.new("RGBA", (BW, BH), BLUE)
    d = _sky(im)
    d.ellipse(_o(-160, 0, 220, 120), fill=GREEN_L)
    d.ellipse(_o(180, 10, 640, 140), fill=(0x8F, 0xCC, 0x66, 255))
    for x in range(-20, BW, 70):
        d.rectangle((x + 12, OY + 10, x + 18, OY + 50), fill=BROWN_D)
        d.ellipse((x, OY - 20, x + 30, OY + 20), fill=GREEN)
    # orilla superior
    d.rectangle((0, OY + 40, BW, OY + 62), fill=GREEN)
    d.rectangle((0, OY + 58, BW, OY + 64), fill=SAND)
    # agua
    d.rectangle((0, OY + 64, BW, OY + 262), fill=BLUE_D)
    rnd = random.Random(8)
    for _ in range(140):
        x, y = rnd.randrange(0, BW), rnd.randrange(OY + 68, OY + 258)
        d.line((x, y, x + rnd.randrange(4, 10), y), fill=BLUE)
    # juncos
    for x in range(10, BW, 90):
        for k in range(3):
            d.line((x + k * 3, OY + 64, x + k * 3 - 2, OY + 48), fill=GREEN_D, width=2)
    # orilla inferior
    d.rectangle((0, OY + 262, BW, BH), fill=SAND)
    d.rectangle((0, OY + 262, BW, OY + 264), fill=WHITE)
    return im



def bird_frames():
    """Garza 32x20, 2 frames (alas arriba / abajo), volando hacia la izquierda."""
    strip = new(64, 20)
    for f in range(2):
        im = new(32, 20)
        d = ImageDraw.Draw(im)
        d.ellipse((8, 8, 24, 14), fill=WHITE)          # cuerpo
        d.ellipse((3, 6, 10, 12), fill=WHITE)          # cabeza
        d.polygon([(3, 9), (0, 10), (3, 10)], fill=ORANGE)  # pico
        d.line((24, 11, 30, 12), fill=GRAY_L, width=2)  # cola/patas
        if f == 0:
            d.polygon([(12, 9), (20, 9), (22, 1), (16, 2)], fill=GRAY_L)
        else:
            d.polygon([(12, 12), (20, 12), (22, 19), (16, 18)], fill=GRAY_L)
        im = outline(im)
        px(im, [(5, 8)], K)
        strip.alpha_composite(im, (f * 32, 0))
    return strip


def onsen_front():
    """Agua delantera de la poza que tapa la parte baja del capibara (300x40)."""
    w, h = 300, 40
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((0, -40, w - 1, h - 1), fill=(0x9F, 0xDF, 0xF0, 215))
    d.rectangle((0, 0, w, 5), fill=(0, 0, 0, 0))
    d.rectangle((0, 5, w, 6), fill=(255, 255, 255, 180))
    for x in range(30, w - 30, 14):
        d.line((x, 14, x + 6, 14), fill=(255, 255, 255, 200))
    d.arc((0, -40, w - 1, h - 1), 15, 165, fill=GRAY, width=6)
    return im


def croc_frames():
    """Cocodrilo 48x24, 2 frames (boca cerrada / abierta), mirando a la derecha."""
    strip = new(96, 24)
    for f in range(2):
        im = new(48, 24)
        d = ImageDraw.Draw(im)
        d.polygon([(0, 14), (14, 10), (16, 18)], fill=GREEN)
        d.ellipse((10, 8, 34, 20), fill=GREEN)
        d.rectangle((14, 18, 18, 22), fill=GREEN_D)
        d.rectangle((26, 18, 30, 22), fill=GREEN_D)
        for x in range(14, 32, 4):
            d.rectangle((x, 8, x + 1, 9), fill=GREEN_D)
        if f == 0:
            d.rectangle((30, 10, 46, 16), fill=GREEN)
            for x in range(33, 46, 3):
                d.point((x, 16), fill=WHITE)
        else:
            d.polygon([(30, 10), (46, 3), (46, 7), (32, 13)], fill=GREEN)
            d.polygon([(30, 14), (46, 18), (46, 20), (30, 17)], fill=GREEN)
            d.polygon([(32, 13), (46, 7), (46, 18), (32, 15)], fill=RED_D)
        d.ellipse((28, 5, 33, 10), fill=GREEN_L)
        im = outline(im)
        px(im, [(31, 7)], K)
        strip.alpha_composite(im, (f * 48, 0))
    return strip


def icon_log():
    im = new(32, 16)
    d = ImageDraw.Draw(im)
    d.rectangle((4, 3, 27, 13), fill=BROWN)
    d.line((6, 6, 24, 6), fill=BROWN_D)
    d.line((8, 10, 22, 10), fill=BROWN_D)
    d.ellipse((24, 3, 31, 13), fill=SAND)
    d.ellipse((26, 6, 29, 10), outline=BROWN_L)
    d.ellipse((0, 3, 7, 13), fill=BROWN_D)
    return outline(im)


# ------------------------------------------------------------------ emojis

def emoji(kind):
    im = new()
    d = ImageDraw.Draw(im)
    d.ellipse((1, 1, 14, 14), fill=RED if kind == "angry" else GOLD)
    im = outline(im)
    d = ImageDraw.Draw(im)
    px(im, [(4, 3), (5, 3)], CREAM)
    if kind == "love":
        for cx in (5, 10):
            px(im, [(cx - 1, 5), (cx + 1, 5), (cx - 1, 6), (cx, 6), (cx + 1, 6), (cx, 7)], RED)
        d.arc((5, 7, 10, 11), 20, 160, fill=K)
    elif kind == "happy":
        px(im, [(4, 6), (5, 5), (6, 6), (9, 6), (10, 5), (11, 6)], K)
        d.rectangle((5, 9, 10, 9), fill=K)
        d.rectangle((5, 10, 10, 11), fill=RED_D)
        d.rectangle((6, 12, 9, 12), fill=K)
    elif kind == "sad":
        px(im, [(5, 6), (10, 6)], K)
        px(im, [(6, 11), (7, 10), (8, 10), (9, 11)], K)
        px(im, [(4, 8), (4, 9), (4, 10)], BLUE)
    elif kind == "tired":
        d.line((4, 6, 6, 6), fill=K)
        d.line((9, 6, 11, 6), fill=K)
        d.ellipse((6, 9, 9, 12), fill=K)
        px(im, [(12, 3), (12, 4), (13, 4)], BLUE)
    elif kind == "hungry":
        px(im, [(5, 5), (5, 6), (10, 5), (10, 6)], K)
        d.ellipse((5, 8, 10, 12), fill=RED_D)
        px(im, [(9, 12), (9, 13)], BLUE)
    elif kind == "full":
        px(im, [(4, 6), (5, 5), (6, 6), (9, 6), (10, 5), (11, 6)], K)
        d.arc((5, 7, 10, 11), 20, 160, fill=K)
        px(im, [(3, 8), (12, 8)], PINK)
    elif kind == "cool":
        d.rectangle((3, 5, 12, 7), fill=K)
        px(im, [(4, 5), (9, 5)], GRAY_L)
        d.arc((5, 7, 10, 11), 20, 160, fill=K)
    elif kind == "star":
        for cx in (5, 10):
            px(im, [(cx, 4), (cx - 1, 5), (cx, 5), (cx + 1, 5), (cx, 6)], ORANGE)
        d.rectangle((5, 9, 10, 9), fill=K)
        d.rectangle((5, 10, 10, 11), fill=RED_D)
    elif kind == "dirty":
        px(im, [(5, 6), (10, 6)], K)
        d.line((5, 10, 10, 10), fill=K)
        px(im, [(12, 9), (13, 8), (12, 7), (13, 6)], GREEN_D)
    elif kind == "angry":
        px(im, [(4, 4), (5, 5), (11, 4), (10, 5), (5, 6), (10, 6)], K)
        d.arc((5, 9, 10, 13), 200, 340, fill=K)
    elif kind == "sleepy":
        d.line((4, 7, 6, 7), fill=K)
        d.line((9, 7, 11, 7), fill=K)
        d.line((6, 10, 9, 10), fill=K)
    return im


# ------------------------------------------------------------- iconos extra

def icon_gear():
    im = new()
    d = ImageDraw.Draw(im)
    for a in range(0, 360, 45):
        x = 7.5 + 6 * math.cos(math.radians(a))
        y = 7.5 + 6 * math.sin(math.radians(a))
        d.rectangle((x - 1.5, y - 1.5, x + 1.5, y + 1.5), fill=GRAY_L)
    d.ellipse((2, 2, 13, 13), fill=GRAY_L)
    d.ellipse((5, 5, 10, 10), fill=(0, 0, 0, 0))
    return outline(im)


def icon_house():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(1, 7), (7, 1), (8, 1), (14, 7)], fill=RED)
    d.rectangle((3, 7, 12, 14), fill=CREAM)
    d.rectangle((6, 10, 9, 14), fill=BROWN)
    d.rectangle((10, 2, 11, 5), fill=RED_D)
    return outline(im)


def icon_pencil():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(2, 13), (3, 10), (11, 2), (14, 5), (6, 13)], fill=GOLD)
    d.polygon([(11, 2), (14, 5), (13, 6), (10, 3)], fill=PINK)
    d.polygon([(2, 13), (3, 10), (5, 12)], fill=SAND)
    return outline(im)


def icon_download():
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((6, 1, 9, 7), fill=GREEN)
    d.polygon([(3, 7), (12, 7), (8, 11), (7, 11)], fill=GREEN)
    d.rectangle((1, 12, 14, 14), fill=GRAY_L)
    return outline(im)


def icon_upload():
    im = new()
    d = ImageDraw.Draw(im)
    d.polygon([(3, 5), (12, 5), (8, 1), (7, 1)], fill=BLUE)
    d.rectangle((6, 5, 9, 10), fill=BLUE)
    d.rectangle((1, 12, 14, 14), fill=GRAY_L)
    return outline(im)


def icon_sound(on=True):
    im = new()
    d = ImageDraw.Draw(im)
    d.rectangle((1, 5, 4, 10), fill=GRAY_L)
    d.polygon([(4, 5), (8, 1), (8, 14), (4, 10)], fill=GRAY_L)
    im = outline(im)
    d = ImageDraw.Draw(im)
    if on:
        d.arc((7, 4, 12, 11), 300, 60, fill=BLUE_D)
        d.arc((7, 1, 15, 14), 300, 60, fill=BLUE_D)
    else:
        d.line((10, 5, 14, 10), fill=RED, width=2)
        d.line((10, 10, 14, 5), fill=RED, width=2)
    return im


def app_icon(size):
    """Icono de la app: el capibara feliz sobre fondo redondeado."""
    base = 64
    im = Image.new("RGBA", (base, base), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, base - 1, base - 1), radius=12, fill=GOLD_D)
    d.rounded_rectangle((2, 2, base - 3, base - 3), radius=10, fill=(0xFF, 0xE7, 0x8C, 255))
    d.ellipse((8, 46, 56, 56), fill=(0xF0, 0xC0, 0x50, 255))
    sheet = Image.open(ROOT / "assets" / "sprites" / "capibara_sheet.png").convert("RGBA")
    frame = sheet.crop((16 * 64, 0, 17 * 64, 64))
    pet = frame.crop(frame.getbbox())
    im.alpha_composite(pet, ((base - pet.width) // 2, 53 - pet.height))
    return im.resize((size, size), Image.NEAREST)



# ------------------------------------------------------- hoja del capibara

EAT_FRAMES = range(10, 16)  # animacion "comer" (ver capibara_sheet.json)
APPLE_COLORS = {(0xD6, 0x3C, 0x3C), (0x9E, 0x2A, 0x2A), (0x5B, 0xB0, 0x4A), (0x6B, 0x3F, 0x22),
                (0xFF, 0xF3, 0xD6)}


def clean_pet_sheet():
    """Copia la hoja original quitando la manzana de los frames de "comer".

    El juego dibuja encima el alimento real que se le da (Pet.set_food), asi que
    la manzana pintada en el sprite haria que siempre se viera una manzana.
    """
    sheet = Image.open(ROOT / "references" / "capibara_sheet.png").convert("RGBA")
    px_ = sheet.load()
    ink = K[:3]
    for f in EAT_FRAMES:
        ox = f * 64
        region = [(x, y) for y in range(42, 60) for x in range(ox + 52, ox + 64)]
        # 1) pixeles de la manzana
        for x, y in region:
            if px_[x, y][3] and px_[x, y][:3] in APPLE_COLORS:
                px_[x, y] = (0, 0, 0, 0)
        # 2) contorno que quedo suelto (no toca el cuerpo del capibara)
        body = lambda c: c[3] and c[:3] != ink
        for x, y in region:
            if px_[x, y][3] and px_[x, y][:3] == ink:
                near_body = any(body(px_[x + dx, y + dy]) for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                                if 0 <= x + dx < sheet.width and 0 <= y + dy < 64)
                if not near_body:
                    px_[x, y] = (0, 0, 0, 0)
    out = ROOT / "assets" / "sprites" / "capibara_sheet.png"
    sheet.save(out)


def main():
    clean_pet_sheet()
    icons = {
        "heart": icon_heart(),
        "bolt": icon_bolt(),
        "drop": icon_drop(),
        "moon": icon_moon(),
        "sun": icon_sun(),
        "note": icon_note(),
        "bubbles": icon_bubbles(),
        "bag": icon_bag(),
        "shirt": icon_shirt(),
        "gamepad": icon_gamepad(),
        "coin": icon_coin(),
        "trophy": icon_trophy(),
        "star": icon_star(),
        "arrow_left": icon_arrow("left", PINK),
        "arrow_down": icon_arrow("down", BLUE),
        "arrow_up": icon_arrow("up", GREEN_L),
        "arrow_right": icon_arrow("right", GOLD),
        "lock": icon_lock(),
        "check": icon_check(),
        "cross": icon_cross(),
        "back": icon_back(),
        "rock": icon_rock(),
        "patito": icon_duck(),
        "globo": icon_balloon(),
        "estambre": icon_yarn(),
        "zzz": icon_zzz(),
        "hourglass": icon_hourglass(),
    }
    for kind in ("muy_feliz", "feliz", "normal", "incomodo", "muy_incomodo"):
        icons["mood_" + kind] = mood_face(kind)
    for name, img in icons.items():
        save(img, f"icons/{name}.png")

    for name, img in {"heart": fx_heart(), "star": fx_star(), "bubble": fx_bubble(),
                      "note": fx_note(), "dust": fx_dust()}.items():
        save(img, f"fx/{name}.png")

    save(box(False), "box_closed.png")
    save(box(True), "box_open.png")
    for k in ("love", "happy", "sad", "tired", "hungry", "full", "cool", "star", "dirty", "angry", "sleepy"):
        save(emoji(k), f"icons/emo_{k}.png")
    croc = croc_frames()
    extra = {"gear": icon_gear(), "house": icon_house(), "pencil": icon_pencil(),
             "download": icon_download(), "upload": icon_upload(), "sound_on": icon_sound(True),
             "sound_off": icon_sound(False), "croc": croc.crop((26, 4, 42, 20))}
    for name, img in extra.items():
        save(img, f"icons/{name}.png")
    save(icon_log(), "log.png")
    save(croc, "croc.png")
    save(bird_frames(), "bird.png")
    save(onsen_front(), "bg/onsen_front.png")
    save(bg_room(), "bg/room.png")
    save(bg_outdoor(), "bg/outdoor.png")
    save(bg_outdoor(flowers=True), "bg/garden.png")
    save(bg_stage(), "bg/stage.png")
    save(bg_disco(), "bg/disco.png")
    save(bg_beach(), "bg/beach.png")
    save(bg_onsen(), "bg/onsen.png")
    save(bg_river(), "bg/river.png")
    for size in (32, 144, 180, 192, 512):
        save(app_icon(size), f"app_icon_{size}.png")
    print("assets generados en", UI)


if __name__ == "__main__":
    main()
