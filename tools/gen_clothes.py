"""Genera las prendas extra del capibara (hojas de 44 frames de 64x64).

Uso:  python tools/gen_clothes.py
Salida: assets/sprites/ropa/<id>.png   (misma tira que capibara_sheet.png)
        assets/ui/icons/ropa_<id>.png  (icono 16x16 para tienda y armario)

Las prendas originales (references/capibara_ropa_*.png) solo se desplazan de
frame en frame, igual en las tres zonas. Aqui se mide ese desplazamiento en
sombrero.png y cada prenda nueva se dibuja una vez (coordenadas del frame 0,
capibara mirando a la derecha) y se pega en cada frame con ese desplazamiento.
"""
from pathlib import Path

from PIL import Image, ImageDraw

from gen_assets import (BROWN_L, BROWN_DD, CREAM, RED, RED_D, PINK, PINK_D, BLUE, BLUE_D,
                        PURPLE, GOLD, GOLD_D, GREEN, GREEN_D, GREEN_L, GRAY, GRAY_D, GRAY_L,
                        PLAT, PLAT_D, ORANGE, WHITE, outline)

ROOT = Path(__file__).resolve().parent.parent
ROPA = ROOT / "assets" / "sprites" / "ropa"
ICONS = ROOT / "assets" / "ui" / "icons"
FRAME = 64
FRAMES = 44
INK = (0x30, 0x2C, 0x48, 255)


def frame_offsets():
    """Desplazamiento (dx, dy) de cada frame respecto al frame 0, medido en el sombrero."""
    im = Image.open(ROPA / "sombrero.png").convert("RGBA")
    b0 = im.crop((0, 0, FRAME, FRAME)).getbbox()
    out = []
    for f in range(FRAMES):
        bb = im.crop((f * FRAME, 0, (f + 1) * FRAME, FRAME)).getbbox()
        out.append((bb[0] - b0[0], bb[1] - b0[1]) if bb else None)
    return out


# ---------------------------------------------------------------- cabeza
# Referencias del frame 0: coronilla en y=26 entre x=38 y x=52, oreja en x=38..43.

def gorra(d):
    d.ellipse((39, 19, 50, 30), fill=RED)
    d.rectangle((39, 25, 50, 30), fill=(0, 0, 0, 0))
    d.rectangle((49, 24, 55, 25), fill=RED_D)
    d.point((44, 19), fill=WHITE)
    d.line((41, 22, 42, 21), fill=(255, 140, 140, 255))


def gorro_lana(d):
    d.ellipse((38, 17, 51, 32), fill=BLUE)
    d.rectangle((38, 25, 51, 32), fill=(0, 0, 0, 0))
    d.rectangle((38, 23, 51, 25), fill=BLUE_D)
    for x in range(39, 51, 2):
        d.point((x, 24), fill=BLUE)
    d.ellipse((42, 13, 46, 17), fill=WHITE)


def boina(d):
    d.ellipse((37, 20, 53, 26), fill=RED_D)
    d.line((39, 21, 46, 20), fill=RED)
    d.rectangle((44, 18, 45, 19), fill=RED_D)


def vaquero(d):
    d.rectangle((34, 24, 56, 25), fill=BROWN_L)
    d.point((34, 23), fill=BROWN_L)
    d.point((56, 23), fill=BROWN_L)
    d.rectangle((39, 16, 51, 23), fill=BROWN_L)
    d.line((43, 16, 47, 16), fill=(0, 0, 0, 0))
    d.rectangle((39, 21, 51, 22), fill=BROWN_DD)
    d.point((44, 17), fill=(0xE0, 0xAE, 0x78, 255))


def copa(d):
    d.rectangle((37, 24, 53, 25), fill=INK)
    d.rectangle((40, 11, 50, 23), fill=INK)
    d.rectangle((40, 20, 50, 21), fill=RED)
    d.line((41, 12, 41, 18), fill=(0x50, 0x4A, 0x70, 255))


def fiesta(d):
    d.polygon([(39, 25), (50, 25), (45, 11)], fill=PINK)
    d.line((41, 21, 48, 21), fill=GOLD)
    d.line((43, 16, 47, 16), fill=GOLD)
    d.ellipse((43, 8, 47, 12), fill=GOLD)


def flor(d):
    cx, cy = 41, 22
    for dx, dy in ((0, -3), (3, -1), (2, 2), (-2, 2), (-3, -1)):
        d.ellipse((cx + dx - 2, cy + dy - 2, cx + dx + 1, cy + dy + 1), fill=PINK)
    d.ellipse((cx - 1, cy - 1, cx + 1, cy + 1), fill=GOLD)
    d.line((43, 24, 46, 25), fill=GREEN)


def orejas_gato(d):
    c = (0x50, 0x48, 0x62, 255)
    d.rectangle((38, 24, 51, 25), fill=c)
    d.polygon([(38, 24), (43, 24), (39, 16)], fill=c)
    d.polygon([(46, 24), (51, 24), (50, 16)], fill=c)
    d.line((40, 22, 40, 20), fill=PINK)
    d.line((49, 22, 49, 20), fill=PINK)


def vikingo(d):
    d.ellipse((38, 17, 51, 32), fill=GRAY_L)
    d.rectangle((38, 25, 51, 32), fill=(0, 0, 0, 0))
    d.rectangle((38, 23, 51, 24), fill=GOLD)
    d.line((44, 17, 44, 22), fill=GRAY)
    d.polygon([(39, 21), (37, 21), (36, 15), (37, 13)], fill=CREAM)
    d.polygon([(50, 21), (52, 21), (53, 15), (52, 13)], fill=CREAM)


def chef(d):
    d.rectangle((40, 20, 50, 25), fill=WHITE)
    d.ellipse((37, 10, 45, 19), fill=WHITE)
    d.ellipse((42, 8, 50, 17), fill=WHITE)
    d.ellipse((45, 11, 53, 20), fill=WHITE)
    d.line((42, 20, 48, 20), fill=GRAY_L)
    d.point((43, 13), fill=GRAY_L)


def tiara(d):
    d.rectangle((40, 24, 50, 25), fill=PLAT)
    for x, h in ((41, 3), (45, 5), (49, 3)):
        d.line((x, 24, x, 24 - h), fill=PLAT)
    d.rectangle((44, 21, 46, 23), fill=PLAT_D)
    d.point((45, 22), fill=PINK)
    d.point((41, 21), fill=PINK)
    d.point((49, 21), fill=PINK)


def hoja(d):
    d.line((45, 25, 45, 21), fill=GREEN_D)
    d.ellipse((38, 13, 52, 21), fill=GREEN)
    d.line((40, 17, 50, 17), fill=GREEN_D)
    d.line((42, 15, 44, 17), fill=GREEN_L)
    d.line((47, 15, 46, 17), fill=GREEN_L)


# ---------------------------------------------------------------- cara
# Ojo en (47, 30), punta de la nariz en (57, 32), boca en (52, 36).

def gafas_sol(d):
    d.line((38, 29, 45, 29), fill=INK)
    d.polygon([(45, 28), (52, 28), (51, 33), (46, 33)], fill=INK)
    d.point((47, 29), fill=WHITE)
    d.point((48, 30), fill=(0x60, 0x5A, 0x80, 255))


def gafas_corazon(d):
    d.line((38, 29, 44, 29), fill=PINK_D)
    d.rectangle((45, 28, 46, 29), fill=PINK)
    d.rectangle((49, 28, 50, 29), fill=PINK)
    d.rectangle((44, 29, 51, 30), fill=PINK)
    d.rectangle((45, 31, 50, 31), fill=PINK)
    d.rectangle((46, 32, 49, 32), fill=PINK)
    d.point((47, 33), fill=PINK)
    d.point((48, 33), fill=PINK)
    d.point((45, 29), fill=WHITE)


def monoculo(d):
    d.ellipse((44, 27, 50, 33), outline=GOLD, width=1)
    for i, y in enumerate(range(34, 40)):
        if i % 2 == 0:
            d.point((44 - i // 2, y), fill=GOLD_D)


def antifaz(d):
    d.line((38, 29, 42, 29), fill=PURPLE)
    d.rectangle((42, 28, 53, 32), fill=PURPLE)
    d.point((53, 28), fill=(0, 0, 0, 0))
    d.rectangle((46, 29, 48, 31), fill=(0, 0, 0, 0))
    d.point((43, 28), fill=(0x9A, 0x7A, 0xE0, 255))


def bigote(d):
    c = (0x24, 0x18, 0x14, 255)
    d.rectangle((51, 33, 57, 35), fill=c)
    d.rectangle((49, 35, 50, 36), fill=c)
    d.rectangle((58, 35, 58, 36), fill=c)
    d.point((48, 37), fill=c)
    d.point((53, 33), fill=(0x50, 0x3A, 0x30, 255))


def nariz_payaso(d):
    d.ellipse((54, 29, 59, 34), fill=RED)
    d.point((55, 30), fill=WHITE)


# ---------------------------------------------------------------- cuello
# Cuello entre x=35 y x=47, de y=35 a y=48 (donde va la bufanda).

def corbata(d):
    d.rectangle((43, 37, 46, 39), fill=BLUE_D)
    d.polygon([(43, 40), (46, 40), (47, 48), (45, 50), (42, 48)], fill=BLUE)
    for y in (42, 45):
        d.line((43, y + 1, 46, y), fill=GOLD)


def pajarita(d):
    d.polygon([(41, 36), (44, 38), (41, 40)], fill=RED)
    d.polygon([(49, 36), (46, 38), (49, 40)], fill=RED)
    d.rectangle((44, 37, 46, 39), fill=RED_D)


def collar_perlas(d):
    pts = [(37, 37), (39, 39), (41, 40), (43, 41), (45, 41), (47, 40), (49, 39)]
    for x, y in pts:
        d.rectangle((x, y, x + 1, y + 1), fill=WHITE)
        d.point((x, y), fill=CREAM)


def medalla(d):
    d.line((37, 37, 43, 41), fill=BLUE)
    d.line((49, 37, 46, 41), fill=RED)
    d.ellipse((42, 41, 47, 46), fill=GOLD)
    d.point((44, 43), fill=GOLD_D)
    d.point((45, 42), fill=WHITE)


def cascabel(d):
    d.line((36, 37, 48, 39), fill=RED, width=2)
    d.ellipse((43, 40, 48, 45), fill=GOLD)
    d.line((44, 44, 47, 44), fill=GOLD_D)
    d.point((44, 41), fill=WHITE)


def hawaiano(d):
    cols = [PINK, GOLD, ORANGE, WHITE, PINK, GOLD, ORANGE]
    pts = [(36, 36), (38, 39), (41, 41), (44, 42), (47, 41), (49, 38), (50, 35)]
    for (x, y), c in zip(pts, cols):
        d.ellipse((x - 1, y - 1, x + 1, y + 1), fill=c)
        d.point((x, y), fill=GOLD_D)


CLOTHES = {
    "gorra": gorra, "gorro_lana": gorro_lana, "boina": boina, "vaquero": vaquero,
    "copa": copa, "fiesta": fiesta, "flor": flor, "orejas_gato": orejas_gato,
    "vikingo": vikingo, "chef": chef, "tiara": tiara, "hoja": hoja,
    "gafas_sol": gafas_sol, "gafas_corazon": gafas_corazon, "monoculo": monoculo,
    "antifaz": antifaz, "bigote": bigote, "nariz_payaso": nariz_payaso,
    "corbata": corbata, "pajarita": pajarita, "collar_perlas": collar_perlas,
    "medalla": medalla, "cascabel": cascabel, "hawaiano": hawaiano,
}


def draw_item(fn):
    img = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
    fn(ImageDraw.Draw(img))
    return outline(img)


def make_icon(item):
    """Icono cuadrado (16x16 o mas si la prenda es grande) centrado en la prenda."""
    x0, y0, x1, y1 = item.getbbox()
    size = max(16, x1 - x0 + 2, y1 - y0 + 2)
    size += size % 2
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    icon.alpha_composite(item.crop((cx - size // 2, cy - size // 2, cx + size // 2, cy + size // 2)))
    return icon


def main():
    offsets = frame_offsets()
    ICONS.mkdir(parents=True, exist_ok=True)
    for name, fn in CLOTHES.items():
        item = draw_item(fn)
        sheet = Image.new("RGBA", (FRAME * FRAMES, FRAME), (0, 0, 0, 0))
        for f, off in enumerate(offsets):
            if off is not None:
                sheet.paste(item, (f * FRAME + off[0], off[1]), item)
        sheet.save(ROPA / f"{name}.png")
        make_icon(item).save(ICONS / f"ropa_{name}.png")
    print(f"{len(CLOTHES)} prendas generadas en", ROPA)


if __name__ == "__main__":
    main()
