extends CanvasLayer
## Cambia de escena con un fundido pixelado.

const HOME := "res://scenes/home.tscn"
const BOX := "res://scenes/box_intro.tscn"
const RAN_AWAY := "res://scenes/ran_away.tscn"
const PLATINUM := "res://scenes/platinum.tscn"

var _fade: ColorRect
var _busy := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color("222034")
	UIKit.fill_screen(_fade)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	add_child(_fade)


## Pantalla que corresponde segun el estado guardado.
func start_screen() -> String:
	if GameState.ran_away_name != "":
		return RAN_AWAY
	if not GameState.has_pet:
		return BOX
	return HOME


func go(path: String) -> void:
	if _busy:
		return
	_busy = true
	SaveManager.save_game()
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_fade, "modulate:a", 1.0, 0.25)
	await t.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	t = create_tween()
	t.tween_property(_fade, "modulate:a", 0.0, 0.25)
	await t.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
