class_name DisciplineState
extends PlayerState
## El esqueleto gira alrededor de la cadera. El cuerpo físico mantiene el eje vertical.
var aerial := false
var elapsed := 0.0
var _direction := Vector3.ZERO
var _spec: MechaData
var _strike := 0
var _trail: StrikeTrail
var _blocked_above := false


func enter(msg: Dictionary = {}) -> void:
	_spec = player.mech
	aerial = msg.get("aerial", false)
	elapsed = 0.0
	_strike = 0
	_blocked_above = false
	player.form_left = _spec.form_cooldown
	player.form_used_air = true
	_direction = player.get_attack_direction()
	player.face_direction(_direction)
	player.hitbox.hit_landed.connect(_on_hit)
	if player.motion != null:
		_trail = StrikeTrail.new()
		player.add_child(_trail)
		_trail.setup(player, aerial)
		player.motion.play(&"aerial" if aerial else &"technique", _spec.form_time, true)
	Soundscape.cue(&"Dodge", 1.16 if aerial else 0.93)


func physics_update(delta: float) -> void:
	var t := elapsed / _spec.form_time
	elapsed += delta
	var end := minf(1.0, elapsed / _spec.form_time)
	var speed := _spec.travel / _spec.form_time * player.get_speed_multiplier()
	var v := _direction * speed
	# Diferencia exacta de la parábola entre dos fotogramas, incluso a baja frecuencia.
	var rise := 4.0 * _spec.form_height * (end - t) * (1.0 - end - t) / delta
	player.velocity = Vector3(v.x, minf(0.0, rise) if _blocked_above else rise, v.z)
	player.move_and_slide()
	_blocked_above = _blocked_above or player.is_on_ceiling()
	var first := 0.14 if _spec.form_effect == &"retreat" else 0.36
	if _strike == 0 and end >= first:
		_impact()
	elif _strike == 1 and end >= first + 0.18:
		player.hitbox.deactivate()
		_strike = 2
	elif _strike == 2 and _spec.form_effect == &"double" and end >= 0.66:
		_impact()
	elif _strike == 3 and end >= 0.83:
		player.hitbox.deactivate()
		_strike = 4
	if end >= 1.0:
		player.velocity.x *= 0.32
		player.velocity.z *= 0.32
		if player.is_on_floor():
			machine.transition_to(&"Move")
		else:
			machine.transition_to(&"Air", {"keep_charges": aerial})
		return


func _impact() -> void:
	_strike += 1
	var reach := 5.6 if _spec.form_effect == &"pierce" else 3.6
	var size := Vector3(_spec.form_width, 2.7, reach)
	var power := _spec.form_damage * player.attack_multiplier
	var push := 18.0 if _spec.form_effect in [&"repel", &"retreat"] else 3.5
	player.hitbox.configure(power, push, 0.04, 0.12, true, Vector3(0, 0.12, -reach * 0.38), size)
	if _trail != null:
		player.hitbox.get_node("SwingFx").hide()
	Soundscape.mecha_attack(player, "discipline_%d" % _strike, true)


func _on_hit(zone: Hurtbox) -> void:
	var foe := zone.owner as AIEnemy
	if _spec.form_effect == &"guard":
		player.shield_left = maxf(player.shield_left, 1.0)
		player.set_invulnerable(true)
	if foe == null or foe is Humbaba or foe.health.is_dead():
		return
	match _spec.form_effect:
		&"launch":
			foe.launch(10.5)
		&"pull":
			foe.push(foe.flat_direction_to_target() * 14.0)
		&"stun":
			foe.stun(0.85)


func exit() -> void:
	if is_instance_valid(_trail):
		_trail.hide()
		_trail.queue_free()
		_trail = null
	player.hitbox.deactivate()
	player.hitbox.hit_landed.disconnect(_on_hit)
