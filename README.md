# Capibaya

Mascota virtual tipo *tamagotchi* para web, protagonizada por un **capibara en pixel art**. Está hecha en Godot 4.7 (renderer Compatibility) y se exporta a HTML5. Se adapta a la pantalla en horizontal y en vertical, funciona con mouse y con pantalla táctil, y se puede instalar como app (PWA).

## Cómo se juega

- **La caja**: al empezar llega una caja; tócala 3 veces para abrirla y ponle nombre a tu capibara.
- **Barras de estado**: hambre, felicidad, energía e higiene bajan con el **tiempo real**, también con el juego cerrado. Está pensado para **dos visitas cortas al día** (unas 12 h entre una y otra): las barras bajan despacio y, por debajo de la mitad, cada vez más lento. Si la energía se acaba con el juego cerrado, el capibara se echa una **siesta solo**. Dormido recupera la energía en unos 7 minutos.
- **Acciones** (columna izquierda): comer, jugar con juguetes, bailar, bañar y dormir/despertar. Si el capibara está haciendo una gracia, la acción espera a que termine y se ejecuta sola; los botones nunca se bloquean.
- **Caricias**: mantén presionado (o arrastra) sobre el capibara para acariciarlo. Ronronea, suelta corazones y sube su felicidad (con un tope por caricia). Un toque corto lo saluda.
- **Minijuegos** (columna derecha): Atrapa la fruta, Baile (ritmo), **Ping-pong** contra el capibara, Memoria y **Cocodrilo corredor**. Este último es estilo dinosaurio de Chrome: el capibara va montado en un cocodrilo por el río, salta troncos y rocas, se agacha bajo las garzas y recoge monedas (3 vidas). En el ping-pong tu paleta está abajo y la del capibara arriba; gana quien llegue a 5 puntos. Los minijuegos dan monedas y XP, y cansan un poco al capibara. Son la forma principal de juntar monedas para la ropa y la decoración.
- **Cuartos** (icono de casa): cuarto, jardín, playa, termas y disco. Cada uno cambia lo que hace el capibara (pastar, jugar con la pelota, remojarse en la poza, bailar) y hace que una barra baje más lento.
- **Decoración** (Cuartos → Decorar): cada cuarto tiene 4 huecos (pared/cielo, piso izquierda, piso derecha y centro) y 23 adornos animados según el cuarto: cuadro, lámpara, reloj de péndulo, girasol, fuente, mariposas, palmera, cometa, linterna de papel, bola de espejos, letrero neón, etc. Es lo más caro del juego (600–2500 monedas). Se compran una vez y se pueden cambiar de lugar.
- **Tienda**: comida, juguetes y ropa. La hierba es gratis e ilimitada.
- **Comida especial**: lata **V220** (energía), **chocolates** (felicidad), jabón (higiene) y batido (hambre). Suben mucho una barra y se pueden tomar aunque esté lleno, pero rinden menos si se toman seguidas, hay un tope de 3 al día y se guardan máximo 5 de cada una.
- **Ropa**: 29 prendas en tres zonas (cabeza, cara y cuello): gorras, sombreros, casco vikingo, tiara, gafas de sol, monóculo, bigote, corbata, collar de perlas… Las nuevas cuestan 400–1500 monedas.
- **Armario**: equipa una prenda por zona (cabeza, cara y cuello), con filtros por zona.
- **Niveles**: cada acción útil y cada minijuego dan XP, y el capibara gana un poco de XP por hora si está bien cuidado. A más nivel, más exigente: las barras bajan más rápido, las acciones rinden menos y se queja antes.
- **Platino**: en el nivel 30 aparece el botón **¡Platinar!**. Se suma un platino (🏆 en el HUD y ★ junto al nombre) y llega un capibara nuevo de otro color (café → dorado → plata → rosa → azul → …). Las monedas, la ropa y los juguetes se conservan.
- **Escape**: si 2 o más barras se quedan en 0 demasiado tiempo (36 h en nivel 1 y 24 h en nivel 30, unos 3 días sin cuidarlo en total), el capibara se escapa. Se pierde todo menos los platinos. Olvidarlo un día entero no basta para que se vaya.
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

### Actualizaciones sin perder la partida

- **No cambies `config/name="Capibaya"`** en `project.godot` ni `LS_KEY` en `save_manager.gd`: en Web la carpeta `user://` depende del nombre del proyecto y la partida “desaparecería”.
- El guardado lleva `version` (`GameState.SAVE_VERSION`). Si cambias el formato, sube la versión y agrega un paso en `GameState._migrate()` que **solo agregue** datos.
- Antes de migrar se guarda una copia del original (`user://save_backup_v<N>.json` y `localStorage["capi_tamagochi_save_v<N>"]`).
- Si un objeto se quita del catálogo, la partida se carga igual: los ids desconocidos se descartan.
- Si una página vieja (en caché) abre un guardado más nuevo, no lo sobrescribe.
- `tests/test_save.gd` carga un guardado v1 y comprueba que no se pierde nada.

## Estructura

```
assets/          sprites (copiados de references/), ui generada, sfx, fuentes
scenes/          boot, box_intro, home, ran_away, platinum, minigames/*
scripts/
  autoload/      GameState, SaveManager, Audio, Router, UiSetup
  pet_sim.gd     reglas puras de la simulación (decaimiento, XP, humor, escape, comida especial)
  catalog.gd     comida, juguetes, ropa, decoración, minijuegos y colores
  room_decor.gd  adornos animados del cuarto actual
  aseprite_sheet.gd  lee los JSON de Aseprite y arma los SpriteFrames
  pet/pet.gd     capibara + capas de ropa sincronizadas + shader de color
  ui/            HUD, globo de diálogo, ventanas, helpers de estilo
  minigames/     base común + 5 minijuegos
shaders/         pet_color.gdshader (recolorea solo el pelaje)
tools/           gen_assets.py (iconos, emojis, fondos, cocodrilo, icono de la app),
                 gen_clothes.py (ropa extra), gen_decor.py (decoración e iconos de comida especial),
                 gen_sfx.py (sonidos chiptune) y gen_shell.py (pantalla de carga web)
web/             shell_template.html -> shell.html: pantalla de carga con el desfile de capibaras
tests/           test_pet_sim.gd, test_save.gd
references/      archivos originales (Aseprite, PNG, fuente)
```

Los iconos, la caja, los fondos y los sonidos se generan con `tools/`. Si los rehaces en Aseprite, conserva el nombre y el tamaño de cada archivo y se reemplazan sin tocar el código.

## Desarrollo local

Requisitos: Godot 4.7 y Python 3 con Pillow (solo para regenerar assets).

```sh
python tools/gen_assets.py     # regenera assets/ui
python tools/gen_clothes.py    # regenera la ropa extra (assets/sprites/ropa)
python tools/gen_decor.py      # regenera la decoración (assets/ui/decor)
python tools/gen_sfx.py        # regenera assets/sfx
python tools/gen_shell.py      # regenera web/shell.html (pantalla de carga)
godot --headless --path . -s res://tests/test_pet_sim.gd   # pruebas de la simulación
godot --headless --path . -s res://tests/test_save.gd      # pruebas de migración del guardado
godot --path .                 # jugar en escritorio
```

Atajos de depuración (solo en builds debug): **F9** adelanta 6 h, **F10** sube un nivel, **F11** da +200 monedas y **F12** llena las barras. Hay más argumentos de línea de comandos, documentados en `scripts/autoload/ui_setup.gd`. Por ejemplo:

```sh
godot --path . -- --fresh --pet=Capi --level=30 --goto=res://scenes/home.tscn
godot --path . -- --pet=Capi --room=disco --decor=disco:fondo:neon,disco:suelo:pista --goto=res://scenes/home.tscn
```

## Exportar a Web

```sh
python tools/export_web.py                   # exporta a build/web y parchea el service worker
cd build/web && python -m http.server 8765   # abrir http://localhost:8765
```

**Importante:** el servidor (Dockerfile) solo copia `build/web/`. Después de cambiar el juego hay que exportar y subir `build/web` en el mismo push, o el juego publicado no cambia. `tools/export_web.py` usa `godot` del PATH o la variable `GODOT` con la ruta del ejecutable.

El preset usa la variante *sin threads*, así que no necesita cabeceras COOP/COEP y se puede subir tal cual a itch.io, GitHub Pages o a la imagen de Nginx del `Dockerfile`.

- La página de carga es `web/shell.html`: el título Capibaya y un desfile de capibaras mientras baja el juego.
- La PWA está activada (icono del capibara e instalable en el teléfono). `tools/export_web.py` parchea el service worker de Godot para que una versión nueva se active sola y recargue las pestañas abiertas; la página busca versiones nuevas al abrir, al volver a la pestaña y cada 30 min. La partida no se pierde al recargar.
- `nginx.conf` manda `Cache-Control` para que navegador y Cloudflare siempre revaliden `index.html`, el service worker, `index.js`, `index.pck` e `index.wasm`. Tras publicar, si usas Cloudflare, purga la caché (Caching → Configuration → Purge Everything).
- Si el editor de Godot está abierto mientras se edita `export_presets.cfg`, puede reescribirlo. Revisa que se mantengan `include_filter="*.json"` y `exclude_filter`.

## Repositorio

https://github.com/prywdev/game-capibaya-virtual-pet (privado)

## Autor

Wilson Yépez (PRYW)
