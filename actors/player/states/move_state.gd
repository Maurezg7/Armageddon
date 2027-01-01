class_name MoveState
extends PlayerState
## Idle + correr. Desde acá se inician los ataques y la esquiva.

func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	var dir := player.get_move_input()
	var has_input := dir.length_squared() > 0.01
	var target := dir * player.move_speed * player.get_speed_multiplier()
	var rate := player.acceleration if has_input else player.deceleration
	player.velocity.x = move_toward(player.velocity.x, target.x, rate * delta)
	player.velocity.z = move_toward(player.velocity.z, target.z, rate * delta)
	if has_input:
		player.turn_toward(dir.normalized(), delta)
	player.move_and_slide()
	# Caída desde una cornisa: conserva el doble salto y el dash.
	if not player.is_on_floor() and player.velocity.y < -4.0:
		machine.transition_to(&"Air")


func handle_input(event: InputEvent) -> void:
	if not player.is_input_enabled():
		return
	if try_discipline(event):
		return
	if event.is_action_pressed(&"attack_light"):
		if player.relay != null and player.relay.power.id == "merlin":
			machine.transition_to(&"Lance",{"art":-1})
			return
		var running := Vector2(player.velocity.x, player.velocity.z).length() > player.move_speed * 0.68
		machine.transition_to(&"Attack", {"attack_id": &"light_1", "rush": running})
	elif event.is_action_pressed(&"attack_heavy"):
		machine.transition_to(&"Attack", {"attack_id": &"heavy_1"})
	elif not try_start_jump(event) and not try_divine(event):
		try_start_dodge(event)
