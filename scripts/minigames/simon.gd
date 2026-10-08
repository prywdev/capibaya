extends MinigameBase
## Luces (estilo "Simon dice"): el capibara enciende una secuencia de luces y hay
## que repetirla tocando los botones. Cada ronda la secuencia crece una luz.
## Hay 3 vidas: al fallar se repite la misma secuencia.

const LIVES := 3
const COLORS := [Color("5bb04a"), Color("d63c3c"), Color("ffd23f"), Color("3a78c8")]
const GAP := 8.0
## Tiempo que queda encendida cada luz al mostrar la secuencia (baja con las rondas).
const SHOW_ON := 0.45
const SHOW_ON_MIN := 0.22
const SHOW_PAUSE := 0.15

var pet: Pet
var pads: Array[Button] = []
var sequence: Array[int] = []
var lives := LIVES
var hearts: HBoxContainer
var _dim: Array[StyleBoxFlat] = []
var _lit: Array[StyleBoxFlat] = []
var _wrong: StyleBoxFlat
var _msg: Label
var _msg_at := Vector2.ZERO
var _flash_id: Array[int] = [0, 0, 0, 0]  # evita que un apagado viejo apague una luz nueva
var _step := 0
var _showing := true  # mostrando la secuencia o entre rondas: no se aceptan toques
var _rounds_done := 0


func _configure() -> void:
	game_id = "simon"
	title = "Luces"
	duration = 0.0
	background = "res://assets/ui/bg/disco.png"


func setup() -> void:
	var portrait := UiSetup.is_portrait()
	var top := 40.0
	var side: float
	var origin: Vector2
	if portrait:
		side = minf((W - 32.0 - GAP) / 2.0, 120.0)
		origin = Vector2((W - side * 2.0 - GAP) / 2.0, H - side * 2.0 - GAP - 24.0)
		pet = make_pet(Vector2(W / 2.0, origin.y - 34.0), 1.5)
	else:
		side = minf((H - top - 34.0 - GAP) / 2.0, 100.0)
		origin = Vector2(W / 2.0 + 40.0 - side, top + 28.0)
		pet = make_pet(Vector2(origin.x - 70.0, origin.y + side * 2.0), 1.5)

	_wrong = UIKit.stylebox(UIKit.NIGHT, UIKit.INK, 3, 5, 0)
	for i in COLORS.size():
		var c: Color = COLORS[i]
		_dim.append(UIKit.stylebox(c.darkened(0.55), UIKit.INK, 3, 5, 0))
		var lit := UIKit.stylebox(c.lightened(0.35), Color.WHITE, 3, 5, 0)
		lit.shadow_color = Color(c, 0.6)
		lit.shadow_size = 8
		_lit.append(lit)
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.size = Vector2(side, side)
		b.position = origin + Vector2(i % 2, i / 2) * (side + GAP)
		b.pivot_offset = b.size / 2.0
		b.disabled = true
		b.button_down.connect(_on_pad.bind(i))
		ui.add_child(b)
		pads.append(b)
		_style(i, _dim[i])

	_msg = UIKit.label("", UIKit.FONT, UIKit.INK)
	_msg.add_theme_stylebox_override("normal", UIKit.stylebox(UIKit.PAPER, UIKit.INK, 1, 1, 2))
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.visible = false
	ui.add_child(_msg)
	_msg_at = Vector2(origin.x + side + GAP / 2.0, origin.y - 4.0)

	hearts = HBoxContainer.new()
	hearts.position = Vector2(6, 34)
	ui.add_child(hearts)
	_update_hearts()


func _say(text: String) -> void:
	_msg.text = text
	_msg.visible = text != ""
	_msg.reset_size()
	_msg.position = _msg_at - Vector2(_msg.size.x / 2.0, _msg.size.y)


func _style(i: int, sb: StyleBoxFlat) -> void:
	_flash_id[i] += 1
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		pads[i].add_theme_stylebox_override(state, sb)


func _update_hearts() -> void:
	for c in hearts.get_children():
		c.queue_free()
	for i in LIVES:
		var h := UIKit.icon("ui:heart")
		h.modulate = Color.WHITE if i < lives else Color(0.2, 0.2, 0.3, 0.5)
		hearts.add_child(h)


func score_text() -> String:
	return "Ronda %d  Pts %d" % [maxi(sequence.size(), 1), score]


func coins_for(s: int) -> int:
	return mini(s / 2, 60)


func start_game() -> void:
	_next_round()


func _next_round() -> void:
	sequence.append(randi() % COLORS.size())
	_update_hud()
	_play_sequence()


## El capibara muestra la secuencia; luego es el turno del jugador.
func _play_sequence() -> void:
	_showing = true
	_step = 0
	for b in pads:
		b.disabled = true
	_say("¡Mira!")
	await get_tree().create_timer(0.7).timeout
	var on := maxf(SHOW_ON - _rounds_done * 0.02, SHOW_ON_MIN)
	for i in sequence:
		if finished:
			return
		_flash(i, on)
		pet.play("jugar")
		pet.facing_left = pads[i].position.x + pads[i].size.x / 2.0 < pet.position.x
		await get_tree().create_timer(on + SHOW_PAUSE).timeout
	if finished:
		return
	pet.play("idle")
	_say("¡Tu turno!")
	_showing = false
	for b in pads:
		b.disabled = false


## Enciende una luz con su nota durante `secs` segundos.
func _flash(i: int, secs: float) -> void:
	_style(i, _lit[i])
	Audio.play("note_%d" % i)
	var b := pads[i]
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector2(1.06, 1.06), 0.06)
	tw.tween_property(b, "scale", Vector2.ONE, 0.1)
	var id := _flash_id[i]
	get_tree().create_timer(secs).timeout.connect(func():
		if _flash_id[i] == id:
			_style(i, _dim[i]))


func _on_pad(i: int) -> void:
	if not running or _showing:
		return
	if i != sequence[_step]:
		_fail(i)
		return
	_flash(i, 0.2)
	_step += 1
	score += 1
	_update_hud()
	if _step >= sequence.size():
		_round_done()


func _round_done() -> void:
	_showing = true
	_rounds_done += 1
	_say("¡Bien!")
	add_score(5, _msg_at + Vector2(0, 30))
	Audio.play("happy", 0.1)
	pet.play("feliz")
	if _rounds_done % 5 == 0:
		UIKit.float_fx(self, "fx:star", pet.position + Vector2(0, -40), 5, 40)
	await get_tree().create_timer(1.0).timeout
	if not finished:
		_next_round()


func _fail(i: int) -> void:
	_showing = true
	lives -= 1
	_update_hearts()
	Audio.play("miss")
	pet.play("triste")
	_say("¡Uy!")
	_style(i, _wrong)
	var correct: int = sequence[_step]
	_style(correct, _lit[correct])  # muestra cual era
	await get_tree().create_timer(1.0).timeout
	_style(i, _dim[i])
	_style(correct, _dim[correct])
	if finished:
		return
	if lives <= 0:
		end_game()
		return
	_play_sequence()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	# 1-4 o Q W / A S (misma forma que la cuadricula de luces).
	match event.physical_keycode:
		KEY_1, KEY_Q:
			_on_pad(0)
		KEY_2, KEY_W:
			_on_pad(1)
		KEY_3, KEY_A:
			_on_pad(2)
		KEY_4, KEY_S:
			_on_pad(3)
