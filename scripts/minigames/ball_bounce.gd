extends MinigameBase
## Ping-pong contra el capibara (vista desde arriba): tu paleta abajo, la suya arriba.
## Arrastra o usa las flechas. Gana quien llegue a WIN_POINTS. El capibara juega
## con calma y a veces falla a proposito para que sea facil y divertido.
## (Conserva el id "ball_bounce" para no perder los records guardados.)

const WIN_POINTS := 5
const BALL_R := 8.0
const PLAYER_W := 64.0
const CAPI_W := 44.0
const PADDLE_H := 6.0
const START_SPEED := 140.0
const MAX_SPEED := 260.0
const SPEED_UP := 1.04
const CAPI_SPEED := 115.0
## Probabilidad de que el capibara falle una devolucion (mas al principio).
const MISS_CHANCE := 0.16
const MISS_CHANCE_EARLY := 0.3

var pet: Pet
var ball: Sprite2D
var player: ColorRect
var capi: ColorRect
var vel := Vector2.ZERO
var returns := 0
var player_points := 0
var capi_points := 0
var _target_x := 0.0
var _capi_aim := 0.0
var _serving := 0.0
var _anim_hold := 0.0  # tiempo que se deja ver una reaccion antes de volver a caminar
var _left := 0.0
var _right := 480.0
var _player_y := 246.0
var _capi_y := 96.0


func _configure() -> void:
	game_id = "ball_bounce"
	title = "Ping-pong"
	duration = 90.0
	background = "res://assets/ui/bg/outdoor.png"


func setup() -> void:
	var tw := minf(W - 24.0, 320.0)
	_left = (W - tw) / 2.0
	_right = _left + tw
	_player_y = H - 22.0
	_capi_y = 96.0
	_target_x = W / 2.0

	# Mesa
	var table := ColorRect.new()
	table.color = Color("3a78c8")
	table.position = Vector2(_left - 4, _capi_y - 14)
	table.size = Vector2(tw + 8, _player_y - _capi_y + 28)
	add_child(table)
	var inner := ColorRect.new()
	inner.color = Color("6fb7ff")
	inner.position = table.position + Vector2(3, 3)
	inner.size = table.size - Vector2(6, 6)
	add_child(inner)
	var net := ColorRect.new()
	net.color = Color(1, 1, 1, 0.85)
	net.position = Vector2(_left - 4, (_capi_y + _player_y) / 2.0 - 1)
	net.size = Vector2(tw + 8, 3)
	add_child(net)
	var mid := ColorRect.new()
	mid.color = Color(1, 1, 1, 0.4)
	mid.position = Vector2(W / 2.0 - 0.5, inner.position.y)
	mid.size = Vector2(1, inner.size.y)
	add_child(mid)

	pet = make_pet(Vector2(W / 2.0, _capi_y - 4), 1.0)
	capi = _paddle(Color("d63c3c"), CAPI_W, _capi_y)
	player = _paddle(Color("ffd23f"), PLAYER_W, _player_y)

	ball = Sprite2D.new()
	ball.texture = UIKit.tex("item:pelota")
	ball.scale = Vector2(1.5, 1.5)
	ball.z_index = 5
	add_child(ball)
	_place_serve()

	var hint := UIKit.label("Arrastra tu paleta o usa las flechas", UIKit.FONT, UIKit.INK)
	hint.add_theme_stylebox_override("normal", UIKit.stylebox(UIKit.PAPER, UIKit.INK, 1, 1, 2))
	hint.position = Vector2(6, 40)
	ui.add_child(hint)
	get_tree().create_timer(3.5).timeout.connect(hint.queue_free)


func _paddle(color: Color, w: float, y: float) -> ColorRect:
	var p := ColorRect.new()
	p.color = color
	p.size = Vector2(w, PADDLE_H)
	p.position = Vector2(W / 2.0 - w / 2.0, y - PADDLE_H / 2.0)
	p.z_index = 4
	add_child(p)
	var edge := ColorRect.new()
	edge.color = UIKit.INK
	edge.size = Vector2(w, 2)
	edge.position = Vector2(0, PADDLE_H - 2)
	p.add_child(edge)
	return p


func score_text() -> String:
	return "Tú %d - %d Capi" % [player_points, capi_points]


## Puntaje: devoluciones + 5 por cada punto ganado.
func coins_for(s: int) -> int:
	return mini(s / 2, 60)


func start_game() -> void:
	_serve()


func _place_serve() -> void:
	ball.position = Vector2(capi.position.x + CAPI_W / 2.0, _capi_y + 14)


## Saca el capibara hacia el jugador, despacio.
func _serve() -> void:
	_place_serve()
	var ang := randf_range(-0.4, 0.4)
	vel = Vector2(sin(ang), cos(ang)) * START_SPEED
	_serving = 0.0
	_react("jugar")


func _paddle_x(p: ColorRect, w: float) -> float:
	return p.position.x + w / 2.0


func _set_paddle_x(p: ColorRect, w: float, x: float) -> void:
	p.position.x = clampf(x, _left + w / 2.0, _right - w / 2.0) - w / 2.0


func tick(delta: float) -> void:
	# Jugador
	var dir := Input.get_axis("ui_left", "ui_right")
	if dir != 0.0:
		_target_x = _paddle_x(player, PLAYER_W) + dir * 320.0 * delta
	var px := _paddle_x(player, PLAYER_W)
	_set_paddle_x(player, PLAYER_W, px + clampf(_target_x - px, -420.0 * delta, 420.0 * delta))

	_move_capi(delta)

	if _serving > 0.0:
		_serving -= delta
		_place_serve()
		if _serving <= 0.0:
			_serve()
		return

	ball.position += vel * delta
	ball.rotation += vel.x * delta * 0.04
	if ball.position.x < _left + BALL_R or ball.position.x > _right - BALL_R:
		ball.position.x = clampf(ball.position.x, _left + BALL_R, _right - BALL_R)
		vel.x = -vel.x
		Audio.play("bounce", 0.1, -8.0)

	# Golpe del jugador
	if vel.y > 0.0 and ball.position.y + BALL_R >= _player_y - PADDLE_H / 2.0 \
			and ball.position.y < _player_y + PADDLE_H:
		var off := ball.position.x - _paddle_x(player, PLAYER_W)
		if absf(off) <= PLAYER_W / 2.0 + BALL_R:
			returns += 1
			score += 1
			_bounce(off / (PLAYER_W / 2.0 + BALL_R), -1.0)
			_pick_capi_aim()
			Audio.play("bounce", 0.1)
			if returns % 5 == 0:
				UIKit.float_fx(self, "fx:star", ball.position, 3)
	# Golpe del capibara
	elif vel.y < 0.0 and ball.position.y - BALL_R <= _capi_y + PADDLE_H / 2.0 \
			and ball.position.y > _capi_y - PADDLE_H:
		var off := ball.position.x - _paddle_x(capi, CAPI_W)
		if absf(off) <= CAPI_W / 2.0 + BALL_R:
			_bounce(off / (CAPI_W / 2.0 + BALL_R) * 0.6, 1.0)
			Audio.play("bounce", 0.1, -3.0)
			_react("jugar")

	# Puntos
	if ball.position.y > H + BALL_R:
		capi_points += 1
		Audio.play("miss")
		_react("feliz", 1.2)
		_after_point()
	elif ball.position.y < _capi_y - 30.0:
		player_points += 1
		add_score(5, Vector2(W / 2.0, _capi_y + 20))
		Audio.play("happy", 0.1)
		_react("triste", 1.2)
		_after_point()


## Rebote con angulo segun donde pega en la paleta (como el Pong clasico).
func _bounce(hit: float, dir_y: float) -> void:
	var spd := minf(vel.length() * SPEED_UP, MAX_SPEED)
	var ang := clampf(hit, -1.0, 1.0) * 0.9
	vel = Vector2(sin(ang), cos(ang) * dir_y) * spd


func _after_point() -> void:
	_update_hud()
	if player_points >= WIN_POINTS or capi_points >= WIN_POINTS:
		if player_points >= WIN_POINTS:
			UIKit.float_fx(self, "fx:star", Vector2(W / 2.0, H / 2.0), 8, 60)
		end_game()
		return
	_serving = 0.9
	vel = Vector2.ZERO


## Hacia donde ira el capibara: casi siempre a la pelota, a veces se equivoca.
func _pick_capi_aim() -> void:
	var early := player_points + capi_points < 2
	var miss := randf() < (MISS_CHANCE_EARLY if early else MISS_CHANCE)
	_capi_aim = randf_range(-12.0, 12.0)
	if miss:
		_capi_aim = (CAPI_W / 2.0 + BALL_R + randf_range(14.0, 30.0)) * (1.0 if randf() < 0.5 else -1.0)


func _react(anim: String, hold := 0.5) -> void:
	pet.play(anim)
	_anim_hold = hold


func _move_capi(delta: float) -> void:
	var cx := _paddle_x(capi, CAPI_W)
	var target := W / 2.0
	if vel.y < 0.0:
		# Predice donde cruzara la pelota su linea (con rebotes en los bordes).
		var t := (ball.position.y - _capi_y) / -vel.y
		target = _reflect(ball.position.x + vel.x * t) + _capi_aim
	var spd := CAPI_SPEED + minf(returns * 3.0, 50.0)
	var step := clampf(target - cx, -spd * delta, spd * delta)
	_set_paddle_x(capi, CAPI_W, cx + step)
	var nx := _paddle_x(capi, CAPI_W)
	pet.position.x = nx
	if absf(step) > 0.5:
		pet.facing_left = step < 0
	if _anim_hold > 0.0:
		_anim_hold -= delta
		return
	pet.play("caminar" if absf(step) > 0.5 else "idle")


func _reflect(x: float) -> float:
	var lo := _left + BALL_R
	var span := (_right - BALL_R) - lo
	var k := fposmod(x - lo, span * 2.0)
	return lo + (k if k <= span else span * 2.0 - k)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_target_x = event.position.x
	var p = press_position(event)
	if p != null:
		_target_x = (p as Vector2).x
