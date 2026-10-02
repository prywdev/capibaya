class_name Catalog
extends RefCounted
## Datos de comida, juguetes, ropa y minijuegos.
## `icon`: "item:<tag>" (capibara_items.png) o "ui:<nombre>" (assets/ui/icons).

const FOODS := {
	"hierba": {"name": "Hierba", "price": 0, "icon": "item:hierba", "free": true,
		"fx": {"hambre": 8.0}},
	"manzana": {"name": "Manzana", "price": 5, "icon": "item:manzana",
		"fx": {"hambre": 20.0, "felicidad": 3.0}},
	"zanahoria": {"name": "Zanahoria", "price": 6, "icon": "item:zanahoria",
		"fx": {"hambre": 25.0, "felicidad": 2.0}},
	"sandia": {"name": "Sandía", "price": 10, "icon": "item:sandia",
		"fx": {"hambre": 30.0, "felicidad": 6.0, "higiene": -5.0}},
	"yuzu": {"name": "Yuzu", "price": 12, "icon": "item:yuzu",
		"fx": {"hambre": 15.0, "felicidad": 12.0}},
	"pastel": {"name": "Pastel", "price": 20, "icon": "item:pastel",
		"fx": {"hambre": 15.0, "felicidad": 22.0, "energia": 5.0, "higiene": -8.0}},
}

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

const CLOTHES := {
	"gafas": {"name": "Gafas", "price": 80, "slot": "cara", "icon": "ropa:gafas"},
	"bufanda": {"name": "Bufanda", "price": 100, "slot": "cuello", "icon": "ropa:bufanda"},
	"mono": {"name": "Moño", "price": 120, "slot": "cabeza", "icon": "ropa:mono"},
	"sombrero": {"name": "Sombrero", "price": 150, "slot": "cabeza", "icon": "ropa:sombrero"},
	"corona": {"name": "Corona", "price": 300, "slot": "cabeza", "icon": "ropa:corona"},
}

const GAMES := {
	"catch_fruit": {"name": "Frutas", "icon": "item:sandia",
		"scene": "res://scenes/minigames/catch_fruit.tscn"},
	"dance_rhythm": {"name": "Baile", "icon": "ui:note",
		"scene": "res://scenes/minigames/dance_rhythm.tscn"},
	"ball_bounce": {"name": "Pelota", "icon": "item:pelota",
		"scene": "res://scenes/minigames/ball_bounce.tscn"},
	"memory": {"name": "Memoria", "icon": "ui:star",
		"scene": "res://scenes/minigames/memory.tscn"},
}

## Lo que el capibara pide en su globo de dialogo para cada barra baja.
const NEEDS := {
	"hambre": {"icon": "item:manzana", "text": "¡Tengo hambre!"},
	"felicidad": {"icon": "item:pelota", "text": "¡Juega conmigo!"},
	"energia": {"icon": "ui:moon", "text": "Tengo sueño..."},
	"higiene": {"icon": "ui:bubbles", "text": "¡Quiero un baño!"},
}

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
