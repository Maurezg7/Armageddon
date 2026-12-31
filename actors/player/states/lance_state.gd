class_name LanceState
extends PlayerState
## Lanza de Belén: gesto corto y proyectil perforante hacia la dirección de apuntado.

var _time := 0.0
var _thrown := false
var _direction := Vector3.FORWARD


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_thrown = false
	player.spend_grace(player.skills.lance_cost)
	_direction = player.camera_rig.get_forward_flat()
	var target := player.find_aim_target(_direction)
	if target != null:
		var to_target := target.global_position - player.global_position
		to_target.y = 0.0
		_direction = to_target.normalized()
	player.face_direction(_direction)


func physics_update(delta: float) -> void:
	_time += delta
	player.velocity = Vector3.ZERO
	player.move_and_slide()
	if not _thrown and _time >= player.skills.lance_cast_time:
		_thrown = true
		MechaSkill.cast(player, _direction)
	if _time >= player.skills.lance_cast_time + player.skills.lance_recovery:
		if player.is_on_floor():
			machine.transition_to(&"Move")
		else:
			machine.transition_to(&"Air", {"keep_charges": true})
