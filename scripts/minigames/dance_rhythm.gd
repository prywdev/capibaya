extends MinigameBase
## Ritmo: presiona la flecha cuando llega a la linea. El capibara baila mientras aciertas.

const BPM := 120.0
const BEATS := 64
const TRAVEL := 1.6  # segundos que tarda una flecha en llegar
const SPAWN_Y := 44.0
const LANES := ["left", "down", "up", "right"]
const PERFECT := 0.07
const GOOD := 0.15

var pet: Pet
var music: AudioStreamPlayer
var notes: Array[Dictionary] = []  # {time, lane, sprite, done}
var combo := 0
var _feedback: Label
var _song_started := false
var _receptors: Array[Sprite2D] = []
var HIT_Y := 214.0
var LANE_X: Array[float] = []


func _configure() -> void:
	game_id = "dance_rhythm"
	title = "Baile"
	duration = 0.0
	background = "res://assets/ui/bg/stage.png"


func setup() -> void:
	# Horizontal: carriles a la derecha y capibara a la izquierda.
	# Vertical: carriles al centro y el capibara baila detras, arriba.
	HIT_Y = H - 56
	var cx := W / 2.0 if UiSetup.is_portrait() else W - 150.0
	for i in 4:
		LANE_X.append(cx + (i - 1.5) * 40.0)
	if UiSetup.is_portrait():
		pet = make_pet(Vector2(W / 2.0, H * 0.42), 2.0)
		pet.modulate = Color(1, 1, 1, 0.8)
	else:
		pet = make_pet(Vector2(W * 0.27, H - 34), 2.0)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/sfx/dance_track.wav")
	music.finished.connect(end_game)
	add_child(music)

	for i in 4:
		var r := Sprite2D.new()
		r.texture = UIKit.tex("ui:arrow_" + LANES[i])
		r.scale = Vector2(2, 2)
		r.position = Vector2(LANE_X[i], HIT_Y)
		r.modulate = Color(1, 1, 1, 0.35)
		add_child(r)
		_receptors.append(r)
		# Botones tactiles bajo cada carril
		var b := UIKit.icon_button("ui:arrow_" + LANES[i], "", 30)
		b.position = Vector2(LANE_X[i] - 15, H - 34)
		b.button_down.connect(_hit.bind(i))
		ui.add_child(b)

	_feedback = UIKit.label("", UIKit.FONT)
	_feedback.add_theme_color_override("font_outline_color", UIKit.INK)
	_feedback.add_theme_constant_override("outline_size", 4)
	_feedback.position = Vector2(LANE_X[0] - 10, HIT_Y - 70)
	ui.add_child(_feedback)

	var hint := UIKit.label("Flechas, WASD o toca", UIKit.FONT, UIKit.PAPER)
	hint.position = Vector2(W / 2.0 - 60, 44)
	ui.add_child(hint)
	get_tree().create_timer(4.0).timeout.connect(hint.queue_free)

	# Partitura generada: una nota por tiempo con algunos silencios y corcheas.
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var beat := 60.0 / BPM
	var last_lane := -1
	for b in range(4, BEATS - 2):
		var t := b * beat
		if rng.randf() < 0.75:
			var lane := rng.randi_range(0, 3)
			if lane == last_lane:
				lane = (lane + 1) % 4
			last_lane = lane
			notes.append({"time": t, "lane": lane, "sprite": null, "done": false})
		if b >= 24 and rng.randf() < 0.3:
			notes.append({"time": t + beat / 2.0, "lane": rng.randi_range(0, 3), "sprite": null, "done": false})


func score_text() -> String:
	return "Puntos: %d  Combo: %d" % [score, combo]


func coins_for(s: int) -> int:
	return s / 8


func start_game() -> void:
	music.play()
	_song_started = true


func _song_time() -> float:
	if not music.playing:
		return 0.0
	return music.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()


func tick(_delta: float) -> void:
	if not _song_started:
		return
	var now := _song_time()
	for n in notes:
		if n.done:
			continue
		var until: float = n.time - now
		if until <= TRAVEL and n.sprite == null:
			var s := Sprite2D.new()
			s.texture = UIKit.tex("ui:arrow_" + LANES[n.lane])
			s.scale = Vector2(2, 2)
			add_child(s)
			n.sprite = s
		if n.sprite:
			n.sprite.position = Vector2(LANE_X[n.lane], lerpf(HIT_Y, SPAWN_Y, until / TRAVEL))
		if until < -GOOD:
			_judge(n, "miss")
	if combo > 0:
		pet.play("bailar")
	elif pet.current_animation() == "bailar":
		pet.play("idle")


func _hit(lane: int) -> void:
	if not running:
		return
	_receptors[lane].modulate = Color(1, 1, 1, 1)
	create_tween().tween_property(_receptors[lane], "modulate:a", 0.35, 0.15)
	var now := _song_time()
	var best: Dictionary = {}
	for n in notes:
		if not n.done and n.lane == lane and absf(n.time - now) <= GOOD:
			best = n
			break
	if best.is_empty():
		return
	var diff := absf(best.time - now)
	_judge(best, "perfect" if diff <= PERFECT else "good")


func _judge(n: Dictionary, result: String) -> void:
	n.done = true
	if n.sprite:
		n.sprite.queue_free()
	match result:
		"perfect":
			combo += 1
			score += 3 + combo / 10
			_show_feedback("¡Perfecto!", Color("a8e07a"))
			Audio.play("note_%d" % n.lane)
			UIKit.float_fx(self, "fx:note", Vector2(LANE_X[n.lane], HIT_Y), 1, 4)
		"good":
			combo += 1
			score += 1 + combo / 10
			_show_feedback("Bien", Color("ffd23f"))
			Audio.play("note_%d" % n.lane)
		_:
			combo = 0
			_show_feedback("Fallo", Color("d63c3c"))
			Audio.play("miss", 0.0, -8.0)
	_update_hud()


func _show_feedback(text: String, color: Color) -> void:
	_feedback.text = text
	_feedback.add_theme_color_override("font_color", color)
	_feedback.scale = Vector2(1.3, 1.3)
	create_tween().tween_property(_feedback, "scale", Vector2.ONE, 0.12)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_LEFT, KEY_A:
			_hit(0)
		KEY_DOWN, KEY_S:
			_hit(1)
		KEY_UP, KEY_W:
			_hit(2)
		KEY_RIGHT, KEY_D:
			_hit(3)
