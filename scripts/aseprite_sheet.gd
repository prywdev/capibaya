class_name AsepriteSheet
extends RefCounted
## Lee los JSON exportados por Aseprite (tira horizontal + frameTags)
## y construye SpriteFrames con las duraciones por frame.

const PET_JSON := "res://assets/sprites/capibara_sheet.json"
const PET_PNG := "res://assets/sprites/capibara_sheet.png"
const ITEMS_JSON := "res://assets/sprites/capibara_items.json"
const ITEMS_PNG := "res://assets/sprites/capibara_items.png"
## Unidades de duracion: la velocidad de la animacion es 100 fps y cada frame dura ms/10.
const SPEED := 100.0

static var _meta_cache := {}
static var _frames_cache := {}


## {"rects": [Rect2], "durations": [ms], "tags": {nombre: [desde, hasta]}}
static func meta(json_path: String) -> Dictionary:
	if _meta_cache.has(json_path):
		return _meta_cache[json_path]
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	var rects: Array[Rect2] = []
	var durations: Array[float] = []
	var frames = data.frames
	# El JSON puede venir como hash (ordenado por indice en el nombre) o como array.
	var list: Array = frames if frames is Array else frames.values()
	for f in list:
		var r: Dictionary = f.frame
		rects.append(Rect2(r.x, r.y, r.w, r.h))
		durations.append(float(f.duration))
	var tags := {}
	for t in data.meta.frameTags:
		tags[t.name] = [int(t.from), int(t.to)]
	var m := {"rects": rects, "durations": durations, "tags": tags}
	_meta_cache[json_path] = m
	return m


## SpriteFrames con una animacion por tag. Sirve tambien para las capas de ropa,
## que comparten el mismo JSON que la hoja base.
static func frames(png_path: String, json_path := PET_JSON) -> SpriteFrames:
	if _frames_cache.has(png_path):
		return _frames_cache[png_path]
	var m := meta(json_path)
	var atlas: Texture2D = load(png_path)
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for tag in m.tags:
		sf.add_animation(tag)
		sf.set_animation_speed(tag, SPEED)
		sf.set_animation_loop(tag, true)
		var range_: Array = m.tags[tag]
		for i in range(range_[0], range_[1] + 1):
			var at := AtlasTexture.new()
			at.atlas = atlas
			at.region = m.rects[i]
			sf.add_frame(tag, at, m.durations[i] / 10.0)
	_frames_cache[png_path] = sf
	return sf


## Duracion en segundos de una vuelta completa de la animacion.
static func anim_duration(anim: String, json_path := PET_JSON) -> float:
	var m := meta(json_path)
	var r: Array = m.tags[anim]
	var total := 0.0
	for i in range(r[0], r[1] + 1):
		total += m.durations[i]
	return total / 1000.0


static func item_icon(tag: String) -> AtlasTexture:
	var m := meta(ITEMS_JSON)
	var at := AtlasTexture.new()
	at.atlas = load(ITEMS_PNG)
	at.region = m.rects[m.tags[tag][0]]
	return at


static func item_tags() -> Array:
	return meta(ITEMS_JSON).tags.keys()
