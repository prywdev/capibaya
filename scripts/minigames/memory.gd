extends MinigameBase
## Memoria: encuentra los pares de items.

const CARD := Vector2(56, 56)
const GAP := 8

var cards: Array[Button] = []
var COLS := 4
var ROWS := 3
var values: Array[String] = []
var revealed: Array[bool] = []
var _first := -1
var _locked := false
var _pairs := 0
var _moves := 0


func _configure() -> void:
	game_id = "memory"
	title = "Memoria"
	duration = 90.0
	background = "res://assets/ui/bg/room.png"


func setup() -> void:
	if UiSetup.is_portrait():
		COLS = 3
		ROWS = 4
	var tags := AsepriteSheet.item_tags()
	tags.shuffle()
	for t in tags.slice(0, COLS * ROWS / 2):
		values.append(t)
		values.append(t)
	values.shuffle()
	var grid_h := ROWS * (CARD.y + GAP) - GAP
	var origin := Vector2((W - COLS * (CARD.x + GAP) + GAP) / 2.0, maxf(40, (H - grid_h) / 2.0 + 10))
	for i in values.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = CARD
		b.size = CARD
		b.position = origin + Vector2(i % COLS, i / COLS) * (CARD + Vector2(GAP, GAP))
		b.pivot_offset = CARD / 2
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 32)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.text = "?"
		b.add_theme_font_size_override("font_size", 32)
		b.pressed.connect(_on_card.bind(i))
		b.disabled = true
		ui.add_child(b)
		cards.append(b)
		revealed.append(false)


func start_game() -> void:
	# Un vistazo a todas las cartas antes de empezar.
	_locked = true
	for i in cards.size():
		_flip(i, true, i == 0)
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree() or finished:
		return
	for i in cards.size():
		_flip(i, false, i == 0)
	_locked = false
	for b in cards:
		b.disabled = false


func score_text() -> String:
	return "%d/%d  Pts %d" % [_pairs, values.size() / 2, score]


func coins_for(s: int) -> int:
	return s / 3


func _on_card(i: int) -> void:
	if not running or _locked or revealed[i] or i == _first:
		return
	_flip(i, true)
	if _first < 0:
		_first = i
		return
	_moves += 1
	var a := _first
	_first = -1
	if values[a] == values[i]:
		revealed[a] = true
		revealed[i] = true
		_pairs += 1
		score += 10
		Audio.play("coin", 0.1)
		UIKit.float_fx(ui, "fx:star", cards[i].position + CARD / 2, 3)
		for c in [a, i]:
			cards[c].add_theme_stylebox_override("normal", UIKit.stylebox(Color("a8e07a"), UIKit.INK, 2, 4))
			cards[c].add_theme_stylebox_override("disabled", UIKit.stylebox(Color("a8e07a"), UIKit.INK, 2, 4))
			cards[c].disabled = true
		if _pairs == values.size() / 2:
			score += int(time_left)  # bonus por tiempo sobrante
			_update_hud()
			await get_tree().create_timer(0.6).timeout
			end_game()
	else:
		_locked = true
		await get_tree().create_timer(0.7).timeout
		_flip(a, false)
		_flip(i, false)
		_locked = false


func _flip(i: int, face_up: bool, sound := true) -> void:
	var b := cards[i]
	if sound:
		Audio.play("flip", 0.1)
	var t := create_tween()
	t.tween_property(b, "scale:x", 0.0, 0.08)
	t.tween_callback(func():
		b.text = "" if face_up else "?"
		b.icon = UIKit.tex("item:" + values[i]) if face_up else null)
	t.tween_property(b, "scale:x", 1.0, 0.08)

