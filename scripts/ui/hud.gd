class_name Hud
extends PanelContainer
## Barra superior: barras de estado, nivel/XP, monedas y platinos.
## En vertical se reparte en dos filas automaticamente (HFlowContainer).

var _bars := {}
var _level_label: Label
var _xp_bar: ProgressBar
var _coins_label: Label
var _plat_label: Label


func _init() -> void:
	var sb := UIKit.stylebox(UIKit.PAPER, UIKit.INK, 0, 2, 4)
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	add_theme_stylebox_override("panel", sb)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 0)
	add_child(flow)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 5)
	flow.add_child(stats)
	for s in PetSim.STATS:
		var box := HBoxContainer.new()
		box.add_theme_constant_override("separation", 2)
		box.add_child(UIKit.icon(Catalog.STAT_ICONS[s]))
		var b := UIKit.bar(Catalog.STAT_COLORS[s], Vector2(40, 8))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.add_child(b)
		_bars[s] = b
		stats.add_child(box)

	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_END
	flow.add_child(info)
	_level_label = UIKit.label("Nv 1")
	info.add_child(_level_label)
	_xp_bar = UIKit.bar(Color("a8e07a"), Vector2(36, 6))
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_child(_xp_bar)
	info.add_child(UIKit.icon("ui:coin"))
	_coins_label = UIKit.label("0")
	_coins_label.custom_minimum_size.x = 28
	info.add_child(_coins_label)
	info.add_child(UIKit.icon("ui:trophy"))
	_plat_label = UIKit.label("0")
	info.add_child(_plat_label)
	layout()


func layout() -> void:
	position = Vector2.ZERO
	custom_minimum_size = Vector2(UIKit.screen().x, 0)
	size = Vector2(UIKit.screen().x, 0)
	reset_size()


func refresh() -> void:
	if GameState.has_pet:
		for s in PetSim.STATS:
			var b: ProgressBar = _bars[s]
			b.value = GameState.pet.stats[s]
			var low: bool = GameState.pet.stats[s] < PetSim.need_threshold(GameState.pet.level)
			b.modulate = Color(1, 0.6, 0.6) if low and Engine.get_frames_drawn() % 40 < 20 else Color.WHITE
		_level_label.text = "Nv %d" % GameState.pet.level
		_xp_bar.max_value = PetSim.xp_needed(GameState.pet.level)
		_xp_bar.value = GameState.pet.xp
	_coins_label.text = str(GameState.coins)
	_plat_label.text = str(GameState.platinum_count)
