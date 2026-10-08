class_name MinigameBase
extends Node2D
## Base de los minijuegos: fondo, HUD, cuenta regresiva, tiempo y pantalla de resultado.
## Las subclases sobreescriben setup(), start_game(), tick(), coins_for().

var game_id := ""
var title := ""
var duration := 30.0  # 0 = sin limite de tiempo
var background := "res://assets/ui/bg/outdoor.png"

var score := 0
var time_left := 0.0
var running := false
var finished := false
var ui: CanvasLayer
## Tamano logico de la pantalla al empezar (horizontal o vertical).
var W := 480.0
var H := 270.0
var score_label: Label
var time_label: Label


func _ready() -> void:
	_configure()
	W = UIKit.screen().x
	H = UIKit.screen().y
	var bg := Sprite2D.new()
	bg.texture = load(background)
	bg.position = Vector2(W / 2.0, H - 320)  # fondos de 640x640 alineados abajo
	add_child(bg)
	# Si el telefono gira se reinicia el minijuego con el nuevo tamano.
	UiSetup.screen_changed.connect(func(_s):
		if not finished:
			get_tree().reload_current_scene())
	ui = CanvasLayer.new()
	add_child(ui)
	_build_hud()
	setup()
	time_left = duration
	_update_hud()
	_countdown()


## Fija game_id, title, duration y background.
func _configure() -> void:
	pass


func setup() -> void:
	pass


func start_game() -> void:
	pass


func tick(_delta: float) -> void:
	pass


func coins_for(s: int) -> int:
	return s / 2


func score_text() -> String:
	return "Puntos: %d" % score


## Capibara del jugador (con su color y ropa) para usar dentro del minijuego.
func make_pet(pos: Vector2, scale_ := 1.0) -> Pet:
	var p := Pet.new()
	p.position = pos
	p.scale = Vector2(scale_, scale_)
	if GameState.has_pet:
		p.set_color_index(GameState.pet.color_index)
		p.set_outfit(GameState.equipped_list())
	add_child(p)
	return p


func _build_hud() -> void:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", UIKit.stylebox(UIKit.PAPER, UIKit.INK, 0, 2, 4))
	bar.custom_minimum_size = Vector2(W, 0)
	ui.add_child(bar)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	bar.add_child(h)
	var back := UIKit.icon_button("ui:back", "Salir", 22)
	back.pressed.connect(_quit)
	h.add_child(back)
	var t := UIKit.label(title)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.clip_text = true
	h.add_child(t)
	score_label = UIKit.label("")
	h.add_child(score_label)
	h.add_child(UIKit.icon("ui:hourglass"))
	time_label = UIKit.label("")
	time_label.custom_minimum_size.x = 28
	h.add_child(time_label)
	time_label.get_parent().get_child(time_label.get_index() - 1).visible = duration > 0
	time_label.visible = duration > 0


func _update_hud() -> void:
	score_label.text = score_text()
	time_label.text = str(ceili(maxf(time_left, 0.0)))


func _countdown() -> void:
	var big := UIKit.label("", UIKit.FONT_BIG)
	big.add_theme_color_override("font_outline_color", UIKit.PAPER)
	big.add_theme_constant_override("outline_size", 8)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	big.size = Vector2(W, 40)
	big.position = Vector2(0, H * 0.4)
	ui.add_child(big)
	for n in ["3", "2", "1"]:
		big.text = n
		Audio.play("count")
		await get_tree().create_timer(0.6).timeout
	big.text = "¡Ya!"
	Audio.play("go")
	running = true
	start_game()
	await get_tree().create_timer(0.5).timeout
	big.queue_free()


func _process(delta: float) -> void:
	if not running:
		return
	if duration > 0:
		time_left -= delta
		if time_left <= 0.0:
			time_left = 0.0
			_update_hud()
			end_game()
			return
	tick(delta)
	_update_hud()


func add_score(points: int, at: Vector2) -> void:
	score = maxi(score + points, 0)
	var txt := ("+%d" % points) if points >= 0 else str(points)
	UIKit.float_text(self, txt, at, UIKit.GREEN if points >= 0 else UIKit.RED)
	_update_hud()


func _quit() -> void:
	if running:
		end_game()
	elif not finished:
		Router.go(Router.HOME)


func end_game() -> void:
	if finished:
		return
	finished = true
	running = false
	var earned := coins_for(score)
	var result := GameState.finish_minigame(game_id, score, earned) if GameState.has_pet else {"record": false, "xp": 0}
	Audio.play("coin")

	var center := CenterContainer.new()
	UIKit.fill_screen(center)
	var dim := ColorRect.new()
	dim.color = Color(0.13, 0.12, 0.2, 0.5)
	UIKit.fill_screen(dim)
	ui.add_child(dim)
	ui.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minf(240, W - 16)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	var head := UIKit.label("¡Fin del juego!")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	var sl := UIKit.label(score_text())
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sl)
	if result.record:
		var r := UIKit.label("¡Nuevo récord!", UIKit.FONT, Color("d04f7f"))
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(r)
	var reward := HBoxContainer.new()
	reward.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_child(UIKit.icon("ui:coin"))
	reward.add_child(UIKit.label("+%d" % earned))
	reward.add_child(UIKit.icon("ui:star"))
	reward.add_child(UIKit.label("+%d XP" % result.xp))
	v.add_child(reward)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(buttons)
	var again := UIKit.button("Otra vez")
	again.disabled = not GameState.has_pet or not GameState.can_play_minigame()
	again.pressed.connect(func(): Router.go(scene_file_path))
	buttons.add_child(again)
	var home := UIKit.button("Volver", "ui:back")
	home.pressed.connect(func(): Router.go(Router.HOME))
	buttons.add_child(home)
	if again.disabled and GameState.has_pet:
		v.add_child(UIKit.label("Tu capibara está cansado", UIKit.FONT, UIKit.BROWN))


## Posicion del puntero/toque en coordenadas del juego, o null.
static func press_position(event: InputEvent) -> Variant:
	# Los toques llegan como clic (emulate_mouse_from_touch), asi no se duplican.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		return event.position
	return null


## Posicion del dedo o del raton mientras se presiona o arrastra, o null.
## En el telefono usa los eventos tactiles directamente (el raton emulado no
## siempre llega al arrastrar) e ignora el raton emulado para no contar doble.
static func pointer_position(event: InputEvent) -> Variant:
	if event is InputEventScreenDrag or (event is InputEventScreenTouch and event.pressed):
		return event.position
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return null
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		return event.position
	return press_position(event)


## true si el evento es el inicio de un toque o clic (no un arrastre).
static func is_pointer_start(event: InputEvent) -> bool:
	return (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed
