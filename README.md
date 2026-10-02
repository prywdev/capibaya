# Capibaya

Mascota virtual tipo *tamagotchi* para web, protagonizada por un **capibara en pixel art**. Está hecha en Godot 4.7 (renderer Compatibility) y se exporta a HTML5. Se adapta a la pantalla en horizontal y en vertical, funciona con mouse y con pantalla táctil, y se puede instalar como app (PWA).

## Cómo se juega

- **La caja**: al empezar llega una caja; tócala 3 veces para abrirla y ponle nombre a tu capibara.
- **Barras de estado**: hambre, felicidad, energía e higiene bajan con el **tiempo real**, también con el juego cerrado.
- **Acciones** (columna izquierda): comer, jugar con juguetes, bailar, bañar y dormir/despertar. Si el capibara está haciendo una gracia, la acción espera a que termine y se ejecuta sola; los botones nunca se bloquean.
- **Caricias**: mantén presionado (o arrastra) sobre el capibara para acariciarlo. Ronronea, suelta corazones y sube su felicidad (con un tope por caricia). Un toque corto lo saluda.
- **Minijuegos** (columna derecha): Atrapa la fruta, Baile (ritmo), Pelota, Memoria y **Cocodrilo corredor**. Este último es estilo dinosaurio de Chrome: el capibara va montado en un cocodrilo por el río, salta troncos y rocas, se agacha bajo las garzas y recoge monedas. Los minijuegos dan monedas y XP, y cansan al capibara.
- **Cuartos** (icono de casa): cuarto, jardín, playa, termas y disco. Cada uno cambia lo que hace el capibara (pastar, jugar con la pelota, remojarse en la poza, bailar) y hace que una barra baje más lento.
- **Tienda**: comida, juguetes y ropa (gafas, bufanda, moño, sombrero, corona). La hierba es gratis e ilimitada.
- **Armario**: equipa una prenda por zona (cabeza, cara y cuello).
- **Niveles**: cada acción útil y cada minijuego dan XP, y el capibara gana un poco de XP por hora si está bien cuidado. A más nivel, más exigente: las barras bajan más rápido, las acciones rinden menos y se queja antes.
- **Platino**: en el nivel 30 aparece el botón **¡Platinar!**. Se suma un platino (🏆 en el HUD y ★ junto al nombre) y llega un capibara nuevo de otro color (café → dorado → plata → rosa → azul → …). Las monedas, la ropa y los juguetes se conservan.
- **Escape**: si 2 o más barras se quedan en 0 demasiado tiempo (24 h en nivel 1 y 12 h en nivel 30), el capibara se escapa. Se pierde todo menos los platinos.
- **Humor**: la barra inferior muestra el nombre y la carita de humor. Tócala para **cambiar el nombre** (cuesta 50 monedas).
- **El capibara habla con emojis**: cuando le falta algo lo pide en un globo con un emoji y el icono de la acción. No usa texto. Hace sonidos cuando está muy incómodo y cuando está muy feliz.
- **Ajustes** (engrane): sonido, cambiar nombre y copias de seguridad de la partida.

## Dónde se guardan los datos

Nada se guarda en el servidor. La partida vive **solo en el dispositivo del jugador**:

- `user://save.json`, que en el navegador queda en IndexedDB.
- Una copia espejo en `localStorage`, por si una de las dos se borra.
- Al iniciar, el juego le pide al navegador almacenamiento persistente para que no lo libere solo.

El servidor solo entrega archivos estáticos (Nginx), así que cada navegador y cada dispositivo tiene su propia partida. Para pasarla a otro dispositivo, en **Ajustes** se puede:

- descargar una copia (archivo `.json`) y cargarla en el otro;
- o copiar un código y pegarlo allá.

Si cambia el dominio, el navegador lo trata como otro sitio y no verá la partida anterior. En ese caso también hay que usar una copia.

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
tools/           gen_assets.py (iconos, emojis, fondos, cocodrilo, icono de la app),
                 gen_sfx.py (sonidos chiptune) y gen_shell.py (pantalla de carga web)
web/             shell_template.html -> shell.html: pantalla de carga con el desfile de capibaras
tests/           test_pet_sim.gd
references/      archivos originales (Aseprite, PNG, fuente)
```

Los iconos, la caja, los fondos y los sonidos se generan con `tools/`. Si los rehaces en Aseprite, conserva el nombre y el tamaño de cada archivo y se reemplazan sin tocar el código.

## Desarrollo local

Requisitos: Godot 4.7 y Python 3 con Pillow (solo para regenerar assets).

```sh
python tools/gen_assets.py     # regenera assets/ui
python tools/gen_sfx.py        # regenera assets/sfx
python tools/gen_shell.py      # regenera web/shell.html (pantalla de carga)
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

El preset usa la variante *sin threads*, así que no necesita cabeceras COOP/COEP y se puede subir tal cual a itch.io, GitHub Pages o a la imagen de Nginx del `Dockerfile`.

- La página de carga es `web/shell.html`: el título Capibaya y un desfile de capibaras mientras baja el juego.
- La PWA está activada (icono del capibara e instalable en el teléfono). El service worker guarda caché, así que tras publicar una versión nueva puede hacer falta recargar dos veces.
- Si el editor de Godot está abierto mientras se edita `export_presets.cfg`, puede reescribirlo. Revisa que se mantengan `include_filter="*.json"` y `exclude_filter`.

## Repositorio

https://github.com/Pryw00/capi-tamagochi (privado)

## Autor

Wilson Yépez (PRYW)
