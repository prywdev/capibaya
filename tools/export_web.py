"""Exporta el juego a Web y parchea el service worker para que se actualice solo.

Uso:  python tools/export_web.py            (usa `godot` del PATH o la variable GODOT)
      python tools/export_web.py --patch-only   (solo parchea build/web ya exportado)

El service worker que genera Godot sirve todo desde su cache y la version nueva
queda "en espera" hasta cerrar TODAS las pestanas, asi que quien deja el juego
abierto (o la app instalada en el telefono) se queda con la version vieja.
El parche hace que la version nueva:
  - se active de inmediato (skipWaiting + clients.claim),
  - recargue las pestanas abiertas cuando reemplaza a una version anterior,
  - descargue los archivos revalidando con el servidor (sin la cache HTTP vieja).
La partida no se toca: vive en IndexedDB/localStorage, no en la cache del service worker.
"""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "build" / "web"
SW = OUT / "index.service.worker.js"
MARK = "// capibaya: auto-actualizacion"


def export():
    godot = os.environ.get("GODOT") or shutil.which("godot") or shutil.which("godot4")
    if not godot:
        sys.exit("No encuentro Godot: ponlo en el PATH o define la variable GODOT con su ruta.")
    subprocess.run([sys.executable, str(ROOT / "tools" / "gen_shell.py")], check=True)
    OUT.mkdir(parents=True, exist_ok=True)
    subprocess.run([godot, "--headless", "--path", str(ROOT), "--export-release", "Web",
                    str(OUT / "index.html")], check=True)


def sub(text, pattern, repl):
    new, n = re.subn(pattern, repl, text, count=1, flags=re.S)
    if n != 1:
        sys.exit(f"No pude parchear el service worker (cambio la plantilla de Godot?): {pattern[:60]}")
    return new


def patch():
    text = SW.read_text(encoding="utf-8")
    if MARK in text:
        print("service worker ya parcheado")
        return
    # 1. Instalar sin esperar y bajando los archivos frescos (no de la cache HTTP).
    text = sub(text, r"self\.addEventListener\('install', \(event\) => \{.*?\n\}\);",
               MARK + """
self.addEventListener('install', (event) => {
	event.waitUntil(caches.open(CACHE_NAME)
		.then((cache) => cache.addAll(CACHED_FILES.map((f) => new Request(f, { cache: 'reload' }))))
		.then(() => self.skipWaiting()));
});""")
    # 2. Al activarse: borrar caches viejas, tomar control y, si habia version
    #    anterior, recargar las pestanas abiertas para que usen la nueva.
    text = sub(text, r"self\.addEventListener\('activate', \(event\) => \{.*?\n\}\);",
               """self.addEventListener('activate', (event) => {
	event.waitUntil((async () => {
		const keys = await caches.keys();
		const old = keys.filter((key) => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME);
		await Promise.all(old.map((key) => caches.delete(key)));
		if ('navigationPreload' in self.registration) {
			await self.registration.navigationPreload.enable();
		}
		await self.clients.claim();
		if (old.length > 0) {
			const wins = await self.clients.matchAll({ type: 'window' });
			wins.forEach((c) => c.navigate(c.url).catch(() => {}));
		}
	})());
});""")
    # 3. Archivos del juego (pck, wasm, js): revalidar con el servidor al descargarlos.
    text = sub(text, r"response = await self\.fetch\(event\.request\);",
               "response = await self.fetch(isCacheable && event.request.mode !== 'navigate'\n"
               "\t\t\t? new Request(event.request, { cache: 'no-cache' }) : event.request);")
    SW.write_text(text, encoding="utf-8", newline="\n")
    print("service worker parcheado:", SW)


if __name__ == "__main__":
    if "--patch-only" not in sys.argv:
        export()
    patch()
