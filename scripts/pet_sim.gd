class_name PetSim
extends RefCounted
## Reglas puras de la simulacion del capibara (sin nodos, testeable).

const STATS: Array[String] = ["hambre", "felicidad", "energia", "higiene"]
const MAX_LEVEL := 30
const MAX_OFFLINE_SECONDS := 7.0 * 24.0 * 3600.0
const STEP_SECONDS := 60.0

## Puntos que pierde cada barra por hora en nivel 1 (antes de DECAY_SCALE).
const BASE_DECAY := {"hambre": 8.0, "felicidad": 6.0, "energia": 5.0, "higiene": 4.0}
## Multiplicador global de lo rapido que bajan las barras (3 = el triple).
const DECAY_SCALE := 3.0
## Energia que recupera por hora durmiendo: 300 = de 0 a 100 en 20 minutos.
const SLEEP_ENERGY_PER_HOUR := 300.0
## La hierba llena menos cada vez que se come seguida (x0.7 por bocado, minimo 15 %);
## el cansancio de hierba se recupera 2 bocados por hora o comiendo otra cosa.
const HIERBA_FALLOFF := 0.7
const HIERBA_MIN := 0.15
const HIERBA_RECOVER_PER_HOUR := 2.0
const PASSIVE_XP_PER_HOUR := 6.0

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
		"color_index": color_index,
	}


## Multiplicador de exigencia: a mayor nivel, las barras bajan mas rapido.
static func difficulty(level: int) -> float:
	return (1.0 + (level - 1) * 0.06) * DECAY_SCALE


## Cuanto llena la hierba segun cuantas veces se comio seguida.
static func hierba_mult(pet: Dictionary) -> float:
	return maxf(HIERBA_MIN, pow(HIERBA_FALLOFF, pet.get("hierba", 0.0)))


## Las acciones rinden un poco menos a mayor nivel.
static func gain_mult(level: int) -> float:
	return 1.0 - (level - 1) * 0.01


## Por debajo de este valor el capibara se queja (sube con el nivel).
static func need_threshold(level: int) -> float:
	return 25.0 + (level - 1) * 0.5


## Segundos de descuido (2+ barras en 0) antes de escaparse: 24 h en nivel 1, 12 h en nivel 30.
static func neglect_limit(level: int) -> float:
	var t := clampf((level - 1) / float(MAX_LEVEL - 1), 0.0, 1.0)
	return lerpf(24.0, 12.0, t) * 3600.0


static func xp_needed(level: int) -> int:
	return 15 + level * 5


static func level_up_coins(level: int) -> int:
	return 10 + level * 2


## Avanza la simulacion `seconds` segundos. Modifica `pet` y devuelve eventos.
## `mods`: multiplicador de decaimiento por barra (bonus del cuarto).
static func simulate(pet: Dictionary, seconds: float, mods := {}) -> Dictionary:
	var events := {"ran_away": false, "woke": false, "levels": 0}
	var remaining := minf(seconds, MAX_OFFLINE_SECONDS)
	while remaining > 0.0:
		var dt := minf(STEP_SECONDS, remaining)
		remaining -= dt
		_step(pet, dt, events, mods)
		if events.ran_away:
			break
	return events


static func _step(pet: Dictionary, dt: float, events: Dictionary, mods: Dictionary) -> void:
	var hours := dt / 3600.0
	var level: int = pet.level
	var mult := difficulty(level)
	var stats: Dictionary = pet.stats
	var sleeping: bool = pet.sleeping
	for s in STATS:
		var rate: float = BASE_DECAY[s] * mult * mods.get(s, 1.0)
		if sleeping:
			rate *= 0.5
		stats[s] = clampf(stats[s] - rate * hours, 0.0, 100.0)
	pet.hierba = maxf(pet.get("hierba", 0.0) - HIERBA_RECOVER_PER_HOUR * hours, 0.0)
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
