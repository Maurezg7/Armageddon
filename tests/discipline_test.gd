extends Node
var failures := 0
var event := InputEventAction.new()


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	# El hitstop usa el reloj de pared y no avanza con --fixed-fps.
	EventBus.hitstop_requested.disconnect(GameFeel._on_hitstop_requested)
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	event.action = &"discipline"
	event.pressed = true
	var names := {}
	for i in Arsenal.MECAS.size():
		host._select(i)
		await host.start_chapter()
		host.waves.set_physics_process(false)
		var hero := host.waves.player
		var spec := hero.mech
		names[spec.discipline] = true
		var target := WaveDirector.SOLDIER.instantiate() as AIEnemy
		target.position = hero.position + Vector3.FORWARD * (1.8 if spec.travel < 0 else 3.5)
		host.waves.container.add_child(target)
		target.state_machine.set_physics_process(false)
		target.health.max_health = 240.0
		target.health.reset()
		await ticks(6)
		var sm := hero.state_machine
		var ap := hero.motion.animator
		hero.camera_rig.captured = true
		sm.current_state.handle_input(event)
		check(sm.current_state is DisciplineState and ap.current_animation == &"technique", spec.title + " · suelo")
		await ticks(ceili(spec.form_time * 30.0))
		var cast := sm.current_state as DisciplineState
		check(cast != null and cast._trail._bone >= 0 and cast._trail._points.size() >= 2, spec.title + " · estela del esqueleto")
		check(hero.global_position.y > 1.1, spec.title + " · altura")
		await ticks(ceili(spec.form_time * 30.0) + 18)
		check(target.health.current < 240.0, spec.title + " · impacto")
		check(hero.is_on_floor() and not hero.hitbox.monitoring, spec.title + " · aterriza")
		sm.current_state.handle_input(event)
		check(sm.current_state is MoveState, spec.title + " · recarga")
		target.queue_free()
		hero.form_left = 0.0
		sm.transition_to(&"Air", {"jump": 10.0})
		await ticks(10)
		var air := sm.current_state as AirState
		air.air_jumps_left = 0
		air.handle_input(event)
		check(sm.current_state is DisciplineState and ap.current_animation == &"aerial", spec.title + " · aire")
		await ticks(ceili(spec.form_time * 60.0) + 2)
		check(sm.current_state is AirState and air.air_jumps_left == 0, spec.title + " · conserva cargas")
		hero.form_left = 0.0
		air.handle_input(event)
		check(sm.current_state is AirState, spec.title + " · sin vuelo infinito")
		await ticks(32)
		check(hero.is_on_floor() and not hero.form_used_air, spec.title + " · recupera la técnica")
	check(names.size() == 12, "doce disciplinas")
	print("DISCIPLINAS: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func ticks(count: int) -> void:
	for tick in count:
		await get_tree().physics_frame


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1
