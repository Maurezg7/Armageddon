class_name EnemyChaseState
extends EnemyState
## Con ficha de ataque: se acerca al MECA y, al tener un ataque en rango, lo inicia.
## Si el Director le revoca la ficha vuelve a circular.

func physics_update(delta: float) -> void:
	var data := enemy.data
	if enemy.target == null:
		_decelerate(delta)
		return
	if not enemy.has_token:
		machine.transition_to(&"Circle")
		return
	var distance_sq := enemy.flat_distance_sq_to_target()
	var dir := enemy.flat_direction_to_target()
	enemy.turn_toward(dir, delta)
	if enemy.can_attack():
		var attack := enemy.pick_attack(distance_sq)
		if attack != null:
			machine.transition_to(&"Attack", {"attack": attack})
			return
	if distance_sq > data.stop_distance * data.stop_distance:
		var goal := dir * data.move_speed
		enemy.move_velocity.x = move_toward(enemy.move_velocity.x, goal.x, data.acceleration * delta)
		enemy.move_velocity.z = move_toward(enemy.move_velocity.z, goal.z, data.acceleration * delta)
	else:
		_decelerate(delta)


func _decelerate(delta: float) -> void:
	var rate := enemy.data.acceleration * delta
	enemy.move_velocity.x = move_toward(enemy.move_velocity.x, 0.0, rate)
	enemy.move_velocity.z = move_toward(enemy.move_velocity.z, 0.0, rate)
