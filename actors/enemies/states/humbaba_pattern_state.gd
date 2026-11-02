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
		if boss.flat_distance_sq_to_target() > data.stop_distance * data.stop_distance:
			goal = dir * data.move_speed
	_move(boss, goal, delta)
	_left -= delta
	if _left <= 0.0:
		machine.transition_to(&"Attack", {"attack": boss.begin_step()})


func _move(boss: Humbaba, goal: Vector3, delta: float) -> void:
	var rate := boss.data.acceleration * delta
	boss.move_velocity.x = move_toward(boss.move_velocity.x, goal.x, rate)
	boss.move_velocity.z = move_toward(boss.move_velocity.z, goal.z, rate)
