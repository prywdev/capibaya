class_name Pet
extends Node2D
## Capibara animado: hoja base + capas de ropa sincronizadas frame a frame.
## El origen del nodo esta en los pies del capibara.

signal action_finished

const FEET_OFFSET := Vector2(0, -25)
const SHADER := preload("res://shaders/pet_color.gdshader")

var base: AnimatedSprite2D
var layers := {}  # slot -> AnimatedSprite2D
var facing_left := false:
	set(v):
		facing_left = v
		_apply_flip()

var _layer_root: Node2D


func _init() -> void:
	base = AnimatedSprite2D.new()
	base.sprite_frames = AsepriteSheet.frames(AsepriteSheet.PET_PNG)
	base.offset = FEET_OFFSET
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	base.material = mat
	add_child(base)
	_layer_root = Node2D.new()
	add_child(_layer_root)
	base.frame_changed.connect(_sync_layers)
	base.animation_changed.connect(_sync_layers)
	base.play("idle")


func set_color_index(index: int) -> void:
	var c := Catalog.pet_color(index)
	var mat: ShaderMaterial = base.material
	mat.set_shader_parameter("hue_shift", c.h)
	mat.set_shader_parameter("sat_mul", c.s)
	mat.set_shader_parameter("val_mul", c.v)


## Recibe la lista de prendas a mostrar (ids de Catalog.CLOTHES).
func set_outfit(ids: Array) -> void:
	for c in _layer_root.get_children():
		c.queue_free()
	layers.clear()
	# Orden de dibujo: cuello, cara, cabeza.
	for slot in ["cuello", "cara", "cabeza"]:
		for id in ids:
			if Catalog.CLOTHES[id].slot != slot:
				continue
			var s := AnimatedSprite2D.new()
			s.sprite_frames = AsepriteSheet.frames("res://assets/sprites/ropa/%s.png" % id)
			s.offset = FEET_OFFSET
			_layer_root.add_child(s)
			layers[slot] = s
	_apply_flip()
	_sync_layers()


func play(anim: String) -> void:
	if base.animation != anim or not base.is_playing():
		base.play(anim)


## Reproduce una animacion `loops` veces y vuelve a la animacion `then`
## (si `then` es "" se deja la animacion como esta y decide quien llama).
func play_action(anim: String, loops := 1, then := "idle") -> void:
	base.play(anim)
	base.frame = 0
	await get_tree().create_timer(AsepriteSheet.anim_duration(anim) * loops).timeout
	if is_inside_tree() and then != "":
		base.play(then)
	action_finished.emit()


func current_animation() -> String:
	return base.animation


func _sync_layers() -> void:
	for s in layers.values():
		if s.animation != base.animation:
			s.animation = base.animation
		s.frame = base.frame


func _apply_flip() -> void:
	base.flip_h = facing_left
	for s in layers.values():
		s.flip_h = facing_left
