class_name DeadState
extends PlayerState
## MECA destruido. Sin input; avisa por EventBus y el nivel se encarga del reinicio.
## Es un estado terminal: nunca transiciona a otro.

func enter(_msg: Dictionary = {}) -> void:
	player.hurtbox.invulnerable = true
	player.hitbox.deactivate()
	player.velocity.x = 0.0
	player.velocity.z = 0.0
	EventBus.camera_shake_requested.emit(player.reaction.death_shake, 0.5)
	EventBus.player_died.emit(player.reaction.restart_delay)


func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	player.velocity.x = move_toward(player.velocity.x, 0.0, 45.0 * delta)
	player.velocity.z = move_toward(player.velocity.z, 0.0, 45.0 * delta)
	player.move_and_slide()
