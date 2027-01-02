class_name EnemyAttackState
extends EnemyState
## Ataque enemigo guiado por EnemyAttackData: telegrafiado (windup) -> golpe -> recuperación.
## msg: {"attack": EnemyAttackData}

var _attack: EnemyAttackData
var _time := 0.0
var _hit_active := false


func enter(msg: Dictionary = {}) -> void:
	_attack = msg.get("attack") as EnemyAttackData
	if _attack == null:
		push_error("EnemyAttackState: falta el ataque en el mensaje de entrada")
		machine.transition_to(enemy.state_after_attack())
		return
	_time = 0.0
	_hit_active = false
	enemy.move_velocity = Vector3.ZERO
	enemy._on_attack_started(_attack)
	Soundscape.cue(&"Warning")
	var clip := &"cleave"
	match _attack.id:
		&"oni_leg_sweep", &"humbaba_sweep":
			clip = &"sweep"
		&"og_charge":
			clip = &"charge"
		&"humbaba_slam":
			clip = &"slam"
		&"humbaba_stomp", &"og_quake":
			clip = &"stomp"
	enemy.motion.play(clip, 0.0, true)
	# El arma se alza en el 40% inicial y golpea en el 20% siguiente del clip.
	enemy.motion.animator.speed_scale = 0.4 / maxf(_attack.windup, 0.01)


func exit() -> void:
	enemy.hitbox.deactivate()
	enemy.set_telegraph(0.0, Color.BLACK)
	enemy.hide_ground_marker()
	_hit_active = false
	# Fin de Recover, aturdimiento o muerte: la ficha vuelve al Director.
	enemy.release_token()
	if _attack != null:
		enemy.attack_ready_at_msec = Time.get_ticks_msec() + int(enemy.data.attack_cooldown * 1000.0)


func physics_update(delta: float) -> void:
	_time += delta
	if _time < _attack.windup:
		if enemy.target != null and _time < _attack.windup * _attack.track_ratio:
			enemy.turn_toward(enemy.flat_direction_to_target(), delta)
		if _attack.telegraph_style == EnemyAttackData.TelegraphStyle.GROUND_MARKER:
			enemy.show_ground_marker(_attack, _time / _attack.windup)
		else:
			enemy.set_telegraph(_time / _attack.windup, _attack.telegraph_color)
	elif _time < _attack.strike_end():
		if not _hit_active:
			_hit_active = true
			Soundscape.enemy_attack(enemy, String(_attack.id), _attack.is_heavy)
			if enemy.data.signature != null and not enemy is Humbaba:
				enemy.signature_ready = true
			enemy.motion.animator.speed_scale = 0.2 / maxf(_attack.active, 0.01)
			enemy.set_telegraph(0.0, _attack.telegraph_color)
			enemy.hide_ground_marker()
			enemy.hitbox.configure(_attack.damage, _attack.knockback, 0.0, 0.0, _attack.is_heavy, _attack.hitbox_offset, _attack.hitbox_size, _attack.on_hit_slow_multiplier, _attack.on_hit_slow_time)
		var fwd := enemy.forward()
		enemy.move_velocity.x = fwd.x * _attack.lunge_speed
		enemy.move_velocity.z = fwd.z * _attack.lunge_speed
	else:
		if _hit_active:
			_hit_active = false
			enemy.motion.animator.speed_scale = 0.4 / maxf(_attack.recovery, 0.01)
			enemy.hitbox.deactivate()
		enemy.move_velocity = enemy.move_velocity.move_toward(Vector3.ZERO, 40.0 * delta)
	if _time >= _attack.total_time():
		machine.transition_to(enemy.state_after_attack())
