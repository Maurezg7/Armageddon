extends Node
## La prueba usa un archivo propio. Nunca abre la partida del usuario.
var failures := 0
var path := "user://test_mission_%d.cfg" % OS.get_process_id()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _host() -> CampaignHost:
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.save_path = path
	add_child(host)
	host._show_briefing()
	host._show_intro = false
	return host


func _field(host: CampaignHost) -> FieldMenu:
	for child in host.arena.get_children():
		if child is FieldMenu:
			return child as FieldMenu
	return null


func _run() -> void:
	var host := _host()
	host._select(11)
	host._on_continue()
	var hero := host.waves.player
	hero.health.take_damage(50.0)
	hero.add_grace(73.0)
	host.waves.wave_index = 0
	var menu := _field(host)
	menu._offer()
	menu._equip(Arsenal.RELICS[0])
	_check(host.mission.next_wave == 1 and host.mission.relics.size() == 1, "reliquia confirmada")
	_check(FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".tmp"), "guardado reemplazado")
	host.queue_free()
	await host.tree_exited
	host = _host()
	_check(host.selected == 11 and host.mission.next_wave == 1, "reanuda MECA y oleada")
	_check(host._continue.text.contains("2/7"), "indica el siguiente sello")
	host._on_continue()
	hero = host.waves.player
	menu = _field(host)
	_check(is_equal_approx(hero.health.current, 190.0) and is_equal_approx(hero.health.max_health, 240.0), "integridad y coraza")
	_check(is_equal_approx(hero.grace, 73.0), "Gracia restaurada")
	_check(menu._owned.size() == 1 and menu._owned[0] == Arsenal.RELICS[0], "reliquia restaurada")
	host.waves.start_next_wave()
	_check(host.waves.wave_index == 1 and host.waves.alive == 7, "salta el sello superado")
	menu._offer()
	_check(not menu._choices.has(Arsenal.RELICS[0]), "no se repite la oferta")
	menu._equip(Arsenal.RELICS[1])
	await host.start_chapter()
	_check(host.mission.next_wave == 2 and _field(host)._owned.size() == 2, "reintento conserva dos reliquias")
	_check(is_equal_approx(host.waves.player.health.max_health, 240.0), "sin acumular dos veces la bonificación")
	await host._return_to_menu()
	host._start_survival()
	_check(host.waves.wave_index == -1 and _field(host)._owned.is_empty(), "Supervivencia independiente")
	host.waves.wave_index = 0
	menu = _field(host)
	menu._offer()
	menu._equip(Arsenal.RELICS[2])
	_check(host.mission.next_wave == 2 and host.mission.relics.size() == 2, "Supervivencia no cambia la partida")
	await host._return_to_menu()
	host._on_continue()
	host._show_debrief()
	_check(host.chapter_index == 1 and host.mission.relics.is_empty(), "nuevo frente sin reliquias")
	host.queue_free()
	await host.tree_exited
	host = _host()
	_check(host.chapter_index == 1 and host.mission.next_wave == 0, "capítulo siguiente guardado")
	host._new_campaign()
	_check(host.chapter_index == 0 and not host._completed, "reinicio de campaña")
	var broken := ConfigFile.new()
	broken.set_value("mission", "wave", 2)
	broken.set_value("mission", "relics", PackedStringArray(["armor","armor"]))
	broken.set_value("mission", "health", 100.0)
	host.mission.read(broken, 7)
	_check(host.mission.next_wave == 0, "descarta reliquias duplicadas")
	broken.set_value("mission", "wave", 97)
	host.mission.read(broken, 7)
	_check(host.mission.next_wave == 0, "descarta oleada fuera del capítulo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("GUARDADO: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func _check(ok: bool, message: String) -> void:
	print("OK " if ok else "FAIL ", message)
	if not ok:
		failures += 1
