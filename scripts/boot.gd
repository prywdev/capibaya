extends Node
## Escena inicial: decide a que pantalla ir segun la partida guardada.


func _ready() -> void:
	if UiSetup.has_arg("goto"):
		return
	get_tree().change_scene_to_file.call_deferred(Router.start_screen())
