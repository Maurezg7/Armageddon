extends Node
## Prueba de humo del combate. Correr con:
##   godot --headless --path . res://tests/smoke_test.tscn
## Carga el nivel, simula un combo de 3 golpes con clics ligeros y verifica daño,
## encadenado de ataques y esquiva. Sale con código 0 si todo pasa.

var _level: Node
var _player: Player
var _dummy: BaseEnemy
var _frame := 0
var _states_seen := {}
var _failures: Array[String] = []
var _enemy_hitbox: Hitbox
var _died_signals := 0
var _restart_requests := 0


func _ready() -> void:
	_level = (load("res://levels/neo_babylon.tscn") as PackedScene).instantiate()
	(_level as Level).auto_restart = false
	add_child(_level)
	(_level as Level).restart_requested.connect(func() -> void: _restart_requests += 1)
	EventBus.player_died.connect(func(_delay: float) -> void: _died_signals += 1)
	_player = _level.get_node("Player") as Player
	_dummy = _level.get_node("Enemies/Dummy1") as BaseEnemy
	# Dummy justo delante del jugador (el jugador mira hacia -Z).
	_dummy.global_position = _player.global_position + Vector3(0, 0, -1.6)
	_enemy_hitbox = _make_enemy_hitbox()


func _physics_process(_delta: float) -> void:
	_frame += 1
	var sm := _player.get_node("StateMachine") as StateMachine
	if sm.current_state != null:
		_states_seen[sm.current_state.name] = true
	match _frame:
		10:
			_press(&"attack_light")
		25:
			_press(&"attack_light")
		40:
			_press(&"attack_light")
		120:
			_press(&"dodge")
		200:
			_verify_combat()
		210:
			_player.global_position = Vector3(0, 0.1, 6.0)
			_enemy_hitbox.source = _dummy
			_dummy.global_position = _player.global_position + Vector3(0, 0, -2.0)
		215:
			_hit_player(20.0)
		217:
			_verify_hurt()
		300:
			_verify_recovered()
		310:
			_hit_player(9999.0)
		315:
			_verify_dead()
		460:
			_finish()


func _press(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  OK   ", message)
	else:
		print("  FAIL ", message)
		_failures.append(message)


func _make_enemy_hitbox() -> Hitbox:
	# Hitbox mínimo armado por código: simula el golpe de un enemigo.
	var hb := Hitbox.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	hb.add_child(shape)
	var fx := MeshInstance3D.new()
	fx.name = &"SwingFx"
	fx.mesh = BoxMesh.new()
	hb.add_child(fx)
	shape.name = &"CollisionShape3D"
	hb.damage = 20.0
	hb.knockback = 8.0
	add_child(hb)
	return hb


func _hit_player(amount: float) -> bool:
	_enemy_hitbox.damage = amount
	return _player.hurtbox.receive_hit(_enemy_hitbox)


func _player_state() -> StringName:
	return _player.state_machine.current_state.name


func _verify_hurt() -> void:
	var health := _player.health
	print("--- Hurt")
	_check(health.current == health.max_health - 20.0, "el golpe enemigo bajó la vida del MECA (%.0f)" % health.current)
	_check(_player_state() == &"Hurt", "el MECA entró en Hurt (estado: %s)" % _player_state())
	_check(_player.hurtbox.invulnerable, "Hurt da invulnerabilidad breve")
	_check(not _hit_player(20.0), "un segundo golpe durante Hurt es ignorado")
	_check(health.current == health.max_health - 20.0, "la vida no cambió por el golpe ignorado")


func _verify_recovered() -> void:
	print("--- Recuperación")
	_check(_player_state() == &"Move", "el MECA volvió a Move tras el aturdimiento (estado: %s)" % _player_state())
	_check(not _player.hurtbox.invulnerable, "se apagó la invulnerabilidad")
	_check(Engine.time_scale == 1.0, "el hitstop del golpe recibido restauró el time_scale")


func _verify_dead() -> void:
	print("--- Dead")
	_check(_player.health.is_dead(), "el MECA murió")
	_check(_player_state() == &"Dead", "el MECA entró en Dead (estado: %s)" % _player_state())
	_check(_died_signals == 1, "EventBus.player_died se emitió una vez (%d)" % _died_signals)
	_check(not _hit_player(20.0), "un MECA muerto no recibe más golpes")
	_check(_restart_requests == 0, "el reinicio espera su delay")


func _finish() -> void:
	print("--- Reinicio")
	_check(_restart_requests == 1, "el nivel pidió reiniciarse una vez (%d)" % _restart_requests)
	_check(_player_state() == &"Dead", "Dead es terminal")
	print("RESULTADO: ", "PASS" if _failures.is_empty() else "FAIL (%d)" % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _verify_combat() -> void:
	var health := _dummy.get_node("HealthComponent") as HealthComponent
	print("Vida del dummy: %.1f / %.1f" % [health.current, health.max_health])
	print("Estados vistos: ", _states_seen.keys())
	_check(health.current < health.max_health, "el dummy recibió daño")
	_check(_states_seen.has(&"Attack"), "el jugador entró en estado Attack")
	_check(_states_seen.has(&"Dodge"), "el jugador entró en estado Dodge")
	_check((_player.get_node("StateMachine") as StateMachine).current_state.name == &"Move", "el jugador volvió a Move")
	_check(Engine.time_scale == 1.0, "el hitstop restauró el time_scale")
	var cam := _player.get_node("CameraRig/SpringArm3D/Camera3D") as Camera3D
	var behind := cam.global_position.z - _player.global_position.z
	_check(behind > 3.0, "la cámara está detrás del jugador (dz=%.2f)" % behind)
