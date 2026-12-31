extends Node
## Pruebas de movilidad, habilidades, oleadas y Og:
##   godot --headless --path . res://tests/feature_test.tscn

var _failures := 0
var _player: Player
var _level: Node


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_level = (load("res://levels/survival.tscn") as PackedScene).instantiate()
	(_level as Level).auto_restart = false
	var waves := _level.get_node("WaveDirector") as WaveDirector
	waves.data = waves.data.duplicate()
	waves.data.first_wave_delay = 9999.0
	add_child(_level)
	_player = _level.get_node("Player") as Player
	await _ticks(20)

	print("--- Movilidad")
	_player.state_machine.transition_to(&"Air", {"jump": _player.mobility.jump_velocity})
	await _ticks(12)
	_check(_player.global_position.y > 1.5, "el salto despega (y=%.2f)" % _player.global_position.y)
	var air := _player.state_machine.get_state(&"Air") as AirState
	_check(air.try_air_jump(), "hay doble salto")
	_check(not air.try_air_jump(), "no hay triple salto")
	_check(air.try_air_dash(), "hay un dash aéreo")
	await _ticks(25)
	_check(_state() == &"Air", "tras el dash vuelve al aire (%s)" % _state())
	_check(not air.try_air_dash(), "el dash no se recarga en el aire")
	_player.state_machine.transition_to(&"Plunge")
	await _ticks(90)
	_check(_state() == &"Move" and _player.is_on_floor(), "la caída demoledora termina en el suelo")

	print("--- Lanza de Belén")
	_player.global_position = Vector3(0, 0.1, 9)
	var soldier := _spawn(WaveDirector.SOLDIER, Vector3(0, 0.1, 0))
	await _ticks(3)
	soldier.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	_player.add_grace(_player.skills.max_grace)
	var hp := soldier.health.current
	_player.state_machine.transition_to(&"Lance")
	await _ticks(60)
	_check(is_equal_approx(_player.grace, _player.skills.max_grace - _player.skills.lance_cost + _player.skills.grace_per_kill), "consume Gracia y recupera por la baja (%d)" % int(_player.grace))
	_check(not is_instance_valid(soldier) or soldier.health.current < hp, "la lanza daña a distancia")

	print("--- Ejecución")
	var weak := _spawn(WaveDirector.SOLDIER, _player.global_position + Vector3(0, 0, -2))
	await _ticks(3)
	_check(_player.find_execute_target() == null, "no se ejecuta a un enemigo sano")
	weak.health.take_damage(weak.health.max_health * 0.8)
	_check(_player.find_execute_target() == weak, "enemigo debilitado es ejecutable")
	_player.health.take_damage(50.0)
	var hurt_hp := _player.health.current
	_player.state_machine.transition_to(&"Execute", {"target": weak})
	await _ticks(70)
	_check(not is_instance_valid(weak) or weak.health.is_dead(), "la ejecución mata")
	_check(_player.health.current > hurt_hp, "la ejecución cura")

	print("--- Oleadas")
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	await _ticks(3)
	waves.start_next_wave()
	await _ticks(150)
	var spawned := get_tree().get_nodes_in_group(&"enemies")
	_check(spawned.size() == 4, "el primer sello trae 4 soldados (%d)" % spawned.size())
	for enemy: AIEnemy in spawned:
		enemy.health.take_damage(9999.0)
	await _ticks(5)
	_check(waves.alive == 0, "al caer todos se cierra el sello")

	print("--- Og")
	_player.health.reset()
	var og := _spawn(WaveDirector.OG, Vector3(0, 0.1, -20)) as Og
	await _ticks(5)
	_check(og.phase == 1, "arranca en fase 1")
	og.health.take_damage(500.0)
	_check(og.phase == 2, "fase 2 bajo el 66 %")
	og.health.take_damage(400.0)
	_check(og.phase == 3 and og.active_steps().size() == 4, "fase 3 bajo el 33 % con su propio ciclo")
	_check(_player.find_execute_target() != og, "el jefe no se ejecuta")
	var quake := load("res://data/enemy_attacks/og_quake.tres") as EnemyAttackData
	_check(quake.hitbox_offset.y + quake.hitbox_size.y * 0.5 < 1.0, "el temblor es bajo: se salta")
	# Deja correr el ciclo completo del jefe para detectar errores en ejecución.
	_player.set_invulnerable(true)
	_player.global_position = Vector3(0, 0.1, -10)
	await _ticks(900)

	Engine.time_scale = 1.0
	print("RESULTADO: %s" % ("PASS" if _failures == 0 else "FAIL (%d)" % _failures))
	get_tree().quit(0 if _failures == 0 else 1)


func _spawn(scene: PackedScene, at: Vector3) -> AIEnemy:
	var enemy := scene.instantiate() as AIEnemy
	enemy.position = at
	_level.get_node("Enemies").add_child(enemy)
	return enemy


func _state() -> StringName:
	return _player.state_machine.current_state.name


func _ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _check(ok: bool, text: String) -> void:
	print("  %s   %s" % ["OK " if ok else "MAL", text])
	if not ok:
		_failures += 1
