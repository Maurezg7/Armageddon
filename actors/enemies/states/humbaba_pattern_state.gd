class_name HumbabaPatternState
extends EnemyState
## Espera entre ataques de Humbaba. En las pausas cortas avanza despacio hacia el MECA;
## en la pausa larga del final del ciclo se queda quieto. Al agotarse la pausa lanza el
## siguiente paso del ciclo. No pide ficha al Director.

var _left := 0.0
var _walk := true


func enter(_msg: Dictionary = {}) -> void:
	var boss := enemy as Humbaba
	_left = boss.pending_pause
	_walk = not boss.pending_long
	if boss.pending_long:
		boss.move_velocity = Vector3.ZERO
		boss.motion.play(&"brace", _left, true)
		boss.long_pause_started.emit(_left)


func physics_update(delta: float) -> void:
	var boss := enemy as Humbaba
	var data := boss.data
	if boss.target == null or not boss.has_pattern() \
			or boss.flat_distance_sq_to_target() > data.aggro_range * data.aggro_range:
		_move(boss, Vector3.ZERO, delta)
		return
	var goal := Vector3.ZERO
	if _walk:
		var dir := boss.flat_direction_to_target()
		boss.turn_toward(dir, delta)
		var distance := sqrt(boss.flat_distance_sq_to_target())
		if boss is RealmGuardian:
			goal = boss.footwork.guardian_goal(boss as RealmGuardian, dir, distance, _left)
		elif distance > data.stop_distance:
			var side := Vector3(-dir.z, 0, dir.x) * boss.circle_sign
			if data.signature != null:
				goal = boss.footwork.pursuit(boss, dir, distance)
			else:
				goal = (dir + side * (.26 if boss.step_index == 1 else -.14)).normalized() * data.move_speed
	_move(boss, goal, delta)
	_left -= delta
	if _left <= 0.0 and not boss.footwork.navigating_air():
		if boss.can_use_signature(boss.flat_distance_sq_to_target()):
			machine.transition_to(&"GuardianArt")
			return
		if boss is RealmGuardian and (boss as RealmGuardian).has_art_ready():
			machine.transition_to(&"GuardianArt")
			return
		machine.transition_to(&"Attack", {"attack": boss.begin_step()})


func _move(boss: Humbaba, goal: Vector3, delta: float) -> void:
	boss.footwork.steer(boss, goal, delta)
