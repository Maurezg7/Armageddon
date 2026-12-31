class_name ExecuteState
extends PlayerState
## Ejecución de un enemigo debilitado: MECA invulnerable, golpe final, cura y Gracia.
## msg: {"target": AIEnemy}

var _time := 0.0
var _target: AIEnemy
var _done := false


func enter(msg: Dictionary = {}) -> void:
	_target = msg.get("target")
	_time = 0.0
	_done = false
	player.velocity = Vector3.ZERO
	player.set_invulnerable(true)
	var to_target := _target.global_position - player.global_position
	to_target.y = 0.0
	if to_target.length_squared() > 0.01:
		player.face_direction(to_target.normalized())
		player.global_position = _target.global_position - to_target.normalized() * 1.3


func exit() -> void:
	player.set_invulnerable(false)


func physics_update(delta: float) -> void:
	_time += delta
	player.apply_gravity(delta)
	player.move_and_slide()
	if not _done and _time >= player.skills.execute_time * 0.55:
		_done = true
		if is_instance_valid(_target) and not _target.health.is_dead():
			EventBus.damage_dealt.emit(_target.global_position + Vector3.UP, _target.health.current, true)
			_target.health.take_damage(_target.health.current, player)
			EventBus.hitstop_requested.emit(0.12)
			EventBus.camera_shake_requested.emit(0.25, 0.25)
			player.health.heal(player.skills.execute_heal)
			player.add_grace(player.skills.execute_grace)
	if _time >= player.skills.execute_time:
		machine.transition_to(&"Move")
