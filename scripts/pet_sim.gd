class_name PetSim
extends RefCounted
## Reglas puras de la simulacion del capibara (sin nodos, testeable).

const STATS: Array[String] = ["hambre", "felicidad", "energia", "higiene"]
const MAX_LEVEL := 30
const MAX_OFFLINE_SECONDS := 7.0 * 24.0 * 3600.0
const STEP_SECONDS := 60.0

## Puntos que pierde cada barra por hora en nivel 1 (antes de DECAY_SCALE).
const BASE_DECAY := {"hambre": 8.0, "felicidad": 6.0, "energia": 5.0, "higiene": 4.0}
## Multiplicador global de lo rapido que bajan las barras. Pensado para que con
## dos visitas al dia (unas 12 h de separacion) el capibara siga bien.
const DECAY_SCALE := 0.55
## Por debajo de este valor una barra baja cada vez mas lento (minimo SOFT_FLOOR_MIN).
const SOFT_FLOOR := 50.0
const SOFT_FLOOR_MIN := 0.35
## Energia que recupera por hora durmiendo: 900 = de 0 a 100 en ~7 minutos.
const SLEEP_ENERGY_PER_HOUR := 900.0
## Con la energia por debajo de esto se echa una siesta solo.
const AUTO_NAP_ENERGY := 15.0
const OFFLINE_NAP_SECONDS := 300.0
## La hierba llena menos cada vez que se come seguida (x0.7 por bocado, minimo 15 %);
## el cansancio de hierba se recupera 2 bocados por hora o comiendo otra cosa.
const HIERBA_FALLOFF := 0.7
const HIERBA_MIN := 0.15
const HIERBA_RECOVER_PER_HOUR := 2.0
const PASSIVE_XP_PER_HOUR := 6.0
## Comida especial (V220, chocolates...): rinde menos si se toma seguida y hay tope diario.
const SPECIAL_FALLOFF := 0.6
const SPECIAL_MIN := 0.2
const SPECIAL_RECOVER_PER_HOUR := 1.0 / 3.0
const SPECIAL_PER_DAY := 3

enum Mood { MUY_INCOMODO, INCOMODO, NORMAL, FELIZ, MUY_FELIZ }
const MOOD_KEYS := ["muy_incomodo", "incomodo", "normal", "feliz", "muy_feliz"]


static func new_pet(pet_name: String, color_index: int) -> Dictionary:
	return {
		"name": pet_name,
		"level": 1,
		"xp": 0.0,
		"stats": {"hambre": 80.0, "felicidad": 80.0, "energia": 80.0, "higiene": 80.0},
		"sleeping": false,
		"neglect": 0.0,
		"hierba": 0.0,
		"special_fatigue": {},
		"special_day": 0,
		"special_count": 0,
		"color_index": color_index,
	}


## Multiplicador de exigencia: a mayor nivel, las barras bajan mas rapido.
static func difficulty(level: int) -> float:
	return (1.0 + (level - 1) * 0.02) * DECAY_SCALE


## Cuanto llena la hierba segun cuantas veces se comio seguida.
static func hierba_mult(pet: Dictionary) -> float:
	return maxf(HIERBA_MIN, pow(HIERBA_FALLOFF, pet.get("hierba", 0.0)))


## Las acciones rinden un poco menos a mayor nivel.
static func gain_mult(level: int) -> float:
	return 1.0 - (level - 1) * 0.005


## Por debajo de este valor el capibara se queja (sube con el nivel).
static func need_threshold(level: int) -> float:
	return 25.0 + (level - 1) * 0.5


## Segundos de descuido (2+ barras en 0) antes de escaparse: 36 h en nivel 1, 24 h en nivel 30.
## Como las barras tardan ~1.5 dias en llegar a 0, el escape llega tras ~3 dias sin cuidarlo.
static func neglect_limit(level: int) -> float:
	var t := clampf((level - 1) / float(MAX_LEVEL - 1), 0.0, 1.0)
	return lerpf(36.0, 24.0, t) * 3600.0


## Cuanto rinde una comida especial segun cuantas veces se tomo seguida.
static func special_mult(pet: Dictionary, food_id: String) -> float:
	var n: float = pet.get("special_fatigue", {}).get(food_id, 0.0)
	return maxf(SPECIAL_MIN, pow(SPECIAL_FALLOFF, n))


## Numero de dia (local) para el tope diario de comida especial.
static func day_number(unix: float) -> int:
	var bias: int = Time.get_time_zone_from_system().get("bias", 0)
	return int(floor((unix + bias * 60.0) / 86400.0))


## Comidas especiales que quedan hoy.
static func specials_left(pet: Dictionary, unix: float) -> int:
	if int(pet.get("special_day", 0)) != day_number(unix):
		return SPECIAL_PER_DAY
	return maxi(SPECIAL_PER_DAY - int(pet.get("special_count", 0)), 0)


static func xp_needed(level: int) -> int:
	return 15 + level * 5


static func level_up_coins(level: int) -> int:
	return 10 + level * 2


## Avanza la simulacion `seconds` segundos. Modifica `pet` y devuelve eventos.
## `mods`: multiplicador de decaimiento por barra (bonus del cuarto).
static func simulate(pet: Dictionary, seconds: float, mods := {}) -> Dictionary:
	var events := {"ran_away": false, "woke": false, "napped": false, "levels": 0}
	var remaining := minf(seconds, MAX_OFFLINE_SECONDS)
	# La siesta automatica solo pasa con el juego cerrado (no le gana al jugador
	# que lo acaba de despertar para darle de comer).
	var allow_nap := seconds >= OFFLINE_NAP_SECONDS
	while remaining > 0.0:
		var dt := minf(STEP_SECONDS, remaining)
		remaining -= dt
		_step(pet, dt, events, mods, allow_nap)
		if events.ran_away:
			break
	return events


static func _step(pet: Dictionary, dt: float, events: Dictionary, mods: Dictionary, allow_nap: bool) -> void:
	var hours := dt / 3600.0
	var level: int = pet.level
	var mult := difficulty(level)
	var stats: Dictionary = pet.stats
	var sleeping: bool = pet.sleeping
	for s in STATS:
		var rate: float = BASE_DECAY[s] * mult * mods.get(s, 1.0)
		if sleeping:
			rate *= 0.5
		rate *= clampf(stats[s] / SOFT_FLOOR, SOFT_FLOOR_MIN, 1.0)
		stats[s] = clampf(stats[s] - rate * hours, 0.0, 100.0)
	pet.hierba = maxf(pet.get("hierba", 0.0) - HIERBA_RECOVER_PER_HOUR * hours, 0.0)
	var fatigue: Dictionary = pet.get("special_fatigue", {})
	for id in fatigue.keys():
		fatigue[id] = fatigue[id] - SPECIAL_RECOVER_PER_HOUR * hours
		if fatigue[id] <= 0.0:
			fatigue.erase(id)
	if allow_nap and not sleeping and stats.energia < AUTO_NAP_ENERGY:
		# Siesta automatica: no se queda sin energia aunque nadie lo acueste.
		pet.sleeping = true
		sleeping = true
		events.napped = true
	if sleeping:
		stats.energia = minf(stats.energia + (SLEEP_ENERGY_PER_HOUR + BASE_DECAY.energia * mult * 0.5) * hours, 100.0)
		if stats.energia >= 100.0:
			pet.sleeping = false
			events.woke = true

	var zeros := 0
	for s in STATS:
		if stats[s] <= 0.0:
			zeros += 1
	if zeros >= 2:
		pet.neglect += dt
	else:
		pet.neglect = maxf(pet.neglect - dt * 2.0, 0.0)
	if pet.neglect >= neglect_limit(level):
		events.ran_away = true
		return

	if mood(stats) >= Mood.NORMAL:
		events.levels += add_xp(pet, PASSIVE_XP_PER_HOUR * hours)


## Suma XP y sube de nivel las veces necesarias. Devuelve niveles ganados.
static func add_xp(pet: Dictionary, amount: float) -> int:
	if pet.level >= MAX_LEVEL:
		pet.xp = float(xp_needed(MAX_LEVEL))
		return 0
	pet.xp += amount
	var gained := 0
	while pet.level < MAX_LEVEL and pet.xp >= xp_needed(pet.level):
		pet.xp -= xp_needed(pet.level)
		pet.level += 1
		gained += 1
	if pet.level >= MAX_LEVEL:
		pet.xp = float(xp_needed(MAX_LEVEL))
	return gained


static func average(stats: Dictionary) -> float:
	var total := 0.0
	for s in STATS:
		total += stats[s]
	return total / STATS.size()


static func mood(stats: Dictionary) -> int:
	var avg := average(stats)
	var lowest := 100.0
	for s in STATS:
		lowest = minf(lowest, stats[s])
	var m: int
	if avg >= 80.0 and lowest >= 50.0:
		m = Mood.MUY_FELIZ
	elif avg >= 60.0:
		m = Mood.FELIZ
	elif avg >= 40.0:
		m = Mood.NORMAL
	elif avg >= 20.0:
		m = Mood.INCOMODO
	else:
		m = Mood.MUY_INCOMODO
	if lowest < 10.0:
		m = mini(m, Mood.INCOMODO)
	return m


## Barras por debajo del umbral, de la mas urgente a la menos.
static func needs(stats: Dictionary, level: int) -> Array[String]:
	var out: Array[String] = []
	var limit := need_threshold(level)
	for s in STATS:
		if stats[s] < limit:
			out.append(s)
	out.sort_custom(func(a, b): return stats[a] < stats[b])
	return out
