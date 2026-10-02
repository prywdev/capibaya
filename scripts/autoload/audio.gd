extends Node
## Reproduce efectos de sonido con un pool de reproductores.

const SOUNDS := [
	"click", "happy", "complain", "eat", "coin", "buy", "error", "levelup", "box_shake",
	"box_open", "escape", "platinum", "clean", "bounce", "flip", "miss", "sleep", "wake",
	"dance", "play", "count", "go", "note_0", "note_1", "note_2", "note_3", "purr", "snap", "swipe", "jump",
]
const POOL_SIZE := 8

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for s in SOUNDS:
		_streams[s] = load("res://assets/sfx/%s.wav" % s)
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(sound: String, pitch_jitter := 0.0, volume_db := 0.0) -> void:
	if GameState.muted or not _streams.has(sound):
		return
	var p := _players[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = _streams[sound]
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.volume_db = volume_db
	p.play()
