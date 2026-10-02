class_name Modal
extends Control
## Ventana emergente con fondo atenuado, titulo y boton de cerrar.

signal closed

var body: VBoxContainer
var header_extra: HBoxContainer
var panel: PanelContainer


static func open(parent: Node, title: String, width := 340, right_half := false) -> Modal:
	var m := Modal.new()
	parent.add_child(m)
	m._build(title, width, right_half)
	return m


func _build(title: String, width: int, right_half: bool) -> void:
	UIKit.fill_screen(self)
	var dim := ColorRect.new()
	dim.color = Color(0.13, 0.12, 0.2, 0.0 if right_half else 0.55)
	UIKit.fill_screen(dim)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			close())
	add_child(dim)

	var center := CenterContainer.new()
	UIKit.fill_screen(center)
	if right_half:
		center.position.x = 216
		center.size.x = 264
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	panel = PanelContainer.new()
	panel.custom_minimum_size.x = width
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)

	var head := HBoxContainer.new()
	v.add_child(head)
	var t := UIKit.label(title)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	header_extra = HBoxContainer.new()
	head.add_child(header_extra)
	var x := UIKit.icon_button("ui:cross", "Cerrar", 24)
	x.pressed.connect(close)
	head.add_child(x)

	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	v.add_child(body)

	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.12)


func close() -> void:
	closed.emit()
	queue_free()


## Tarjeta clicable con icono grande y dos lineas de texto.
static func card(icon_ref: String, title: String, subtitle := "", size := Vector2(64, 64)) -> Button:
	var b := UIKit.button("", "", size)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ic := UIKit.icon(icon_ref, 2)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	var l := UIKit.label(title, 16)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	if subtitle != "":
		var s := UIKit.label(subtitle, 16, UIKit.BROWN)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(s)
	return b
