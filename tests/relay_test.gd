extends Node
## Ejercita la escena real sin usar ninguna partida del usuario.
var failures := 0
var path := "user://ark_relay_%d.cfg" % OS.get_process_id()
var arena: Level


func _ready() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func play(team: ArchiveRoster) -> ArchiveRelay:
	if is_instance_valid(arena):
		arena.queue_free()
		await arena.tree_exited
	arena = preload("res://levels/survival.tscn").instantiate() as Level
	arena.auto_restart = false
	var hero := arena.get_node("Player") as Player
	hero.mech = team.frame(team.active)
	hero.avatar_scene = hero.mech.avatar
	var hud := arena.get_node("HUD") as Hud
	hud.fighter = hero
	add_child(arena)
	arena.get_node("WaveDirector").set_physics_process(false)
	var relay := ArchiveRelay.new()
	arena.add_child(relay)
	relay.setup(team, hero, hud)
	for i in 12:
		await get_tree().physics_frame
	return relay


func run() -> void:
	EventBus.hitstop_requested.disconnect(GameFeel._on_hitstop_requested)
	var team := ArchiveRoster.new()
	check(team.available() == PackedStringArray(["david"]), "sólo David al comenzar")
	check(not team.select(["juana_de_arco"]), "rechaza unidad bloqueada")
	team.stage = 0
	team.unlock_rescue()
	check(team.available().size() == 3 and team.select(["david","escipion","juana_de_arco"]), "ambos aliados tras el rescate")
	check(team.frame(0) != Arsenal.MECAS[0] and team.frame(0).id == Arsenal.MECAS[0].id, "adaptador independiente y habilidades compatibles")
	var relay := await play(team)
	var hero := relay.hero
	var direction := hero.global_transform
	var life := hero.health.max_health
	hero.health.take_damage(37)
	hero.grace = 43
	hero.form_left = 10
	hero.shield_left = 2
	hero.apply_slow(.6, 3.0)
	var dodge := hero.state_machine.get_state(&"Dodge") as DodgeState
	dodge._ready_at_msec = Time.get_ticks_msec()+5000
	check(relay.switch_to(1) and hero.global_transform == direction, "relevo sin desplazar el cuerpo")
	check(not hero.is_invulnerable() and not hero.is_slow_tint_visible() and hero.grace == 0 and dodge.can_enter(), "no hereda escudo, slow, energía ni enfriamiento")
	check(not relay.switch_to(0) and not relay.switch_to(2,true), "espera compartida y rescate restringido")
	relay.wait = 0
	hero.health.take_damage(18)
	check(relay.switch_to(0) and hero.health.current == life-37 and hero.grace == 43 and hero.form_left == 10, "recursos individuales")
	check(hero.shield_left > 0 and is_equal_approx(hero.get_speed_multiplier(), .6) and not dodge.can_enter(), "estados por unidad")
	team.checkpoint = 1
	relay.capture()
	check(team.save(path) == OK, "guardado atómico")
	var loaded := ArchiveRoster.new()
	loaded.read(path)
	check(loaded.stage == 0 and loaded.checkpoint == 1 and loaded.ids == team.ids and loaded.rescued, "formación, misión y rescate")
	relay = await play(loaded)
	hero = relay.hero
	check(hero.health.current == life-37 and hero.grace == 43 and hero.form_left > 9, "carga en la escena")
	check(relay.wait > 5 and hero.is_invulnerable() and hero.is_slow_tint_visible(), "relevo y estados restaurados")
	relay.wait = 0
	hero.state_machine.transition_to(&"Hurt")
	check(not relay.switch_to(1), "bloqueado durante aturdimiento")
	hero.state_machine.transition_to(&"Move")
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	wall.add_child(collision)
	arena.add_child(wall)
	wall.global_position = hero.global_position + Vector3.UP
	hero.set_physics_process(false)
	hero.state_machine.set_physics_process(false)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(not relay.switch_to(1), "rechazo por posición ocupada")
	wall.queue_free()
	await wall.tree_exited
	hero.set_physics_process(true)
	hero.state_machine.set_physics_process(true)
	await get_tree().physics_frame
	check(relay.switch_to(1) and hero.health.current == life - 18, "reserva restaurada tras cargar")
	for i in 32:
		await get_tree().physics_frame
	var blow := hero.hitbox
	blow.damage = 9999
	blow.on_hit_slow_time = 12
	blow.on_hit_slow_multiplier = .1
	check(hero.hurtbox.receive_hit(blow) and loaded.active == 0 and hero.state_machine.current_state is MoveState, "relevo de emergencia desde Hurtbox")
	check(hero.get_speed_multiplier() > .5 and relay.reserve[1].x == 0, "el golpe letal no daña a la nueva unidad")
	relay.capture()
	check(not loaded.select(["escipion"]), "una formación íntegramente caída no despliega")
	relay.capture(true)
	check(hero.health.current == life and relay.reserve[1].x == life * ArchiveRoster.RULES.checkpoint_revive, "reparación sólo en punto de control")
	check(hero.grace == 43 and hero.form_left > 8, "la reparación conserva Gracia y enfriamiento")
	loaded.stage = -1
	relay = await play(loaded)
	check(relay.wait == 0 and relay.hero.grace == 0 and relay.hero.form_left == 0, "entrenamiento independiente")
	var future := ConfigFile.new()
	future.set_value("sim", "version", ArchiveRoster.SAVE_VERSION + 1)
	future.save(path)
	loaded.read(path)
	check(loaded.save(path) == ERR_FILE_UNRECOGNIZED, "no sobrescribe versiones futuras")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("RELEVO: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)
