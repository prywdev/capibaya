extends Node2D
## El capibara se escapo por descuido: se pierde todo menos los platinos.


func _ready() -> void:
	var bg := Sprite2D.new()
	bg.texture = load("res://assets/ui/bg/room.png")
	bg.centered = false
	bg.modulate = Color(0.55, 0.55, 0.7)
	add_child(bg)
	# Huellitas hacia la ventana
	for i in 6:
		var s := Sprite2D.new()
		s.texture = UIKit.tex("fx:dust")
		s.modulate = Color(0.35, 0.22, 0.14, 0.8)
		s.position = Vector2(260 - i * 30, 240 - i * 14 + (i % 2) * 6)
		add_child(s)

	var ui := CanvasLayer.new()
	add_child(ui)
	var center := CenterContainer.new()
	UIKit.fill_screen(center)
	ui.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	var face := UIKit.icon("ui:mood_muy_incomodo", 3)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(face)
	for line in [
		"¡%s se escapó!" % GameState.ran_away_name,
		"Estuvo descuidado demasiado tiempo...",
		"Perdiste tus monedas, comida y ropa.",
	]:
		var l := UIKit.label(line)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	if GameState.platinum_count > 0:
		var p := UIKit.label("Tus %d platinos siguen contigo." % GameState.platinum_count, 16, UIKit.BROWN)
		p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(p)
	var b := UIKit.button("Recibir una nueva caja", "ui:bag")
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		GameState.acknowledge_run_away()
		Router.go(Router.BOX))
	v.add_child(b)
	Audio.play("escape")
