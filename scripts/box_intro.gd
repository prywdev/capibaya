extends Node2D
## Llega una caja: el jugador la toca, se abre, sale el capibara y se le pone nombre.

const TAPS_TO_OPEN := 3

var screen := Vector2(480, 270)
var box_pos := Vector2(240, 176)  # centro de la caja
var bg: Sprite2D
var box: Sprite2D
var pet: Pet
var ui: CanvasLayer
var title: Label
var hint: Label
var plat_label: Label
var credit: Label
var name_panel: PanelContainer
var name_edit: LineEdit
var ok_button: Button
var _taps := 0
var _opened := false


func _ready() -> void:
	bg = Sprite2D.new()
	bg.texture = load("res://assets/ui/bg/room.png")
	bg.modulate = Color(0.75, 0.72, 0.85)
	add_child(bg)

	box = Sprite2D.new()
	box.texture = load("res://assets/ui/box_closed.png")
	box.scale = Vector2(2, 2)
	box.offset = Vector2(0, -32)  # origen en la base de la caja
	add_child(box)

	ui = CanvasLayer.new()
	add_child(ui)
	var color_name: String = Catalog.pet_color(GameState.next_color_index).name
	var heading := "¡Llegó una caja!"
	if GameState.platinum_count > 0:
		heading = "¡Caja especial! Capibara %s" % color_name
	title = _make_label(heading)
	hint = _make_label("Toca la caja")
	var blink := hint.create_tween().set_loops()
	blink.tween_property(hint, "modulate:a", 0.3, 0.5)
	blink.tween_property(hint, "modulate:a", 1.0, 0.5)
	if GameState.platinum_count > 0:
		plat_label = _make_label("Platinos: %d" % GameState.platinum_count)

	# Autoria en la esquina inferior
	credit = UIKit.label(Catalog.CREDIT, UIKit.FONT, UIKit.PAPER)
	credit.add_theme_color_override("font_outline_color", UIKit.INK)
	credit.add_theme_constant_override("outline_size", 4)
	ui.add_child(credit)

	_layout()
	UiSetup.screen_changed.connect(func(_s): _layout())

	var idle := box.create_tween().set_loops()
	idle.tween_property(box, "scale", Vector2(2.06, 1.94), 0.6).set_trans(Tween.TRANS_SINE)
	idle.tween_property(box, "scale", Vector2(2, 2), 0.6).set_trans(Tween.TRANS_SINE)
	if UiSetup.has_arg("autoopen"):
		for i in TAPS_TO_OPEN:
			_tap()


func _make_label(text: String) -> Label:
	var l := UIKit.label(text)
	l.add_theme_stylebox_override("normal", UIKit.stylebox(UIKit.PAPER, UIKit.INK, 2, 2, 3))
	ui.add_child(l)
	return l


func _center_label(l: Label, y: float) -> void:
	if l == null:
		return
	l.reset_size()
	l.position = Vector2(round((screen.x - l.size.x) / 2.0), y)


func _layout() -> void:
	screen = UIKit.screen()
	bg.position = Vector2(screen.x / 2.0, screen.y - 320)
	box_pos = Vector2(screen.x / 2.0, screen.y - 94)
	if not _opened:
		box.position = box_pos + Vector2(0, 58)
	elif pet:
		pet.position.x = screen.x / 2.0
		pet.position.y = box_pos.y + 52
	var top := 16.0 if not UiSetup.is_portrait() else screen.y * 0.12
	_center_label(title, top)
	_center_label(plat_label, top + 28)
	_center_label(hint, top + (56 if plat_label else 28))
	credit.reset_size()
	credit.position = Vector2(round((screen.x - credit.size.x) / 2.0), screen.y - credit.size.y - 2)
	if name_panel:
		name_panel.reset_size()
		name_panel.position = Vector2(round((screen.x - name_panel.size.x) / 2.0), top + 30)


func _unhandled_input(event: InputEvent) -> void:
	if _opened:
		return
	var p = MinigameBase.press_position(event)
	if p != null and Rect2(box_pos - Vector2(64, 50), Vector2(128, 120)).has_point(p):
		_tap()


func _tap() -> void:
	_taps += 1
	if _taps < TAPS_TO_OPEN:
		Audio.play("box_shake", 0.1)
		var t := create_tween()
		for i in 4:
			t.tween_property(box, "rotation", 0.12 * (1 if i % 2 == 0 else -1) * _taps, 0.05)
		t.tween_property(box, "rotation", 0.0, 0.05)
		UIKit.float_fx(self, "fx:dust", box_pos + Vector2(0, 50), 3, 50)
		hint.text = "¡Se mueve! Otra vez" if _taps == 1 else "¡Ya casi!"
		_center_label(hint, hint.position.y)
		return
	_open_box()


func _open_box() -> void:
	_opened = true
	hint.visible = false
	Audio.play("box_open")
	box.texture = load("res://assets/ui/box_open.png")
	box.rotation = 0
	UIKit.float_fx(self, "fx:star", box_pos, 8, 60)

	pet = Pet.new()
	pet.set_color_index(GameState.next_color_index)
	pet.position = box_pos + Vector2(0, 10)
	pet.scale = Vector2(0.2, 0.2)
	add_child(pet)
	move_child(pet, box.get_index())  # detras de la caja al salir
	pet.play("feliz")
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(pet, "scale", Vector2(2, 2), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(pet, "position:y", box_pos.y - 40, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.chain().tween_callback(func(): move_child(pet, -1))
	t.chain().tween_property(pet, "position:y", box_pos.y + 52, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.chain().tween_property(box, "modulate:a", 0.0, 0.4)
	await t.finished
	Audio.play("happy")
	UIKit.float_fx(self, "fx:heart", pet.position + Vector2(0, -60), 5)
	title.text = "¡Es un capibara!"
	_show_name_panel()
	_layout()


func _show_name_panel() -> void:
	name_panel = PanelContainer.new()
	var v := VBoxContainer.new()
	name_panel.add_child(v)
	v.add_child(UIKit.label("¿Cómo se llamará?"))
	var h := HBoxContainer.new()
	v.add_child(h)
	name_edit = LineEdit.new()
	name_edit.max_length = 12
	name_edit.placeholder_text = "Nombre"
	name_edit.custom_minimum_size = Vector2(130, 0)
	name_edit.text_changed.connect(func(t): ok_button.disabled = t.strip_edges().is_empty())
	name_edit.text_submitted.connect(func(_t): _confirm())
	h.add_child(name_edit)
	ok_button = UIKit.button("¡Listo!", "ui:check")
	ok_button.disabled = true
	ok_button.pressed.connect(_confirm)
	h.add_child(ok_button)
	ui.add_child(name_panel)
	name_edit.grab_focus()


func _confirm() -> void:
	var n := name_edit.text.strip_edges()
	if n.is_empty() or GameState.has_pet:
		return
	GameState.adopt(n)
	Audio.play("coin")
	Router.go(Router.HOME)
