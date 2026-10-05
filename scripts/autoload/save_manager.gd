extends Node
## Guarda la partida SOLO en el dispositivo del jugador (nada va al servidor):
##  - user://save.json  -> en Web vive en IndexedDB del navegador.
##  - copia espejo en localStorage (Web) por si IndexedDB se borra.
##  - se pide al navegador almacenamiento persistente para que no lo libere.
## Para pasar la partida a otro dispositivo hay copias de seguridad (archivo o codigo).
## Al cargar se aplica el tiempo transcurrido mientras el juego estaba cerrado.
##
## Para no perder partidas entre versiones:
##  - NO cambiar `config/name` en project.godot ni LS_KEY: en Web la carpeta user://
##    (IndexedDB) depende del nombre del proyecto.
##  - Un guardado de version anterior se copia a save_backup_v<N>.json antes de migrarlo.
##  - Un guardado de version MAS NUEVA (pagina vieja en cache) nunca se sobrescribe.

const SAVE_PATH := "user://save.json"
const LS_KEY := "capi_tamagochi_save"
const AUTOSAVE_SECONDS := 5.0

var _timer := 0.0
var _read_only := false  # el guardado es de una version mas nueva del juego
var _import_cb: JavaScriptObject  # se mantiene viva mientras el selector de archivo esta abierto
var _import_target: Callable


func _ready() -> void:
	# Las pruebas (godot -s tests/...) nunca tocan la partida guardada.
	var args := OS.get_cmdline_args()
	if args.has("-s") or args.has("--script"):
		_read_only = true
		return
	if OS.has_feature("web"):
		JavaScriptBridge.eval("navigator.storage && navigator.storage.persist && navigator.storage.persist()", true)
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
	if _read_only:
		return
	var text := JSON.stringify(GameState.to_dict())
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("No se pudo guardar: %s" % FileAccess.get_open_error())
	else:
		f.store_string(text)
		f.close()
	if OS.has_feature("web"):
		var ls = JavaScriptBridge.get_interface("localStorage")
		if ls:
			ls.setItem(LS_KEY, text)


func load_game() -> void:
	var text := ""
	if FileAccess.file_exists(SAVE_PATH):
		text = FileAccess.get_file_as_string(SAVE_PATH)
	if text.is_empty() and OS.has_feature("web"):
		var ls = JavaScriptBridge.get_interface("localStorage")
		if ls:
			var v = ls.getItem(LS_KEY)
			if v is String:
				text = v
	if text.is_empty():
		return
	var data = JSON.parse_string(text)
	if typeof(data) == TYPE_DICTIONARY and data.has("version"):
		var v := int(data.version)
		if v > GameState.SAVE_VERSION:
			push_warning("Guardado de una version mas nueva (%d): no se sobrescribe." % v)
			_read_only = true
		elif v < GameState.SAVE_VERSION:
			_backup(text, v)
	if not apply_json(text):
		push_warning("Guardado corrupto, se ignora.")
		_backup(text, 0)  # se guarda aparte por si se puede recuperar a mano


## Copia de seguridad del texto original antes de migrarlo o si no se pudo leer.
func _backup(text: String, version: int) -> void:
	var path := "user://save_backup_v%d.json" % version
	if not FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_string(text)
			f.close()
	if OS.has_feature("web"):
		var ls = JavaScriptBridge.get_interface("localStorage")
		if ls and not (ls.getItem(LS_KEY + "_v%d" % version) is String):
			ls.setItem(LS_KEY + "_v%d" % version, text)


## Carga una partida desde texto JSON. Devuelve false si no es valida.
func apply_json(text: String) -> bool:
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY or not data.has("version"):
		return false
	GameState.from_dict(data)
	catch_up()
	return true


func catch_up() -> void:
	if not GameState.has_pet:
		return
	var elapsed := GameState.now() - GameState.last_update_unix
	if elapsed > 2.0:
		GameState.advance(elapsed)


func delete_save() -> void:
	_read_only = false
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	GameState.reset_all()


# ------------------------------------------------------------------ copias de seguridad

## Codigo de texto con toda la partida (para copiar y pegar en otro dispositivo).
func export_code() -> String:
	save_game()
	return Marshalls.utf8_to_base64(JSON.stringify(GameState.to_dict()))


func import_code(code: String) -> bool:
	_read_only = false
	code = code.strip_edges()
	if code.is_empty():
		return false
	var text := Marshalls.base64_to_utf8(code)
	if text.is_empty() and code.begins_with("{"):
		text = code
	if not apply_json(text):
		return false
	save_game()
	return true


## Descarga la partida como archivo (Web) o la guarda en la carpeta de datos (escritorio).
func download_backup() -> String:
	save_game()
	var text := JSON.stringify(GameState.to_dict(), "\t")
	var file_name := "capibara_partida.json"
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(text.to_utf8_buffer(), file_name, "application/json")
		return file_name
	var path := "user://" + file_name
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(text)
		f.close()
	return ProjectSettings.globalize_path(path)


## Abre el selector de archivos del navegador y carga la partida elegida.
## `done` recibe true/false. Solo disponible en Web.
func pick_backup_file(done: Callable) -> void:
	if not OS.has_feature("web"):
		done.call(false)
		return
	_import_target = done
	_import_cb = JavaScriptBridge.create_callback(_on_file_text)
	JavaScriptBridge.get_interface("window").capiImportCb = _import_cb
	JavaScriptBridge.eval("""
		(function () {
			var input = document.createElement('input');
			input.type = 'file';
			input.accept = '.json,application/json,text/plain';
			input.onchange = function (e) {
				var f = e.target.files[0];
				if (f) { f.text().then(function (t) { window.capiImportCb(t); }); }
			};
			input.click();
		})();
	""", true)


func _on_file_text(args: Array) -> void:
	_read_only = false
	var ok := args.size() > 0 and apply_json(str(args[0]))
	if ok:
		save_game()
	if _import_target.is_valid():
		_import_target.call(ok)
