class_name UIKit
extends RefCounted
## Colores, texturas y fabricas de controles con estilo pixel art.

const INK := Color("3b2417")
const PAPER := Color("fff3d6")
const SAND := Color("dcae78")
const SAND_L := Color("f5d08a")
const BROWN := Color("a86b3c")
const BROWN_L := Color("c48a52")
const BROWN_D := Color("5e3820")
const GOLD := Color("ffd23f")
const GREEN := Color("5bb04a")
const RED := Color("d63c3c")
const GRAY := Color("9a9aa8")
const GRAY_L := Color("d0d0dc")
const NIGHT := Color("222034")
const PLAT := Color("cfe8ff")
## Tamanos de letra (Jersey 10 se lee bien a partir de 20).
const FONT := 20
const FONT_BIG := 36

const ROPA_ICON_CENTER := {
	"gafas": Vector2(45, 30), "bufanda": Vector2(41, 41), "mono": Vector2(40, 23),
	"sombrero": Vector2(43, 22), "corona": Vector2(43, 22),
}

static var _tex_cache := {}


## Textura a partir de una referencia "item:<tag>", "ui:<nombre>", "fx:<nombre>", "ropa:<id>" o "decor:<id>".
static func tex(ref: String) -> Texture2D:
	if _tex_cache.has(ref):
		return _tex_cache[ref]
	var parts := ref.split(":")
	var t: Texture2D
	match parts[0]:
		"item":
			t = AsepriteSheet.item_icon(parts[1])
		"ui":
			t = load("res://assets/ui/icons/%s.png" % parts[1])
		"fx":
			t = load("res://assets/ui/fx/%s.png" % parts[1])
		"ropa":
			var a := AtlasTexture.new()
			a.atlas = load("res://assets/sprites/ropa/%s.png" % parts[1])
			var c: Vector2 = ROPA_ICON_CENTER[parts[1]]
			a.region = Rect2(c - Vector2(8, 8), Vector2(16, 16))
			t = a
		"decor":
			# Primer cuadro de la tira del adorno.
			var a := AtlasTexture.new()
			a.atlas = load("res://assets/ui/decor/%s.png" % parts[1])
			var w: float = a.atlas.get_width() / float(Catalog.DECOR[parts[1]].frames)
			a.region = Rect2(0, 0, w, a.atlas.get_height())
			t = a
		_:
			t = load(ref)
	_tex_cache[ref] = t
	return t


static func stylebox(bg: Color, border := INK, width := 2, bottom := -1, margin := 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.border_width_bottom = width if bottom < 0 else bottom
	sb.set_corner_radius_all(2 if width > 0 else 0)
	sb.corner_detail = 1
	sb.anti_aliasing = false
	sb.set_content_margin_all(margin)
	return sb


static func build_theme() -> Theme:
	var font: FontFile = load("res://assets/fonts/Jersey10-Regular.ttf")
	font.hinting = TextServer.HINTING_NONE
	var th := Theme.new()
	th.default_font = font
	th.default_font_size = FONT

	th.set_color("font_color", "Label", INK)

	var normal := stylebox(SAND, INK, 2, 4)
	normal.content_margin_bottom = 4
	var hover := stylebox(SAND_L, INK, 2, 4)
	hover.content_margin_bottom = 4
	var pressed := stylebox(BROWN_L, INK, 2, 2)
	pressed.content_margin_top = 6
	pressed.content_margin_bottom = 2
	var disabled := stylebox(GRAY_L, GRAY, 2, 4)
	disabled.content_margin_bottom = 4
	th.set_stylebox("normal", "Button", normal)
	th.set_stylebox("hover", "Button", hover)
	th.set_stylebox("pressed", "Button", pressed)
	th.set_stylebox("hover_pressed", "Button", pressed)
	th.set_stylebox("disabled", "Button", disabled)
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
			"font_hover_pressed_color"]:
		th.set_color(c, "Button", INK)
	th.set_color("font_disabled_color", "Button", GRAY)
	th.set_color("icon_disabled_color", "Button", Color(1, 1, 1, 0.4))
	th.set_constant("h_separation", "Button", 4)

	th.set_stylebox("panel", "PanelContainer", stylebox(PAPER, INK, 2, 4, 6))
	th.set_stylebox("panel", "Panel", stylebox(PAPER, INK, 2, 4, 6))

	th.set_stylebox("background", "ProgressBar", stylebox(BROWN_D, INK, 1, 1, 0))
	th.set_stylebox("fill", "ProgressBar", stylebox(GREEN, INK, 0, 0, 0))

	var le := stylebox(Color.WHITE, INK, 2, 2, 4)
	th.set_stylebox("normal", "LineEdit", le)
	th.set_stylebox("focus", "LineEdit", stylebox(Color.WHITE, Color("d04f7f"), 2, 2, 4))
	th.set_color("font_color", "LineEdit", INK)
	th.set_color("caret_color", "LineEdit", INK)
	th.set_color("font_placeholder_color", "LineEdit", GRAY)
	th.set_color("selection_color", "LineEdit", Color("ff7fa8"))

	th.set_stylebox("panel", "TooltipPanel", stylebox(PAPER, INK, 1, 1, 3))
	th.set_color("font_color", "TooltipLabel", INK)
	th.set_font_size("font_size", "TooltipLabel", FONT)
	return th


## Ocupa toda la pantalla (bajo un CanvasLayer los anclajes no siempre bastan).
static func fill_screen(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


static func screen() -> Vector2:
	return UiSetup.screen


static func label(text: String, size := FONT, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func icon(ref: String, scale := 1) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex(ref)
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.custom_minimum_size = Vector2(16, 16) * scale
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func button(text: String, icon_ref := "", min_size := Vector2.ZERO) -> Button:
	var b := Button.new()
	b.text = text
	if icon_ref != "":
		b.icon = tex(icon_ref)
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): Audio.play("click"))
	return b


static func icon_button(icon_ref: String, tooltip: String, size := 28) -> Button:
	var b := button("", icon_ref, Vector2(size, size))
	b.tooltip_text = tooltip
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


static func bar(color: Color, size: Vector2) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.custom_minimum_size = size
	p.max_value = 100.0
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("fill", stylebox(color, INK, 0, 0, 0))
	return p


## Hace flotar una textura hacia arriba y la desvanece (corazones, notas, burbujas...).
static func float_fx(parent: Node, tex_ref: String, pos: Vector2, count := 3, spread := 24.0) -> void:
	for i in count:
		var s := Sprite2D.new()
		s.texture = tex(tex_ref)
		s.position = pos + Vector2(randf_range(-spread, spread), randf_range(-8, 8))
		s.z_index = 10
		parent.add_child(s)
		var t := s.create_tween()
		t.set_parallel(true)
		var dur := randf_range(0.8, 1.4)
		t.tween_property(s, "position:y", s.position.y - randf_range(24, 48), dur).set_delay(i * 0.15)
		t.tween_property(s, "position:x", s.position.x + randf_range(-10, 10), dur).set_delay(i * 0.15)
		t.tween_property(s, "modulate:a", 0.0, dur * 0.5).set_delay(i * 0.15 + dur * 0.5)
		t.chain().tween_callback(s.queue_free)


## Texto flotante tipo "+5" sobre un punto.
static func float_text(parent: Node, text: String, pos: Vector2, color := INK) -> void:
	var l := label(text, FONT, color)
	l.add_theme_color_override("font_outline_color", PAPER)
	l.add_theme_constant_override("outline_size", 4)
	l.position = pos - Vector2(20, 8)
	l.z_index = 20
	parent.add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 24, 0.9)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.5)
	t.tween_callback(l.queue_free)
