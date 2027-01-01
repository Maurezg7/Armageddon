class_name EnemyFootwork
extends RefCounted
## Movimiento en el espacio del objetivo. Sólo la IA solicita cambios de rumbo.
var clock := 0.0
var _avoid_left := 0.0
var _avoid_dir := Vector3.ZERO
var _bound_left := 0.0
var _bound_cooldown := 0.0
var _clip: StringName = &"idle"
var _hold := 0.0


func update(actor: AIEnemy, delta: float) -> void:
	clock += delta
	_avoid_left = maxf(0, _avoid_left - delta)
	_bound_cooldown = maxf(0, _bound_cooldown - delta)
	if _bound_left > 0.0:
		# Mantener la pose hasta tocar suelo, incluso al caer desde un desnivel.
		_bound_left = 0.0 if actor.is_on_floor() and actor.velocity.y <= 0 else maxf(.001, _bound_left - delta)
	_hold = maxf(0, _hold - delta)
	if actor.state_machine.current_state == null:
		return
	match actor.state_machine.current_state.name:
		&"Circle", &"Chase", &"Pattern":
			if actor is Humbaba and (actor as Humbaba).pending_long:
				return
			if _bound_left <= 0.0:
				_animate(actor)
		_:
			_bound_left = 0.0
			_hold = 0.0


func _animate(actor: AIEnemy) -> void:
	var local := actor.global_basis.transposed() * actor.get_real_velocity()
	var speed := Vector2(local.x, local.z).length()
	var scale := actor.visual.position.y / 1.2
	var next: StringName = &"idle"
	if speed > (0.23 if _clip == &"idle" else 0.13):
		if absf(local.x) > absf(local.z) * (0.78 if _clip in [&"strafe_r", &"strafe_l"] else 1.12):
			next = &"strafe_r" if local.x > 0 else &"strafe_l"
		elif local.z > 0:
			next = &"backstep"
		else:
			next = &"run" if speed > scale * (2.25 if _clip == &"run" else 2.7) else &"walk"
	if next != _clip and _hold <= 0.0:
		_clip = next
		_hold = 0.105
	actor.motion.play(_clip)
	var rate := 1.0
	match _clip:
		&"walk": rate = 1.5
		&"run": rate = 5.0
		&"backstep": rate = 1.4
		&"strafe_r", &"strafe_l": rate = 1.25
	actor.motion.animator.speed_scale = 1.0 if _clip == &"idle" else clampf(speed / (rate * scale), .35, 1.85)


func bound(actor: AIEnemy, height: float) -> bool:
	if _bound_cooldown > 0 or not actor.is_on_floor():
		return false
	actor.velocity.y = sqrt(2.0 * actor.gravity * height)
	_bound_left = 2.0 * actor.velocity.y / actor.gravity
	_bound_cooldown = _bound_left + 1.25
	actor.motion.play(&"bound", _bound_left, true)
	return true


func navigating_air() -> bool:
	return _bound_left > 0.0


func steer(actor: AIEnemy, goal: Vector3, delta: float) -> void:
	# La colisión con el escenario se distingue de un roce con otro soldado.
	if goal.length_squared() > 0.1:
		if _avoid_left <= 0 and actor.is_on_wall() and _bound_left <= 0:
			for i in actor.get_slide_collision_count():
				var collision := actor.get_slide_collision(i)
				if not collision.get_collider() is StaticBody3D:
					continue
				var normal := collision.get_normal()
				if absf(normal.y) > .25 or goal.dot(normal) >= -0.2:
					continue
				if actor.target != null and actor.target.global_position.y > actor.global_position.y + .65:
					if bound(actor, 3.2):
						break
				var tangent := Vector3(-normal.z, 0, normal.x)
				var along := goal.dot(tangent)
				var side := signf(along) if absf(along) > 0.35 else actor.circle_sign
				_avoid_dir = (tangent * side + normal * .18).normalized()
				_avoid_left = .52
				break
		if _avoid_left > 0:
			goal = _avoid_dir * goal.length()
	actor.move_velocity = actor.move_velocity.move_toward(goal, actor.data.acceleration * delta)


func pursuit(actor: AIEnemy, direction: Vector3, distance: float) -> Vector3:
	var side := Vector3(-direction.z, 0, direction.x) * actor.flank_side
	var angle := clampf((distance - 2.35) / 4.0, 0.0, 1.0)
	var speed := actor.data.move_speed
	var art := actor.data.signature
	if art != null:
		# El pie que conduce y la cadencia anticipan el siguiente ataque.
		var curve := art.travel.y * .31
		var tempo := clock * (2.4 + absf(art.travel.x) * .27)
		match art.clip:
			&"sweep":
				curve *= sin(tempo)
			&"charge":
				curve *= .35
				speed *= 1.17
			&"brace":
				curve += cos(tempo) * .55
			&"bound":
				speed *= 1.04 + .28 * sin(tempo)
			&"cleave":
				curve *= 1.0 if actor.signature_ready else -1.0
		return (direction + side * angle * curve).normalized() * speed
	if actor is Oni:
		var cloaked := (actor as Oni).is_cloaked()
		var curve := 1.12 if cloaked else 0.56
		return (direction + side * angle * curve).normalized() * speed * (1.26 if cloaked else 1.0)
	return (direction + side * angle * .28).normalized() * speed


func guardian_goal(boss: RealmGuardian, dir: Vector3, distance: float, remaining: float) -> Vector3:
	var profile := boss.data as OgData
	var side := Vector3(-dir.z, 0, dir.x) * boss.circle_sign
	var phase := float(boss.phase - 1)
	var orbit := profile.orbit
	var forward := clampf((distance - profile.spacing) / 2.4, -0.58, 1.0)
	var pace := 1.0
	match profile.motif:
		"crown":
			orbit *= 1.0 if boss.step_index % 2 == 0 else -1.0
			forward = maxf(0, forward)
		"storm":
			if distance > 7.0 and remaining > .78 and bound(boss, 1.75):
				Soundscape.cue(&"Dodge", .75)
			pace = 1.85 if navigating_air() else 1.12
		"serpent":
			orbit *= sin(clock * (3.4 + phase * .45))
		"forge":
			pace = 1.6 if distance > 7 else .80
			orbit *= signf(sin(clock * 1.6))
		"muspel":
			# Surtr cierra el paso y acelera durante la última arremetida.
			forward = maxf(forward, .23 if distance > 2.8 else -.15)
			orbit *= -.75 if boss.phase == 2 else .45
			pace = 1.55 if boss.phase == 3 and distance > 5.0 else .94
		"ice":
			if distance < 6.0 and remaining > .50:
				forward = -.72
				orbit *= -1.0
			else:
				pace = 1.35
		"mask":
			orbit *= 1.0 if boss.step_index % 2 == 0 else -1.0
			pace = 1.8 if remaining > .5 else .72
		"monsoon":
			var center := -boss.global_position
			center.y = 0.0
			orbit = clampf(center.dot(side) * .13, -.8, .8)
			forward = maxf(0.0, forward)
		"beast":
			if distance > 6.0 and remaining > .72:
				bound(boss, 1.25)
			pace = 2.0 if navigating_air() else 1.0
			forward = maxf(0.0, forward)
		"watcher":
			orbit *= -1.0 if boss.phase == 2 else 1.0
			if boss.phase == 3:
				orbit *= cos(clock * 3.0)
				pace = 1.35
	# Al terminar el paso queda quieto antes de levantar el arma.
	var settle := clampf(remaining / .23, 0.0, 1.0)
	var path := dir * forward + side * orbit * (1.0 + .12 * phase)
	return path.limit_length() * profile.move_speed * pace * settle
