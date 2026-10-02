extends Node2D
## El capibara se escapo por descuido: se pierde todo menos los platinos.


func _ready() -> void:
	var s := UIKit.screen()
	var bg := Sprite2D.new()
	bg.texture = load("res://assets/ui/bg/room.png")
	bg.position = Vector2(s.x / 2.0, s.y - 320)
	bg.modulate = Color(0.55, 0.55, 0.7)
	add_child(bg)
	# Huellitas hacia la ventana
	for i in 6:
		var p := Sprite2D.new()
		p.texture = UIKit.tex("fx:dust")
		p.modulate = Color(0.35, 0.22, 0.14, 0.8)
		p.position = Vector2(s.x / 2.0 + 20 - i * 26, s.y - 30 - i * 12 + (i % 2) * 6)
		add_child(p)

	var ui := CanvasLayer.new()
	add_child(ui)
	var center := CenterContainer.new()
	UIKit.fill_screen(center)
	ui.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minf(320, s.x - 16)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	var face := UIKit.icon("ui:mood_muy_incomodo", 3)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(face)
	var lines := [
		"¡%s se escapó!" % GameState.ran_away_name,
		"Estuvo descuidado demasiado tiempo...",
		"Perdiste tus monedas, comida y ropa.",
	]
	if GameState.platinum_count > 0:
		lines.append("Tus %d platinos siguen contigo." % GameState.platinum_count)
	for line in lines:
		var l := UIKit.label(line)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	var b := UIKit.button("Recibir una nueva caja", "ui:bag")
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		GameState.acknowledge_run_away()
		Router.go(Router.BOX))
	v.add_child(b)
	Audio.play("escape")
	UiSetup.screen_changed.connect(func(_s): get_tree().reload_current_scene())
