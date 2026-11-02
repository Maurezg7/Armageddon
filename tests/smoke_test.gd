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
var _soldier: AIEnemy
var _soldier_hp_before := 0.0
var _pack: Array[AIEnemy] = []
var _track_tokens := false
var _max_holders := 0
var _ever_held := {}
var _pack_flanked := false
var _track_flank := false
var _flanked := false
var _attack_outside_front := false
var _max_attacking := 0
var _watch_iframes := false
var _iframe_window_seen := false
var _iframe_window_blocked := false
var _hitstop_t0 := -1
var _hitstop_seen_slow := false
var _hitstop_ms := -1
var _soldier_states := {}
var _player_stub: Hitbox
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
	_player_stub = _make_enemy_hitbox()
	_player_stub.source = _player
	_player_stub.damage = 5.0
	_player_stub.knockback = 3.0
	# Los soldados del nivel se retiran: la fase del Soldado spawnea el suyo, controlado.
	for node_name in ["Soldier1", "Soldier2", "Soldier3", "Soldier4"]:
		var extra := _level.get_node_or_null("Enemies/" + node_name)
		if extra != null:
			extra.free()


func _physics_process(_delta: float) -> void:
	_frame += 1
	if _soldier != null and is_instance_valid(_soldier) and _soldier.state_machine.current_state != null:
		_soldier_states[_soldier.state_machine.current_state.name] = true
	if _watch_iframes and not _iframe_window_seen and _player_state() == &"Move" and _player.hurtbox.invulnerable:
		# Ventana buscada: terminó el aturdimiento pero los i-frames siguen.
		_iframe_window_seen = true
		_iframe_window_blocked = not _hit_player(20.0)
	if _track_tokens:
		_sample_tokens()
	if _track_flank:
		_sample_flank()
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
			_watch_iframes = true
		217:
			_verify_hurt()
		290:
			_verify_iframes_outlast_stagger()
		300:
			_verify_recovered()
		305:
			_dummy.global_position = Vector3(30.0, 0.1, -30.0)
			_spawn_soldier()
		420:
			_verify_soldier_attacked()
			_player.health.reset()
			_soldier_states.clear()
		425:
			_soldier.hurtbox.receive_hit(_player_stub)
		428:
			_verify_soldier_hurt()
		480:
			_verify_soldier_recovered()
		485:
			_soldier.hurtbox.receive_hit(_kill_stub())
		490:
			_verify_soldier_dead()
		560:
			_double_hit()
		600:
			_verify_double_hit()
		603:
			_heavy_over_short_hitstop()
		615:
			_verify_heavy_over_short()
		618:
			_hitstop_cap()
		630:
			_verify_hitstop_cap()
		640:
			_verify_soldier_freed()
			_start_pack()
		920:
			_verify_pack_cap()
			_kill_a_holder()
		925:
			_verify_token_returned_on_death()
		980:
			_stun_a_holder()
		982:
			_verify_token_returned_on_stun()
		1000:
			_end_pack()
		1005:
			_start_flank_phase()
		1290:
			_verify_flank()
		1295:
			_end_flank_phase()
		1320:
			_player.health.max_health = 200.0
			_player.health.reset()
			_hit_player(9999.0)
		1325:
			_verify_dead()
		1470:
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
	_check(_player.get_node("Visual/Torso").material_overlay != null, "el MECA muestra el destello al recibir el golpe")
	_check(not _hit_player(20.0), "un segundo golpe durante Hurt es ignorado")
	_check(health.current == health.max_health - 20.0, "la vida no cambió por el golpe ignorado")


func _verify_iframes_outlast_stagger() -> void:
	print("--- Invulnerabilidad más larga que el aturdimiento")
	_watch_iframes = false
	var r := _player.reaction
	_check(r.invulnerable_time > r.stagger_time, "los datos piden i-frames (%.2fs) más largos que el aturdimiento (%.2fs)" % [r.invulnerable_time, r.stagger_time])
	_check(_iframe_window_seen, "hubo una ventana en Move con el MECA aún invulnerable")
	_check(_iframe_window_blocked, "un golpe en esa ventana no entra")


func _verify_recovered() -> void:
	print("--- Recuperación")
	_check(_player_state() == &"Move", "el MECA volvió a Move tras el aturdimiento (estado: %s)" % _player_state())
	_check(not _player.hurtbox.invulnerable, "se apagó la invulnerabilidad")
	_check(_player.get_node("Visual/Torso").material_overlay == null, "se apagó el destello")
	_check(Engine.time_scale == 1.0, "el hitstop del golpe recibido restauró el time_scale")


func _verify_dead() -> void:
	print("--- Dead")
	_check(_player.health.is_dead(), "el MECA murió")
	_check(_player_state() == &"Dead", "el MECA entró en Dead (estado: %s)" % _player_state())
	_check(_died_signals == 1, "EventBus.player_died se emitió una vez (%d)" % _died_signals)
	_check(not _hit_player(20.0), "un MECA muerto no recibe más golpes")
	_check(_restart_requests == 0, "el reinicio espera su delay")


func _process(_delta: float) -> void:
	# Se mide en _process (tiempo real): durante el hitstop los ticks de física casi no avanzan.
	if _hitstop_t0 < 0 or _hitstop_ms >= 0:
		return
	if Engine.time_scale < 1.0:
		_hitstop_seen_slow = true
	elif _hitstop_seen_slow:
		_hitstop_ms = Time.get_ticks_msec() - _hitstop_t0


## Dos soldados golpean en el mismo frame: el hitstop no debe encadenarse ni extenderse.
func _double_hit() -> void:
	_hitstop_t0 = Time.get_ticks_msec()
	var first := _hit_player(10.0)
	var second := _hit_player(10.0)
	_check(first and not second, "dos golpes en el mismo frame: el segundo lo absorben los i-frames")


func _verify_double_hit() -> void:
	print("--- Hitstop con dos golpes simultáneos")
	_check(_hitstop_seen_slow, "el golpe recibido pidió hitstop")
	_check(_hitstop_ms >= 0 and _hitstop_ms < 200, "time_scale volvió a 1.0 en menos de 0,2 s (%d ms)" % _hitstop_ms)
	_check(Engine.time_scale == 1.0, "time_scale está en 1.0")


func _director() -> EnemyDirector:
	return _level.get_node("EnemyDirector") as EnemyDirector


func _start_pack() -> void:
	# 4 soldados contra el MECA (con vida de sobra para no morir en esta fase).
	_player.health.max_health = 100000.0
	_player.health.reset()
	for i in 4:
		var e := (load("res://actors/enemies/nephilim_soldier.tscn") as PackedScene).instantiate() as AIEnemy
		_level.get_node("Enemies").add_child(e)
		e.global_position = _player.global_position + Vector3(-4.5 + 3.0 * i, 0.0, -7.0)
		_pack.append(e)
	_track_tokens = true


func _sample_tokens() -> void:
	var dir := _director()
	_max_holders = maxi(_max_holders, dir.holders.size())
	for h in dir.holders:
		_ever_held[h.get_instance_id()] = true
	for e in dir.enemies:
		if e.is_flanking:
			_pack_flanked = true
	var attacking := 0
	for e in dir.enemies:
		if e.state_machine.current_state != null and e.state_machine.current_state.name == &"Attack":
			attacking += 1
	_max_attacking = maxi(_max_attacking, attacking)


func _verify_pack_cap() -> void:
	print("--- 4 soldados: fichas de ataque")
	var cap := _director().data.max_attackers
	_check(_director().enemies.size() == 4, "el Director tiene 4 soldados registrados (%d)" % _director().enemies.size())
	_check(_max_attacking >= 1, "hubo atacantes (máx. simultáneos: %d)" % _max_attacking)
	_check(_max_attacking <= cap, "nunca más de %d atacantes a la vez (máx. observado: %d)" % [cap, _max_attacking])
	_check(_max_holders <= cap, "nunca más de %d fichas en uso (máx. observado: %d)" % [cap, _max_holders])
	_check(_ever_held.size() == 4, "los 4 soldados llegaron a tener ficha: sin starvation (%d)" % _ever_held.size())
	_check(not _pack_flanked, "con vida alta ningún soldado flanquea")
	_check(_max_holders == cap, "las fichas se llegaron a usar todas (%d)" % _max_holders)


var _victim: AIEnemy
var _holders_before := 0


func _kill_a_holder() -> void:
	var holders := _director().holders
	if holders.is_empty():
		return
	_victim = holders[0]
	_holders_before = holders.size()
	_victim.hurtbox.receive_hit(_kill_stub())


func _verify_token_returned_on_death() -> void:
	print("--- Ficha devuelta al morir")
	_check(_victim != null, "había un portador de ficha para matar")
	_check(not _director().holders.has(_victim), "el portador muerto ya no figura con ficha")
	_check(not _victim.has_token, "el enemigo muerto no conserva la ficha")
	_check(_director().holders.size() <= _director().data.max_attackers, "no hay más fichas que el máximo")
	_check(not _director().enemies.has(_victim), "el Director lo sacó del registro")


func _stun_a_holder() -> void:
	_victim = null
	for e in _director().holders:
		_victim = e
		break
	if _victim != null:
		_player_stub.damage = 1.0
		_victim.hurtbox.receive_hit(_player_stub)


func _verify_token_returned_on_stun() -> void:
	print("--- Ficha devuelta al ser aturdido")
	_check(_victim != null, "había un portador de ficha para aturdir")
	_check(not _victim.has_token, "el aturdido devolvió la ficha")
	_check(_victim.state_machine.current_state.name == &"Hurt", "el aturdido está en Hurt")


func _end_pack() -> void:
	_track_tokens = false
	for e in _pack:
		if is_instance_valid(e) and not e.health.is_dead():
			e.hurtbox.receive_hit(_kill_stub())


func _begin_hitstop_measure() -> void:
	_hitstop_t0 = Time.get_ticks_msec()
	_hitstop_seen_slow = false
	_hitstop_ms = -1


## Un golpe pesado del jugador cae sobre un hitstop corto: el pesado sí debe congelar.
func _heavy_over_short_hitstop() -> void:
	_begin_hitstop_measure()
	EventBus.hitstop_requested.emit(0.06)
	EventBus.hitstop_requested.emit((load("res://data/attacks/heavy_1.tres") as AttackData).hitstop)


func _verify_heavy_over_short() -> void:
	print("--- Hitstop: pesado sobre corto")
	var heavy_ms := int((load("res://data/attacks/heavy_1.tres") as AttackData).hitstop * 1000.0)
	_check(_hitstop_ms >= heavy_ms - 15, "el pesado extendió el congelamiento (%d ms, esperado ~%d ms)" % [_hitstop_ms, heavy_ms])
	_check(_hitstop_ms < 190, "sin pasarse del tope (%d ms)" % _hitstop_ms)
	_check(Engine.time_scale == 1.0, "time_scale volvió a 1.0")


## Dos pedidos largos seguidos: el congelamiento total queda limitado por data/game_feel.tres.
func _hitstop_cap() -> void:
	_begin_hitstop_measure()
	EventBus.hitstop_requested.emit(0.10)
	EventBus.hitstop_requested.emit(0.30)


func _verify_hitstop_cap() -> void:
	print("--- Hitstop: tope acumulado")
	var cap_ms := int(GameFeel.DATA.max_total_hitstop * 1000.0)
	_check(_hitstop_ms >= cap_ms - 15, "el congelamiento llegó al tope (%d ms, tope %d ms)" % [_hitstop_ms, cap_ms])
	_check(_hitstop_ms < cap_ms + 45, "y no lo superó (%d ms)" % _hitstop_ms)
	_check(Engine.time_scale == 1.0, "time_scale volvió a 1.0")


func _start_flank_phase() -> void:
	# MECA al 30 % de vida (bajo el umbral del soldado). Vida enorme para que no muera en la fase.
	_player.health.max_health = 100000.0
	_player.health.reset()
	_player.health.current = 30000.0
	_ever_held.clear()
	_pack.clear()
	for i in 3:
		var e := (load("res://actors/enemies/nephilim_soldier.tscn") as PackedScene).instantiate() as AIEnemy
		_level.get_node("Enemies").add_child(e)
		e.global_position = _player.global_position + Vector3(-3.0 + 3.0 * i, 0.0, -6.0)
		_pack.append(e)
	_track_flank = true


func _sample_flank() -> void:
	for e in _director().enemies:
		if e.is_flanking:
			_flanked = true
		if e.state_machine.current_state != null and e.state_machine.current_state.name == &"Attack":
			if e.angle_from_player_front() >= e.data.flank_min_attack_angle_deg:
				_attack_outside_front = true


func _verify_flank() -> void:
	print("--- Flanqueo con el MECA dañado")
	var threshold := (load("res://data/enemies/soldier.tres") as EnemyData).flank_health_threshold
	_check(_player.health.current < _player.health.max_health * threshold, "el MECA está bajo el umbral de flanqueo (%.0f%%)" % (100.0 * _player.health.current / _player.health.max_health))
	_check(_flanked, "con vida baja los soldados con ficha flanquean")
	_check(_attack_outside_front, "al menos un soldado atacó fuera del arco frontal del MECA")


func _end_flank_phase() -> void:
	_track_flank = false
	for e in _pack:
		if is_instance_valid(e) and not e.health.is_dead():
			e.hurtbox.receive_hit(_kill_stub())


func _kill_stub() -> Hitbox:
	_player_stub.damage = 9999.0
	return _player_stub


func _spawn_soldier() -> void:
	_soldier = (load("res://actors/enemies/nephilim_soldier.tscn") as PackedScene).instantiate() as AIEnemy
	_level.get_node("Enemies").add_child(_soldier)
	_soldier.global_position = _player.global_position + Vector3(0, 0, -4.0)
	_soldier_hp_before = _player.health.current


func _verify_soldier_attacked() -> void:
	print("--- Soldado: ataque")
	var director := _level.get_node("EnemyDirector") as EnemyDirector
	_check(director.enemies.has(_soldier), "el Director registró al soldado")
	_check(_soldier.target == _player, "el Director le asignó el MECA como objetivo")
	_check(_soldier_states.has(&"Chase"), "el soldado persiguió al MECA")
	_check(_soldier_states.has(&"Attack"), "el soldado atacó al llegar a rango")
	_check(_player.health.current < _soldier_hp_before, "el ataque del soldado dañó al MECA (%.0f -> %.0f)" % [_soldier_hp_before, _player.health.current])
	_check(_soldier.hitbox.broadcast_feedback == false, "el hitbox enemigo no emite hitstop global")
	_check(_soldier.hitbox.collision_mask == Layers.PLAYER_HURTBOX, "el hitbox enemigo solo ve al hurtbox del jugador")
	var slash := _soldier.data.attacks[0]
	_check(slash.windup > 0.3, "el ataque tiene telegrafiado (windup %.2fs)" % slash.windup)


func _verify_soldier_hurt() -> void:
	print("--- Soldado: Hurt")
	_check(_soldier.health.current < _soldier.health.max_health, "el golpe del MECA dañó al soldado")
	_check(_soldier.state_machine.current_state.name == &"Hurt", "el soldado entró en Hurt (estado: %s)" % _soldier.state_machine.current_state.name)
	_check(_soldier.hitbox.monitoring == false, "Hurt apagó el hitbox del soldado")


func _verify_soldier_recovered() -> void:
	print("--- Soldado: recuperación")
	_check(_soldier_states.has(&"Hurt") and _soldier.state_machine.current_state.name != &"Hurt", "el soldado salió de Hurt")


func _verify_soldier_dead() -> void:
	print("--- Soldado: muerte")
	var director := _level.get_node("EnemyDirector") as EnemyDirector
	_check(_soldier.state_machine.current_state.name == &"Dead", "el soldado entró en Dead")
	_check(not director.enemies.has(_soldier), "el Director lo sacó de la lista")


func _verify_soldier_freed() -> void:
	_check(not is_instance_valid(_soldier), "el soldado muerto se liberó de la escena")


func _finish() -> void:
	_check(Engine.time_scale == 1.0, "time_scale vuelve a 1.0 al final de la prueba")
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
