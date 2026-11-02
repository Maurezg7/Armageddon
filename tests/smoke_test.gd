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
var _slow_hp_before := 0.0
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
var _sweep: EnemyAttackData
var _slow_stub: Hitbox
var _slow_watch := false
var _slow_elapsed := 0.0
var _slow_expired_at := -1.0
var _speed_run := false
var _recording_dodge := false
var _dodge_samples: Array[float] = []
var _dodge_a: Array[float] = []
var _oni_a: Oni
var _oni_b: Oni
var _marker_seen := false
var _min_mult_during_sweep := 1.0
var _track_sweep_slow := false
var _cloak_step := 0
var _cloak_ticks := 0
var _cloak_alpha_ok := false
var _cloak_hittable := false
var _cloak_revealed_on_hit := false
var _recloaked := false
var _attack_revealed := false
var _attack_marker := false
var _aim: Array[AIEnemy] = []
var _aim_origin := Vector3(0.0, 0.1, 6.0)
var _aim_facing_after := 0.0
var _aim_expected := 0.0
var _aim_back_facing := Vector3.ZERO
var _lunge_track := false
var _lunge_min_dist := 99.0
var _aim_data_backup: AimAssistData
var _hitstop_t0 := -1
var _hitstop_seen_slow := false
var _hitstop_ms := -1
var _soldier_states := {}
var _player_stub: Hitbox
var _restart_requests := 0
var _boss: Humbaba
var _boss_clock := 0.0
var _boss_steps: Array[int] = []
var _boss_ids: Array[StringName] = []
var _boss_pauses: Array[float] = []
var _boss_pause_start := -1.0
var _boss_prev_state: StringName = &""
var _boss_long_window := false
var _boss_long_samples := 0
var _boss_long_violations := 0
var _boss_states := {}
var _boss_token_seen := false
var _boss_marker_seen := false
var _boss_state_before_hit: StringName = &""
var _boss_hp_before_hit := 0.0
var _tint_color_ok := false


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
	for node_name in ["Soldier1", "Soldier2", "Soldier3", "Soldier4", "Oni1", "Humbaba1"]:
		var extra := _level.get_node_or_null("Enemies/" + node_name)
		if extra != null:
			extra.free()


func _physics_process(delta: float) -> void:
	_frame += 1
	_tick_extras(delta)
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
		1345:
			_slow_first_hit()
		1348:
			_verify_slow_applied()
		1395:
			_slow_second_hit()
		1397:
			_verify_slow_not_stacked()
		1420:
			_start_speed_run()
		1445:
			_verify_slowed_speed()
		1525:
			_verify_slow_expired()
			_start_speed_run()
		1555:
			_verify_normal_speed()
		1565:
			_dodge_begin(false)
		1590:
			_dodge_end_a()
		1595:
			_dodge_begin(true)
		1598:
			_player.apply_slow(0.65, 1.5)
		1625:
			_verify_dodge_unaffected()
		1635:
			_spawn_onis()
		1638:
			_oni_sweep_begin()
		1645:
			_verify_oni_marker_and_pick()
		1775:
			_verify_oni_sweep()
		1780:
			_end_onis()
		1790:
			_verify_oni_cloak()
		1795:
			_aim_spawn()
		1800:
			_aim_verify_pure()
		1805:
			_aim_attack_with_input(&"move_forward")
		1810:
			_aim_verify_partial_turn()
		1840:
			_aim_attack_with_input(&"move_back")
		1842:
			_aim_verify_opposite_input()
		1880:
			_aim_cleanup_and_spawn_target()
		1885:
			_aim_lunge_run(1.8)
		1930:
			_aim_verify_stop(true)
			_aim_lunge_run(0.0)
		1975:
			_aim_verify_stop(false)
		1985:
			_boss_spawn()
		2030:
			_boss_hit_armor()
		2032:
			_boss_verify_armor()
		2420:
			_boss_verify_cycle()
		2430:
			_boss_verify_data()
			_slow_tint_apply()
		2432:
			_slow_tint_verify_on()
		2520:
			_slow_tint_verify_off()
		2540:
			_player.health.max_health = 200.0
			_player.health.reset()
			_hit_player(9999.0)
		2545:
			_verify_dead()
		2690:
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


func _tick_extras(delta: float) -> void:
	if _slow_watch:
		_slow_elapsed += delta
		if _slow_expired_at < 0.0 and _player.get_speed_multiplier() >= 1.0:
			_slow_expired_at = _slow_elapsed
	if _recording_dodge and _player_state() == &"Dodge":
		_dodge_samples.append(Vector2(_player.velocity.x, _player.velocity.z).length())
	if _oni_a != null and is_instance_valid(_oni_a) and _oni_a.ground_marker != null and _oni_a.ground_marker.visible:
		_marker_seen = true
	if _lunge_track and _aim.size() > 0:
		_lunge_min_dist = minf(_lunge_min_dist, Vector2(_aim[0].global_position.x - _player.global_position.x, _aim[0].global_position.z - _player.global_position.z).length())
	if _track_sweep_slow:
		_min_mult_during_sweep = minf(_min_mult_during_sweep, _player.get_speed_multiplier())
	if _oni_b != null and is_instance_valid(_oni_b):
		_step_cloak_sequence()
	if _boss != null and is_instance_valid(_boss):
		_tick_boss(delta)


func _tick_boss(delta: float) -> void:
	_boss_clock += delta
	var state := _boss.state_machine.current_state.name
	_boss_states[state] = true
	if state == &"Pattern" and _boss_prev_state != &"Pattern":
		_boss_pause_start = _boss_clock
	_boss_prev_state = state
	if _boss.has_token or _boss.wants_token or _director().holders.has(_boss):
		_boss_token_seen = true
	if _boss.ground_marker != null and _boss.ground_marker.visible:
		_boss_marker_seen = true
	if _boss_long_window:
		_boss_long_samples += 1
		if state != &"Pattern" or _boss.hitbox.monitoring:
			_boss_long_violations += 1


## Humbaba real, con el ciclo del .tres acelerado (mismo orden, tiempos cortos) y sin caminar.
func _boss_spawn() -> void:
	_reset_player_spot()
	var fast := (load("res://data/enemies/humbaba.tres") as HumbabaData).duplicate() as HumbabaData
	fast.move_speed = 0.0
	fast.opening_delay = 0.2
	fast.cycle_pause = 0.8
	var steps: Array[HumbabaStepData] = []
	for step in fast.steps:
		var s := step.duplicate() as HumbabaStepData
		s.attack = step.attack.duplicate() as EnemyAttackData
		s.attack.windup = 0.2
		s.attack.active = 0.05
		s.attack.recovery = 0.1
		s.pause_after = 0.15
		steps.append(s)
	fast.steps = steps
	_boss = (load("res://actors/enemies/nephilim_humbaba.tscn") as PackedScene).instantiate() as Humbaba
	_boss.data = fast
	_level.get_node("Enemies").add_child(_boss)
	_boss.global_position = _player.global_position + Vector3(0.0, 0.0, -20.0)
	_boss.step_started.connect(func(index: int, attack: EnemyAttackData) -> void:
		_boss_steps.append(index)
		_boss_ids.append(attack.id)
		_boss_pauses.append(_boss_clock - _boss_pause_start)
		_boss_long_window = false)
	_boss.long_pause_started.connect(func(_duration: float) -> void: _boss_long_window = true)


func _boss_hit_armor() -> void:
	_boss_state_before_hit = _boss.state_machine.current_state.name
	_boss_hp_before_hit = _boss.health.current
	_player_stub.damage = 5.0
	_boss.hurtbox.receive_hit(_player_stub)


func _boss_verify_armor() -> void:
	print("--- Humbaba: armadura")
	_check(_boss.health.current < _boss_hp_before_hit, "el golpe del MECA le quitó vida (%.0f -> %.0f)" % [_boss_hp_before_hit, _boss.health.current])
	_check(_boss.state_machine.current_state.name != &"Dead" and not _boss_states.has(&"Hurt"), "el golpe no lo aturde ni interrumpe el ciclo")
	_check(_boss.state_machine.get_node_or_null("Hurt") == null, "Humbaba no tiene estado Hurt")


func _boss_verify_cycle() -> void:
	print("--- Humbaba: ciclo fijo")
	var expected_ids: Array[StringName] = [&"humbaba_slam", &"humbaba_sweep", &"humbaba_stomp"]
	_check(_boss_steps.size() >= 6, "completó al menos dos ciclos (%d ataques)" % _boss_steps.size())
	var in_order := true
	for i in mini(_boss_steps.size(), 6):
		if _boss_steps[i] != i % 3 or _boss_ids[i] != expected_ids[i % 3]:
			in_order = false
	_check(in_order, "repite golpe vertical -> barrido -> pisotón en ese orden (índices %s)" % str(_boss_steps.slice(0, 6)))
	var long_gap := _boss_pauses[3] if _boss_pauses.size() > 3 else 0.0
	var short_max := maxf(_boss_pauses[1] if _boss_pauses.size() > 1 else 0.0, _boss_pauses[2] if _boss_pauses.size() > 2 else 0.0)
	_check(long_gap >= _boss.data.cycle_pause - 0.05, "la pausa larga del final del ciclo existe (%.2fs, datos %.2fs)" % [long_gap, (_boss.data as HumbabaData).cycle_pause])
	_check(long_gap > short_max + 0.3, "la pausa larga es bastante mayor que las cortas (%.2fs vs %.2fs)" % [long_gap, short_max])
	_check(_boss_long_samples >= 20, "la pausa larga se muestreó (%d ticks)" % _boss_long_samples)
	_check(_boss_long_violations == 0, "no ataca durante la pausa larga (%d violaciones)" % _boss_long_violations)
	_check(not _boss_token_seen, "nunca pidió ni tuvo ficha del Director")
	_check(not _boss_states.has(&"Circle") and not _boss_states.has(&"Chase"), "no usa Circle ni Chase (estados: %s)" % str(_boss_states.keys()))
	_check(_boss_marker_seen, "el telegrafiado muestra el marcador de suelo")
	_check(_director().enemies.has(_boss), "el Director lo registró (cuenta en el HUD y en el auto-apuntado)")
	_boss.free()
	_boss = null


func _boss_verify_data() -> void:
	print("--- Humbaba: datos reales")
	var d := load("res://data/enemies/humbaba.tres") as HumbabaData
	var ids: Array[StringName] = []
	var longest_pause := 0.0
	var min_windup := 99.0
	for i in d.steps.size():
		ids.append(d.steps[i].attack.id)
		min_windup = minf(min_windup, d.steps[i].attack.windup)
		if i < d.steps.size() - 1:
			longest_pause = maxf(longest_pause, d.steps[i].pause_after)
	_check(ids == [&"humbaba_slam", &"humbaba_sweep", &"humbaba_stomp"], "el .tres define golpe vertical, barrido, pisotón (%s)" % str(ids))
	_check(d.cycle_pause > longest_pause, "la pausa larga (%.1fs) supera a toda pausa corta (%.1fs)" % [d.cycle_pause, longest_pause])
	_check(min_windup >= 1.0, "telegrafiado largo: windup mínimo %.2fs (el soldado usa %.2fs)" % [min_windup, (load("res://data/enemy_attacks/soldier_slash.tres") as EnemyAttackData).windup])


func _slow_tint_apply() -> void:
	_reset_player_spot()
	_player.apply_slow(0.65, 0.8)


func _slow_tint_verify_on() -> void:
	print("--- Slow: indicador")
	var mesh := _player.get_node("Visual").get_child(0) as MeshInstance3D
	_check(_player.is_slow_tint_visible(), "con slow activo el MECA muestra el tinte")
	var overlay := mesh.material_overlay as StandardMaterial3D
	_check(overlay != null, "el tinte es un overlay sobre el modelo")
	var want := _player.reaction.slow_tint_color
	if overlay != null:
		_tint_color_ok = absf(overlay.albedo_color.r - want.r) < 0.01 and absf(overlay.albedo_color.b - want.b) < 0.01
	_check(_tint_color_ok, "el color del tinte viene de reaction.tres")


func _slow_tint_verify_off() -> void:
	var mesh := _player.get_node("Visual").get_child(0) as MeshInstance3D
	_check(_player.get_speed_multiplier() == 1.0, "el slow expiró")
	_check(not _player.is_slow_tint_visible() and mesh.material_overlay == null, "el tinte se apaga al expirar el slow")


func _sweep_data() -> EnemyAttackData:
	if _sweep == null:
		_sweep = load("res://data/enemy_attacks/oni_leg_sweep.tres") as EnemyAttackData
	return _sweep


func _reset_player_spot() -> void:
	_player.global_position = Vector3(0.0, 0.1, 6.0)
	_player.velocity = Vector3.ZERO


## Golpe con los valores del barrido del Oni (daño y slow incluidos), sin pasar por la física.
func _sweep_hit_player() -> bool:
	if _slow_stub == null:
		_slow_stub = _make_enemy_hitbox()
		_slow_stub.source = null
	var a := _sweep_data()
	_slow_stub.configure(a.damage, a.knockback, 0.0, 0.0, false, a.hitbox_offset, a.hitbox_size, a.on_hit_slow_multiplier, a.on_hit_slow_time)
	return _player.hurtbox.receive_hit(_slow_stub)


func _slow_first_hit() -> void:
	_reset_player_spot()
	_check(_player_state() == &"Move" and not _player.is_invulnerable(), "el MECA está listo para recibir el barrido")
	_check(_sweep_hit_player(), "el barrido conectó")


func _verify_slow_applied() -> void:
	print("--- Slow del barrido")
	var a := _sweep_data()
	_check(is_equal_approx(_player.get_speed_multiplier(), a.on_hit_slow_multiplier), "el barrido aplicó slow x%.2f (datos: x%.2f)" % [_player.get_speed_multiplier(), a.on_hit_slow_multiplier])
	_check(_player.get_slow_time_left() > a.on_hit_slow_time - 0.2 and _player.get_slow_time_left() <= a.on_hit_slow_time, "con la duración de los datos (%.2fs)" % _player.get_slow_time_left())


func _slow_second_hit() -> void:
	_slow_watch = true
	_slow_elapsed = 0.0
	_slow_expired_at = -1.0
	_check(_player.get_slow_time_left() > 0.0, "el slow del primer golpe seguía activo")
	_check(_sweep_hit_player(), "el segundo barrido conectó (ya sin i-frames)")


func _verify_slow_not_stacked() -> void:
	print("--- Slow: sin acumular")
	var a := _sweep_data()
	_check(is_equal_approx(_player.get_speed_multiplier(), a.on_hit_slow_multiplier), "el multiplicador no se acumuló (x%.3f, no x%.3f)" % [_player.get_speed_multiplier(), a.on_hit_slow_multiplier * a.on_hit_slow_multiplier])
	_check(_player.get_slow_time_left() > a.on_hit_slow_time - 0.2, "la duración se refrescó (%.2fs)" % _player.get_slow_time_left())


func _start_speed_run() -> void:
	_reset_player_spot()
	Input.action_press(&"move_forward")
	_speed_run = true


func _horizontal_speed() -> float:
	return Vector2(_player.velocity.x, _player.velocity.z).length()


func _verify_slowed_speed() -> void:
	print("--- Slow: velocidad")
	var expected := _player.move_speed * _sweep_data().on_hit_slow_multiplier
	_check(absf(_horizontal_speed() - expected) < 0.3, "con slow corre a %.2f m/s (esperado %.2f)" % [_horizontal_speed(), expected])
	Input.action_release(&"move_forward")


func _verify_slow_expired() -> void:
	print("--- Slow: expira")
	var a := _sweep_data()
	_check(_player.get_speed_multiplier() == 1.0, "el slow expiró")
	_check(_slow_expired_at > a.on_hit_slow_time - 0.1 and _slow_expired_at < a.on_hit_slow_time + 0.2, "tras %.2fs de juego desde el último golpe (datos: %.2fs)" % [_slow_expired_at, a.on_hit_slow_time])
	_slow_watch = false
	_reset_player_spot()


func _verify_normal_speed() -> void:
	_check(absf(_horizontal_speed() - _player.move_speed) < 0.3, "sin slow vuelve a correr a %.2f m/s" % _horizontal_speed())
	Input.action_release(&"move_forward")


func _dodge_begin(with_slow: bool) -> void:
	_reset_player_spot()
	_dodge_samples = []
	if with_slow:
		_player.apply_slow(0.65, 1.5)
	_player.state_machine.transition_to(&"Dodge")
	_recording_dodge = true


func _dodge_end_a() -> void:
	_recording_dodge = false
	_dodge_a = _dodge_samples.duplicate()


func _verify_dodge_unaffected() -> void:
	_recording_dodge = false
	print("--- Slow: la esquiva no se ve afectada")
	_check(_dodge_a.size() >= 10 and _dodge_samples.size() == _dodge_a.size(), "ambas esquivas duraron lo mismo (%d y %d ticks)" % [_dodge_a.size(), _dodge_samples.size()])
	var same := true
	for i in mini(_dodge_a.size(), _dodge_samples.size()):
		if absf(_dodge_a[i] - _dodge_samples[i]) > 0.01:
			same = false
	_check(same, "la velocidad tick a tick es idéntica con slow activo y con slow aplicado en plena esquiva")


func _spawn_onis() -> void:
	_reset_player_spot()
	var scene := load("res://actors/enemies/nephilim_oni.tscn") as PackedScene
	_oni_a = scene.instantiate() as Oni
	_oni_b = scene.instantiate() as Oni
	# B tiene un ciclo de camuflaje corto para poder probarlo sin esperar 20 s.
	var quick := (load("res://data/enemies/oni.tres") as OniData).duplicate() as OniData
	quick.cloak_interval = 0.4
	quick.cloak_duration = 1.2
	quick.reveal_on_hit_time = 0.5
	quick.fade_speed = 8.0
	_oni_b.data = quick
	_level.get_node("Enemies").add_child(_oni_a)
	_level.get_node("Enemies").add_child(_oni_b)
	_oni_a.global_position = Vector3(0.0, 0.1, 4.7)
	_oni_a.rotation.y = PI
	_oni_b.global_position = Vector3(20.0, 0.1, -20.0)
	# Nadie ataca solo: los ataques de la prueba se fuerzan.
	_oni_a.attack_ready_at_msec = Time.get_ticks_msec() + 3600000
	_oni_b.attack_ready_at_msec = Time.get_ticks_msec() + 3600000


func _oni_sweep_begin() -> void:
	_player.health.reset()
	_player.health.max_health = 100000.0
	_player.health.reset()
	_slow_hp_before = _player.health.current
	_track_sweep_slow = true
	_oni_a.state_machine.transition_to(&"Attack", {"attack": _sweep_data()})


func _verify_oni_marker_and_pick() -> void:
	print("--- Oni: marcador y elección por peso")
	var a := _sweep_data()
	_check(_marker_seen and _oni_a.ground_marker.visible, "el marcador del suelo se ve durante el windup")
	var mesh := _oni_a.ground_marker.mesh as BoxMesh
	_check(is_equal_approx(mesh.size.x, a.hitbox_size.x) and is_equal_approx(mesh.size.z, a.hitbox_size.z), "con la huella del hitbox (%.1f x %.1f)" % [mesh.size.x, mesh.size.z])
	_check(is_equal_approx(_oni_a.ground_marker.position.x, a.hitbox_offset.x) and is_equal_approx(_oni_a.ground_marker.position.z, a.hitbox_offset.z), "ubicado en el offset del hitbox")
	_check(a.telegraph_style == EnemyAttackData.TelegraphStyle.GROUND_MARKER, "el Oni usa marcador de suelo")
	var slash := load("res://data/enemy_attacks/soldier_slash.tres") as EnemyAttackData
	_check(slash.telegraph_style == EnemyAttackData.TelegraphStyle.GLOW, "el Soldado sigue usando brillo en el cuerpo")
	seed(7)
	var sweeps := 0
	var claws := 0
	for i in 600:
		var pick := _oni_a.pick_attack(2.25)
		if pick.id == &"oni_leg_sweep":
			sweeps += 1
		elif pick.id == &"oni_claw":
			claws += 1
	_check(claws > 0 and sweeps > claws * 1.5, "prioriza las piernas sin ser exclusivo (%d barridos, %d zarpazos)" % [sweeps, claws])
	var soldier := (load("res://actors/enemies/nephilim_soldier.tscn") as PackedScene).instantiate() as AIEnemy
	_level.get_node("Enemies").add_child(soldier)
	var only_slash := true
	for i in 30:
		if soldier.pick_attack(2.25).id != &"soldier_slash":
			only_slash = false
	soldier.free()
	_check(only_slash, "el Soldado siempre elige su único tajo")


func _verify_oni_sweep() -> void:
	print("--- Oni: el barrido conecta y aplica slow")
	var a := _sweep_data()
	_check(is_equal_approx(_slow_hp_before - _player.health.current, a.damage), "el barrido dañó al MECA una sola vez (%.1f de daño)" % (_slow_hp_before - _player.health.current))
	_track_sweep_slow = false
	_check(is_equal_approx(_min_mult_during_sweep, a.on_hit_slow_multiplier), "y le aplicó el slow de los datos (x%.2f)" % _min_mult_during_sweep)
	_check(not _oni_a.ground_marker.visible, "el marcador se apagó al terminar el ataque")


func _step_cloak_sequence() -> void:
	_cloak_ticks += 1
	match _cloak_step:
		0:
			if _oni_b.is_cloaked():
				_cloak_step = 1
		1:
			if _oni_b.current_alpha() <= 0.1:
				_cloak_alpha_ok = true
				var before := _oni_b.health.current
				_oni_b.hurtbox.receive_hit(_player_stub_for_cloak())
				_cloak_hittable = _oni_b.health.current < before
				_cloak_step = 2
		2:
			_cloak_revealed_on_hit = not _oni_b.is_cloaked()
			_cloak_step = 3
		3:
			if _oni_b.is_cloaked():
				_recloaked = true
				_oni_b.state_machine.transition_to(&"Attack", {"attack": _sweep_data()})
				_cloak_step = 4
		4:
			_attack_revealed = not _oni_b.is_cloaked()
			_attack_marker = _oni_b.ground_marker.visible
			_cloak_step = 5


func _player_stub_for_cloak() -> Hitbox:
	_player_stub.damage = 1.0
	return _player_stub


func _end_onis() -> void:
	for oni in [_oni_a, _oni_b]:
		if is_instance_valid(oni) and not oni.health.is_dead():
			oni.hurtbox.receive_hit(_kill_stub())


func _verify_oni_cloak() -> void:
	print("--- Oni: camuflaje y revelado")
	_check(_cloak_step >= 5, "la secuencia completa de camuflaje se ejecutó (paso %d, %d ticks)" % [_cloak_step, _cloak_ticks])
	_check(_cloak_alpha_ok, "camuflado se vuelve casi transparente")
	_check(_cloak_hittable, "camuflado sigue siendo golpeable")
	_check(_cloak_revealed_on_hit, "se revela al recibir un golpe")
	_check(_recloaked, "vuelve a camuflarse tras el revelado")
	_check(_attack_revealed, "se revela al empezar un ataque")
	_check(_attack_marker, "y su marcador de suelo se ve en ese momento")
	var director := _level.get_node("EnemyDirector") as EnemyDirector
	_check(not director.enemies.has(_oni_a) and not director.enemies.has(_oni_b), "los Onis muertos salieron del registro")
	_check(not _oni_a.has_token and not _oni_b.has_token, "y no conservan fichas")


## Soldado inmóvil (proceso desactivado) a `dist` metros del MECA, `angle_deg` a la izquierda (+) de -Z.
func _frozen_soldier(dist: float, angle_deg: float) -> AIEnemy:
	var e := (load("res://actors/enemies/nephilim_soldier.tscn") as PackedScene).instantiate() as AIEnemy
	_level.get_node("Enemies").add_child(e)
	e.global_position = _aim_origin + Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(angle_deg)) * dist
	e.process_mode = Node.PROCESS_MODE_DISABLED
	return e


func _aim_spawn() -> void:
	_reset_player_spot()
	_player.rotation = Vector3.ZERO
	_aim = [_frozen_soldier(4.0, 10.0), _frozen_soldier(2.0, -20.0), _frozen_soldier(3.0, 60.0), _frozen_soldier(3.0, 180.0)]


func _aim_verify_pure() -> void:
	print("--- Auto-apuntado: selección")
	var data := _player.aim_assist
	var a := _aim[0]
	var b := _aim[1]
	var c := _aim[2]
	var d := _aim[3]
	var all: Array[AIEnemy] = [a, b, c, d]
	_check(_director().enemies.has(a), "los soldados están en el registro del Director")
	_check(AimAssist.pick_target(_aim_origin, Vector3.FORWARD, all, data) == a, "elige el enemigo más alineado dentro del cono (10° gana a 20°)")
	var outside: Array[AIEnemy] = [c, d]
	_check(AimAssist.pick_target(_aim_origin, Vector3.FORWARD, outside, data) == null, "ignora los que están fuera del cono (60° y a la espalda)")
	var toward_c := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(60.0))
	_check(AimAssist.pick_target(_aim_origin, toward_c, outside, data) == c, "el cono sigue a la dirección de input (hacia c sí lo elige)")
	a.health.take_damage(99999.0, null)
	var with_dead: Array[AIEnemy] = [a, b]
	_check(AimAssist.pick_target(_aim_origin, Vector3.FORWARD, with_dead, data) == b, "no apunta a enemigos muertos")
	var far := _frozen_soldier(data.range + 3.0, 0.0)
	var only_far: Array[AIEnemy] = [far]
	_check(AimAssist.pick_target(_aim_origin, Vector3.FORWARD, only_far, data) == null, "ignora los que están fuera del rango")
	far.free()
	var in_front_of_player: Array[AIEnemy] = [b, c]
	_check(AimAssist.pick_target(_aim_origin, Vector3.BACK, in_front_of_player, data) == null, "con input opuesto (hacia atrás) no elige a los que quedan al frente, a su espalda")
	var behind_input: Array[AIEnemy] = [d]
	_check(AimAssist.pick_target(_aim_origin, Vector3.BACK, behind_input, data) == d, "y sí elige al que está en la dirección del input")
	# a murió: el registro ya lo sacó; los demás siguen.
	_check(not _director().enemies.has(a), "el registro no conserva al muerto")


func _aim_attack_with_input(action: StringName) -> void:
	_reset_player_spot()
	_player.rotation = Vector3.ZERO
	Input.action_press(action)
	_player.state_machine.transition_to(&"Attack", {"attack_id": &"light_1"})
	var f := -_player.global_basis.z
	if action == &"move_forward":
		var b := _aim[1]
		var to_b := b.global_position - _player.global_position
		to_b.y = 0.0
		_aim_facing_after = Vector3.FORWARD.signed_angle_to(f, Vector3.UP)
		_aim_expected = Vector3.FORWARD.signed_angle_to(to_b.normalized(), Vector3.UP) * _player.aim_assist.correction_strength
	else:
		_aim_back_facing = f
	Input.action_release(action)


func _aim_verify_partial_turn() -> void:
	print("--- Auto-apuntado: corrección parcial")
	var full := absf(rad_to_deg(_aim_expected / _player.aim_assist.correction_strength))
	_check(absf(rad_to_deg(_aim_facing_after - _aim_expected)) < 0.5, "giró %.1f° hacia el objetivo (esperado %.1f° = %.0f%% de %.1f°)" % [rad_to_deg(_aim_facing_after), rad_to_deg(_aim_expected), _player.aim_assist.correction_strength * 100.0, full])
	_check(absf(_aim_facing_after) > deg_to_rad(1.0) and absf(rad_to_deg(_aim_facing_after)) < full - 1.0, "es una corrección parcial: no es cero ni un snap")


func _aim_verify_opposite_input() -> void:
	print("--- Auto-apuntado: input opuesto")
	_check(_aim_back_facing.angle_to(Vector3.BACK) < deg_to_rad(1.0), "con input hacia atrás no gira hacia el enemigo que está al frente")


func _aim_cleanup_and_spawn_target() -> void:
	for e in _aim:
		if is_instance_valid(e) and not e.health.is_dead():
			e.health.take_damage(99999.0, null)
	_aim = [_frozen_soldier(2.2, 0.0)]
	_aim_data_backup = _player.aim_assist


func _aim_lunge_run(stop_distance: float) -> void:
	_reset_player_spot()
	_player.rotation = Vector3.ZERO
	var data := _aim_data_backup.duplicate() as AimAssistData
	data.stop_distance = stop_distance
	_player.aim_assist = data
	_lunge_min_dist = 99.0
	_lunge_track = true
	_player.state_machine.transition_to(&"Attack", {"attack_id": &"light_1"})


func _aim_verify_stop(with_stop: bool) -> void:
	_lunge_track = false
	if with_stop:
		print("--- Auto-apuntado: distancia mínima")
		var stop := _player.aim_assist.stop_distance
		_check(_lunge_min_dist >= stop - 0.05, "el avance frena a %.2f m del objetivo (mínimo %.2f m)" % [_lunge_min_dist, stop])
	else:
		_check(_lunge_min_dist < 1.6, "sin distancia mínima el mismo avance llega más cerca (%.2f m): el freno es el del dato" % _lunge_min_dist)
		_player.aim_assist = _aim_data_backup
		for e in _aim:
			if is_instance_valid(e):
				e.free()
		_aim.clear()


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
