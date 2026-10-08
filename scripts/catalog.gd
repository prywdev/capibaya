class_name Catalog
extends RefCounted
## Datos de comida, juguetes, ropa y minijuegos.
## `icon`: "item:<tag>" (capibara_items.png) o "ui:<nombre>" (assets/ui/icons).

const FOODS := {
	"hierba": {"name": "Hierba", "price": 0, "icon": "item:hierba", "free": true,
		"fx": {"hambre": 14.0}},
	"manzana": {"name": "Manzana", "price": 5, "icon": "item:manzana",
		"fx": {"hambre": 25.0, "felicidad": 3.0}},
	"zanahoria": {"name": "Zanahoria", "price": 6, "icon": "item:zanahoria",
		"fx": {"hambre": 32.0, "felicidad": 2.0}},
	"sandia": {"name": "Sandía", "price": 10, "icon": "item:sandia",
		"fx": {"hambre": 38.0, "felicidad": 6.0, "higiene": -5.0}},
	"yuzu": {"name": "Yuzu", "price": 12, "icon": "item:yuzu",
		"fx": {"hambre": 20.0, "felicidad": 12.0}},
	"pastel": {"name": "Pastel", "price": 20, "icon": "item:pastel",
		"fx": {"hambre": 20.0, "felicidad": 22.0, "energia": 5.0, "higiene": -8.0}},
	# Especiales: suben mucho una barra, pero rinden menos si se toman seguidas
	# y hay un tope diario (PetSim.SPECIAL_PER_DAY). Se pueden tomar con la panza llena.
	"v220": {"name": "Lata V220", "price": 40, "icon": "ui:v220", "special": true,
		"fx": {"energia": 45.0, "felicidad": 3.0, "hambre": -2.0}},
	"chocolates": {"name": "Chocolates", "price": 35, "icon": "ui:chocolate", "special": true,
		"fx": {"felicidad": 35.0, "hambre": 5.0, "higiene": -4.0}},
	"jabon": {"name": "Jabón", "price": 35, "icon": "ui:jabon", "special": true,
		"fx": {"higiene": 50.0, "felicidad": 4.0}},
	"batido": {"name": "Batido", "price": 45, "icon": "ui:batido", "special": true,
		"fx": {"hambre": 45.0, "energia": 10.0}},
}
## Maximo de cada comida especial que se puede tener guardada.
const SPECIAL_MAX_STOCK := 5

const TOYS := {
	"pelota": {"name": "Pelota", "price": 30, "icon": "item:pelota",
		"fx": {"felicidad": 12.0, "energia": -6.0, "hambre": -3.0}},
	"globo": {"name": "Globo", "price": 45, "icon": "ui:globo",
		"fx": {"felicidad": 14.0, "energia": -5.0, "hambre": -3.0}},
	"patito": {"name": "Patito", "price": 60, "icon": "ui:patito",
		"fx": {"felicidad": 16.0, "energia": -4.0, "higiene": 6.0}},
	"estambre": {"name": "Estambre", "price": 80, "icon": "ui:estambre",
		"fx": {"felicidad": 20.0, "energia": -8.0, "hambre": -4.0}},
}

const SLOTS := ["cabeza", "cara", "cuello"]

const SLOT_NAMES := {"cabeza": "Cabeza", "cara": "Cara", "cuello": "Cuello"}

## Las 5 primeras vienen de references/ (icono "ropa:<id>"); el resto las genera
## tools/gen_clothes.py (icono "ui:ropa_<id>"). Las nuevas son caras a proposito:
## se consiguen jugando minijuegos.
const CLOTHES := {
	"gafas": {"name": "Gafas", "price": 80, "slot": "cara", "icon": "ropa:gafas"},
	"bufanda": {"name": "Bufanda", "price": 100, "slot": "cuello", "icon": "ropa:bufanda"},
	"mono": {"name": "Moño", "price": 120, "slot": "cabeza", "icon": "ropa:mono"},
	"sombrero": {"name": "Sombrero", "price": 150, "slot": "cabeza", "icon": "ropa:sombrero"},
	"corona": {"name": "Corona", "price": 300, "slot": "cabeza", "icon": "ropa:corona"},
	"gorra": {"name": "Gorra", "price": 400, "slot": "cabeza", "icon": "ui:ropa_gorra"},
	"gorro_lana": {"name": "Gorro de lana", "price": 450, "slot": "cabeza", "icon": "ui:ropa_gorro_lana"},
	"boina": {"name": "Boina", "price": 450, "slot": "cabeza", "icon": "ui:ropa_boina"},
	"flor": {"name": "Flor", "price": 400, "slot": "cabeza", "icon": "ui:ropa_flor"},
	"hoja": {"name": "Hoja", "price": 400, "slot": "cabeza", "icon": "ui:ropa_hoja"},
	"fiesta": {"name": "Gorro de fiesta", "price": 550, "slot": "cabeza", "icon": "ui:ropa_fiesta"},
	"orejas_gato": {"name": "Orejas de gato", "price": 650, "slot": "cabeza", "icon": "ui:ropa_orejas_gato"},
	"vaquero": {"name": "Sombrero vaquero", "price": 800, "slot": "cabeza", "icon": "ui:ropa_vaquero"},
	"chef": {"name": "Gorro de chef", "price": 800, "slot": "cabeza", "icon": "ui:ropa_chef"},
	"copa": {"name": "Sombrero de copa", "price": 1100, "slot": "cabeza", "icon": "ui:ropa_copa"},
	"tiara": {"name": "Tiara", "price": 1300, "slot": "cabeza", "icon": "ui:ropa_tiara"},
	"vikingo": {"name": "Casco vikingo", "price": 1500, "slot": "cabeza", "icon": "ui:ropa_vikingo"},
	"bigote": {"name": "Bigote", "price": 400, "slot": "cara", "icon": "ui:ropa_bigote"},
	"nariz_payaso": {"name": "Nariz de payaso", "price": 450, "slot": "cara", "icon": "ui:ropa_nariz_payaso"},
	"gafas_sol": {"name": "Gafas de sol", "price": 600, "slot": "cara", "icon": "ui:ropa_gafas_sol"},
	"gafas_corazon": {"name": "Gafas corazón", "price": 750, "slot": "cara", "icon": "ui:ropa_gafas_corazon"},
	"antifaz": {"name": "Antifaz", "price": 900, "slot": "cara", "icon": "ui:ropa_antifaz"},
	"monoculo": {"name": "Monóculo", "price": 1200, "slot": "cara", "icon": "ui:ropa_monoculo"},
	"pajarita": {"name": "Pajarita", "price": 450, "slot": "cuello", "icon": "ui:ropa_pajarita"},
	"cascabel": {"name": "Cascabel", "price": 500, "slot": "cuello", "icon": "ui:ropa_cascabel"},
	"corbata": {"name": "Corbata", "price": 600, "slot": "cuello", "icon": "ui:ropa_corbata"},
	"hawaiano": {"name": "Collar hawaiano", "price": 750, "slot": "cuello", "icon": "ui:ropa_hawaiano"},
	"collar_perlas": {"name": "Collar de perlas", "price": 1200, "slot": "cuello", "icon": "ui:ropa_collar_perlas"},
	"medalla": {"name": "Medalla", "price": 1500, "slot": "cuello", "icon": "ui:ropa_medalla"},
}

const GAMES := {
	"catch_fruit": {"name": "Frutas", "icon": "item:sandia",
		"scene": "res://scenes/minigames/catch_fruit.tscn"},
	"dance_rhythm": {"name": "Baile", "icon": "ui:note",
		"scene": "res://scenes/minigames/dance_rhythm.tscn"},
	"ball_bounce": {"name": "Ping-pong", "icon": "item:pelota",
		"scene": "res://scenes/minigames/ball_bounce.tscn"},
	"memory": {"name": "Memoria", "icon": "ui:star",
		"scene": "res://scenes/minigames/memory.tscn"},
	"merge_2048": {"name": "2048", "icon": "ui:trophy",
		"scene": "res://scenes/minigames/merge_2048.tscn"},
	"simon": {"name": "Luces", "icon": "ui:sun",
		"scene": "res://scenes/minigames/simon.tscn"},
}

## Lo que el capibara pide en su globo de dialogo (solo iconos/emojis).
const NEEDS := {
	"hambre": ["ui:emo_hungry", "item:manzana"],
	"felicidad": ["ui:emo_sad", "item:pelota"],
	"energia": ["ui:emo_tired", "ui:moon"],
	"higiene": ["ui:emo_dirty", "ui:bubbles"],
}

## Respuestas del capibara a una accion (solo iconos/emojis).
const REACTIONS := {
	"lleno": ["ui:emo_full", "ui:check"],
	"cansado": ["ui:emo_tired", "ui:zzz"],
	"durmiendo": ["ui:emo_sleepy", "ui:zzz"],
	"limpio": ["ui:emo_cool", "ui:drop"],
	"sin_comida": ["ui:emo_sad", "ui:bag"],
	"caricia": ["ui:emo_love", "ui:heart"],
	"feliz": ["ui:emo_happy"],
	"platinar": ["ui:emo_star", "ui:trophy"],
	"despierto": ["ui:emo_angry", "ui:zzz"],
	"nuevo_nombre": ["ui:emo_star", "ui:pencil"],
	"cuarto": ["ui:emo_happy", "ui:house"],
	"tope_especial": ["ui:emo_full", "ui:cross"],
	"decor": ["ui:emo_love", "ui:paint"],
}

const RENAME_PRICE := 50
const CREDIT := "Capibaya · un juego de PRYW"

## Cuartos: fondo, precio, comportamiento del capibara y bonus a las barras
## (multiplicador del decaimiento: < 1 baja mas lento).
const ROOMS := {
	"cuarto": {"name": "Cuarto", "price": 0, "bg": "res://assets/ui/bg/room.png",
		"behavior": "normal", "mods": {}},
	"jardin": {"name": "Jardín", "price": 250, "bg": "res://assets/ui/bg/garden.png",
		"behavior": "pastar", "mods": {"hambre": 0.8}},
	"playa": {"name": "Playa", "price": 350, "bg": "res://assets/ui/bg/beach.png",
		"behavior": "jugar", "mods": {"felicidad": 0.8}},
	"onsen": {"name": "Termas", "price": 450, "bg": "res://assets/ui/bg/onsen.png",
		"behavior": "banarse", "mods": {"higiene": 0.6, "energia": 0.9}},
	"disco": {"name": "Disco", "price": 600, "bg": "res://assets/ui/bg/disco.png",
		"behavior": "bailar", "mods": {"felicidad": 0.7}},
}

## Huecos para decoracion en cada cuarto. `pos` en pixeles del fondo 640x640:
## en "fondo" es el centro del adorno; en "piso_*" y "suelo" es el punto de apoyo (abajo al centro).
const DECOR_SLOTS := {
	"cuarto": {"fondo": Vector2(302, 452), "piso_izq": Vector2(212, 584), "piso_der": Vector2(440, 584),
		"suelo": Vector2(320, 612)},
	"jardin": {"fondo": Vector2(320, 470), "piso_izq": Vector2(212, 584), "piso_der": Vector2(432, 584),
		"suelo": Vector2(320, 612)},
	"playa": {"fondo": Vector2(290, 455), "piso_izq": Vector2(210, 586), "piso_der": Vector2(412, 586),
		"suelo": Vector2(320, 612)},
	"onsen": {"fondo": Vector2(320, 440), "piso_izq": Vector2(196, 532), "piso_der": Vector2(446, 532),
		"suelo": Vector2(414, 560)},
	"disco": {"fondo": Vector2(244, 452), "piso_izq": Vector2(200, 584), "piso_der": Vector2(440, 584),
		"suelo": Vector2(320, 612)},
}
const DECOR_SLOT_NAMES := {"fondo": "Pared / cielo", "piso_izq": "Piso izquierda",
	"piso_der": "Piso derecha", "suelo": "Al centro"}

## Decoracion: lo mas caro del juego. `slots`: tipo de hueco ("fondo", "piso" = piso_izq/piso_der,
## "suelo"); `frames`: cuadros de la tira assets/ui/decor/<id>.png; `fps`; `anim`: animacion extra
## por codigo ("sway" se mece, "bob" flota, "blink" brilla, "pulse" late, "" ninguna).
const DECOR := {
	"cuadro": {"name": "Cuadro capibara", "price": 800, "rooms": ["cuarto"], "slots": "fondo",
		"frames": 2, "fps": 1.5, "anim": ""},
	"lampara": {"name": "Lámpara", "price": 900, "rooms": ["cuarto"], "slots": "piso",
		"frames": 2, "fps": 1.0, "anim": "blink"},
	"florero": {"name": "Florero", "price": 700, "rooms": ["cuarto", "onsen"], "slots": "piso",
		"frames": 1, "fps": 1.0, "anim": "sway"},
	"reloj": {"name": "Reloj de péndulo", "price": 1200, "rooms": ["cuarto"], "slots": "piso",
		"frames": 4, "fps": 3.0, "anim": ""},
	"alfombra": {"name": "Alfombra", "price": 600, "rooms": ["cuarto", "onsen"], "slots": "suelo",
		"frames": 2, "fps": 1.0, "anim": ""},
	"girasol": {"name": "Girasol", "price": 700, "rooms": ["jardin", "playa"], "slots": "piso",
		"frames": 1, "fps": 1.0, "anim": "sway"},
	"fuente": {"name": "Fuente", "price": 2500, "rooms": ["jardin"], "slots": "piso",
		"frames": 3, "fps": 6.0, "anim": ""},
	"mariposas": {"name": "Mariposas", "price": 1000, "rooms": ["jardin", "playa"], "slots": "fondo",
		"frames": 2, "fps": 5.0, "anim": "bob"},
	"farol": {"name": "Farol", "price": 900, "rooms": ["jardin", "onsen"], "slots": "piso",
		"frames": 2, "fps": 2.0, "anim": "blink"},
	"mantel": {"name": "Mantel de picnic", "price": 600, "rooms": ["jardin", "playa"], "slots": "suelo",
		"frames": 1, "fps": 1.0, "anim": ""},
	"palmera": {"name": "Palmera", "price": 1100, "rooms": ["playa"], "slots": "piso",
		"frames": 1, "fps": 1.0, "anim": "sway"},
	"castillo": {"name": "Castillo de arena", "price": 800, "rooms": ["playa"], "slots": "piso",
		"frames": 2, "fps": 3.0, "anim": ""},
	"cometa": {"name": "Cometa", "price": 900, "rooms": ["playa", "jardin"], "slots": "fondo",
		"frames": 2, "fps": 4.0, "anim": "bob"},
	"toalla": {"name": "Toalla", "price": 600, "rooms": ["playa"], "slots": "suelo",
		"frames": 1, "fps": 1.0, "anim": ""},
	"linterna": {"name": "Linterna de papel", "price": 900, "rooms": ["onsen", "jardin"], "slots": "fondo",
		"frames": 2, "fps": 1.5, "anim": "bob"},
	"bambu": {"name": "Bambú", "price": 800, "rooms": ["onsen", "jardin"], "slots": "piso",
		"frames": 1, "fps": 1.0, "anim": "sway"},
	"bonsai": {"name": "Bonsái", "price": 1000, "rooms": ["onsen", "cuarto"], "slots": "piso",
		"frames": 1, "fps": 1.0, "anim": "sway"},
	"patito_agua": {"name": "Patito flotante", "price": 700, "rooms": ["onsen"], "slots": "suelo",
		"frames": 1, "fps": 1.0, "anim": "bob"},
	"bola_espejos": {"name": "Bola de espejos", "price": 2500, "rooms": ["disco"], "slots": "fondo",
		"frames": 4, "fps": 6.0, "anim": ""},
	"neon": {"name": "Letrero neón", "price": 1400, "rooms": ["disco"], "slots": "fondo",
		"frames": 2, "fps": 2.0, "anim": "blink"},
	"parlante": {"name": "Parlante", "price": 1200, "rooms": ["disco"], "slots": "piso",
		"frames": 1, "fps": 1.0, "anim": "pulse"},
	"luces": {"name": "Luces de fiesta", "price": 1000, "rooms": ["disco", "cuarto"], "slots": "piso",
		"frames": 3, "fps": 4.0, "anim": ""},
	"pista": {"name": "Pista de baile", "price": 1500, "rooms": ["disco"], "slots": "suelo",
		"frames": 2, "fps": 2.0, "anim": ""},
}


## True si el adorno `id` puede ir en el hueco `slot` del cuarto `room`.
static func decor_fits(id: String, room: String, slot: String) -> bool:
	if not DECOR.has(id) or not DECOR_SLOTS.get(room, {}).has(slot):
		return false
	var d: Dictionary = DECOR[id]
	var kind := "piso" if slot.begins_with("piso") else slot
	return d.rooms.has(room) and d.slots == kind


const STAT_ICONS := {
	"hambre": "item:manzana",
	"felicidad": "ui:heart",
	"energia": "ui:bolt",
	"higiene": "ui:drop",
}

const STAT_COLORS := {
	"hambre": Color("f2952e"),
	"felicidad": Color("ff7fa8"),
	"energia": Color("ffc93c"),
	"higiene": Color("6fb7ff"),
}

## Colores del capibara por cada platino (hue shift, saturacion, brillo).
const PET_COLORS := [
	{"name": "Café", "h": 0.0, "s": 1.0, "v": 1.0},
	{"name": "Dorado", "h": 0.045, "s": 1.25, "v": 1.3},
	{"name": "Plata", "h": 0.0, "s": 0.12, "v": 1.15},
	{"name": "Rosa", "h": 0.89, "s": 0.85, "v": 1.3},
	{"name": "Azul", "h": 0.5, "s": 0.8, "v": 1.1},
	{"name": "Blanco", "h": 0.0, "s": 0.1, "v": 1.55},
	{"name": "Verde", "h": 0.22, "s": 0.8, "v": 1.05},
	{"name": "Lila", "h": 0.7, "s": 0.6, "v": 1.25},
	{"name": "Negro", "h": 0.0, "s": 0.35, "v": 0.5},
]


static func pet_color(index: int) -> Dictionary:
	if index < PET_COLORS.size():
		return PET_COLORS[index]
	# Mas alla de la lista: tonos generados.
	return {"name": "Arcoíris %d" % (index - PET_COLORS.size() + 1),
		"h": fmod(index * 0.137, 1.0), "s": 1.1, "v": 1.15}
