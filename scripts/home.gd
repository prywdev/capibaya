extends Node2D
## Pantalla principal: cuarto, capibara, HUD, acciones, caricias y ventanas.
## Se reacomoda en horizontal y vertical (UiSetup.screen_changed).

const NIGHT_COLOR := Color(0.38, 0.38, 0.62)
const FLOOR_OFFSET := 56.0  # pies del capibara sobre el borde inferior
const BG_SIZE := 640.0
const PET_HIT := Rect2(-50, -76, 100, 78)
const PET_SESSION_MAX := 15.0  # felicidad maxima por sesion de caricias

var pet: Pet
var world: Node2D
var bg: Sprite2D
var decor: RoomDecor
var onsen_water: Sprite2D
var night: CanvasModulate
var ui: CanvasLayer
var hud: Hud
var bubble: SpeechBubble
var left_col: VBoxContainer
var right_col: VBoxContainer
var name_bar: PanelContainer
var mood_icon: TextureRect
var name_label: Label
var plat_icon: TextureRect
var plat_label: Label
var platinum_button: Button
var buttons := {}
var modal: Modal

var screen := Vector2(480, 270)
var floor_y := 214.0

# Estado del capibara
var _action_running := false   # accion pedida por el jugador
var _ambient_running := false  # gracia espontanea (salto, pastar, bailar...)
var _queued := Callable()      # accion esperando a que termine la gracia
var _walk_tween: Tween
var _room_tween: Tween
var _bob_tween: Tween
var _idle_timer := 2.0
var _complain_timer := 4.0
var _happy_timer := 20.0
var _need_timer := 0.0
var _need_index := 0
var _zzz_timer := 0.0
var _steam_timer := 0.0
var _last_mood := -1

# Caricias
var _press_pos: Variant = null
var _press_time := 0.0
var _stroke := 0.0
var _petting := false
var _pet_gain := 0.0
var _pet_tick := 0.0
var _purr_timer := 0.0


func _ready() -> void:
	if not GameState.has_pet:
		Router.go.call_deferred(Router.start_screen())
		return
	_build_world()
	_build_ui()
	GameState.stats_changed.connect(_refresh)
	GameState.xp_changed.connect(_refresh)
	GameState.coins_changed.connect(_refresh)
	GameState.pet_renamed.connect(_refresh)
	GameState.level_up.connect(_on_level_up)
	GameState.sleep_changed.connect(_on_sleep_changed)
	GameState.room_changed.connect(_apply_room)
	GameState.equipped_changed.connect(func(): pet.set_outfit(GameState.equipped_list()))
	GameState.ran_away.connect(func(): Router.go(Router.RAN_AWAY))
	UiSetup.screen_changed.connect(func(_s): _layout())
	_layout()
	_apply_room()
	_on_sleep_changed(GameState.pet.sleeping, true)
	_last_mood = GameState.mood()
	_refresh()
	if UiSetup.has_arg("open"):
		var opener := {"food": _open_food, "toys": _open_toys, "games": _open_games,
			"shop": _open_shop, "wardrobe": _open_wardrobe, "rooms": _open_rooms,
			"decor": _open_decor, "settings": _open_settings, "rename": _open_rename}
		opener.get(UiSetup.arg("open"), func(): pass).call()


# ------------------------------------------------------------------ construccion

func _build_world() -> void:
	world = Node2D.new()
	add_child(world)
	bg = Sprite2D.new()
	world.add_child(bg)
	decor = RoomDecor.new()
	world.add_child(decor)
	pet = Pet.new()
	pet.scale = Vector2(2, 2)
	pet.set_color_index(GameState.pet.color_index)
	pet.set_outfit(GameState.equipped_list())
	world.add_child(pet)
	onsen_water = Sprite2D.new()
	onsen_water.texture = load("res://assets/ui/bg/onsen_front.png")
	onsen_water.centered = false
	onsen_water.z_index = 1
	world.add_child(onsen_water)
	night = CanvasModulate.new()
	add_child(night)


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	hud = Hud.new()
	ui.add_child(hud)
	hud.resized.connect(_place_columns)

	left_col = VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 4)
	ui.add_child(left_col)
	_add_action(left_col, "comer", "item:manzana", "Comer", _open_food)
	_add_action(left_col, "jugar", "item:pelota", "Jugar", _open_toys)
	_add_action(left_col, "bailar", "ui:note", "Bailar", func(): _request(_do_dance))
	_add_action(left_col, "limpiar", "ui:bubbles", "Bañar", func(): _request(_do_clean))
	_add_action(left_col, "dormir", "ui:moon", "Dormir", _on_sleep)

	right_col = VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 4)
	ui.add_child(right_col)
	_add_action(right_col, "juegos", "ui:gamepad", "Minijuegos", _open_games)
	_add_action(right_col, "tienda", "ui:bag", "Tienda", _open_shop)
	_add_action(right_col, "armario", "ui:shirt", "Armario", _open_wardrobe)
	_add_action(right_col, "cuartos", "ui:house", "Cuartos", _open_rooms)
	_add_action(right_col, "ajustes", "ui:gear", "Ajustes", _open_settings)

	platinum_button = UIKit.button("¡Platinar!", "ui:trophy")
	platinum_button.pressed.connect(func(): Router.go(Router.PLATINUM))
	ui.add_child(platinum_button)
	var pulse := platinum_button.create_tween().set_loops()
	pulse.tween_property(platinum_button, "modulate", Color(1.3, 1.3, 1.6), 0.5)
	pulse.tween_property(platinum_button, "modulate", Color.WHITE, 0.5)

	# Barra inferior: icono de humor + nombre (tocarla permite cambiar el nombre)
	name_bar = PanelContainer.new()
	name_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	name_bar.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			Audio.play("click")
			_open_rename())
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	name_bar.add_child(h)
	mood_icon = UIKit.icon("ui:mood_feliz")
	h.add_child(mood_icon)
	name_label = UIKit.label(GameState.pet.name)
	h.add_child(name_label)
	plat_icon = UIKit.icon("ui:trophy")
	h.add_child(plat_icon)
	plat_label = UIKit.label("")
	h.add_child(plat_label)
	var pencil := UIKit.icon("ui:pencil")
	pencil.modulate.a = 0.6
	h.add_child(pencil)
	ui.add_child(name_bar)
	name_bar.resized.connect(_place_name_bar)

	bubble = SpeechBubble.new()
	ui.add_child(bubble)


func _add_action(parent: Container, id: String, icon_ref: String, tip: String, cb: Callable) -> void:
	var b := UIKit.icon_button(icon_ref, tip, 32)
	b.pressed.connect(cb)
	parent.add_child(b)
	buttons[id] = b


func _layout() -> void:
	screen = UIKit.screen()
	floor_y = screen.y - FLOOR_OFFSET
	bg.position = Vector2(screen.x / 2.0, screen.y - BG_SIZE / 2.0)
	decor.position = bg.position - Vector2(BG_SIZE, BG_SIZE) / 2.0
	onsen_water.position = Vector2(round(screen.x / 2.0 - 150), screen.y - 84)
	hud.layout()
	_place_columns()
	_place_name_bar()
	_stop_walking()
	var x := pet.position.x if pet.position.x > 0 else screen.x / 2.0
	pet.position = Vector2(clampf(x, _min_x(), _max_x()), _pet_floor())
	if GameState.room == "onsen":
		pet.position.x = screen.x / 2.0


func _place_columns() -> void:
	var top := hud.size.y + 8
	left_col.position = Vector2(6, top)
	right_col.position = Vector2(screen.x - 38, top)
	platinum_button.reset_size()
	platinum_button.position = Vector2(round((screen.x - platinum_button.size.x) / 2.0), top)


func _place_name_bar() -> void:
	name_bar.reset_size()
	name_bar.position = Vector2(round((screen.x - name_bar.size.x) / 2.0), screen.y - name_bar.size.y - 2)


func _min_x() -> float:
	return 76.0


func _max_x() -> float:
	return maxf(screen.x - 76.0, 77.0)


func _pet_floor() -> float:
	return floor_y + (6.0 if GameState.room == "onsen" else 0.0)


# ------------------------------------------------------------------ cuartos

func _apply_room() -> void:
	var data: Dictionary = Catalog.ROOMS[GameState.room]
	bg.texture = load(data.bg)
	decor.build(GameState.room)
	onsen_water.visible = GameState.room == "onsen"
	if _room_tween:
		_room_tween.kill()
		_room_tween = null
	bg.modulate = Color.WHITE
	if GameState.room == "disco":
		_room_tween = create_tween().set_loops()
		for c in [Color(1.15, 0.85, 1.1), Color(0.85, 1.0, 1.2), Color(1.2, 1.15, 0.8)]:
			_room_tween.tween_property(bg, "modulate", c, 0.45)
	if _bob_tween:
		_bob_tween.kill()
		_bob_tween = null
	_stop_walking()
	pet.position.y = _pet_floor()
	if GameState.room == "onsen":
		pet.position.x = screen.x / 2.0
		_bob_tween = create_tween().set_loops()
		_bob_tween.tween_property(pet, "position:y", _pet_floor() - 1, 0.8).set_trans(Tween.TRANS_SINE)
		_bob_tween.tween_property(pet, "position:y", _pet_floor() + 1, 0.8).set_trans(Tween.TRANS_SINE)
	_idle_timer = 1.5


# ------------------------------------------------------------------ ciclo

func _process(delta: float) -> void:
	if pet == null:
		return
	hud.refresh()
	bubble.set_anchor_point(pet.position + Vector2(10 if not pet.facing_left else -10, -72))
	_update_needs(delta)
	_update_petting(delta)
	_update_room_fx(delta)
	if GameState.pet.sleeping:
		_update_sleep_fx(delta)
		return
	if _action_running or _ambient_running or _petting:
		return
	_idle_timer -= delta
	if _idle_timer <= 0.0:
		_idle_timer = randf_range(2.5, 5.5)
		_wander()


func _refresh() -> void:
	if pet == null or not GameState.has_pet:
		return
	var m := GameState.mood()
	mood_icon.texture = UIKit.tex("ui:mood_" + PetSim.MOOD_KEYS[m])
	var plat := GameState.platinum_count
	name_label.text = GameState.pet.name
	plat_icon.visible = plat > 0
	plat_label.visible = plat > 0
	plat_label.text = str(plat)
	platinum_button.visible = GameState.can_platinum()
	var sleeping: bool = GameState.pet.sleeping
	for id in ["comer", "jugar", "bailar", "limpiar", "juegos"]:
		buttons[id].disabled = sleeping
	buttons.dormir.icon = UIKit.tex("ui:sun" if sleeping else "ui:moon")
	buttons.dormir.tooltip_text = "Despertar" if sleeping else "Dormir"
	if m != _last_mood:
		if m == PetSim.Mood.MUY_FELIZ:
			_happy_burst()
		elif m < _last_mood and m <= PetSim.Mood.INCOMODO:
			_complain()
		_last_mood = m
	if not _action_running and not _ambient_running and not _petting and _walk_tween == null:
		pet.play(_base_anim())


func _base_anim() -> String:
	if GameState.pet.sleeping:
		return "dormir"
	if GameState.mood() <= PetSim.Mood.INCOMODO:
		return "triste"
	return "idle"


## Pasea o hace una gracia segun el cuarto. Las gracias NO bloquean los botones:
## si el jugador pide algo mientras tanto, se ejecuta al terminar.
func _wander() -> void:
	var m := GameState.mood()
	var happy := m >= PetSim.Mood.NORMAL
	match Catalog.ROOMS[GameState.room].behavior:
		"pastar":
			if happy and randf() < 0.35:
				pet.set_food("item:hierba")
				_ambient("comer", 1, "fx:heart")
				return
		"jugar":
			if happy and randf() < 0.35:
				_ambient("jugar", 2, "fx:star")
				return
		"bailar":
			if happy and randf() < 0.5:
				_ambient("bailar", 2, "fx:note")
				return
		"banarse":
			# En la poza no camina: se relaja y a ratos dormita.
			if randf() < 0.4:
				_ambient("dormir" if happy else "triste", 2, "")
			elif m == PetSim.Mood.MUY_FELIZ and randf() < 0.3:
				_ambient("feliz", 1, "fx:heart")
			return
	if m == PetSim.Mood.MUY_FELIZ and randf() < 0.25:
		_ambient("feliz", 1, "fx:heart")
		return
	if randf() < 0.55:
		var target := clampf(pet.position.x + randf_range(-140, 140), _min_x(), _max_x())
		if absf(target - pet.position.x) < 20:
			return
		pet.facing_left = target < pet.position.x
		pet.play("caminar")
		var speed := 22.0 if m <= PetSim.Mood.INCOMODO else 36.0
		_walk_tween = create_tween()
		_walk_tween.tween_property(pet, "position:x", target, absf(target - pet.position.x) / speed)
		_walk_tween.tween_callback(func():
			_walk_tween = null
			if not _action_running and not _ambient_running and not _petting:
				pet.play(_base_anim()))


func _stop_walking() -> void:
	if _walk_tween:
		_walk_tween.kill()
		_walk_tween = null


func _ambient(anim: String, loops: int, fx_ref: String) -> void:
	_ambient_running = true
	_spawn_fx_during(anim, loops, fx_ref)
	await pet.play_action(anim, loops, "")
	_ambient_running = false
	if not _petting:
		pet.play(_base_anim())
	_run_queued()


## Ejecuta la accion ya o la deja en cola si el capibara esta ocupado.
func _request(action: Callable) -> void:
	if _petting:
		_end_petting()
	_stop_walking()
	if _action_running or _ambient_running:
		_queued = action
		return
	action.call()


func _run_queued() -> void:
	if _queued.is_valid() and not _action_running and not _ambient_running:
		var a := _queued
		_queued = Callable()
		a.call()


func _update_needs(delta: float) -> void:
	if GameState.pet.sleeping:
		bubble.hide_bubble()
		return
	var needs := GameState.needs()
	if needs.is_empty() or _petting:
		bubble.hide_bubble()
	else:
		_need_timer -= delta
		if _need_timer <= 0.0:
			_need_timer = 3.0
			_need_index += 1
		bubble.show_need(Catalog.NEEDS[needs[_need_index % needs.size()]])
		if GameState.mood() <= PetSim.Mood.INCOMODO:
			_complain_timer -= delta
			if _complain_timer <= 0.0:
				_complain()
	if GameState.mood() == PetSim.Mood.MUY_FELIZ:
		_happy_timer -= delta
		if _happy_timer <= 0.0:
			_happy_burst()


func _complain() -> void:
	_complain_timer = 20.0
	Audio.play("complain", 0.05)
	bubble.shake()


func _happy_burst() -> void:
	_happy_timer = randf_range(35.0, 55.0)
	Audio.play("happy", 0.08)
	bubble.say(Catalog.REACTIONS.feliz, 1.5)
	UIKit.float_fx(world, "fx:heart", pet.position + Vector2(0, -60), 4)


func _update_sleep_fx(delta: float) -> void:
	_zzz_timer -= delta
	if _zzz_timer <= 0.0:
		_zzz_timer = 1.6
		UIKit.float_fx(world, "ui:zzz", pet.position + Vector2(30 if not pet.facing_left else -30, -50), 1, 4)


func _update_room_fx(delta: float) -> void:
	if GameState.room != "onsen":
		return
	_steam_timer -= delta
	if _steam_timer <= 0.0:
		_steam_timer = 0.7
		UIKit.float_fx(world, "fx:dust", Vector2(screen.x / 2.0 + randf_range(-120, 120), screen.y - 70), 1, 4)


# ------------------------------------------------------------------ caricias

func _unhandled_input(event: InputEvent) -> void:
	if pet == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if PET_HIT.has_point(event.position - pet.position):
				_press_pos = event.position
				_press_time = 0.0
				_stroke = 0.0
		elif _press_pos != null:
			if _petting:
				_end_petting()
			else:
				_poke()
			_press_pos = null
	elif event is InputEventMouseMotion and _press_pos != null:
		_stroke += event.relative.length()
		if not _petting and _stroke > 14.0:
			_start_petting()


func _update_petting(delta: float) -> void:
	if _press_pos != null and not _petting:
		_press_time += delta
		if _press_time > 0.35:
			_start_petting()
	if not _petting:
		return
	_pet_tick -= delta
	if _pet_tick <= 0.0:
		_pet_tick = 0.5
		UIKit.float_fx(world, "fx:heart", pet.position + Vector2(0, -60), 1, 20)
		if _pet_gain < PET_SESSION_MAX:
			GameState.caress(1.5)
			_pet_gain += 1.5
	_purr_timer -= delta
	if _purr_timer <= 0.0:
		_purr_timer = 1.3
		Audio.play("purr", 0.05)


func _start_petting() -> void:
	if GameState.pet.sleeping:
		bubble.say(Catalog.REACTIONS.despierto, 1.5)
		Audio.play("complain", 0.05)
		_press_pos = null
		return
	if _action_running:
		return
	_petting = true
	_pet_gain = 0.0
	_pet_tick = 0.0
	_purr_timer = 0.0
	_stop_walking()
	pet.play("feliz")
	Audio.play("happy", 0.08)
	bubble.say(Catalog.REACTIONS.caricia, 1.5)


func _end_petting() -> void:
	if not _petting:
		return
	_petting = false
	_press_pos = null
	if _pet_gain > 0.0:
		GameState.add_xp(1)
	bubble.say(Catalog.REACTIONS.caricia, 1.2)
	if not _ambient_running and not _action_running:
		pet.play(_base_anim())
	_idle_timer = 2.0
	_run_queued()


## Toque corto: el capibara saluda con su carita de humor.
func _poke() -> void:
	if GameState.pet.sleeping:
		bubble.say(Catalog.REACTIONS.durmiendo, 1.2)
		return
	if _action_running or _ambient_running:
		return
	Audio.play("happy", 0.15, -4.0)
	bubble.say(["ui:mood_" + PetSim.MOOD_KEYS[GameState.mood()]], 1.2)
	UIKit.float_fx(world, "fx:heart", pet.position + Vector2(0, -60), 1)


# ------------------------------------------------------------------ acciones

func _spawn_fx_during(anim: String, loops: int, fx_ref: String) -> void:
	if fx_ref == "":
		return
	var dur := AsepriteSheet.anim_duration(anim) * loops
	for i in maxi(1, int(dur / 0.6)):
		get_tree().create_timer(i * 0.6).timeout.connect(func():
			if is_instance_valid(pet):
				UIKit.float_fx(world, fx_ref, pet.position + Vector2(0, -50), 2))


## Accion del jugador: animacion completa; al terminar corre lo que este en cola.
func _perform(anim: String, loops: int, sound: String, fx_ref: String) -> void:
	_action_running = true
	_stop_walking()
	if sound != "":
		Audio.play(sound, 0.05)
	_spawn_fx_during(anim, loops, fx_ref)
	await pet.play_action(anim, loops, "")
	_action_running = false
	pet.play(_base_anim())
	_refresh()
	_run_queued()


func _show_result(result: String) -> bool:
	if result == "ok":
		return true
	bubble.say(Catalog.REACTIONS.get(result, ["ui:emo_sad"]))
	Audio.play("error")
	return false


func _open_food() -> void:
	_open_modal("Comida", 456)
	var grid := modal.grid(84)
	var specials := []
	for id in Catalog.FOODS:
		var data: Dictionary = Catalog.FOODS[id]
		var free: bool = data.get("free", false)
		var count: int = GameState.food.get(id, 0)
		if not free and count <= 0:
			continue
		if data.get("special", false):
			specials.append(id)
			continue
		var sub := "x%d" % count
		if id == "hierba":
			sub = "Gratis %d%%" % int(round(PetSim.hierba_mult(GameState.pet) * 100))
		grid.add_child(_food_card(id, sub))
	if not specials.is_empty():
		var left := PetSim.specials_left(GameState.pet, GameState.now())
		var head := UIKit.label("Especiales · hoy quedan %d" % left, UIKit.FONT, UIKit.BROWN)
		modal.body.add_child(head)
		var sgrid := modal.grid(84)
		for id in specials:
			var pct := int(round(PetSim.special_mult(GameState.pet, id) * 100))
			var c := _food_card(id, "x%d · %d%%" % [GameState.food[id], pct])
			c.disabled = left <= 0
			sgrid.add_child(c)
	if GameState.food.is_empty():
		modal.body.add_child(UIKit.label("Compra más comida en la tienda", UIKit.FONT, UIKit.BROWN))


func _food_card(id: String, sub: String) -> Button:
	var data: Dictionary = Catalog.FOODS[id]
	var c := Modal.card(data.icon, data.name, sub)
	c.pressed.connect(func():
		_close_modal()
		_request(_do_feed.bind(id)))
	return c


func _do_feed(id: String) -> void:
	if not _show_result(GameState.feed(id)):
		return
	pet.set_food(Catalog.FOODS[id].icon)
	_perform("comer", 1, "eat", "")


func _open_toys() -> void:
	_open_modal("Juguetes", 380)
	var grid := modal.grid(84)
	for id in GameState.toys:
		var data: Dictionary = Catalog.TOYS[id]
		var c := Modal.card(data.icon, data.name, "", Vector2(84, 64))
		c.pressed.connect(func():
			_close_modal()
			_request(_do_play.bind(id)))
		grid.add_child(c)


func _do_play(id: String) -> void:
	if not _show_result(GameState.play_with(id)):
		return
	var toy_fx: String = Catalog.TOYS[id].icon if id != "pelota" else "fx:star"
	_perform("jugar", 2, "play", toy_fx)


func _do_dance() -> void:
	if not _show_result(GameState.dance()):
		return
	_perform("bailar", 2, "dance", "fx:note")


func _do_clean() -> void:
	if not _show_result(GameState.clean()):
		return
	_perform("feliz", 2, "clean", "fx:bubble")


func _on_sleep() -> void:
	if _petting:
		_end_petting()
	_queued = Callable()
	GameState.set_sleeping(not GameState.pet.sleeping)


func _on_sleep_changed(sleeping: bool, instant := false) -> void:
	_stop_walking()
	var target := NIGHT_COLOR if sleeping else Color.WHITE
	if instant:
		night.color = target
	else:
		create_tween().tween_property(night, "color", target, 0.6)
		Audio.play("sleep" if sleeping else "wake")
	if not _action_running:
		pet.play(_base_anim())
	_refresh()


func _on_level_up(level: int, bonus: int) -> void:
	Audio.play("levelup")
	var banner := UIKit.label("¡Nivel %d!  +%d" % [level, bonus])
	banner.add_theme_stylebox_override("normal", UIKit.stylebox(UIKit.GOLD, UIKit.INK, 2, 3, 4))
	ui.add_child(banner)
	banner.reset_size()
	var top := hud.size.y + 46
	banner.position = Vector2(round((screen.x - banner.size.x) / 2.0), top + 16)
	var t := banner.create_tween()
	t.tween_property(banner, "position:y", top, 0.4).set_trans(Tween.TRANS_BACK)
	t.tween_interval(1.6)
	t.tween_property(banner, "modulate:a", 0.0, 0.4)
	t.tween_callback(banner.queue_free)
	UIKit.float_fx(world, "fx:star", pet.position + Vector2(0, -60), 6, 40)
	if level >= PetSim.MAX_LEVEL:
		bubble.say(Catalog.REACTIONS.platinar, 4.0)


func _toast(text: String) -> void:
	var l := UIKit.label(text)
	l.add_theme_stylebox_override("normal", UIKit.stylebox(UIKit.PAPER, UIKit.INK, 2, 3, 4))
	l.z_index = 50
	ui.add_child(l)
	l.reset_size()
	l.position = Vector2(round((screen.x - l.size.x) / 2.0), screen.y - 70)
	var t := l.create_tween()
	t.tween_interval(2.0)
	t.tween_property(l, "modulate:a", 0.0, 0.4)
	t.tween_callback(l.queue_free)


# ------------------------------------------------------------------ ventanas

func _open_modal(title: String, width := 340, right_half := false) -> void:
	_close_modal()
	modal = Modal.open(ui, title, width, right_half)


func _close_modal() -> void:
	if is_instance_valid(modal):
		modal.close()
	modal = null


func _coins_header() -> void:
	var coins := HBoxContainer.new()
	coins.add_child(UIKit.icon("ui:coin"))
	coins.add_child(UIKit.label(str(GameState.coins)))
	modal.header_extra.add_child(coins)


func _open_games() -> void:
	if not GameState.can_play_minigame():
		bubble.say(["ui:emo_tired", "ui:gamepad"])
		Audio.play("error")
		return
	_open_modal("Minijuegos", 420)
	var grid := modal.grid(92)
	for id in Catalog.GAMES:
		var data: Dictionary = Catalog.GAMES[id]
		var best: int = GameState.best_scores.get(id, 0)
		var c := Modal.card(data.icon, data.name, "Récord %d" % best, Vector2(92, 76))
		c.pressed.connect(func(): Router.go(data.scene))
		grid.add_child(c)


func _open_shop(tab := "food", slot := "cabeza") -> void:
	_open_modal("Tienda", 456)
	_coins_header()
	var tabs := HBoxContainer.new()
	modal.body.add_child(tabs)
	for t in [["food", "Comida", "item:manzana"], ["toy", "Juguetes", "item:pelota"], ["clothes", "Ropa", "ui:shirt"]]:
		var b := UIKit.button(t[1], t[2])
		b.disabled = t[0] == tab
		b.pressed.connect(_open_shop.bind(t[0]))
		tabs.add_child(b)
	if tab == "clothes":
		_slot_filter(slot, func(sl): _open_shop("clothes", sl))

	var grid := modal.grid(84)
	var table: Dictionary = {"food": Catalog.FOODS, "toy": Catalog.TOYS, "clothes": Catalog.CLOTHES}[tab]
	for id in table:
		var data: Dictionary = table[id]
		if data.get("free", false):
			continue
		if tab == "clothes" and data.slot != slot:
			continue
		var owned := GameState.owns(tab, id)
		var price := GameState.price_of(tab, id)
		var sub := "Tienes" if owned else "$%d" % price
		var full := false
		if tab == "food":
			full = GameState.food_stock_full(id)
			sub = "Máx. %d" % Catalog.SPECIAL_MAX_STOCK if full else "$%d (%d)" % [price, GameState.food.get(id, 0)]
		var c := Modal.card(data.icon, data.name, sub)
		c.disabled = owned or full or GameState.coins < price
		c.pressed.connect(_buy.bind(tab, id, slot))
		grid.add_child(c)


## Fila de botones Cabeza / Cara / Cuello para filtrar la ropa.
func _slot_filter(current: String, on_pick: Callable) -> void:
	var row := HBoxContainer.new()
	modal.body.add_child(row)
	for sl in Catalog.SLOTS:
		var b := UIKit.button(Catalog.SLOT_NAMES[sl])
		b.disabled = sl == current
		b.pressed.connect(func(): on_pick.call(sl))
		row.add_child(b)


func _buy(kind: String, id: String, slot := "cabeza") -> void:
	var r := GameState.buy(kind, id)
	Audio.play("buy" if r == "ok" else "error")
	_open_shop(kind, slot)


func _open_wardrobe(slot := "") -> void:
	_open_modal("Armario", 260, true)
	_stop_walking()
	if not UiSetup.is_portrait() and GameState.room != "onsen":
		create_tween().tween_property(pet, "position:x", screen.x * 0.25, 0.4)
		pet.facing_left = false
	modal.closed.connect(func(): _idle_timer = 1.0)
	if GameState.clothes.is_empty():
		modal.body.add_child(UIKit.label("Aún no tienes ropa.\n¡Cómprala en la tienda!", UIKit.FONT, UIKit.BROWN))
		return
	if slot == "":
		# Abre en la primera zona que tenga ropa.
		for sl in Catalog.SLOTS:
			if GameState.clothes.any(func(id): return Catalog.CLOTHES[id].slot == sl):
				slot = sl
				break
	_slot_filter(slot, func(sl): _open_wardrobe(sl))
	var grid := modal.grid(76)
	var shown := 0
	for id in GameState.clothes:
		var data: Dictionary = Catalog.CLOTHES[id]
		if data.slot != slot:
			continue
		shown += 1
		var on: bool = GameState.equipped[data.slot] == id
		var c := Modal.card(data.icon, data.name, "Puesto" if on else "", Vector2(76, 76))
		if on:
			c.add_theme_stylebox_override("normal", UIKit.stylebox(Color("a8e07a"), UIKit.INK, 2, 4))
		c.pressed.connect(func():
			GameState.toggle_clothes(id)
			bubble.say(Catalog.REACTIONS.feliz, 1.2)
			Audio.play("happy", 0.1)
			_open_wardrobe(slot))
		grid.add_child(c)
	if shown == 0:
		modal.body.add_child(UIKit.label("Nada para esta zona.\n¡Búscalo en la tienda!", UIKit.FONT, UIKit.BROWN))


func _open_rooms() -> void:
	_open_modal("Cuartos", 456)
	_coins_header()
	var grid := modal.grid(130)
	for id in Catalog.ROOMS:
		var data: Dictionary = Catalog.ROOMS[id]
		var owned := GameState.owns("room", id)
		var here: bool = GameState.room == id
		var b := UIKit.button("", "", Vector2(130, 96))
		b.clip_contents = true
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", -2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		var thumb := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = load(data.bg)
		at.region = Rect2(BG_SIZE / 2 - 160, BG_SIZE - 180, 320, 180)
		thumb.texture = at
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.custom_minimum_size = Vector2(96, 54)
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(thumb)
		var sub := "Aquí" if here else ("Ir" if owned else "$%d" % data.price)
		var l := UIKit.label("%s · %s" % [data.name, sub])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		b.tooltip_text = _room_bonus_text(data)
		b.disabled = here or (not owned and GameState.coins < data.price)
		if here:
			b.add_theme_stylebox_override("disabled", UIKit.stylebox(Color("a8e07a"), UIKit.INK, 2, 4))
		b.pressed.connect(func():
			if not GameState.owns("room", id):
				if GameState.buy("room", id) != "ok":
					Audio.play("error")
					return
				Audio.play("buy")
			GameState.set_room(id)
			_close_modal()
			bubble.say(Catalog.REACTIONS.cuarto, 1.5))
		grid.add_child(b)
	var deco := UIKit.button("Decorar %s" % Catalog.ROOMS[GameState.room].name, "ui:paint")
	deco.pressed.connect(_open_decor)
	modal.body.add_child(deco)
	var hint := UIKit.label("Cada cuarto cuida una barra y cambia lo que hace tu capibara.", UIKit.FONT, UIKit.BROWN)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.x = modal.width - 20
	modal.body.add_child(hint)


## Decoracion del cuarto actual: primero se elige el hueco y luego el adorno.
func _open_decor(slot := "") -> void:
	var room_id := GameState.room
	var slots: Dictionary = Catalog.DECOR_SLOTS.get(room_id, {})
	if slot == "":
		_open_modal("Decorar · %s" % Catalog.ROOMS[room_id].name, 456)
		_coins_header()
		var grid := modal.grid(100)
		var placed := GameState.decor_in(room_id)
		for sl in slots:
			var id: String = placed.get(sl, "")
			var icon: String = ("decor:" + id) if id != "" else "ui:paint"
			var c := Modal.card(icon, Catalog.DECOR_SLOT_NAMES[sl],
				Catalog.DECOR[id].name if id != "" else "Vacío", Vector2(100, 76))
			c.pressed.connect(_open_decor.bind(sl))
			grid.add_child(c)
		var hint := UIKit.label("Los adornos se mueven solos. Se compran una vez y puedes cambiarlos de lugar.",
			UIKit.FONT, UIKit.BROWN)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.custom_minimum_size.x = modal.width - 20
		modal.body.add_child(hint)
		return

	_open_modal(Catalog.DECOR_SLOT_NAMES[slot], 456)
	_coins_header()
	var back := UIKit.button("Huecos", "ui:back")
	back.pressed.connect(_open_decor.bind(""))
	modal.body.add_child(back)
	var grid := modal.grid(92)
	var current: String = GameState.decor_in(room_id).get(slot, "")
	if current != "":
		var off := Modal.card("ui:cross", "Quitar", "", Vector2(92, 76))
		off.pressed.connect(_place_decor.bind(slot, ""))
		grid.add_child(off)
	for id in Catalog.DECOR:
		if not Catalog.decor_fits(id, room_id, slot):
			continue
		var data: Dictionary = Catalog.DECOR[id]
		var owned := GameState.owns("decor", id)
		var sub := "Puesto" if id == current else ("Poner" if owned else "$%d" % data.price)
		var c := Modal.card("decor:" + id, data.name, sub, Vector2(92, 76))
		c.disabled = id == current or (not owned and GameState.coins < data.price)
		if id == current:
			c.add_theme_stylebox_override("disabled", UIKit.stylebox(Color("a8e07a"), UIKit.INK, 2, 4))
		c.pressed.connect(func():
			if not GameState.owns("decor", id):
				if GameState.buy("decor", id) != "ok":
					Audio.play("error")
					return
				Audio.play("buy")
			_place_decor(slot, id))
		grid.add_child(c)


func _place_decor(slot: String, id: String) -> void:
	GameState.place_decor(GameState.room, slot, id)
	decor.build(GameState.room, slot if id != "" else "")
	_close_modal()
	if id != "":
		Audio.play("happy", 0.1)
		bubble.say(Catalog.REACTIONS.decor, 1.5)
		UIKit.float_fx(world, "fx:star", decor.slot_position(slot), 4, 30)
	else:
		Audio.play("click")


func _room_bonus_text(data: Dictionary) -> String:
	var parts := []
	for s in data.mods:
		parts.append("%s baja %d%% más lento" % [s.capitalize(), int(round((1.0 - data.mods[s]) * 100))])
	return ", ".join(parts) if parts else "Tu cuarto de siempre"


func _open_rename() -> void:
	_open_modal("Cambiar nombre", 300)
	var edit := LineEdit.new()
	edit.max_length = 12
	edit.text = GameState.pet.name
	edit.select_all_on_focus = true
	modal.body.add_child(edit)
	var price := HBoxContainer.new()
	price.add_child(UIKit.label("Cuesta"))
	price.add_child(UIKit.icon("ui:coin"))
	price.add_child(UIKit.label(str(Catalog.RENAME_PRICE)))
	modal.body.add_child(price)
	var ok := UIKit.button("Cambiar", "ui:pencil")
	ok.disabled = GameState.coins < Catalog.RENAME_PRICE
	modal.body.add_child(ok)
	var apply := func():
		var r := GameState.rename(edit.text)
		if r == "ok":
			Audio.play("buy")
			_close_modal()
			_refresh()
			bubble.say(Catalog.REACTIONS.nuevo_nombre, 2.0)
		else:
			Audio.play("error")
	ok.pressed.connect(apply)
	edit.text_submitted.connect(func(_t): apply.call())
	if GameState.coins < Catalog.RENAME_PRICE:
		modal.body.add_child(UIKit.label("No tienes monedas suficientes", UIKit.FONT, UIKit.RED))


func _open_settings() -> void:
	_open_modal("Ajustes", 360)
	var sound := UIKit.button("Sonido: %s" % ("no" if GameState.muted else "sí"),
		"ui:sound_off" if GameState.muted else "ui:sound_on")
	sound.pressed.connect(func():
		GameState.muted = not GameState.muted
		SaveManager.save_game()
		_open_settings())
	modal.body.add_child(sound)

	var rename := UIKit.button("Cambiar nombre ($%d)" % Catalog.RENAME_PRICE, "ui:pencil")
	rename.pressed.connect(_open_rename)
	modal.body.add_child(rename)

	var info := UIKit.label("Tu partida se guarda solo en este dispositivo. Haz una copia para llevarla a otro.",
		UIKit.FONT, UIKit.BROWN)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = modal.width - 20
	modal.body.add_child(info)

	var row := HFlowContainer.new()
	modal.body.add_child(row)
	var dl := UIKit.button("Guardar copia", "ui:download")
	dl.pressed.connect(func():
		var where := SaveManager.download_backup()
		_toast("Copia guardada" if OS.has_feature("web") else "Copia en: " + where.get_file()))
	row.add_child(dl)
	var copy := UIKit.button("Copiar código", "ui:check")
	copy.pressed.connect(func():
		DisplayServer.clipboard_set(SaveManager.export_code())
		_toast("Código copiado"))
	row.add_child(copy)
	if OS.has_feature("web"):
		var up := UIKit.button("Cargar copia", "ui:upload")
		up.pressed.connect(func(): SaveManager.pick_backup_file(_on_imported))
		row.add_child(up)

	var paste_row := HBoxContainer.new()
	modal.body.add_child(paste_row)
	var code := LineEdit.new()
	code.placeholder_text = "Pega aquí un código"
	code.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paste_row.add_child(code)
	var load_b := UIKit.button("Cargar", "ui:upload")
	load_b.pressed.connect(func(): _on_imported(SaveManager.import_code(code.text)))
	paste_row.add_child(load_b)

	var credit := UIKit.label(Catalog.CREDIT, UIKit.FONT, UIKit.BROWN)
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modal.body.add_child(credit)


func _on_imported(ok: bool) -> void:
	if ok:
		Audio.play("coin")
		_close_modal()
		Router.go(Router.start_screen())
	else:
		Audio.play("error")
		_toast("Esa copia no es válida")
