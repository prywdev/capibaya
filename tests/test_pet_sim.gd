extends SceneTree
## Pruebas de la simulacion. Ejecutar:
##   godot --headless --path . -s res://tests/test_pet_sim.gd

var failures := 0


func _init() -> void:
	test_decay_scales_with_level()
	test_sleep_restores_energy_and_wakes()
	test_neglect_runs_away()
	test_cared_pet_does_not_run_away()
	test_xp_and_level_cap()
	test_mood_and_needs()
	test_offline_cap()
	test_hierba_falloff()
	test_twice_a_day()
	test_missed_day_does_not_run_away()
	test_auto_nap_only_offline()
	test_special_falloff_and_daily_cap()
	print("pet_sim: %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	quit(1 if failures > 0 else 0)


func check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		printerr("FALLO: ", msg)


func test_decay_scales_with_level() -> void:
	var a := PetSim.new_pet("A", 0)
	var b := PetSim.new_pet("B", 0)
	b.level = 30
	PetSim.simulate(a, 3600.0)
	PetSim.simulate(b, 3600.0)
	var expected := 80.0 - PetSim.BASE_DECAY.hambre * PetSim.DECAY_SCALE
	check(is_equal_approx(a.stats.hambre, expected), "nivel 1 pierde %s de hambre por hora (%s)" % [80.0 - expected, a.stats.hambre])
	check(b.stats.hambre < a.stats.hambre, "nivel 30 baja mas rapido")


func test_sleep_restores_energy_and_wakes() -> void:
	var p := PetSim.new_pet("S", 0)
	p.stats.energia = 20.0
	p.sleeping = true
	var ev := PetSim.simulate(p, 20 * 60.0)
	check(p.stats.energia > 95.0, "dormir llena la energia (%s)" % p.stats.energia)
	check(not p.sleeping and ev.woke, "se despierta solo al llenar energia")


func test_neglect_runs_away() -> void:
	var p := PetSim.new_pet("N", 0)
	var ev := PetSim.simulate(p, 4 * 24 * 3600.0)
	check(ev.ran_away, "abandonado 4 dias se escapa")


func test_cared_pet_does_not_run_away() -> void:
	var p := PetSim.new_pet("C", 0)
	for i in 48:
		var ev := PetSim.simulate(p, 3600.0)
		check(not ev.ran_away, "cuidado cada hora no se escapa")
		for s in PetSim.STATS:
			p.stats[s] = 90.0


func test_xp_and_level_cap() -> void:
	var p := PetSim.new_pet("X", 0)
	var gained := PetSim.add_xp(p, PetSim.xp_needed(1))
	check(gained == 1 and p.level == 2, "sube a nivel 2")
	PetSim.add_xp(p, 100000.0)
	check(p.level == PetSim.MAX_LEVEL, "tope en nivel 30")
	check(PetSim.add_xp(p, 50.0) == 0, "no pasa de 30")


func test_mood_and_needs() -> void:
	var stats := {"hambre": 90.0, "felicidad": 90.0, "energia": 90.0, "higiene": 90.0}
	check(PetSim.mood(stats) == PetSim.Mood.MUY_FELIZ, "todo alto = muy feliz")
	stats.hambre = 5.0
	check(PetSim.mood(stats) <= PetSim.Mood.INCOMODO, "una barra critica = incomodo")
	var needs := PetSim.needs(stats, 1)
	check(needs.size() == 1 and needs[0] == "hambre", "pide comida")
	stats.energia = 20.0
	needs = PetSim.needs(stats, 1)
	check(needs[0] == "hambre" and needs[1] == "energia", "ordena por urgencia")


func test_hierba_falloff() -> void:
	var p := PetSim.new_pet("H", 0)
	var first := PetSim.hierba_mult(p)
	p.hierba = 3.0
	check(PetSim.hierba_mult(p) < first, "la hierba seguida llena menos")
	PetSim.simulate(p, 2 * 3600.0)
	check(p.hierba < 3.0, "el cansancio de hierba se recupera con el tiempo")


func test_offline_cap() -> void:
	var p := PetSim.new_pet("O", 0)
	p.stats = {"hambre": 100.0, "felicidad": 100.0, "energia": 100.0, "higiene": 100.0}
	var t0 := Time.get_ticks_msec()
	PetSim.simulate(p, 365 * 24 * 3600.0)
	check(Time.get_ticks_msec() - t0 < 2000, "simular un ano offline es rapido (tope 7 dias)")


## Dos visitas al dia (cada 12 h) bastan: llega "normal" o mejor y sin barras criticas.
func test_twice_a_day() -> void:
	for level in [1, 30]:
		var p := PetSim.new_pet("D", 0)
		p.level = level
		p.stats = {"hambre": 100.0, "felicidad": 100.0, "energia": 100.0, "higiene": 100.0}
		PetSim.simulate(p, 12 * 3600.0)
		check(PetSim.mood(p.stats) >= PetSim.Mood.NORMAL, "nivel %d: tras 12 h sigue normal (%s)" % [level, p.stats])
		for s in PetSim.STATS:
			check(p.stats[s] >= 25.0, "nivel %d: %s no baja de 25 en 12 h (%s)" % [level, s, p.stats[s]])


func test_missed_day_does_not_run_away() -> void:
	var p := PetSim.new_pet("M", 0)
	p.level = 30
	var ev := PetSim.simulate(p, 48 * 3600.0)
	check(not ev.ran_away, "olvidarlo 2 dias no lo hace escapar")


func test_auto_nap_only_offline() -> void:
	var p := PetSim.new_pet("Z", 0)
	p.stats.energia = 10.0
	PetSim.simulate(p, 1.0)
	check(not p.sleeping, "en vivo no se duerme solo")
	var ev := PetSim.simulate(p, 3600.0)
	check(ev.napped and p.stats.energia > 50.0, "con el juego cerrado se echa una siesta (%s)" % p.stats.energia)


func test_special_falloff_and_daily_cap() -> void:
	var p := PetSim.new_pet("E", 0)
	var now := 1_800_000_000.0
	check(PetSim.specials_left(p, now) == PetSim.SPECIAL_PER_DAY, "dia nuevo: tope completo")
	var first := PetSim.special_mult(p, "v220")
	p.special_fatigue = {"v220": 2.0}
	check(PetSim.special_mult(p, "v220") < first, "seguidas rinden menos")
	check(is_equal_approx(PetSim.special_mult(p, "chocolates"), 1.0), "el cansancio es por tipo")
	p.special_day = PetSim.day_number(now)
	p.special_count = PetSim.SPECIAL_PER_DAY
	check(PetSim.specials_left(p, now) == 0, "tope diario alcanzado")
	check(PetSim.specials_left(p, now + 86400.0) == PetSim.SPECIAL_PER_DAY, "al dia siguiente se reinicia")
	PetSim.simulate(p, 7 * 3600.0)
	check(not p.special_fatigue.has("v220"), "el cansancio de especiales se recupera")
