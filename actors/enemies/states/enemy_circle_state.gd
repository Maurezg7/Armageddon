class_name EnemyCircleState
extends EnemyState
## Sin ficha de ataque: se acerca al anillo de espera y circula alrededor del MECA sin atacar.
## Pide ficha al Director; apenas la recibe pasa a Chase.

func enter(_msg: Dictionary = {}) -> void:
	enemy.queue_for_token()


func physics_update(delta: float) -> void:
	var data := enemy.data
	if enemy.target == null or enemy.director == null:
		_decelerate(delta)
		return
	if enemy.has_token:
		machine.transition_to(&"Chase")
		return
	var distance_sq := enemy.flat_distance_sq_to_target()
	if distance_sq > data.aggro_range * data.aggro_range:
		_decelerate(delta)
		return
	enemy.queue_for_token()
	var dir := enemy.flat_direction_to_target()
	enemy.turn_toward(dir, delta)
	var wait := enemy.director.data.wait_distance
	var tolerance := enemy.director.data.wait_tolerance
	var dist := sqrt(distance_sq)
	var goal := Vector3.ZERO
	if dist > wait + tolerance:
		goal = dir * data.move_speed
	elif dist < wait - tolerance:
		goal = -dir * data.move_speed * 0.6
	else:
		goal = Vector3(-dir.z, 0.0, dir.x) * enemy.circle_sign * data.move_speed * data.circle_speed_ratio
	enemy.move_velocity.x = move_toward(enemy.move_velocity.x, goal.x, data.acceleration * delta)
	enemy.move_velocity.z = move_toward(enemy.move_velocity.z, goal.z, data.acceleration * delta)


func _decelerate(delta: float) -> void:
	var rate := enemy.data.acceleration * delta
	enemy.move_velocity.x = move_toward(enemy.move_velocity.x, 0.0, rate)
	enemy.move_velocity.z = move_toward(enemy.move_velocity.z, 0.0, rate)
