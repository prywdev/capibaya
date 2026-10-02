class_name SpeechBubble
extends PanelContainer
## Globo de dialogo del capibara. Solo "habla" con emojis/iconos, sin texto.
## Su posicion es la punta de la colita (abajo a la izquierda).

const TAIL := 8.0
const MAX_ICONS := 3

var _icons: Array[TextureRect] = []
var _key := ""
var _say_until := 0.0
var anchor_point := Vector2.ZERO


func _init() -> void:
	add_theme_stylebox_override("panel", UIKit.stylebox(Color.WHITE, UIKit.INK, 2, 2, 3))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	add_child(h)
	for i in MAX_ICONS:
		var ic := UIKit.icon("ui:heart", 1)
		ic.custom_minimum_size = Vector2(24, 24)
		h.add_child(ic)
		_icons.append(ic)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	resized.connect(_place)


func _draw() -> void:
	var base_y := size.y - 2
	draw_colored_polygon(PackedVector2Array([Vector2(10, base_y), Vector2(22, base_y), Vector2(8, size.y + TAIL)]), UIKit.INK)
	draw_colored_polygon(PackedVector2Array([Vector2(13, base_y - 2), Vector2(19, base_y - 2), Vector2(10, size.y + TAIL - 4)]), Color.WHITE)


## Reaccion temporal que tiene prioridad sobre las necesidades.
func say(icon_refs: Array, seconds := 2.0) -> void:
	_say_until = Time.get_ticks_msec() / 1000.0 + seconds
	_show(icon_refs)


func is_saying() -> bool:
	return Time.get_ticks_msec() / 1000.0 < _say_until


func show_need(icon_refs: Array) -> void:
	if is_saying():
		return
	if visible and _key == str(icon_refs):
		return
	_show(icon_refs)


func hide_bubble() -> void:
	if is_saying():
		return
	visible = false
	_key = ""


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


func _show(icon_refs: Array) -> void:
	_key = str(icon_refs)
	for i in MAX_ICONS:
		var has := i < icon_refs.size()
		_icons[i].visible = has
		if has:
			_icons[i].texture = UIKit.tex(icon_refs[i])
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
	p.x = clampf(p.x, 42, UIKit.screen().x - 42 - size.x)
	position = p.round()
