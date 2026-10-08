extends MinigameBase
## 2048: desliza (dedo o flechas) para mover todos los bloques; dos bloques con el
## mismo numero se unen y suman. Termina cuando ya no queda ningun movimiento.

const N := 4
const GAP := 5.0
const SLIDE := 0.09
const SWIPE_MIN := 18.0  # pixeles logicos para contar un deslizamiento
const TILE_COLORS := {
	2: Color("fff3d6"), 4: Color("f5d08a"), 8: Color("f2a65a"), 16: Color("e8833a"),
	32: Color("e05d4a"), 64: Color("d63c3c"), 128: Color("ffd23f"), 256: Color("c8d94a"),
	512: Color("5bb04a"), 1024: Color("3a9ad9"), 2048: Color("8a5cd6"),
}

var pet: Pet
var vals: Array = []  # vals[y][x] -> int (0 = vacio)
var nodes: Array = []  # nodes[y][x] -> Panel o null
var board: Panel
var _cell := 48.0
var _busy := false
var _swipe_from := Vector2.ZERO
var _swiping := false
var _won := false
var _best_tile := 0


func _configure() -> void:
	game_id = "merge_2048"
	title = "2048"
	duration = 0.0
	background = "res://assets/ui/bg/room.png"


func setup() -> void:
	var side: float
	var origin: Vector2
	if UiSetup.is_portrait():
		side = minf(W - 24.0, 260.0)
		origin = Vector2((W - side) / 2.0, H - side - 30.0)
		pet = make_pet(Vector2(W / 2.0, origin.y - 12.0), 1.5)
	else:
		side = minf(H - 50.0, 230.0)
		origin = Vector2(W / 2.0 + 40.0 - side / 2.0, 40.0 + (H - 40.0 - side) / 2.0)
		pet = make_pet(Vector2(origin.x - 60.0, origin.y + side), 1.5)
	_cell = (side - GAP * (N + 1)) / N

	board = Panel.new()
	board.add_theme_stylebox_override("panel", UIKit.stylebox(UIKit.BROWN_D, UIKit.INK, 2, 3, 0))
	board.position = origin
	board.size = Vector2(side, side)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(board)
	for y in N:
		vals.append([0, 0, 0, 0])
		nodes.append([null, null, null, null])
		for x in N:
			var slot := Panel.new()
			slot.add_theme_stylebox_override("panel", UIKit.stylebox(UIKit.BROWN, UIKit.BROWN, 0, 0, 0))
			slot.position = _cell_pos(Vector2i(x, y))
			slot.size = Vector2(_cell, _cell)
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			board.add_child(slot)

	var hint := UIKit.label("Desliza para unir números iguales", UIKit.FONT, UIKit.INK)
	hint.add_theme_stylebox_override("normal", UIKit.stylebox(UIKit.PAPER, UIKit.INK, 1, 1, 2))
	hint.position = Vector2(6, 36) if UiSetup.is_portrait() else Vector2(6, H * 0.4)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD
	hint.custom_minimum_size.x = W - 12.0 if UiSetup.is_portrait() else board.position.x - 12.0
	ui.add_child(hint)
	get_tree().create_timer(4.0).timeout.connect(hint.queue_free)


func score_text() -> String:
	return "Pts %d" % score


## Una partida normal hace miles de puntos (cada union suma el nuevo valor).
func coins_for(s: int) -> int:
	return mini(s / 50, 60)


func start_game() -> void:
	_spawn()
	_spawn()


func _cell_pos(c: Vector2i) -> Vector2:
	return Vector2(GAP, GAP) + Vector2(c) * (_cell + GAP)


func _make_tile(v: int, c: Vector2i) -> Panel:
	var t := Panel.new()
	t.size = Vector2(_cell, _cell)
	t.pivot_offset = t.size / 2.0
	t.position = _cell_pos(c)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.name = "L"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = t.size
	t.add_child(l)
	board.add_child(t)
	_paint(t, v)
	return t


func _paint(t: Panel, v: int) -> void:
	var c: Color = TILE_COLORS.get(v, Color("222034"))
	t.add_theme_stylebox_override("panel", UIKit.stylebox(c, UIKit.INK, 2, 3, 0))
	var l: Label = t.get_node("L")
	l.text = str(v)
	var digits := str(v).length()
	l.add_theme_font_size_override("font_size", int(_cell * (0.55 if digits <= 2 else 0.42 if digits == 3 else 0.32)))
	l.add_theme_color_override("font_color", UIKit.INK if v < 64 or v == 128 or v == 256 else UIKit.PAPER)


func _pop(t: Panel, from := 0.0) -> void:
	t.scale = Vector2(from, from) if from > 0.0 else Vector2(1.15, 1.15)
	t.create_tween().tween_property(t, "scale", Vector2.ONE, 0.12)


## Pone un 2 (o a veces un 4) en una casilla vacia.
func _spawn() -> void:
	var empty: Array[Vector2i] = []
	for y in N:
		for x in N:
			if vals[y][x] == 0:
				empty.append(Vector2i(x, y))
	if empty.is_empty():
		return
	var c: Vector2i = empty.pick_random()
	var v := 4 if randf() < 0.1 else 2
	vals[c.y][c.x] = v
	nodes[c.y][c.x] = _make_tile(v, c)
	_pop(nodes[c.y][c.x], 0.3)


func _move(dir: Vector2i) -> void:
	if not running or _busy:
		return
	var xs := range(N)
	var ys := range(N)
	if dir.x > 0:
		xs.reverse()
	if dir.y > 0:
		ys.reverse()
	var merged := {}
	var moved := false
	var gained := 0
	var tw := create_tween().set_parallel()
	for y in ys:
		for x in xs:
			var v: int = vals[y][x]
			if v == 0:
				continue
			var from := Vector2i(x, y)
			var to := from
			while _inside(to + dir) and vals[to.y + dir.y][to.x + dir.x] == 0:
				to += dir
			var nxt := to + dir
			var node: Panel = nodes[y][x]
			vals[y][x] = 0
			nodes[y][x] = null
			if _inside(nxt) and vals[nxt.y][nxt.x] == v and not merged.has(nxt):
				# Se une con el de adelante: se desliza encima y desaparece.
				var nv := v * 2
				vals[nxt.y][nxt.x] = nv
				merged[nxt] = true
				gained += nv
				_best_tile = maxi(_best_tile, nv)
				var target: Panel = nodes[nxt.y][nxt.x]
				tw.tween_property(node, "position", _cell_pos(nxt), SLIDE)
				tw.tween_callback(func():
					node.queue_free()
					_paint(target, nv)
					_pop(target)).set_delay(SLIDE)
				moved = true
			else:
				vals[to.y][to.x] = v
				nodes[to.y][to.x] = node
				if to != from:
					tw.tween_property(node, "position", _cell_pos(to), SLIDE)
					moved = true
	if not moved:
		tw.kill()
		return
	_busy = true
	Audio.play("swipe", 0.1, -6.0)
	await tw.finished
	if finished:
		return
	if gained > 0:
		score += gained
		_update_hud()
		Audio.play("bounce" if gained < 64 else "happy", 0.1)
		if gained >= 64:
			pet.play("feliz")
			_hold_idle(0.8)
	if _best_tile >= 2048 and not _won:
		_won = true
		Audio.play("levelup")
		UIKit.float_fx(self, "fx:star", board.position + board.size / 2.0, 10, 70)
	_spawn()
	_busy = false
	if not _can_move():
		pet.play("triste")
		await get_tree().create_timer(1.2).timeout
		end_game()


func _hold_idle(secs: float) -> void:
	await get_tree().create_timer(secs).timeout
	if not finished:
		pet.play("idle")


func _inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < N and c.y < N


func _can_move() -> bool:
	for y in N:
		for x in N:
			var v: int = vals[y][x]
			if v == 0:
				return true
			if x + 1 < N and vals[y][x + 1] == v:
				return true
			if y + 1 < N and vals[y + 1][x] == v:
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_LEFT, KEY_A:
				_move(Vector2i.LEFT)
			KEY_RIGHT, KEY_D:
				_move(Vector2i.RIGHT)
			KEY_UP, KEY_W:
				_move(Vector2i.UP)
			KEY_DOWN, KEY_S:
				_move(Vector2i.DOWN)
		return
	# Deslizar: un movimiento por toque, en cuanto el dedo recorre SWIPE_MIN.
	var p = pointer_position(event)
	if p == null:
		return
	var pos := p as Vector2
	if is_pointer_start(event):
		_swipe_from = pos
		_swiping = true
		return
	var d := pos - _swipe_from
	if not _swiping or d.length() < SWIPE_MIN:
		return
	_swiping = false
	if absf(d.x) > absf(d.y):
		_move(Vector2i.RIGHT if d.x > 0.0 else Vector2i.LEFT)
	else:
		_move(Vector2i.DOWN if d.y > 0.0 else Vector2i.UP)
