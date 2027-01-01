class_name EnemyChaseState
extends EnemyState
## Con ficha de ataque: se acerca al MECA y, al tener un ataque en rango, lo inicia.
## Si el MECA está dañado (umbral en EnemyData) va a su posición de flanqueo en vez de ir de frente
## y solo ataca una vez fuera del arco frontal. Si el Director revoca la ficha vuelve a circular.

func exit() -> void:
	enemy.is_flanking = false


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
	enemy.is_flanking = enemy.should_flank()
	var can_strike := true
	if enemy.is_flanking:
		can_strike = enemy.angle_from_player_front() >= data.flank_min_attack_angle_deg
	if can_strike and enemy.can_attack() and not enemy.footwork.navigating_air():
		if enemy.can_use_signature(distance_sq):
			machine.transition_to(&"GuardianArt")
			return
		var attack := enemy.pick_attack(distance_sq)
		if attack != null:
			machine.transition_to(&"Attack", {"attack": attack})
			return
	if not enemy.can_attack() and distance_sq < 16.0 and not enemy.is_flanking:
		var side := Vector3(-dir.z, 0, dir.x) * enemy.flank_side
		_accelerate((side * .42 - dir * .6) * data.move_speed, delta)
	elif enemy.is_flanking:
		_move_to_flank_slot(delta)
	elif distance_sq > data.stop_distance * data.stop_distance:
		_accelerate(enemy.footwork.pursuit(enemy, dir, sqrt(distance_sq)), delta)
	else:
		_decelerate(delta)


func _move_to_flank_slot(delta: float) -> void:
	var to_slot := enemy.flank_slot() - enemy.global_position
	to_slot.y = 0.0
	if to_slot.length_squared() > 0.25:
		_accelerate(to_slot.normalized() * enemy.data.move_speed, delta)
	else:
		_decelerate(delta)


func _accelerate(goal: Vector3, delta: float) -> void:
	enemy.footwork.steer(enemy, goal, delta)


func _decelerate(delta: float) -> void:
	_accelerate(Vector3.ZERO, delta)
