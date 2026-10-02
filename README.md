# Capi Tamagochi

Mascota virtual tipo *tamagotchi* para web, protagonizada por un **capibara en pixel art**. Hecho en Godot 4.7 (renderer Compatibility) y exportado a HTML5.

## Cómo se juega

- **La caja**: al empezar llega una caja; tócala 3 veces para abrirla y ponle nombre a tu capibara.
- **Barras de estado**: hambre, felicidad, energía e higiene bajan con el **tiempo real**, también con el juego cerrado.
- **Acciones** (columna izquierda): comer, jugar con juguetes, bailar, bañar y dormir/despertar.
- **Minijuegos** (columna derecha): Atrapa la fruta, Baile (ritmo), Pelota y Memoria. Dan monedas y XP, y cansan al capibara.
- **Tienda**: comida, juguetes y ropa (gafas, bufanda, moño, sombrero, corona). La hierba es gratis e ilimitada.
- **Armario**: equipa una prenda por zona (cabeza, cara y cuello).
- **Niveles**: cada acción útil y cada minijuego dan XP, y el capibara gana un poco de XP por hora si está bien cuidado. A más nivel, más exigente: las barras bajan más rápido, las acciones rinden menos y se queja antes.
- **Platino**: en el nivel 30 aparece el botón **¡Platinar!**. Se suma un platino (🏆 en el HUD y ★ junto al nombre) y llega un capibara nuevo de otro color (café → dorado → plata → rosa → azul → …). Las monedas, la ropa y los juguetes se conservan.
- **Escape**: si 2 o más barras se quedan en 0 demasiado tiempo (24 h en nivel 1 y 12 h en nivel 30), el capibara se escapa. Se pierde todo menos los platinos.
- **Humor**: la barra inferior muestra el nombre y la carita de humor. Cuando le falta algo, el capibara lo pide en un globo de diálogo con el icono de la acción. Hace sonidos cuando está muy incómodo y cuando está muy feliz.

## Estructura

```
assets/          sprites (copiados de references/), ui generada, sfx, fuentes
scenes/          boot, box_intro, home, ran_away, platinum, minigames/*
scripts/
  autoload/      GameState, SaveManager, Audio, Router, UiSetup
  pet_sim.gd     reglas puras de la simulación (decaimiento, XP, humor, escape)
  catalog.gd     comida, juguetes, ropa, minijuegos y colores
  aseprite_sheet.gd  lee los JSON de Aseprite y arma los SpriteFrames
  pet/pet.gd     capibara + capas de ropa sincronizadas + shader de color
  ui/            HUD, globo de diálogo, ventanas, helpers de estilo
  minigames/     base común + 4 minijuegos
shaders/         pet_color.gdshader (recolorea solo el pelaje)
tools/           gen_assets.py (iconos, caja, fondos) y gen_sfx.py (sonidos chiptune)
tests/           test_pet_sim.gd
references/      archivos originales (Aseprite, PNG, fuente)
```

Los iconos, la caja, los fondos y los sonidos se generan con `tools/`. Si los rehaces en Aseprite, conserva el nombre y el tamaño de cada archivo y se reemplazan sin tocar el código.

## Desarrollo local

Requisitos: Godot 4.7 y Python 3 con Pillow (solo para regenerar assets).

```sh
python tools/gen_assets.py     # regenera assets/ui
python tools/gen_sfx.py        # regenera assets/sfx
godot --headless --path . -s res://tests/test_pet_sim.gd   # pruebas de la simulación
godot --path .                 # jugar en escritorio
```

Atajos de depuración (solo en builds debug): **F9** adelanta 6 h, **F10** sube un nivel, **F11** da +200 monedas y **F12** llena las barras. Hay más argumentos de línea de comandos, documentados en `scripts/autoload/ui_setup.gd`. Por ejemplo:

```sh
godot --path . -- --fresh --pet=Capi --level=30 --goto=res://scenes/home.tscn
```

## Exportar a Web

```sh
godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python -m http.server 8765   # abrir http://localhost:8765
```

El preset usa la variante *sin threads*, así que no necesita cabeceras COOP/COEP y se puede subir tal cual a itch.io o GitHub Pages. La partida se guarda en `user://save.json`, que en el navegador queda en IndexedDB.

## Repositorio

https://github.com/Pryw00/capi-tamagochi (privado)

## Autor

Wilson Yépez (PRYW)
