extends Node2D
## Pantalla principal: habitacion, capibara, HUD, acciones y ventanas.

const FLOOR_Y := 214.0
const MIN_X := 100.0
const MAX_X := 380.0
const NIGHT_COLOR := Color(0.38, 0.38, 0.62)

const MESSAGES := {
	"lleno": ["ui:check", "¡Estoy lleno!"],
	"cansado": ["ui:moon", "Estoy muy cansado..."],
	"durmiendo": ["ui:zzz", "Zzz..."],
	"limpio": ["ui:drop", "¡Ya estoy limpio!"],
	"sin_comida": ["ui:bag", "No hay de eso..."],
}

var pet: Pet
var world: Node2D
var night: CanvasModulate
var ui: CanvasLayer
var hud: Hud
var bubble: SpeechBubble
var name_bar: PanelContainer
var mood_icon: TextureRect
var name_label: Label
var platinum_button: Button
var buttons := {}
var modal: Modal

var busy := false
var _walk_tween: Tween
var _idle_timer := 2.0
var _complain_timer := 4.0
var _happy_timer := 20.0
var _need_timer := 0.0
var _need_index := 0
var _zzz_timer := 0.0
var _last_mood := -1


func _ready() -> void:
	if not GameState.has_pet:
		Router.go.call_deferred(Router.start_screen())
		return
	_build_world()
	_build_ui()
	GameState.stats_changed.connect(_refresh)
	GameState.xp_changed.connect(_refresh)
	GameState.coins_changed.connect(_refresh)
	GameState.level_up.connect(_on_level_up)
	GameState.sleep_changed.connect(_on_sleep_changed)
	GameState.equipped_changed.connect(func(): pet.set_outfit(GameState.equipped_list()))
	GameState.ran_away.connect(func(): Router.go(Router.RAN_AWAY))
	_on_sleep_changed(GameState.pet.sleeping, true)
	_last_mood = GameState.mood()
	_refresh()
	if UiSetup.has_arg("open"):
		var opener := {"food": _open_food, "toys": _open_toys, "games": _open_games,
			"shop": _open_shop, "wardrobe": _open_wardrobe}
		opener.get(UiSetup.arg("open"), func(): pass).call()


# ------------------------------------------------------------------ construccion

func _build_world() -> void:
	world = Node2D.new()
	add_child(world)
	var bg := Sprite2D.new()
	bg.texture = load("res://assets/ui/bg/room.png")
	bg.centered = false
	world.add_child(bg)
	pet = Pet.new()
	pet.scale = Vector2(2, 2)
	pet.position = Vector2(240, FLOOR_Y)
	pet.set_color_index(GameState.pet.color_index)
	pet.set_outfit(GameState.equipped_list())
	world.add_child(pet)
	night = CanvasModulate.new()
	add_child(night)


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	hud = Hud.new()
	ui.add_child(hud)

	var left := VBoxContainer.new()
	left.position = Vector2(6, 38)
	left.add_theme_constant_override("separation", 4)
	ui.add_child(left)
	_add_action(left, "comer", "item:manzana", "Comer", _open_food)
	_add_action(left, "jugar", "item:pelota", "Jugar", _open_toys)
	_add_action(left, "bailar", "ui:note", "Bailar", _on_dance)
	_add_action(left, "limpiar", "ui:bubbles", "Bañar", _on_clean)
	_add_action(left, "dormir", "ui:moon", "Dormir", _on_sleep)

	var right := VBoxContainer.new()
	right.position = Vector2(442, 38)
	right.add_theme_constant_override("separation", 4)
	ui.add_child(right)
	_add_action(right, "juegos", "ui:gamepad", "Minijuegos", _open_games)
	_add_action(right, "tienda", "ui:bag", "Tienda", _open_shop)
	_add_action(right, "armario", "ui:shirt", "Armario", _open_wardrobe)

	platinum_button = UIKit.button("¡Platinar!", "ui:trophy")
	platinum_button.position = Vector2(184, 34)
	platinum_button.pressed.connect(func(): Router.go(Router.PLATINUM))
	ui.add_child(platinum_button)
	var pulse := platinum_button.create_tween().set_loops()
	pulse.tween_property(platinum_button, "modulate", Color(1.3, 1.3, 1.6), 0.5)
	pulse.tween_property(platinum_button, "modulate", Color.WHITE, 0.5)

	# Barra inferior: icono de humor + nombre
	name_bar = PanelContainer.new()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	name_bar.add_child(h)
	mood_icon = UIKit.icon("ui:mood_feliz")
	h.add_child(mood_icon)
	name_label = UIKit.label(GameState.pet.name)
	h.add_child(name_label)
	ui.add_child(name_bar)
	name_bar.resized.connect(_place_name_bar)
	_place_name_bar.call_deferred()

	bubble = SpeechBubble.new()
	ui.add_child(bubble)


func _place_name_bar() -> void:
	name_bar.reset_size()
	name_bar.position = Vector2(round((480 - name_bar.size.x) / 2.0), 270 - name_bar.size.y - 2)


func _add_action(parent: Container, id: String, icon_ref: String, tip: String, cb: Callable) -> void:
	var b := UIKit.icon_button(icon_ref, tip, 32)
	b.pressed.connect(cb)
	parent.add_child(b)
	buttons[id] = b


# ------------------------------------------------------------------ ciclo

func _process(delta: float) -> void:
	if pet == null:
		return
	hud.refresh()
	bubble.set_anchor_point(pet.position + Vector2(10 if not pet.facing_left else -10, -72))
	_update_needs(delta)
	if busy or GameState.pet.sleeping:
		_update_sleep_fx(delta)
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
	name_label.text = GameState.pet.name + ("  ★%d" % plat if plat > 0 else "")
	_place_name_bar.call_deferred()
	platinum_button.visible = GameState.can_platinum()
	var sleeping: bool = GameState.pet.sleeping
	for id in buttons:
		if id != "dormir":
			buttons[id].disabled = busy or (sleeping and id in ["comer", "jugar", "bailar", "limpiar", "juegos"])
	buttons.dormir.disabled = busy
	buttons.dormir.icon = UIKit.tex("ui:sun" if sleeping else "ui:moon")
	buttons.dormir.tooltip_text = "Despertar" if sleeping else "Dormir"
	if m != _last_mood:
		if m == PetSim.Mood.MUY_FELIZ:
			_happy_burst()
		elif m < _last_mood and m <= PetSim.Mood.INCOMODO:
			_complain()
		_last_mood = m
	if not busy and not sleeping and _walk_tween == null:
		pet.play(_base_anim())


func _base_anim() -> String:
	if GameState.pet.sleeping:
		return "dormir"
	if GameState.mood() <= PetSim.Mood.INCOMODO:
		return "triste"
	return "idle"


## Pasea por la habitacion o hace alguna gracia.
func _wander() -> void:
	var m := GameState.mood()
	if m == PetSim.Mood.MUY_FELIZ and randf() < 0.25:
		_perform("feliz", 1, "", "fx:heart")
		return
	if randf() < 0.55:
		var target := clampf(pet.position.x + randf_range(-140, 140), MIN_X, MAX_X)
		if absf(target - pet.position.x) < 20:
			return
		pet.facing_left = target < pet.position.x
		pet.play("caminar")
		var speed := 22.0 if m <= PetSim.Mood.INCOMODO else 36.0
		_walk_tween = create_tween()
		_walk_tween.tween_property(pet, "position:x", target, absf(target - pet.position.x) / speed)
		_walk_tween.tween_callback(func():
			_walk_tween = null
			if not busy:
				pet.play(_base_anim()))


func _stop_walking() -> void:
	if _walk_tween:
		_walk_tween.kill()
		_walk_tween = null


func _update_needs(delta: float) -> void:
	if GameState.pet.sleeping:
		bubble.hide_bubble()
		return
	var needs := GameState.needs()
	if needs.is_empty():
		bubble.hide_bubble()
	else:
		_need_timer -= delta
		if _need_timer <= 0.0:
			_need_timer = 3.0
			_need_index += 1
		var need: Dictionary = Catalog.NEEDS[needs[_need_index % needs.size()]]
		bubble.show_need(need.icon, need.text)
		# Queja con sonido cuando esta incomodo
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
	UIKit.float_fx(world, "fx:heart", pet.position + Vector2(0, -60), 4)


func _update_sleep_fx(delta: float) -> void:
	if not GameState.pet.sleeping:
		return
	_zzz_timer -= delta
	if _zzz_timer <= 0.0:
		_zzz_timer = 1.6
		UIKit.float_fx(world, "ui:zzz", pet.position + Vector2(30 if not pet.facing_left else -30, -50), 1, 4)


# ------------------------------------------------------------------ acciones

## Reproduce una animacion bloqueando otras acciones mientras dura.
func _perform(anim: String, loops: int, sound: String, fx_ref: String) -> void:
	busy = true
	_stop_walking()
	_refresh()
	if sound != "":
		Audio.play(sound, 0.05)
	var dur := AsepriteSheet.anim_duration(anim) * loops
	if fx_ref != "":
		var bursts := maxi(1, int(dur / 0.6))
		for i in bursts:
			get_tree().create_timer(i * 0.6).timeout.connect(func():
				if is_instance_valid(pet):
					UIKit.float_fx(world, fx_ref, pet.position + Vector2(0, -50), 2))
	await pet.play_action(anim, loops, _base_anim())
	busy = false
	_refresh()


func _show_result(result: String) -> bool:
	if result == "ok":
		return true
	var msg: Array = MESSAGES.get(result, ["ui:cross", "..."])
	bubble.say(msg[0], msg[1])
	Audio.play("error")
	return false


func _open_food() -> void:
	_open_modal("Comida", 456)
	var grid := GridContainer.new()
	grid.columns = 5
	modal.body.add_child(grid)
	for id in Catalog.FOODS:
		var data: Dictionary = Catalog.FOODS[id]
		var free: bool = data.get("free", false)
		var count: int = GameState.food.get(id, 0)
		if not free and count <= 0:
			continue
		var c := Modal.card(data.icon, data.name, "∞" if free else "x%d" % count, Vector2(84, 76))
		c.pressed.connect(_feed.bind(id))
		grid.add_child(c)
	if GameState.food.is_empty():
		modal.body.add_child(UIKit.label("Compra más comida en la tienda", 16, UIKit.BROWN))


func _feed(id: String) -> void:
	_close_modal()
	if not _show_result(GameState.feed(id)):
		return
	pet.facing_left = false
	_perform("comer", 1, "eat", "")


func _open_toys() -> void:
	_open_modal("Juguetes", 360)
	var grid := GridContainer.new()
	grid.columns = 4
	modal.body.add_child(grid)
	for id in GameState.toys:
		var data: Dictionary = Catalog.TOYS[id]
		var c := Modal.card(data.icon, data.name, "", Vector2(80, 64))
		c.pressed.connect(_play_toy.bind(id))
		grid.add_child(c)


func _play_toy(id: String) -> void:
	_close_modal()
	if not _show_result(GameState.play_with(id)):
		return
	var toy_fx: String = Catalog.TOYS[id].icon if id != "pelota" else "fx:star"
	_perform("jugar", 2, "play", toy_fx)


func _on_dance() -> void:
	if not _show_result(GameState.dance()):
		return
	_perform("bailar", 2, "dance", "fx:note")


func _on_clean() -> void:
	if not _show_result(GameState.clean()):
		return
	_perform("feliz", 2, "clean", "fx:bubble")


func _on_sleep() -> void:
	GameState.set_sleeping(not GameState.pet.sleeping)


func _on_sleep_changed(sleeping: bool, instant := false) -> void:
	_stop_walking()
	var target := NIGHT_COLOR if sleeping else Color.WHITE
	if instant:
		night.color = target
	else:
		create_tween().tween_property(night, "color", target, 0.6)
		Audio.play("sleep" if sleeping else "wake")
	pet.play(_base_anim())
	_refresh()


func _on_level_up(level: int, bonus: int) -> void:
	Audio.play("levelup")
	var banner := UIKit.label("¡Nivel %d!  +%d" % [level, bonus], 16)
	banner.add_theme_color_override("font_outline_color", UIKit.PAPER)
	banner.add_theme_constant_override("outline_size", 6)
	banner.position = Vector2(190, 60)
	ui.add_child(banner)
	var t := banner.create_tween()
	t.tween_property(banner, "position:y", 44.0, 0.4).set_trans(Tween.TRANS_BACK)
	t.tween_interval(1.6)
	t.tween_property(banner, "modulate:a", 0.0, 0.4)
	t.tween_callback(banner.queue_free)
	UIKit.float_fx(world, "fx:star", pet.position + Vector2(0, -60), 6, 40)
	if level >= PetSim.MAX_LEVEL:
		bubble.say("ui:trophy", "¡Puedo platinar!", 4.0)


# ------------------------------------------------------------------ ventanas

func _open_modal(title: String, width := 340, right_half := false) -> void:
	_close_modal()
	modal = Modal.open(ui, title, width, right_half)


func _close_modal() -> void:
	if is_instance_valid(modal):
		modal.close()
	modal = null


func _open_games() -> void:
	if not GameState.can_play_minigame():
		bubble.say("ui:moon", "Estoy cansado para jugar...")
		Audio.play("error")
		return
	_open_modal("Minijuegos", 400)
	var grid := GridContainer.new()
	grid.columns = 4
	modal.body.add_child(grid)
	for id in Catalog.GAMES:
		var data: Dictionary = Catalog.GAMES[id]
		var best: int = GameState.best_scores.get(id, 0)
		var c := Modal.card(data.icon, data.name, "Récord %d" % best, Vector2(92, 76))
		c.pressed.connect(func(): Router.go(data.scene))
		grid.add_child(c)
	modal.body.add_child(UIKit.label("¡Gana monedas jugando!", 16, UIKit.BROWN))


func _open_shop(tab := "food") -> void:
	_open_modal("Tienda", 456)
	var coins := HBoxContainer.new()
	coins.add_child(UIKit.icon("ui:coin"))
	coins.add_child(UIKit.label(str(GameState.coins)))
	modal.header_extra.add_child(coins)

	var tabs := HBoxContainer.new()
	modal.body.add_child(tabs)
	for t in [["food", "Comida", "item:manzana"], ["toy", "Juguetes", "item:pelota"], ["clothes", "Ropa", "ui:shirt"]]:
		var b := UIKit.button(t[1], t[2])
		b.disabled = t[0] == tab
		b.pressed.connect(_open_shop.bind(t[0]))
		tabs.add_child(b)

	var grid := GridContainer.new()
	grid.columns = 5
	modal.body.add_child(grid)
	var table: Dictionary = {"food": Catalog.FOODS, "toy": Catalog.TOYS, "clothes": Catalog.CLOTHES}[tab]
	for id in table:
		var data: Dictionary = table[id]
		if data.get("free", false):
			continue
		var owned := GameState.owns(tab, id)
		var price := GameState.price_of(tab, id)
		var sub := "Tienes" if owned else "$%d" % price
		if tab == "food":
			sub = "$%d (%d)" % [price, GameState.food.get(id, 0)]
		var c := Modal.card(data.icon, data.name, sub, Vector2(84, 76))
		c.disabled = owned or GameState.coins < price
		c.pressed.connect(_buy.bind(tab, id))
		grid.add_child(c)


func _buy(kind: String, id: String) -> void:
	var r := GameState.buy(kind, id)
	if r == "ok":
		Audio.play("buy")
	else:
		Audio.play("error")
	_open_shop(kind)


func _open_wardrobe() -> void:
	_open_modal("Armario", 250, true)
	_stop_walking()
	create_tween().tween_property(pet, "position:x", 130.0, 0.4)
	pet.facing_left = false
	modal.closed.connect(func(): _idle_timer = 1.0)
	if GameState.clothes.is_empty():
		modal.body.add_child(UIKit.label("Aún no tienes ropa.\n¡Cómprala en la tienda!", 16, UIKit.BROWN))
		return
	var grid := GridContainer.new()
	grid.columns = 3
	modal.body.add_child(grid)
	for id in GameState.clothes:
		var data: Dictionary = Catalog.CLOTHES[id]
		var on: bool = GameState.equipped[data.slot] == id
		var c := Modal.card(data.icon, data.name, "Puesto" if on else "", Vector2(76, 76))
		if on:
			c.add_theme_stylebox_override("normal", UIKit.stylebox(Color("a8e07a"), UIKit.INK, 2, 4))
		c.pressed.connect(func():
			GameState.toggle_clothes(id)
			pet.play_action("feliz", 1, _base_anim())
			Audio.play("happy", 0.1)
			_open_wardrobe())
		grid.add_child(c)
