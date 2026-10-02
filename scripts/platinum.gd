extends Node2D
## Ceremonia de platino: el capibara llego a nivel 30 y llega uno nuevo de otro color.

var pet: Pet


func _ready() -> void:
	if not GameState.can_platinum():
		Router.go.call_deferred(Router.start_screen())
		return
	var pet_name: String = GameState.pet.name
	var color_index: int = GameState.pet.color_index
	var outfit := GameState.equipped_list()
	GameState.do_platinum()
	var next_color: String = Catalog.pet_color(GameState.next_color_index).name
	var s := UIKit.screen()

	var bg := Sprite2D.new()
	bg.texture = load("res://assets/ui/bg/stage.png")
	bg.position = Vector2(s.x / 2.0, s.y - 320)
	add_child(bg)

	pet = Pet.new()
	pet.set_color_index(color_index)
	pet.set_outfit(outfit)
	pet.scale = Vector2(2, 2)
	pet.position = Vector2(s.x / 2.0, s.y - 44)
	pet.play("bailar")
	add_child(pet)

	var trophy := Sprite2D.new()
	trophy.texture = UIKit.tex("ui:trophy")
	trophy.scale = Vector2(3, 3)
	trophy.position = Vector2(s.x / 2.0, s.y - 150)
	add_child(trophy)
	var t := trophy.create_tween().set_loops()
	t.tween_property(trophy, "position:y", trophy.position.y - 8, 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(trophy, "position:y", trophy.position.y, 0.6).set_trans(Tween.TRANS_SINE)

	var ui := CanvasLayer.new()
	add_child(ui)
	var v := VBoxContainer.new()
	v.position = Vector2(8, 30 if s.y < 400 else s.y * 0.15)
	v.custom_minimum_size = Vector2(s.x - 16, 0)
	ui.add_child(v)
	for line in [
		["¡%s llegó al nivel 30!" % pet_name, UIKit.GOLD],
		["¡Capibara platinado! Platinos: %d" % GameState.platinum_count, UIKit.PLAT],
		["Premio: +100 monedas. Tu próximo capibara será %s." % next_color, UIKit.PAPER],
	]:
		var l := UIKit.label(line[0], UIKit.FONT, line[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_outline_color", UIKit.INK)
		l.add_theme_constant_override("outline_size", 4)
		v.add_child(l)

	var b := UIKit.button("Recibir nueva caja", "ui:bag")
	b.pressed.connect(func(): Router.go(Router.BOX))
	ui.add_child(b)
	b.reset_size()
	b.position = Vector2(round((s.x - b.size.x) / 2.0), s.y - b.size.y - 4)

	Audio.play("platinum")
	for i in 6:
		get_tree().create_timer(i * 0.5).timeout.connect(func():
			UIKit.float_fx(self, "fx:star", Vector2(randf_range(40, s.x - 40), randf_range(s.y - 130, s.y - 50)), 4, 30))
