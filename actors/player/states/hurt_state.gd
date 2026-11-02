class_name HurtState
extends PlayerState
## Aturdimiento al recibir un golpe. Empuja al MECA, da invulnerabilidad breve
## y permite cancelar con esquiva pasado `dodge_cancel_time`.
## msg: {"knockback": Vector3} velocidad horizontal inicial del empuje.

var _time := 0.0
var _push := Vector3.ZERO


func enter(msg: Dictionary = {}) -> void:
	_time = 0.0
	_push = msg.get("knockback", Vector3.ZERO)
	_push.y = 0.0
	player.hurtbox.invulnerable = true
	EventBus.hitstop_requested.emit(player.reaction.hurt_hitstop)
	EventBus.camera_shake_requested.emit(player.reaction.hurt_shake, 0.25)


func exit() -> void:
	player.hurtbox.invulnerable = false


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= player.reaction.invulnerable_time:
		player.hurtbox.invulnerable = false
	_push = _push.move_toward(Vector3.ZERO, player.reaction.knockback_friction * delta)
	player.apply_gravity(delta)
	player.velocity.x = _push.x
	player.velocity.z = _push.z
	player.move_and_slide()
	if _time >= player.reaction.stagger_time:
		machine.transition_to(&"Move")


func handle_input(event: InputEvent) -> void:
	if not player.is_input_enabled():
		return
	if _time >= player.reaction.dodge_cancel_time:
		try_start_dodge(event)
