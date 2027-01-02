class_name GuardianArtState
extends EnemyState
## La huella y el volumen de daño usan la misma transformación, fija desde el aviso.
const RUNE := preload("res://shaders/guardian_rune.gdshader")

class Stroke:
	var missile: Node3D
	var marker: MeshInstance3D
	var hit: Hitbox
	var material: ShaderMaterial
	var impact: float
	var armed := false
	var finished := false

var art: GuardianArt
var strokes: Array[Stroke] = []
var _field: Node3D
var _elapsed := 0.0
var _end := 0.0
var _landed := false
var _veiled := false
var _aim := Vector3.ZERO
var _step := Vector3.ZERO
var _jumped := false
var _home_yaw := 0.0
var _shot_origin := Vector3.ZERO


func enter(_msg: Dictionary = {}) -> void:
	var boss := enemy as RealmGuardian
	if boss != null:
		art = (boss.data as OgData).arts[boss.phase - 1]
		boss.art_pending = false
	else:
		art = enemy.data.signature
		enemy.signature_ready = false
	if enemy is Humbaba:
		var officer := enemy as Humbaba
		officer.pending_long = false
		officer.pending_pause = art.recovery
	enemy.move_velocity = Vector3.ZERO
	_veiled = art.effect == &"veil" and DisplayServer.get_name() != "headless"
	_jumped = false
	_home_yaw = enemy.visual.rotation.y
	_shot_origin = enemy.global_position + Vector3.UP * enemy.visual.position.y * 1.45
	_elapsed = 0.0
	_end = 0.0
	_landed = false
	_field = Node3D.new()
	_field.top_level = true
	enemy.add_child(_field)
	var at := enemy.target.global_position
	var probe := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.2, at + Vector3.DOWN * 80.0, Layers.WORLD)
	var floor_hit := enemy.get_world_3d().direct_space_state.intersect_ray(probe)
	at.y = floor_hit.position.y if not floor_hit.is_empty() else 0.0
	_aim = enemy.flat_direction_to_target()
	if _aim == Vector3.ZERO:
		_aim = enemy.forward()
	var yaw := atan2(-_aim.x,-_aim.z)
	_field.global_transform = Transform3D(Basis(Vector3.UP, yaw), at)
	var distance := sqrt(enemy.flat_distance_sq_to_target())
	var advance := minf(art.travel.x, maxf(0,distance - enemy.data.stop_distance*.7))
	_step = _aim * advance + _aim.cross(Vector3.UP) * art.travel.y
	for mark in art.strokes:
		_add_stroke(mark)
	if art.effect == &"echo":
		# El primer daño recibido prepara otra pareja para la siguiente invocación.
		var officer := enemy as Humbaba
		if officer.echo_pending:
			for side in [-1,1]:
				_add_stroke(Vector4(art.size.x * side, -art.size.z * .56, -side*45, .73))
			officer.echo_pending = false
	enemy.motion.play(art.clip, 0.0, true)
	enemy.motion.animator.speed_scale = .4 / art.warning
	Soundscape.cue(&"Warning", .73 if enemy is Humbaba else .42)
	if enemy is Humbaba:
		var hint := art.hint
		if hint.is_empty():
			hint = "Saltá la onda" if art.size.y < 1.0 else "Salí de las marcas"
		EventBus.guardian_art.emit(art.title, hint)


func _move(delta: float) -> void:
	var t := clampf(_elapsed / art.warning,0,1)
	enemy.turn_toward(_aim,delta)
	var flight := art.travel.z
	if flight > 0 and not _jumped and _elapsed >= art.warning-flight:
		_jumped = true
		if enemy.is_on_floor():
			enemy.velocity.y = enemy.gravity * flight * .5
	# Curva de velocidad con integral unitaria. La colisión del cuerpo limita el avance.
	var start := .44 if art.clip == &"charge" else .08
	var progress := clampf((t-start)/(1.0-start),0,1)
	var rate := 6.0*progress*(1-progress) / (art.warning*(1.0-start))
	enemy.move_velocity = _step * rate
	var angle := deg_to_rad(art.travel.w)
	if absf(angle) >= PI:
		# Cerrar la vuelta sobre la guardia evita un salto de pose al aterrizar.
		var arc := angle*smoothstep(.2,.88,t)
		arc += (signf(angle)*TAU-angle)*smoothstep(.74,1.0,t)
		enemy.visual.rotation.y = _home_yaw + arc
	else:
		enemy.visual.rotation.y = _home_yaw - angle*.46*sin(t*PI)
	if _veiled:
		enemy.visual.get_child(0).position.y = -enemy.visual.position.y * (1.0 + sin(PI*t)*1.45)
	# Conservar las escamas, el rostro y las armas legibles durante el aviso.
	enemy.set_telegraph(.056*t*t,art.tint)


func _add_stroke(mark: Vector4) -> void:
	var s := Stroke.new()
	s.impact = art.warning + mark.w
	_end = maxf(_end, s.impact + art.active)
	var pivot := Node3D.new()
	_field.add_child(pivot)
	pivot.position = Vector3(mark.x, 0.0, mark.y)
	pivot.rotation.y = deg_to_rad(mark.z)
	var plane := PlaneMesh.new()
	plane.size = Vector2(art.size.x, art.size.z)
	s.material = ShaderMaterial.new()
	s.material.shader = RUNE
	s.material.set_shader_parameter(&"meters", plane.size)
	s.material.set_shader_parameter(&"tint", RealmEffect.color(art))
	s.marker = MeshInstance3D.new()
	s.marker.mesh = plane
	s.marker.position.y = 0.07
	s.marker.material_override = s.material
	s.marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(s.marker)
	s.hit = Hitbox.new()
	s.hit.source = enemy
	s.hit.collision_layer = 0
	s.hit.collision_mask = Layers.PLAYER_HURTBOX
	s.hit.broadcast_feedback = false
	var shape := CollisionShape3D.new()
	shape.name = &"CollisionShape3D"
	shape.shape = BoxShape3D.new()
	s.hit.add_child(shape)
	var fx := MeshInstance3D.new()
	fx.name = &"SwingFx"
	fx.mesh = BoxMesh.new()
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(art.tint, .18 if art.visual != &"" else .43)
	fx.material_override = glow
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.hit.add_child(fx)
	pivot.add_child(s.hit)
	if art.visual == &"shot" and DisplayServer.get_name() != "headless":
		s.missile = RealmEffect.missile(pivot,art)
		s.missile.hide()
	if art.effect == &"echo" and mark.w > 0 and DisplayServer.get_name() != "headless":
		RealmEffect.echo(pivot,enemy,art,s.impact)
	strokes.append(s)


func physics_update(delta: float) -> void:
	_elapsed += delta
	if _elapsed < art.warning:
		_move(delta)
	elif not _landed:
		enemy.move_velocity = Vector3.ZERO
		enemy.set_telegraph(0,art.tint)
		enemy.visual.rotation.y = _home_yaw
		if _veiled:
			enemy.visual.get_child(0).position.y = -enemy.visual.position.y
		if art.effect == &"mend":
			_mend_ally()
	for s in strokes:
		if s.finished:
			continue
		if _elapsed < s.impact:
			s.material.set_shader_parameter(&"charge", _elapsed / s.impact)
			if s.missile != null and s.impact - _elapsed < .56:
				var p := 1.0 - (s.impact-_elapsed)/.56
				var end := s.marker.global_position + Vector3.UP*.55
				s.missile.show()
				s.missile.global_position = _shot_origin.lerp(end,p) + Vector3.UP*5*p*(1-p)
				s.missile.look_at(end,Vector3.RIGHT if absf(end.x-_shot_origin.x)<.001 else Vector3.UP)
		elif not s.armed:
			s.armed = true
			if s.missile != null:
				s.missile.hide()
			if not _landed:
				_landed = true
				enemy.motion.animator.speed_scale = 0.6 / maxf(0.4, _end - art.warning)
				if art.effect == &"expose":
					enemy.mark_left = maxf(enemy.mark_left,art.recovery + _end - art.warning)
					enemy.set_mark(true)
			s.material.set_shader_parameter(&"charge", 1.0)
			if art.visual == &"shot":
				var ray := PhysicsRayQueryParameters3D.create(_shot_origin,s.marker.global_position+Vector3.UP*.7,Layers.WORLD)
				if not enemy.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
					s.marker.hide()
					s.finished = true
					continue
			Soundscape.enemy_attack(enemy, art.title, enemy is Humbaba)
			RealmEffect.impact(s.marker.get_parent(),art)
			s.hit.configure(art.damage, art.push, 0, 0, enemy is Humbaba, Vector3.UP * art.size.y / 2.0, art.size, art.slow, art.slow_time)
		elif _elapsed >= s.impact + art.active:
			s.hit.deactivate()
			s.marker.hide()
			s.finished = true
	var recovery := 0.0 if enemy is Humbaba else art.recovery
	if _elapsed >= _end + recovery:
		machine.transition_to(enemy.state_after_attack())
		return


func _mend_ally() -> void:
	if enemy.director == null:
		return
	var ally: AIEnemy
	var lowest := 1.0
	for other in enemy.director.enemies:
		if other == enemy or other.health.is_dead() or other is Humbaba:
			continue
		if enemy.global_position.distance_squared_to(other.global_position) > art.reach*art.reach:
			continue
		var ratio := other.health.current / other.health.max_health
		if ratio < lowest:
			ally = other
			lowest = ratio
	if ally != null:
		ally.health.heal(art.damage)
		Shockwave.spawn(enemy.get_parent(),ally.global_position,1.5,art.tint)


func exit() -> void:
	for s in strokes:
		s.hit.deactivate()
	strokes.clear()
	_field.hide()
	_field.queue_free()
	if _veiled:
		enemy.visual.get_child(0).position.y = -enemy.visual.position.y
	enemy.move_velocity = Vector3.ZERO
	enemy.visual.rotation.y = _home_yaw
	enemy.set_telegraph(0,art.tint)
	if enemy is Humbaba:
		EventBus.guardian_art.emit("", "")
	else:
		enemy.release_token()
		enemy.attack_ready_at_msec = Time.get_ticks_msec() + int(enemy.data.attack_cooldown * 1000.0)
