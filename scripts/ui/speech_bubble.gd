class_name SpeechBubble
extends PanelContainer
## Globo de dialogo del capibara: icono de lo que necesita + texto corto.
## Su posicion es la punta de la colita (abajo a la izquierda).

const TAIL := 8.0

var _icon: TextureRect
var _label: Label
var _say_until := 0.0
var anchor_point := Vector2.ZERO


func _init() -> void:
	add_theme_stylebox_override("panel", UIKit.stylebox(Color.WHITE, UIKit.INK, 2, 2, 4))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	add_child(h)
	_icon = UIKit.icon("ui:heart")
	h.add_child(_icon)
	_label = UIKit.label("")
	h.add_child(_label)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	resized.connect(_place)


func _draw() -> void:
	# Colita del globo
	var base_y := size.y - 2
	var pts := PackedVector2Array([Vector2(10, base_y), Vector2(22, base_y), Vector2(8, size.y + TAIL)])
	draw_colored_polygon(pts, UIKit.INK)
	var inner := PackedVector2Array([Vector2(13, base_y - 2), Vector2(19, base_y - 2), Vector2(10, size.y + TAIL - 4)])
	draw_colored_polygon(inner, Color.WHITE)


## Muestra un mensaje temporal que tiene prioridad sobre las necesidades.
func say(icon_ref: String, text: String, seconds := 2.0) -> void:
	_say_until = Time.get_ticks_msec() / 1000.0 + seconds
	_show(icon_ref, text)


func is_saying() -> bool:
	return Time.get_ticks_msec() / 1000.0 < _say_until


func show_need(icon_ref: String, text: String) -> void:
	if is_saying():
		return
	if visible and _label.text == text:
		return
	_show(icon_ref, text)


func hide_bubble() -> void:
	if is_saying():
		return
	visible = false


func shake() -> void:
	if not visible:
		return
	var t := create_tween()
	for i in 3:
		t.tween_property(self, "rotation", 0.08, 0.05)
		t.tween_property(self, "rotation", -0.08, 0.05)
	t.tween_property(self, "rotation", 0.0, 0.05)


func set_anchor_point(p: Vector2) -> void:
	anchor_point = p
	_place()


func _show(icon_ref: String, text: String) -> void:
	_icon.texture = UIKit.tex(icon_ref)
	_label.text = text
	var was_visible := visible
	visible = true
	reset_size()
	_place()
	if not was_visible:
		scale = Vector2(0.2, 0.2)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	queue_redraw()


func _place() -> void:
	pivot_offset = Vector2(8, size.y + TAIL)
	var p := anchor_point - Vector2(8, size.y + TAIL)
	# Mantener dentro de la pantalla
	p.x = clampf(p.x, 44, 436 - size.x)
	position = p.round()
