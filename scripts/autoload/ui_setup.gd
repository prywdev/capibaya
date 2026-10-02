extends Node
## Tema global, escalado pixel perfect y herramientas de depuracion.
##
## Argumentos de depuracion (despues de `--` en la linea de comandos):
##   --fresh                 empieza sin partida guardada (no borra el archivo hasta guardar)
##   --pet=<nombre>          crea un capibara directamente
##   --goto=<res://...tscn>  abre esa escena al iniciar
##   --level=<n>             pone el capibara en ese nivel
##   --advance=<horas>       simula ese tiempo transcurrido
##   --coins=<n>             fija las monedas
##   --stats=<h,f,e,hi>      fija las barras
##   --open=<food|toys|games|shop|wardrobe>  abre esa ventana en la pantalla principal
##   --shot=<ruta.png>       guarda una captura tras --shot-delay segundos (def. 2) y sale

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
	get_tree().root.size_changed.connect(_update_stretch)
	_update_stretch()
	_parse_args()
	_apply_debug_args()


func has_arg(arg_name: String) -> bool:
	return _args.has(arg_name)


func arg(arg_name: String, default := "") -> String:
	return _args.get(arg_name, default)


func _update_stretch() -> void:
	# Escala entera cuando cabe (pixeles nitidos); fraccional en pantallas pequenas.
	var win := get_tree().root
	var size := DisplayServer.window_get_size()
	if size.x >= 480 and size.y >= 270:
		win.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	else:
		win.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL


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
	if _args.has("coins"):
		GameState.coins = int(_args.coins)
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
