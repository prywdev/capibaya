extends MinigameBase
## Atrapa la fruta que cae; evita las piedras.

const FRUITS := ["manzana", "sandia", "zanahoria", "yuzu", "hierba"]

var pet: Pet
var items: Array[Dictionary] = []  # {sprite, speed, points}
var _spawn_timer := 0.5
var _stun := 0.0
var _target_x := 240.0
var GROUND_Y := 246.0


func _configure() -> void:
	game_id = "catch_fruit"
	title = "Atrapa la fruta"
	duration = 40.0
	background = "res://assets/ui/bg/outdoor.png"


func setup() -> void:
	GROUND_Y = H - 24
	_target_x = W / 2.0
	pet = make_pet(Vector2(W / 2.0, GROUND_Y), 1.0)
	var hint := UIKit.label("Arrastra o usa las flechas", UIKit.FONT, UIKit.INK)
	hint.position = Vector2(W / 2.0 - 60, 44)
	ui.add_child(hint)
	get_tree().create_timer(4.0).timeout.connect(hint.queue_free)


func coins_for(s: int) -> int:
	return s / 2


func _progress() -> float:
	return 1.0 - time_left / duration


func tick(delta: float) -> void:
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = lerpf(0.9, 0.4, _progress())
		_spawn()

	# Movimiento del capibara
	_stun = maxf(_stun - delta, 0.0)
	var dir := Input.get_axis("ui_left", "ui_right")
	if dir != 0.0:
		_target_x = pet.position.x + dir * 300.0 * delta
	_target_x = clampf(_target_x, 30.0, W - 30.0)
	var dx := _target_x - pet.position.x
	if _stun > 0.0:
		pet.play("triste")
	elif absf(dx) > 2.0:
		var step := signf(dx) * minf(absf(dx), 260.0 * delta)
		pet.position.x += step
		pet.facing_left = dx < 0
		pet.play("caminar")
	else:
		pet.play("idle")

	# Caida y captura
	var mouth_x := pet.position.x + (-12.0 if pet.facing_left else 12.0)
	for it in items.duplicate():
		var s: Sprite2D = it.sprite
		s.position.y += it.speed * delta
		s.rotation += delta * 2.0
		if s.position.y > GROUND_Y - 44 and s.position.y < GROUND_Y and absf(s.position.x - mouth_x) < 30 and _stun <= 0.0:
			_catch(it)
		elif s.position.y > H + 10:
			s.queue_free()
			items.erase(it)


func _spawn() -> void:
	var s := Sprite2D.new()
	var points := 1
	var r := randf()
	if r < 0.12 + _progress() * 0.06:
		s.texture = UIKit.tex("ui:rock")
		points = -3
	elif r < 0.22 + _progress() * 0.06:
		s.texture = UIKit.tex("item:pastel")
		points = 3
	else:
		s.texture = UIKit.tex("item:" + FRUITS.pick_random())
	s.scale = Vector2(2, 2)
	s.position = Vector2(randf_range(30, W - 30), 40)
	add_child(s)
	items.append({"sprite": s, "speed": randf_range(70, 100) + _progress() * 90.0, "points": points})


func _catch(it: Dictionary) -> void:
	var s: Sprite2D = it.sprite
	add_score(it.points, s.position)
	if it.points < 0:
		Audio.play("error")
		_stun = 0.8
	else:
		Audio.play("eat", 0.15)
		if it.points > 1:
			UIKit.float_fx(self, "fx:heart", s.position, 2)
	s.queue_free()
	items.erase(it)


func _unhandled_input(event: InputEvent) -> void:
	# Solo sigue al dedo/raton mientras esta presionado (no al pasar el puntero).
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_target_x = event.position.x
	var p = press_position(event)
	if p != null:
		_target_x = p.x
