extends Node
## Estado global del juego: capibara actual, monedas, inventario y progreso.

signal stats_changed
signal coins_changed
signal xp_changed
signal level_up(level: int, coins: int)
signal inventory_changed
signal equipped_changed
signal sleep_changed(sleeping: bool)
signal ran_away
signal room_changed
signal pet_renamed

const SAVE_VERSION := 1

var has_pet := false
var pet: Dictionary = {}
var coins := 0
var food := {}  # id -> cantidad
var toys: Array = []
var clothes: Array = []
var equipped := {"cabeza": "", "cara": "", "cuello": ""}
var platinum_count := 0
var next_color_index := 0
var ran_away_name := ""
var best_scores := {}
var rooms: Array = ["cuarto"]
var room := "cuarto"
var muted := false
var last_update_unix := 0.0

var _tick_accum := 0.0


func _ready() -> void:
	reset_all()


func reset_all() -> void:
	has_pet = false
	pet = {}
	coins = 0
	food = {}
	toys = []
	clothes = []
	equipped = {"cabeza": "", "cara": "", "cuello": ""}
	platinum_count = 0
	next_color_index = 0
	ran_away_name = ""
	best_scores = {}
	rooms = ["cuarto"]
	room = "cuarto"
	last_update_unix = now()


static func now() -> float:
	return Time.get_unix_time_from_system()


func _process(delta: float) -> void:
	if not has_pet:
		return
	_tick_accum += delta
	if _tick_accum >= 1.0:
		advance(_tick_accum)
		_tick_accum = 0.0


## Avanza la simulacion (en vivo o al volver despues de estar offline).
func advance(seconds: float) -> void:
	if not has_pet:
		return
	var was_sleeping: bool = pet.sleeping
	var level_before: int = pet.level
	var events := PetSim.simulate(pet, seconds, room_mods())
	last_update_unix = now()
	if events.ran_away:
		_run_away()
		return
	if was_sleeping != pet.sleeping:
		sleep_changed.emit(pet.sleeping)
	if events.levels > 0:
		_on_levels_gained(level_before)
	stats_changed.emit()
	xp_changed.emit()


# ------------------------------------------------------------------ ciclo de vida

func adopt(pet_name: String) -> void:
	pet = PetSim.new_pet(pet_name, next_color_index)
	has_pet = true
	ran_away_name = ""
	if food.is_empty():
		food = {"manzana": 3}
	if not toys.has("pelota"):
		toys.append("pelota")
	last_update_unix = now()
	SaveManager.save_game()


func _run_away() -> void:
	# Se pierde el capibara, la ropa y las monedas; se conservan los platinos.
	var lost_name: String = pet.name
	var keep_platinum := platinum_count
	var keep_color := next_color_index
	var keep_best := best_scores
	var keep_muted := muted
	reset_all()
	muted = keep_muted
	platinum_count = keep_platinum
	next_color_index = keep_color
	best_scores = keep_best
	ran_away_name = lost_name
	SaveManager.save_game()
	ran_away.emit()


func acknowledge_run_away() -> void:
	ran_away_name = ""
	SaveManager.save_game()


func room_mods() -> Dictionary:
	return Catalog.ROOMS.get(room, Catalog.ROOMS.cuarto).mods


func set_room(id: String) -> void:
	if not rooms.has(id) or room == id:
		return
	room = id
	room_changed.emit()
	SaveManager.save_game()


## Devuelve "ok", "sin_monedas" o "vacio".
func rename(new_name: String) -> String:
	new_name = new_name.strip_edges()
	if new_name.is_empty() or new_name == pet.name:
		return "vacio"
	if coins < Catalog.RENAME_PRICE:
		return "sin_monedas"
	add_coins(-Catalog.RENAME_PRICE)
	pet.name = new_name
	pet_renamed.emit()
	SaveManager.save_game()
	return "ok"


## Caricias: suben la felicidad poco a poco (con tope por sesion en home.gd).
func caress(amount: float) -> void:
	if not has_pet or pet.sleeping:
		return
	apply_stats({"felicidad": amount})


func can_platinum() -> bool:
	return has_pet and pet.level >= PetSim.MAX_LEVEL


## Completa el capibara actual: suma un platino y prepara uno nuevo de otro color.
func do_platinum() -> void:
	if not can_platinum():
		return
	platinum_count += 1
	next_color_index = pet.color_index + 1
	has_pet = false
	pet = {}
	coins += 100
	SaveManager.save_game()
	coins_changed.emit()


# ------------------------------------------------------------------ acciones

## Aplica cambios a las barras. Las ganancias se reducen con el nivel.
func apply_stats(fx: Dictionary) -> void:
	var mult := PetSim.gain_mult(pet.level)
	for s in fx:
		var v: float = fx[s]
		if v > 0.0:
			v *= mult
		pet.stats[s] = clampf(pet.stats[s] + v, 0.0, 100.0)
	stats_changed.emit()


func add_xp(amount: float) -> void:
	var before: int = pet.level
	var gained := PetSim.add_xp(pet, amount)
	if gained > 0:
		_on_levels_gained(before)
	xp_changed.emit()


func _on_levels_gained(level_before: int) -> void:
	var bonus := 0
	for l in range(level_before + 1, pet.level + 1):
		bonus += PetSim.level_up_coins(l)
	add_coins(bonus)
	level_up.emit(pet.level, bonus)


func add_coins(amount: int) -> void:
	coins = maxi(coins + amount, 0)
	coins_changed.emit()


## Devuelve "ok", "lleno", "sin_comida" o "durmiendo".
func feed(food_id: String) -> String:
	if pet.sleeping:
		return "durmiendo"
	var data: Dictionary = Catalog.FOODS[food_id]
	if not data.get("free", false) and food.get(food_id, 0) <= 0:
		return "sin_comida"
	if pet.stats.hambre >= 95.0:
		return "lleno"
	var fx: Dictionary = data.fx.duplicate()
	if food_id == "hierba":
		# Mientras mas hierba seguida, menos llena.
		var k := PetSim.hierba_mult(pet)
		for s in fx:
			if fx[s] > 0.0:
				fx[s] *= k
		pet.hierba = pet.get("hierba", 0.0) + 1.0
	else:
		pet.hierba = maxf(pet.get("hierba", 0.0) - 2.0, 0.0)
	if not data.get("free", false):
		food[food_id] -= 1
		if food[food_id] <= 0:
			food.erase(food_id)
		inventory_changed.emit()
	apply_stats(fx)
	add_xp(3 if pet.stats.hambre < 90.0 else 1)
	return "ok"


## Devuelve "ok", "cansado" o "durmiendo".
func play_with(toy_id: String) -> String:
	if pet.sleeping:
		return "durmiendo"
	if pet.stats.energia < 10.0:
		return "cansado"
	var useful: bool = pet.stats.felicidad < 90.0
	apply_stats(Catalog.TOYS[toy_id].fx)
	add_xp(5 if useful else 1)
	return "ok"


func dance() -> String:
	if pet.sleeping:
		return "durmiendo"
	if pet.stats.energia < 10.0:
		return "cansado"
	var useful: bool = pet.stats.felicidad < 90.0
	apply_stats({"felicidad": 10.0, "energia": -8.0, "hambre": -3.0})
	add_xp(4 if useful else 1)
	return "ok"


func clean() -> String:
	if pet.sleeping:
		return "durmiendo"
	if pet.stats.higiene >= 95.0:
		return "limpio"
	apply_stats({"higiene": 45.0, "felicidad": 3.0})
	add_xp(3)
	return "ok"


func set_sleeping(value: bool) -> void:
	if pet.sleeping == value:
		return
	pet.sleeping = value
	sleep_changed.emit(value)
	SaveManager.save_game()


func can_play_minigame() -> bool:
	return not pet.sleeping and pet.stats.energia >= 15.0


func finish_minigame(game_id: String, score: int, earned: int) -> Dictionary:
	var best: int = best_scores.get(game_id, 0)
	var record := score > best
	if record:
		best_scores[game_id] = score
	add_coins(earned)
	# Salir sin jugar no da recompensas, pero si cansa.
	apply_stats({"felicidad": 10.0 if score > 0 else 0.0, "energia": -12.0, "hambre": -5.0})
	var xp := 5 + mini(score / 4, 20) if score > 0 else 0
	add_xp(xp)
	SaveManager.save_game()
	return {"record": record, "xp": xp}


# ------------------------------------------------------------------ tienda y ropa

func price_of(kind: String, id: String) -> int:
	var table: Dictionary = {"food": Catalog.FOODS, "toy": Catalog.TOYS, "clothes": Catalog.CLOTHES,
		"room": Catalog.ROOMS}[kind]
	var base: int = table[id].price
	if kind == "food" and has_pet:
		# La comida sube un poco de precio con el nivel.
		return base + int(base * (pet.level - 1) * 0.02)
	return base


func owns(kind: String, id: String) -> bool:
	match kind:
		"toy":
			return toys.has(id)
		"clothes":
			return clothes.has(id)
		"room":
			return rooms.has(id)
	return false


## Devuelve "ok", "sin_monedas" o "ya_tienes".
func buy(kind: String, id: String) -> String:
	if owns(kind, id):
		return "ya_tienes"
	var price := price_of(kind, id)
	if coins < price:
		return "sin_monedas"
	coins -= price
	match kind:
		"food":
			food[id] = food.get(id, 0) + 1
		"toy":
			toys.append(id)
		"clothes":
			clothes.append(id)
		"room":
			rooms.append(id)
	coins_changed.emit()
	inventory_changed.emit()
	SaveManager.save_game()
	return "ok"


func toggle_clothes(id: String) -> void:
	var slot: String = Catalog.CLOTHES[id].slot
	equipped[slot] = "" if equipped[slot] == id else id
	equipped_changed.emit()
	SaveManager.save_game()


func equipped_list() -> Array:
	var out := []
	for slot in Catalog.SLOTS:
		if equipped[slot] != "":
			out.append(equipped[slot])
	return out


# ------------------------------------------------------------------ consultas

func mood() -> int:
	return PetSim.mood(pet.stats)


func needs() -> Array[String]:
	return PetSim.needs(pet.stats, pet.level)


# ------------------------------------------------------------------ guardado

func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"has_pet": has_pet,
		"pet": pet,
		"coins": coins,
		"food": food,
		"toys": toys,
		"clothes": clothes,
		"equipped": equipped,
		"platinum_count": platinum_count,
		"next_color_index": next_color_index,
		"ran_away_name": ran_away_name,
		"best_scores": best_scores,
		"rooms": rooms,
		"room": room,
		"muted": muted,
		"last_update_unix": last_update_unix,
	}


func from_dict(d: Dictionary) -> void:
	reset_all()
	has_pet = d.get("has_pet", false)
	pet = d.get("pet", {})
	coins = int(d.get("coins", 0))
	food = {}
	for k in d.get("food", {}):
		food[k] = int(d.food[k])
	toys = d.get("toys", [])
	clothes = d.get("clothes", [])
	for slot in Catalog.SLOTS:
		equipped[slot] = d.get("equipped", {}).get(slot, "")
	platinum_count = int(d.get("platinum_count", 0))
	next_color_index = int(d.get("next_color_index", 0))
	ran_away_name = d.get("ran_away_name", "")
	best_scores = d.get("best_scores", {})
	rooms = d.get("rooms", ["cuarto"])
	room = d.get("room", "cuarto")
	if not Catalog.ROOMS.has(room) or not rooms.has(room):
		room = "cuarto"
	muted = bool(d.get("muted", false))
	last_update_unix = float(d.get("last_update_unix", now()))
	if has_pet:
		# JSON devuelve numeros como float: normalizar enteros.
		pet.level = int(pet.level)
		pet.color_index = int(pet.color_index)
		pet.xp = float(pet.xp)
		pet.neglect = float(pet.get("neglect", 0.0))
		pet.hierba = float(pet.get("hierba", 0.0))
		pet.sleeping = bool(pet.get("sleeping", false))
		for s in PetSim.STATS:
			pet.stats[s] = float(pet.stats.get(s, 50.0))
