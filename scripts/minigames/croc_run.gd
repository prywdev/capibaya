extends MinigameBase
## Estilo "dinosaurio de Chrome": el capibara va montado en su cocodrilo por el rio.
## Salta troncos y rocas, agachate bajo las garzas y recoge monedas.
## Hay 3 vidas: cada choque quita una y da un momento de invencibilidad.

const GRAVITY := 1250.0
const JUMP_SPEED := 400.0
const RIDER_OFFSET := Vector2(-6, -21)  # el capibara sentado en el lomo
const STAND_BOX := Rect2(-24, -50, 48, 48)
const DUCK_BOX := Rect2(-24, -28, 48, 26)
const START_SPEED := 130.0
const MAX_SPEED := 250.0
const LIVES := 3
const INVINCIBLE := 1.2
const COYOTE := 0.1  # se puede saltar un instante despues de dejar el agua
const JUMP_BUFFER := 0.15  # un toque un poco antes de aterrizar salta al aterrizar
const HERON_DISTANCE := 2500.0

var pet: Pet
var croc: Sprite2D
var ground := 230.0
var vy := 0.0
var ducking := false
var speed := START_SPEED
var distance := 0.0
var coins_got := 0
var things: Array[Dictionary] = []  # {node, kind, box}
var waves: Array[ColorRect] = []
var coins_label: Label
var _next_spawn := 260.0
var _flap := 0.0
var _duck_key := false
var _duck_button := false
var _x := 130.0
var lives := LIVES
var hearts: HBoxContainer
var _invincible := 0.0
var _air_time := 0.0
var _jump_buffer := 0.0


func _configure() -> void:
	game_id = "croc_run"
	title = "¡Cocodrilo corredor!"
	duration = 0.0
	background = "res://assets/ui/bg/river.png"


func setup() -> void:
	ground = H - 40
	_x = maxf(W * 0.25, 80)
	for i in int(W / 40) + 2:
		var w := ColorRect.new()
		w.color = Color(1, 1, 1, 0.45)
		w.size = Vector2(10, 2)
		w.position = Vector2(i * 40 + randf_range(0, 16), ground + randf_range(-4, 14))
		add_child(w)
		waves.append(w)

	croc = Sprite2D.new()
	croc.texture = _frame("croc", 0, Vector2(48, 24))
	croc.scale = Vector2(1.5, 1.5)
	croc.offset = Vector2(0, -12)
	croc.position = Vector2(_x, ground)
	croc.z_index = 5
	add_child(croc)
	pet = make_pet(croc.position + RIDER_OFFSET, 1.0)
	pet.z_index = 6
	pet.play("feliz")

	# Botones tactiles: agacharse (izquierda) y saltar (derecha)
	var duck := UIKit.icon_button("ui:arrow_down", "Agacharse", 44)
	duck.position = Vector2(8, H - 52)
	duck.modulate.a = 0.85
	duck.button_down.connect(func(): _duck_button = true)
	duck.button_up.connect(func(): _duck_button = false)
	ui.add_child(duck)
	var jump := UIKit.icon_button("ui:arrow_up", "Saltar", 44)
	jump.position = Vector2(W - 52, H - 52)
	jump.modulate.a = 0.85
	jump.button_down.connect(_jump)
	ui.add_child(jump)

	var hb := HBoxContainer.new()
	hb.position = Vector2(6, 40)
	hb.add_child(UIKit.icon("ui:coin"))
	coins_label = UIKit.label("0")
	coins_label.add_theme_color_override("font_outline_color", UIKit.PAPER)
	coins_label.add_theme_constant_override("outline_size", 4)
	hb.add_child(coins_label)
	ui.add_child(hb)
	hearts = HBoxContainer.new()
	hearts.position = Vector2(6, 58)
	ui.add_child(hearts)
	_update_hearts()

	var hint := UIKit.label("Toca para saltar · botón de abajo para agacharte", UIKit.FONT, UIKit.INK)
	hint.add_theme_stylebox_override("normal", UIKit.stylebox(UIKit.PAPER, UIKit.INK, 1, 1, 2))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.x = minf(W - 12, 360)
	hint.position = Vector2(6, 80)
	ui.add_child(hint)
	get_tree().create_timer(4.5).timeout.connect(hint.queue_free)


func _frame(sheet: String, f: int, size_: Vector2) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = load("res://assets/ui/%s.png" % sheet)
	at.region = Rect2(Vector2(f * size_.x, 0), size_)
	return at


func score_text() -> String:
	return "Puntos: %d" % score


## Las monedas recogidas se ganan tal cual, mas un extra por la distancia.
func coins_for(s: int) -> int:
	return coins_got + s / 20


func _on_ground() -> bool:
	return croc.position.y >= ground and vy >= 0.0


func _update_hearts() -> void:
	for c in hearts.get_children():
		c.queue_free()
	for i in LIVES:
		var h := UIKit.icon("ui:heart")
		h.modulate = Color.WHITE if i < lives else Color(0.2, 0.2, 0.3, 0.5)
		hearts.add_child(h)


func _jump() -> void:
	if not running:
		return
	if not _on_ground() and _air_time > COYOTE:
		_jump_buffer = JUMP_BUFFER
		return
	_jump_buffer = 0.0
	_air_time = COYOTE + 1.0  # no se puede volver a saltar en el aire
	vy = -JUMP_SPEED
	Audio.play("jump", 0.05)
	UIKit.float_fx(self, "fx:bubble", croc.position + Vector2(0, -2), 3, 18)


func tick(delta: float) -> void:
	speed = minf(START_SPEED + distance / 60.0, MAX_SPEED)
	distance += speed * delta
	score = int(distance / 10.0) + coins_got * 5

	# Salto y agacharse
	vy += GRAVITY * delta * (1.8 if (_duck_key or _duck_button) and vy < 0 else 1.0)
	croc.position.y = minf(croc.position.y + vy * delta, ground)
	if croc.position.y >= ground:
		vy = 0.0
		_air_time = 0.0
	else:
		_air_time += delta
	if _jump_buffer > 0.0:
		_jump_buffer -= delta
		if _on_ground():
			_jump()
	if _invincible > 0.0:
		_invincible -= delta
		var blink := 0.35 if int(_invincible * 10) % 2 == 0 else 1.0
		pet.modulate.a = blink
		croc.modulate.a = blink
		if _invincible <= 0.0:
			pet.modulate.a = 1.0
			croc.modulate.a = 1.0
			croc.texture = _frame("croc", 0, Vector2(48, 24))
	ducking = (_duck_key or _duck_button) and _on_ground()
	pet.play("dormir" if ducking else "feliz")
	var bob := sin(distance / 16.0) if _on_ground() else 0.0
	pet.position = croc.position + RIDER_OFFSET + Vector2(0, bob + (6.0 if ducking else 0.0))

	for w in waves:
		w.position.x -= speed * delta
		if w.position.x < -12:
			w.position.x += (int(W / 40) + 2) * 40

	_next_spawn -= speed * delta
	if _next_spawn <= 0.0:
		_spawn()
		var min_gap := speed * 0.9 + 90.0  # siempre da tiempo de caer y volver a saltar
		_next_spawn = randf_range(min_gap, min_gap + 220.0)

	_flap += delta
	var rider := (DUCK_BOX if ducking else STAND_BOX)
	rider.position += croc.position
	for t in things.duplicate():
		var n: Sprite2D = t.node
		n.position.x -= speed * delta * (1.15 if t.kind == "garza" else 1.0)
		if t.kind == "garza":
			n.texture = _frame("bird", int(_flap * 6) % 2, Vector2(32, 20))
		if n.position.x < -50:
			n.queue_free()
			things.erase(t)
			continue
		var box: Rect2 = t.box
		box.position += n.position
		if not rider.intersects(box):
			continue
		if t.kind == "moneda":
			coins_got += 1
			coins_label.text = str(coins_got)
			Audio.play("coin", 0.1, -4.0)
			UIKit.float_fx(self, "fx:star", n.position, 2, 6)
			n.queue_free()
			things.erase(t)
		elif _invincible <= 0.0:
			_crash()
			if lives <= 0:
				return


func _spawn() -> void:
	var r := randf()
	if r < 0.4:
		_add("tronco", load("res://assets/ui/log.png"), Vector2(1.5, 1.5), Vector2(0, -8),
			ground, Rect2(-15, -15, 30, 12))
	elif r < 0.65:
		_add("roca", UIKit.tex("ui:rock"), Vector2(2, 2), Vector2(0, -8), ground, Rect2(-8, -22, 16, 18))
	elif distance > HERON_DISTANCE:
		_add("garza", _frame("bird", 0, Vector2(32, 20)), Vector2(1.5, 1.5), Vector2.ZERO,
			ground - 50, Rect2(-14, -7, 28, 14))
	else:
		_add("tronco", load("res://assets/ui/log.png"), Vector2(1.5, 1.5), Vector2(0, -8),
			ground, Rect2(-15, -15, 30, 12))
	# Monedas: a ras del agua o arriba (hay que saltar)
	if randf() < 0.6:
		var high := randf() < 0.5
		var count := randi_range(1, 3)
		for i in count:
			_add("moneda", UIKit.tex("ui:coin"), Vector2(1.5, 1.5), Vector2.ZERO,
				ground - (80.0 if high else 22.0), Rect2(-10, -10, 20, 20), 120.0 + i * 28.0)


func _add(kind: String, tex: Texture2D, scale_: Vector2, offset: Vector2, y: float, box: Rect2, extra_x := 0.0) -> void:
	var s := Sprite2D.new()
	s.texture = tex
	s.scale = scale_
	s.offset = offset
	s.position = Vector2(W + 40 + extra_x, y)
	s.z_index = 4
	add_child(s)
	things.append({"node": s, "kind": kind, "box": box})


func _crash() -> void:
	lives -= 1
	_update_hearts()
	croc.texture = _frame("croc", 1, Vector2(48, 24))
	Audio.play("snap")
	var t := create_tween()
	t.tween_property(self, "position:x", 5.0, 0.04)
	t.tween_property(self, "position:x", -5.0, 0.04)
	t.tween_property(self, "position:x", 0.0, 0.04)
	if lives > 0:
		_invincible = INVINCIBLE
		Audio.play("miss", 0.0, -6.0)
		return
	pet.play("triste")
	end_game()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo:
		match event.physical_keycode:
			KEY_UP, KEY_W, KEY_SPACE:
				if event.pressed:
					_jump()
			KEY_DOWN, KEY_S:
				_duck_key = event.pressed
		return
	# Tocar en cualquier parte de la pantalla tambien salta.
	var p = press_position(event)
	if p != null and p.y > 40:
		_jump()
