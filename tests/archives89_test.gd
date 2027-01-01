extends Node
var failures := 0


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	var team := ArchiveRoster.new()
	var book := ArchiveRoster.BOOK
	check(book.mecas.size() == 24 and book.jefes.size() == 9 and book.tropas.size() == 38, "catálogo")
	check(book.subjefes.size() == 27 and book.escenarios.size() == 27, "propuestas")
	check(book.jefes[0].title == "Goliat" and book.jefes[-1].title == "Og", "canon")
	for path in book.sheets:
		check(ResourceLoader.exists(path), path)
	check(not team.select([]) and not team.select(["david","david"]), "vacío y duplicados")
	check(not team.select(["escipion"]) and not team.select(["foo"]), "bloqueado y desconocido")
	for i in 27:
		team.cleared = i
		check(team.drill(i) != null and not team.can_enter(i + 1), book.escenarios[i].title)
	team.cleared = 24
	check(team.available().size() == 24 and team.can_enter(24) and not team.can_enter(26), "Basán")
	check(not team.select(["david","juana_de_arco","escipion","ragnar"]), "cuatro")
	check(team.select(["david","escipion"]), "dos")
	check(team.select(["david","escipion","juana_de_arco"]), "tres")
	var path := "user://archive89_test.cfg"
	team.active = 1
	check(team.save(path) == OK, "guardado")
	var other := ArchiveRoster.new()
	other.read(path)
	check(other.ids == team.ids and other.active == 1 and other.cleared == 24, "lectura")
	var old := ConfigFile.new()
	old.set_value("sim","team",PackedStringArray(["adan_david"]))
	old.save(path)
	other.read(path)
	check(other.ids == PackedStringArray(["david"]), "alias antiguo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	host.roster.cleared = 2
	host.roster.select(team.ids)
	host._open_archive()
	check(host.desk.entries.selected == 2 and not host.desk.launch.disabled, "hangar")
	host.desk._launch()
	await ticks(12)
	var hero := host.waves.player
	var relay := hero.relay
	hero.health.take_damage(45)
	hero.add_grace(31)
	hero.form_left = 9
	var hp := hero.health.current
	var energy := hero.grace
	check(relay.switch_to(1) and hero.mech == host.roster.frame(1), "relevo antes de la oleada")
	check(not relay.switch_to(0), "espera común")
	relay.wait = 0
	check(relay.switch_to(0) and hero.health.current == hp and hero.grace == energy and hero.form_left > 8, "sin curación ni reinicio")
	hero.health.take_damage(9999)
	check(host.roster.active == 1 and not hero.health.is_dead(), "relevo de emergencia")
	relay.wait = 0
	check(not relay.switch_to(0), "incapacitado")
	host._on_victory()
	await ticks(6)
	check(host.roster.cleared == 3 and host.chapter_index == 0 and host.drill_index == -1, "progreso aislado")
	host.desk._close()
	check(host.sortie.visible and host.history_mode, "regreso al hangar")
	host.roster = ArchiveRoster.new()
	host.desk.team = host.roster
	host._open_archive()
	for index in 27:
		host.desk._launch()
		await ticks(2)
		var waves := host.waves
		if waves == null:
			check(false, "no se pudo iniciar %d" % index)
			break
		check(waves.route != null and waves.route.stage.stage_id == book.escenarios[index].id and not host.arena.has_node("Ziggurats"), "escenario del ejercicio %d" % index)
		waves.data.spawn_interval = 0
		waves.player.set_invulnerable(true)
		waves.start_next_wave()
		for step in 50:
			await get_tree().physics_frame
			if not is_instance_valid(waves):
				break
			for enemy in waves.container.get_children():
				if enemy is AIEnemy and not enemy.health.is_dead():
					enemy.health.take_damage(99999)
		await ticks(3)
		check(host.roster.cleared == index + 1 and host.drill_index == -1, "simulación %d" % (index + 1))
	check(host.roster.available().size() == 24 and host.chapter_index == 0, "ruta completa aislada")
	print("ARCHIVES89: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1
