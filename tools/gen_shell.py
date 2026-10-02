"""Genera web/shell.html (pantalla de carga web) a partir de web/shell_template.html.

Incrusta en base64 la fuente Jersey 10 y la tira de "caminar" del capibara
para que la pantalla de carga no necesite archivos extra en el servidor.

Uso:  python tools/gen_shell.py
"""
from pathlib import Path
import base64
import io

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent


def walk_strip() -> bytes:
    sheet = Image.open(ROOT / "assets" / "sprites" / "capibara_sheet.png").convert("RGBA")
    # frames 6-9 = animacion "caminar" (ver capibara_sheet.json)
    strip = sheet.crop((6 * 64, 0, 10 * 64, 64))
    buf = io.BytesIO()
    strip.save(buf, "PNG", optimize=True)
    return buf.getvalue()


def main():
    tpl = (ROOT / "web" / "shell_template.html").read_text(encoding="utf-8")
    font = (ROOT / "assets" / "fonts" / "Jersey10-Regular.ttf").read_bytes()
    out = tpl.replace("{{FONT}}", base64.b64encode(font).decode()).replace(
        "{{WALK}}", base64.b64encode(walk_strip()).decode())
    (ROOT / "web" / "shell.html").write_text(out, encoding="utf-8", newline="\n")
    print("web/shell.html generado")


if __name__ == "__main__":
    main()
