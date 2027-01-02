class_name AirState
extends PlayerState
## En el aire: control aéreo, doble salto, rebote en pared, dash y caída demoledora.
## msg: {"jump": float} velocidad vertical inicial · {"momentum": Vector3} impulso horizontal.

const AIR_CUT: AttackData = preload("res://data/attacks/light_1.tres")
var flight_left := 0.0
var hits_left := 0
var slash_left := 0.0
var air_jumps_left := 0
var air_dashes_left := 0


func enter(msg: Dictionary = {}) -> void:
	# Las cargas solo se recargan al despegar, no al volver de un dash aéreo.
	if not msg.get("keep_charges", false):
		hits_left = player.mobility.aerial_hits
		air_jumps_left = player.mobility.air_jumps
		air_dashes_left = player.mobility.air_dashes
	if msg.has("jump"):
		player.velocity.y = msg["jump"]
	if msg.has("momentum"):
		var momentum: Vector3 = msg["momentum"]
		player.velocity.x = momentum.x
		player.velocity.z = momentum.z

	if msg.has("jump"):
		var running := Vector2(player.velocity.x, player.velocity.z).length() > player.move_speed * 0.68
		_start_flight(&"vault" if running else &"jump")


func _start_flight(clip: StringName) -> void:
	# La animación termina antes del contacto. El movimiento físico conserva su trayectoria.
	flight_left = 1.92 * player.velocity.y / player.gravity
	if player.motion != null:
		player.motion.play(clip, flight_left, true)


func physics_update(delta: float) -> void:
	flight_left = maxf(0.0, flight_left - delta)
	if slash_left > 0.0:
		var active_until := player.mobility.aerial_interval - AIR_CUT.active
		var was_active := slash_left > active_until
		slash_left = maxf(0.0, slash_left - delta)
		if was_active and slash_left <= active_until:
			player.hitbox.deactivate()
	player.apply_gravity(delta)
	var dir := player.get_move_input()
	if dir.length_squared() > 0.01:
		# Sin input se conserva el impulso: es lo que permite las piruetas largas.
		var target := dir * player.move_speed * player.get_speed_multiplier()
		var horizontal := Vector3(player.velocity.x, 0.0, player.velocity.z)
		if horizontal.length() > target.length():
			target = dir.normalized() * horizontal.length()
		player.velocity.x = move_toward(player.velocity.x, target.x, player.mobility.air_acceleration * delta)
		player.velocity.z = move_toward(player.velocity.z, target.z, player.mobility.air_acceleration * delta)
		player.turn_toward(dir.normalized(), delta)
	player.move_and_slide()
	if player.is_on_ceiling():
		flight_left = 0.0
	if player.is_on_floor() and player.velocity.y <= 0.0:
		machine.transition_to(&"Move")


func handle_input(event: InputEvent) -> void:
	if not player.is_input_enabled():
		return
	if slash_left <= 0.0 and try_discipline(event, true):
		return
	if event.is_action_pressed(&"jump"):
		try_air_jump()
	elif event.is_action_pressed(&"attack_light"):
		try_aerial_cut()
	elif event.is_action_pressed(&"attack_heavy"):
		machine.transition_to(&"Plunge")
	elif event.is_action_pressed(&"dodge"):
		try_air_dash()
	else:
		try_divine(event)


## Rebote en pared (no gasta saltos) o, si no hay pared, doble salto.
func try_air_jump() -> bool:
	var mobility := player.mobility
	if player.is_on_wall_only():
		var normal := player.get_wall_normal()
		player.velocity = normal * mobility.wall_jump_push
		player.velocity.y = mobility.wall_jump_velocity
		player.face_direction(Vector3(normal.x, 0.0, normal.z).normalized())
		_start_flight(&"wall_jump")
		Soundscape.cue(&"Dodge", 1.12)
		# La pared devuelve el dash: permite encadenar rebote, dash y rebote.
		air_dashes_left = mobility.air_dashes
		return true
	if air_jumps_left <= 0:
		return false
	air_jumps_left -= 1
	player.velocity.y = mobility.double_jump_velocity
	_start_flight(&"double_jump")
	Soundscape.cue(&"Air", 1.18)
	return true


func try_air_dash() -> bool:
	var dodge := machine.get_state(&"Dodge") as DodgeState
	if air_dashes_left <= 0 or not dodge.can_enter():
		return false
	air_dashes_left -= 1
	machine.transition_to(&"Dodge")
	return true


func try_aerial_cut() -> bool:
	if slash_left > 0.0 or hits_left <= 0:
		return false
	Soundscape.mecha_attack(player, "aerial_cut_%d" % hits_left)
	flight_left = 0.0
	hits_left -= 1
	slash_left = player.mobility.aerial_interval
	player.velocity.y = maxf(player.velocity.y, player.mobility.aerial_lift)
	player.hitbox.activate(AIR_CUT)
	player.hitbox.damage *= player.attack_multiplier
	if player.motion != null:
		player.motion.play(&"light_1" if hits_left % 2 == 0 else &"light_2", slash_left, true)
	return true


func exit() -> void:
	flight_left = 0.0
	if slash_left > 0.0:
		player.hitbox.deactivate()
	slash_left = 0.0
