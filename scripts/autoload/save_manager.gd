extends Node
## Guarda el juego en user://save.json (en Web persiste en IndexedDB).
## Al cargar aplica el tiempo transcurrido mientras el juego estaba cerrado.

const SAVE_PATH := "user://save.json"
const AUTOSAVE_SECONDS := 5.0

var _timer := 0.0


func _ready() -> void:
	load_game()


func _process(delta: float) -> void:
	_timer += delta
	if _timer >= AUTOSAVE_SECONDS:
		_timer = 0.0
		save_game()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT, \
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			save_game()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			# La pestana pudo estar suspendida: ponerse al dia con el reloj real.
			catch_up()


func _exit_tree() -> void:
	save_game()


func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("No se pudo guardar: %s" % FileAccess.get_open_error())
		return
	f.store_string(JSON.stringify(GameState.to_dict()))
	f.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("Guardado corrupto, se ignora.")
		return
	GameState.from_dict(data)
	catch_up()


func catch_up() -> void:
	if not GameState.has_pet:
		return
	var elapsed := GameState.now() - GameState.last_update_unix
	if elapsed > 2.0:
		GameState.advance(elapsed)


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	GameState.reset_all()
