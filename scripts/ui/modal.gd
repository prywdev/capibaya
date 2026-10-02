class_name Modal
extends Control
## Ventana emergente con fondo atenuado, titulo, boton de cerrar y scroll.
## Se adapta al ancho de la pantalla (horizontal o vertical).

signal closed

const MARGIN := 8

var body: VBoxContainer
var header_extra: HBoxContainer
var panel: PanelContainer
var width := 340
var _scroll: ScrollContainer
var _center: CenterContainer
var _right_half := false


static func open(parent: Node, title: String, width_ := 340, right_half := false) -> Modal:
	var m := Modal.new()
	parent.add_child(m)
	m._build(title, width_, right_half)
	return m


func _build(title: String, width_: int, right_half: bool) -> void:
	_right_half = right_half and not UiSetup.is_portrait()
	width = mini(width_, int(UIKit.screen().x) - MARGIN * 2)
	UIKit.fill_screen(self)
	var dim := ColorRect.new()
	dim.color = Color(0.13, 0.12, 0.2, 0.0 if _right_half else 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			close())
	add_child(dim)

	_center = CenterContainer.new()
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)

	panel = PanelContainer.new()
	panel.custom_minimum_size.x = width
	_center.add_child(panel)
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
	var x := UIKit.icon_button("ui:cross", "Cerrar", 26)
	x.pressed.connect(close)
	head.add_child(x)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_scroll)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(body)
	body.minimum_size_changed.connect(_fit)
	UiSetup.screen_changed.connect(_on_screen_changed)
	_layout()

	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.12)


func _on_screen_changed(_s: Vector2) -> void:
	# Al girar el telefono la ventana se cierra para no quedar mal ubicada.
	close()


func _layout() -> void:
	var s := UIKit.screen()
	if _right_half:
		_center.position = Vector2(s.x * 0.45, 0)
		_center.size = Vector2(s.x * 0.55, s.y)
	else:
		_center.position = Vector2.ZERO
		_center.size = s
	_fit()


func _fit() -> void:
	var max_h := UIKit.screen().y - 70
	_scroll.custom_minimum_size.y = minf(body.get_combined_minimum_size().y, max_h)


## Columnas que caben para tarjetas de ancho `card_w`.
func columns_for(card_w: float) -> int:
	return maxi(1, int((width - 16) / (card_w + 4)))


func grid(card_w: float) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns_for(card_w)
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 4)
	body.add_child(g)
	return g


func close() -> void:
	if is_queued_for_deletion():
		return
	if UiSetup.screen_changed.is_connected(_on_screen_changed):
		UiSetup.screen_changed.disconnect(_on_screen_changed)
	closed.emit()
	queue_free()


## Tarjeta clicable con icono grande y dos lineas de texto.
static func card(icon_ref: String, title: String, subtitle := "", size_ := Vector2(84, 76)) -> Button:
	var b := UIKit.button("", "", size_)
	b.clip_contents = true
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", -2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ic := UIKit.icon(icon_ref, 2)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	var l := UIKit.label(title)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	if subtitle != "":
		var s := UIKit.label(subtitle, UIKit.FONT, UIKit.BROWN)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(s)
	return b
