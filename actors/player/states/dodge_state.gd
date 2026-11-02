class_name DodgeState
extends PlayerState
## Esquiva con frames de invulnerabilidad. Sin input de dirección, da un paso atrás.
## Duración, velocidad, i-frames y cooldown viven en data/player/reaction.tres.

var _time := 0.0
var _direction := Vector3.ZERO
var _ready_at_msec := 0


func can_enter() -> bool:
	return Time.get_ticks_msec() >= _ready_at_msec


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	var input_dir := player.get_move_input()
	if input_dir.length_squared() > 0.01:
		_direction = input_dir.normalized()
		player.face_direction(_direction)
	else:
		_direction = player.global_basis.z
	player.hurtbox.invulnerable = true


func exit() -> void:
	player.hurtbox.invulnerable = false
	_ready_at_msec = Time.get_ticks_msec() + int(player.reaction.dodge_cooldown * 1000.0)


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= player.reaction.dodge_invulnerable_time:
		player.hurtbox.invulnerable = false
	var progress := clampf(_time / player.reaction.dodge_duration, 0.0, 1.0)
	var current_speed := player.reaction.dodge_speed * lerpf(1.0, 0.3, progress)
	player.apply_gravity(delta)
	player.velocity.x = _direction.x * current_speed
	player.velocity.z = _direction.z * current_speed
	player.move_and_slide()
	if _time >= player.reaction.dodge_duration:
		machine.transition_to(&"Move")
