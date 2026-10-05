extends Node
## Tema global, escalado adaptable (horizontal / vertical) y herramientas de depuracion.
##
## La pantalla logica mide 480x270 en horizontal y 270x480 en vertical; con
## aspect "expand" crece por el lado sobrante. Las escenas leen `screen` y se
## reacomodan con la senal `screen_changed`.
##
## Argumentos de depuracion (despues de `--` en la linea de comandos):
##   --fresh                 empieza sin partida guardada (no borra el archivo hasta guardar)
##   --pet=<nombre>          crea un capibara directamente
##   --goto=<res://...tscn>  abre esa escena al iniciar
##   --level=<n>             pone el capibara en ese nivel
##   --advance=<horas>       simula ese tiempo transcurrido
##   --coins=<n>             fija las monedas
##   --stats=<h,f,e,hi>      fija las barras
##   --room=<id>             cambia de cuarto
##   --decor=<cuarto:hueco:id,...>  pone adornos (ej. cuarto:fondo:cuadro)
##   --clothes=<id,...>      da y equipa prendas
##   --food=<id:n,...>       fija la comida guardada (ej. v220:3)
##   --open=<food|toys|games|shop|wardrobe|rooms|decor>  abre esa ventana en la pantalla principal
##   --shot=<ruta.png>       guarda una captura tras --shot-delay segundos (def. 2) y sale

signal screen_changed(size: Vector2)

const LANDSCAPE := Vector2i(480, 270)
const PORTRAIT := Vector2i(270, 480)

var screen := Vector2(480, 270)
var _args := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Se mezcla en el tema por defecto para que llegue tambien a los controles
	# que cuelgan de un CanvasLayer (no heredan el tema de la ventana).
	var th := UIKit.build_theme()
	var default_theme := ThemeDB.get_default_theme()
	default_theme.merge_with(th)
	default_theme.default_font = th.default_font
	default_theme.default_font_size = th.default_font_size
	ThemeDB.fallback_font = th.default_font
	ThemeDB.fallback_font_size = th.default_font_size
	get_tree().root.size_changed.connect(func(): _update_stretch.call_deferred())
	_update_stretch()
	_parse_args()
	_apply_debug_args()


func has_arg(arg_name: String) -> bool:
	return _args.has(arg_name)


func arg(arg_name: String, default := "") -> String:
	return _args.get(arg_name, default)


func is_portrait() -> bool:
	return screen.y > screen.x


func _update_stretch() -> void:
	var win := get_tree().root
	var size := DisplayServer.window_get_size()
	var base := PORTRAIT if size.y > size.x else LANDSCAPE
	if win.content_scale_size != base:
		win.content_scale_size = base
	# Escala fraccional: con "expand" llena toda la pantalla (la entera deja bordes).
	win.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	var factor := minf(float(size.x) / base.x, float(size.y) / base.y)
	var new_screen := (Vector2(size) / maxf(factor, 0.01)).floor()
	if new_screen != screen:
		screen = new_screen
		screen_changed.emit(screen)


func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "true"


func _apply_debug_args() -> void:
	if _args.has("fresh"):
		GameState.reset_all()
	if _args.has("pet"):
		GameState.reset_all()
		GameState.adopt(_args.pet)
	if GameState.has_pet:
		if _args.has("level"):
			GameState.pet.level = int(_args.level)
		if _args.has("stats"):
			var v: PackedStringArray = _args.stats.split(",")
			for i in mini(v.size(), PetSim.STATS.size()):
				GameState.pet.stats[PetSim.STATS[i]] = float(v[i])
	if _args.has("advance") and GameState.has_pet:
		GameState.advance(float(_args.advance) * 3600.0)
	if _args.has("room"):
		if not GameState.rooms.has(_args.room):
			GameState.rooms.append(_args.room)
		GameState.room = _args.room
	if _args.has("decor"):
		for e in _args.decor.split(","):
			var p: PackedStringArray = e.split(":")
			if p.size() == 3 and Catalog.decor_fits(p[2], p[0], p[1]):
				if not GameState.decor_owned.has(p[2]):
					GameState.decor_owned.append(p[2])
				if not GameState.decor.has(p[0]):
					GameState.decor[p[0]] = {}
				GameState.decor[p[0]][p[1]] = p[2]
	if _args.has("coins"):
		GameState.coins = int(_args.coins)
	if _args.has("food"):
		for e in _args.food.split(","):
			var p: PackedStringArray = e.split(":")
			if Catalog.FOODS.has(p[0]):
				GameState.food[p[0]] = int(p[1]) if p.size() > 1 else 1
	if _args.has("clothes"):
		for id in _args.clothes.split(","):
			GameState.clothes.append(id)
			GameState.equipped[Catalog.CLOTHES[id].slot] = id
	if _args.has("goto"):
		get_tree().change_scene_to_file.call_deferred(_args.goto)
	if _args.has("shot"):
		_take_shot.call_deferred(_args.shot, float(_args.get("shot-delay", "2")))


func _take_shot(path: String, delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("captura guardada: ", path)
	if not _args.has("keep"):
		get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not (event is InputEventKey) or not event.pressed:
		return
	match event.keycode:
		KEY_F9:  # adelantar 6 horas
			GameState.advance(6 * 3600.0)
			print("debug: +6h")
		KEY_F10:  # subir un nivel
			if GameState.has_pet:
				GameState.add_xp(PetSim.xp_needed(GameState.pet.level))
		KEY_F11:
			GameState.add_coins(200)
		KEY_F12:  # llenar barras
			if GameState.has_pet:
				GameState.apply_stats({"hambre": 100.0, "felicidad": 100.0, "energia": 100.0, "higiene": 100.0})
