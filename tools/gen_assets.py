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


# -------------------------------------------------------------- fondos 480x270

def bg_room():
    w, h = 480, 270
    im = Image.new("RGBA", (w, h), (0xE8, 0xC9, 0xA0, 255))
    d = ImageDraw.Draw(im)
    for x in range(0, w, 16):
        d.rectangle((x, 0, x + 7, 190), fill=(0xE0, 0xBE, 0x92, 255))
    # ventana
    d.rectangle((48, 44, 143, 123), fill=CREAM)
    d.rectangle((54, 50, 137, 117), fill=BLUE)
    d.rectangle((54, 96, 137, 117), fill=(0x9F, 0xD0, 0xFF, 255))
    d.ellipse((60, 58, 76, 66), fill=WHITE)
    d.ellipse((70, 55, 88, 66), fill=WHITE)
    d.rectangle((94, 50, 97, 117), fill=CREAM)
    d.rectangle((54, 82, 137, 85), fill=CREAM)
    d.rectangle((42, 122, 149, 127), fill=BROWN)
    # cuadro con zanahoria
    d.rectangle((356, 50, 411, 95), fill=BROWN)
    d.rectangle((361, 55, 406, 90), fill=GREEN_L)
    d.polygon([(370, 82), (395, 62), (398, 66)], fill=ORANGE)
    d.rectangle((394, 58, 398, 61), fill=GREEN)
    # repisa con planta
    d.rectangle((300, 112, 440, 116), fill=BROWN_D)
    d.rectangle((312, 100, 323, 111), fill=RED_D)
    d.ellipse((306, 84, 330, 102), fill=GREEN)
    d.ellipse((312, 80, 324, 92), fill=GREEN_L)
    d.rectangle((420, 96, 432, 111), fill=BLUE_D)
    d.rectangle((400, 102, 414, 111), fill=GOLD)
    # zocalo y piso
    d.rectangle((0, 186, w, 193), fill=BROWN_D)
    d.rectangle((0, 194, w, h), fill=BROWN)
    for y in range(194, h, 10):
        d.line((0, y, w, y), fill=BROWN_D)
        off = 40 if (y // 10) % 2 else 0
        for x in range(off, w, 80):
            d.line((x, y, x, y + 9), fill=BROWN_D)
    # alfombra
    d.ellipse((150, 206, 330, 248), fill=PINK_D)
    d.ellipse((158, 210, 322, 244), fill=PINK)
    # banera / onsen
    d.rectangle((388, 188, 466, 220), fill=GRAY_L)
    d.rectangle((392, 190, 462, 198), fill=BLUE)
    d.rectangle((388, 214, 466, 220), fill=GRAY)
    return im


def bg_outdoor():
    w, h = 480, 270
    im = Image.new("RGBA", (w, h), BLUE)
    d = ImageDraw.Draw(im)
    bands = [(0x9F, 0xD0, 0xFF, 255), (0xB8, 0xDC, 0xFF, 255), (0xD4, 0xEA, 0xFF, 255)]
    for i, c in enumerate(bands):
        d.rectangle((0, 60 + i * 40, w, 100 + i * 40), fill=c)
    rnd = random.Random(3)
    for _ in range(5):
        x, y = rnd.randrange(0, w), rnd.randrange(10, 90)
        d.ellipse((x, y, x + 40, y + 12), fill=WHITE)
        d.ellipse((x + 10, y - 6, x + 30, y + 8), fill=WHITE)
    # colinas
    d.ellipse((-80, 160, 220, 300), fill=GREEN_L)
    d.ellipse((180, 170, 560, 320), fill=(0x8F, 0xCC, 0x66, 255))
    # arboles
    for x in (40, 420):
        d.rectangle((x + 12, 170, x + 20, 220), fill=BROWN_D)
        d.ellipse((x - 6, 130, x + 38, 180), fill=GREEN)
        d.ellipse((x + 2, 128, x + 26, 150), fill=GREEN_L)
    d.rectangle((0, 230, w, h), fill=GREEN)
    for x in range(0, w, 6):
        d.line((x, 230, x + 2, 226), fill=GREEN)
    d.rectangle((0, 236, w, h), fill=GREEN_D)
    return im


def bg_stage():
    w, h = 480, 270
    im = Image.new("RGBA", (w, h), NIGHT)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, w, 24), fill=RED_D)
    for x in range(0, w, 24):
        d.polygon([(x, 24), (x + 24, 24), (x + 12, 34)], fill=RED_D)
    for x, c in ((80, PINK), (240, BLUE), (400, GOLD)):
        col = (c[0], c[1], c[2], 40)
        layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon([(x - 6, 30), (x + 6, 30), (x + 70, 230), (x - 70, 230)], fill=col)
        im.alpha_composite(layer)
        d = ImageDraw.Draw(im)
        d.rectangle((x - 8, 26, x + 8, 34), fill=GRAY_D)
    d.rectangle((0, 226, w, h), fill=PURPLE)
    for x in range(0, w, 32):
        d.rectangle((x, 226, x + 15, 233), fill=(0x8A, 0x6A, 0xD0, 255))
    d.rectangle((0, 234, w, h), fill=(0x4A, 0x32, 0x80, 255))
    return im


def main():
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
    save(bg_room(), "bg/room.png")
    save(bg_outdoor(), "bg/outdoor.png")
    save(bg_stage(), "bg/stage.png")
    print("assets generados en", UI)


if __name__ == "__main__":
    main()
