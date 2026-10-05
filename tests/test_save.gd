extends SceneTree
## Pruebas de migracion del guardado (no toca el save.json real). Ejecutar:
##   godot --headless --path . -s res://tests/test_save.gd

var failures := 0

## Guardado tal como lo escribia la version 1 del juego (JSON -> numeros float).
const V1 := {
	"version": 1.0, "has_pet": true,
	"pet": {"name": "Capi", "level": 12.0, "xp": 7.0, "color_index": 1.0, "sleeping": false,
		"neglect": 0.0, "hierba": 1.0,
		"stats": {"hambre": 70.0, "felicidad": 60.0, "energia": 50.0, "higiene": 40.0}},
	"coins": 345.0, "food": {"manzana": 2.0, "fruta_vieja": 3.0},
	"toys": ["pelota", "juguete_borrado"], "clothes": ["gafas", "corona", "capa_borrada"],
	"equipped": {"cabeza": "corona", "cara": "gafas", "cuello": "capa_borrada"},
	"platinum_count": 2.0, "next_color_index": 2.0, "ran_away_name": "",
	"best_scores": {"memory": 40.0}, "rooms": ["cuarto", "playa"], "room": "playa",
	"muted": true, "last_update_unix": 1_800_000_000.0,
}


func _initialize() -> void:
	var gs = load("res://scripts/autoload/game_state.gd").new()
	gs.from_dict(JSON.parse_string(JSON.stringify(V1)))
	check(gs.has_pet and gs.pet.name == "Capi" and gs.pet.level == 12, "conserva el capibara y su nivel")
	check(gs.coins == 345 and gs.platinum_count == 2, "conserva monedas y platinos")
	check(gs.clothes == ["gafas", "corona"], "conserva la ropa y descarta ids que ya no existen")
	check(gs.equipped.cabeza == "corona" and gs.equipped.cuello == "", "equipado saneado")
	check(gs.toys == ["pelota"], "juguetes saneados")
	check(gs.rooms.has("playa") and gs.room == "playa", "conserva los cuartos")
	check(gs.food.get("manzana", 0) == 2 and not gs.food.has("fruta_vieja"), "comida saneada")
	check(gs.food.get("v220", 0) == 2 and gs.food.get("chocolates", 0) == 2, "regalo de bienvenida v2")
	check(gs.best_scores.get("memory", 0) == 40 and gs.muted, "conserva records y ajustes")
	check(gs.decor_owned == [] and gs.decor == {}, "decoracion vacia tras migrar")

	# Ida y vuelta con el formato actual: no se pierde nada ni se repite el regalo.
	gs.decor_owned = ["cuadro", "palmera"]
	gs.decor = {"cuarto": {"fondo": "cuadro"}, "playa": {"piso_izq": "palmera", "fondo": "cuadro"}}
	var again = load("res://scripts/autoload/game_state.gd").new()
	again.from_dict(JSON.parse_string(JSON.stringify(gs.to_dict())))
	check(again.food.get("v220", 0) == 2, "el regalo no se repite")
	check(again.decor.get("cuarto", {}).get("fondo") == "cuadro", "conserva la decoracion")
	check(not again.decor.get("playa", {}).has("fondo"), "descarta adornos en cuartos no permitidos")
	check(again.decor.get("playa", {}).get("piso_izq") == "palmera", "palmera en la playa")
	check(again.to_dict().version == again.SAVE_VERSION, "se guarda con la version actual")

	# Basura no rompe la carga.
	var junk = load("res://scripts/autoload/game_state.gd").new()
	junk.from_dict({"version": 1, "has_pet": true, "pet": "x", "food": [], "decor": 3})
	check(not junk.has_pet and junk.coins == 0, "datos invalidos no crashean")

	gs.free()
	again.free()
	junk.free()
	print("save: %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	quit(1 if failures > 0 else 0)


func check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		printerr("FALLO: ", msg)
