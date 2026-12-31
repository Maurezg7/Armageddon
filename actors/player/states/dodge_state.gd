class_name DodgeState
extends PlayerState
## Esquiva con frames de invulnerabilidad. Sin input de dirección, da un paso atrás.
## Duración, velocidad, i-frames y cooldown viven en data/player/reaction.tres.

var _time := 0.0
var _parried := false
var _direction := Vector3.ZERO
var _ready_at_msec := 0
var _airborne := false


func can_enter() -> bool:
	return Time.get_ticks_msec() >= _ready_at_msec


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_parried = false
	_airborne = not player.is_on_floor()
	var input_dir := player.get_move_input()
	if input_dir.length_squared() > 0.01:
		_direction = input_dir.normalized()
		player.face_direction(_direction)
	else:
		_direction = player.global_basis.z
	player.set_invulnerable(true)


func exit() -> void:
	player.set_invulnerable(false)
	_ready_at_msec = Time.get_ticks_msec() + int(player.reaction.dodge_cooldown * 1000.0)


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= player.reaction.dodge_invulnerable_time:
		player.set_invulnerable(false)
	var progress := clampf(_time / player.reaction.dodge_duration, 0.0, 1.0)
	var current_speed := player.reaction.dodge_speed * lerpf(1.0, 0.3, progress)
	if _airborne:
		player.velocity.y = 0.0
	else:
		player.apply_gravity(delta)
	player.velocity.x = _direction.x * current_speed
	player.velocity.z = _direction.z * current_speed
	player.move_and_slide()
	if _time >= player.reaction.dodge_duration:
		if player.is_on_floor():
			machine.transition_to(&"Move")
		else:
			machine.transition_to(&"Air", {"keep_charges": _airborne})


## Cancelar el dash con salto conserva el impulso (la base de las piruetas).
func handle_input(event: InputEvent) -> void:
	if not player.is_input_enabled() or not event.is_action_pressed(&"jump"):
		return
	var momentum := _direction * player.reaction.dodge_speed * player.mobility.dash_jump_carry
	if player.is_on_floor():
		machine.transition_to(&"Air", {"jump": player.mobility.jump_velocity, "momentum": momentum})


func consume_parry() -> bool:
	if _parried or _time > player.reaction.parry_window:
		return false
	_parried = true
	return true
