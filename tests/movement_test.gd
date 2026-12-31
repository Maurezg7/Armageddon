extends Node
var failures := 0


func _ready() -> void:
	run.call_deferred()


func press(hero: Player, action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	hero.state_machine.current_state.handle_input(event)


func run() -> void:
	EventBus.hitstop_requested.disconnect(GameFeel._on_hitstop_requested)
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	var combinations := {}
	for i in Arsenal.MECAS.size():
		host._select(i)
		await host.start_chapter()
		host.waves.set_physics_process(false)
		var hero := host.waves.player
		var tag := hero.mech.title + " · "
		var ap := hero.motion.animator
		var sm := hero.state_machine
		combinations[hero.mech.rush_title] = true
		await ticks(6)
		hero.camera_rig.captured = true
		press(hero, &"jump")
		check(ap.current_animation == &"jump", tag + "salto")
		await ticks(12)
		press(hero, &"jump")
		check(ap.current_animation == &"double_jump", tag + "doble salto")
		await ticks(22)
		check(ap.current_animation == &"double_jump", tag + "giro atraviesa el ápice")
		await ticks(32)
		check(hero.is_on_floor() and sm.current_state is MoveState, tag + "apoyo")
		Input.action_press(&"move_forward")
		await ticks(22)
		check(ap.current_animation == &"run", tag + "carrera")
		press(hero, &"jump")
		Input.action_release(&"move_forward")
		check(ap.current_animation == &"vault", tag + "salto en carrera")
		# El contacto puede variar un paso según la velocidad horizontal.
		await ticks(40)
		for frame in 14:
			if hero.is_on_floor():
				break
			await ticks(1)
		check(hero.is_on_floor() and ap.current_animation == &"land", tag + "amortiguación")
		await ticks(18)
		var target := WaveDirector.SOLDIER.instantiate() as AIEnemy
		target.position = hero.position + Vector3.FORWARD * 2.4
		host.waves.container.add_child(target)
		target.state_machine.set_physics_process(false)
		target.health.max_health = 500.0
		target.health.reset()
		await ticks(3)
		hero.velocity = Vector3.FORWARD * hero.move_speed
		press(hero, &"attack_light")
		for stage in range(1,4):
			check(ap.current_animation == StringName("rush_%d" % stage), tag + "entrada %d" % stage)
			if stage < 3:
				press(hero, &"attack_light")
				await ticks(11)
		await ticks(45)
		check(target.health.current < 500 and not hero.hitbox.monitoring, tag + "impacto y cierre")
		target.queue_free()
		hero.velocity = Vector3.ZERO
		press(hero, &"attack_light")
		check(ap.current_animation == &"light_1", tag + "combo estático intacto")
		hero.global_position = Vector3(28, 1.5, 0)
		hero.velocity = Vector3(11, 1.5, 0)
		sm.transition_to(&"Air")
		for frame in 16:
			await ticks(1)
			if hero.is_on_wall_only():
				break
		press(hero, &"jump")
		check(ap.current_animation == &"wall_jump" and hero.velocity.x < 0.0, tag + "rebote de pared")
		press(hero, &"attack_light")
		check(ap.current_animation == &"light_1" and (sm.current_state as AirState).flight_left == 0.0, tag + "cancela el giro con ataque")
	check(combinations.size() == 12, "12 secuencias")
	print("MOVIMIENTO: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1
