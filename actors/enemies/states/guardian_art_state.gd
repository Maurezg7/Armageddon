class_name GuardianArtState
extends EnemyState
## La huella y el volumen de daño usan la misma transformación, fija desde el aviso.
const RUNE := preload("res://shaders/guardian_rune.gdshader")

class Stroke:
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


func enter(_msg: Dictionary = {}) -> void:
	var boss := enemy as RealmGuardian
	art = (boss.data as OgData).arts[boss.phase - 1]
	boss.art_pending = false
	boss.pending_long = false
	boss.pending_pause = art.recovery
	boss.move_velocity = Vector3.ZERO
	_elapsed = 0.0
	_end = 0.0
	_landed = false
	_field = Node3D.new()
	_field.top_level = true
	boss.add_child(_field)
	var at := boss.target.global_position
	var probe := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.2, at + Vector3.DOWN * 80.0, Layers.WORLD)
	var floor_hit := boss.get_world_3d().direct_space_state.intersect_ray(probe)
	at.y = floor_hit.position.y if not floor_hit.is_empty() else 0.0
	var aim := boss.flat_direction_to_target()
	_field.global_transform = Transform3D(Basis(Vector3.UP, atan2(-aim.x, -aim.z)), at)
	for mark: Vector4 in art.strokes:
		_add_stroke(mark)
	boss.motion.play(&"slam", 0.0, true)
	boss.motion.animator.speed_scale = 0.4 / art.warning
	Soundscape.cue(&"Warning", 0.73)
	var hint := "Saltá la onda" if art.size.y < 1.0 else "Salí de las marcas"
	EventBus.guardian_art.emit(art.title, hint)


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
	s.material.set_shader_parameter(&"tint", art.tint)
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
	glow.albedo_color = Color(art.tint, 0.43)
	fx.material_override = glow
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.hit.add_child(fx)
	pivot.add_child(s.hit)
	strokes.append(s)


func physics_update(delta: float) -> void:
	_elapsed += delta
	for s in strokes:
		if s.finished:
			continue
		if _elapsed < s.impact:
			s.material.set_shader_parameter(&"charge", _elapsed / s.impact)
		elif not s.armed:
			s.armed = true
			if not _landed:
				_landed = true
				enemy.motion.animator.speed_scale = 0.6 / maxf(0.4, _end - art.warning)
				Soundscape.cue(&"Hurt", 0.62)
			s.material.set_shader_parameter(&"charge", 1.0)
			s.hit.configure(art.damage, art.push, 0, 0, true, Vector3.UP * art.size.y / 2.0, art.size, art.slow, art.slow_time)
		elif _elapsed >= s.impact + art.active:
			s.hit.deactivate()
			s.marker.hide()
			s.finished = true
	if _elapsed >= _end:
		machine.transition_to(&"Pattern")
		return


func exit() -> void:
	for s in strokes:
		s.hit.deactivate()
	strokes.clear()
	_field.hide()
	_field.queue_free()
	EventBus.guardian_art.emit("", "")
