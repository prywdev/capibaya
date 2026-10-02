extends MinigameBase
## Toca la pelota para mantenerla en el aire. Termina cuando toca el suelo.

const RADIUS := 16.0

var pet: Pet
var ball: Sprite2D
var vel := Vector2.ZERO
var gravity := 380.0
var hits := 0
var GROUND_Y := 244.0


func _configure() -> void:
	game_id = "ball_bounce"
	title = "Pelota"
	duration = 0.0
	background = "res://assets/ui/bg/outdoor.png"


func setup() -> void:
	GROUND_Y = H - 26
	pet = make_pet(Vector2(W / 2.0, H - 14), 1.0)
	ball = Sprite2D.new()
	ball.texture = UIKit.tex("item:pelota")
	ball.scale = Vector2(2, 2)
	ball.position = Vector2(W / 2.0, H * 0.33)
	add_child(ball)
	var hint := UIKit.label("¡Toca la pelota!", UIKit.FONT)
	hint.position = Vector2(W / 2.0 - 50, 44)
	ui.add_child(hint)
	get_tree().create_timer(3.5).timeout.connect(hint.queue_free)


func score_text() -> String:
	return "Toques: %d" % score


func coins_for(s: int) -> int:
	return mini(s, 60)


func start_game() -> void:
	vel = Vector2(randf_range(-40, 40), -60)


func tick(delta: float) -> void:
	vel.y += gravity * delta
	ball.position += vel * delta
	ball.rotation += vel.x * delta * 0.05
	if ball.position.x < RADIUS or ball.position.x > W - RADIUS:
		ball.position.x = clampf(ball.position.x, RADIUS, W - RADIUS)
		vel.x = -vel.x * 0.9
		Audio.play("bounce", 0.1, -6.0)
	if ball.position.y < 40 + RADIUS and vel.y < 0:
		vel.y = -vel.y * 0.5

	# El capibara sigue la pelota con la mirada
	var dx := ball.position.x - pet.position.x
	if absf(dx) > 30:
		pet.position.x += signf(dx) * 60.0 * delta
		pet.facing_left = dx < 0
		pet.play("caminar")
	else:
		pet.play("idle")

	if ball.position.y >= GROUND_Y - RADIUS:
		ball.position.y = GROUND_Y - RADIUS
		Audio.play("miss")
		pet.play("triste")
		end_game()


func _unhandled_input(event: InputEvent) -> void:
	if not running:
		return
	var p = press_position(event)
	if p == null:
		return
	if (p as Vector2).distance_to(ball.position) <= RADIUS + 12:
		hits += 1
		vel.y = -260.0 - minf(hits * 3.0, 90.0)
		vel.x = clampf((ball.position.x - p.x) * 9.0 + randf_range(-30, 30), -220, 220)
		gravity = 380.0 + minf(hits * 6.0, 260.0)
		add_score(1, ball.position + Vector2(0, -20))
		Audio.play("bounce", 0.1)
		if hits % 10 == 0:
			UIKit.float_fx(self, "fx:star", ball.position, 4)
			Audio.play("happy", 0.1)
