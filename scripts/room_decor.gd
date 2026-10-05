class_name RoomDecor
extends Node2D
## Adornos del cuarto actual (Catalog.DECOR) en sus huecos fijos, cada uno con su animacion.
## Va detras del capibara; su origen coincide con la esquina superior izquierda del fondo 640x640.

const SCALE := 2.0

var _items := {}  # hueco -> Node2D


## Rehace los adornos del cuarto. `pop_slot`: hueco recien decorado (aparece con un salto).
func build(room_id: String, pop_slot := "") -> void:
	for c in get_children():
		c.queue_free()
	_items.clear()
	var slots: Dictionary = Catalog.DECOR_SLOTS.get(room_id, {})
	var placed := GameState.decor_in(room_id)
	for slot in placed:
		if slots.has(slot) and Catalog.DECOR.has(placed[slot]):
			_add(placed[slot], slot, slots[slot], slot == pop_slot)


func _add(id: String, slot: String, pos: Vector2, pop: bool) -> void:
	var data: Dictionary = Catalog.DECOR[id]
	var holder := Node2D.new()
	holder.position = pos
	add_child(holder)
	_items[slot] = holder

	var s := Sprite2D.new()
	s.texture = load("res://assets/ui/decor/%s.png" % id)
	s.hframes = int(data.frames)
	s.scale = Vector2(SCALE, SCALE)
	var h := s.texture.get_height()
	if slot != "fondo":
		s.offset = Vector2(0, -h / 2.0)  # apoyado en el piso: el origen queda abajo al centro
	holder.add_child(s)

	if data.frames > 1:
		var t := s.create_tween().set_loops()
		for f in data.frames:
			t.tween_callback(func(): s.frame = f)
			t.tween_interval(1.0 / data.fps)
	match data.anim:
		"sway":
			s.rotation = deg_to_rad(-3)
			var t := s.create_tween().set_loops()
			t.tween_property(s, "rotation", deg_to_rad(3), 1.4 + randf() * 0.4).set_trans(Tween.TRANS_SINE)
			t.tween_property(s, "rotation", deg_to_rad(-3), 1.4 + randf() * 0.4).set_trans(Tween.TRANS_SINE)
		"bob":
			var t := s.create_tween().set_loops()
			t.tween_property(s, "position:y", -3.0, 1.0).set_trans(Tween.TRANS_SINE)
			t.tween_property(s, "position:y", 2.0, 1.0).set_trans(Tween.TRANS_SINE)
		"blink":
			var t := s.create_tween().set_loops()
			t.tween_property(s, "modulate", Color(1.35, 1.3, 1.1), 0.7)
			t.tween_property(s, "modulate", Color.WHITE, 0.7)
		"pulse":
			var t := s.create_tween().set_loops()
			t.tween_property(s, "scale", Vector2(SCALE * 1.08, SCALE * 1.08), 0.25)
			t.tween_property(s, "scale", Vector2(SCALE, SCALE), 0.25)

	if pop:
		holder.scale = Vector2(0.2, 0.2)
		holder.create_tween().tween_property(holder, "scale", Vector2.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Posicion en pantalla de un hueco (para efectos al decorar).
func slot_position(slot: String) -> Vector2:
	var data: Dictionary = Catalog.DECOR_SLOTS.get(GameState.room, {})
	return position + data.get(slot, Vector2(320, 500)) - Vector2(0, 20)
