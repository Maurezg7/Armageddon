class_name CampaignHazard
extends Node3D
## Peligro diegético de arena. Usa el mismo Hitbox/Hurtbox del resto del combate.
enum Phase { WAIT, WARNING, ACTIVE }
var data: HazardData
var waves: WaveDirector
var phase := Phase.WAIT
var _remaining := 0.0
var _count := 0
var _center := Vector3.ZERO
var _size := Vector3.ZERO
var _marker: MeshInstance3D
var _marker_material: StandardMaterial3D
var _label: Label3D
var _hitbox: Hitbox
var _guardian_casting := false

func _ready() -> void:
	EventBus.guardian_art.connect(_on_guardian_art)
	_remaining = data.interval
	_marker = MeshInstance3D.new()
	_marker.mesh = PlaneMesh.new()
	_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marker_material = StandardMaterial3D.new()
	_marker_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_marker_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_marker_material.albedo_color = Color(1.0,0.4,0.08,0.40)
	_marker.material_override = _marker_material
	add_child(_marker)
	_marker.hide()
	_label = Label3D.new()
	_label.text = data.title
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.modulate = Color(1.0,0.87,0.48)
	_label.font_size = 36
	_label.pixel_size = 0.014
	_label.outline_size = 15
	add_child(_label)
	_label.hide()
	_hitbox = Hitbox.new()
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = Layers.PLAYER_HURTBOX
	_hitbox.broadcast_feedback = false
	_hitbox.source = _hitbox
	_hitbox.hit_landed.connect(_on_hazard_hit)
	var shape := CollisionShape3D.new()
	shape.name = &"CollisionShape3D"
	shape.shape = BoxShape3D.new()
	_hitbox.add_child(shape)
	var fx := MeshInstance3D.new()
	fx.name = &"SwingFx"
	fx.mesh = BoxMesh.new()
	var fx_mat := StandardMaterial3D.new()
	fx_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fx_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fx_mat.albedo_color = Color(1.0,0.33,0.06,0.23)
	fx.material_override = fx_mat
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hitbox.add_child(fx)
	add_child(_hitbox)

func _on_guardian_art(title: String, _hint: String) -> void:
	_guardian_casting = not title.is_empty()
	if _guardian_casting and phase != Phase.WAIT:
		_reset()

func _physics_process(delta: float) -> void:
	if _guardian_casting:
		return
	if waves.alive <= 0 or waves.player.health.is_dead():
		if phase != Phase.WAIT:
			_reset()
		return
	_remaining -= delta
	match phase:
		Phase.WAIT:
			if _remaining <= 0.0:
				begin_warning()
		Phase.WARNING:
			_marker_material.albedo_color.a = 0.32 + 0.24 * (1.0 - clampf(_remaining/data.warning_time,0.0,1.0))
			if _remaining <= 0.0:
				_hitbox.configure(data.damage,0.0,0.0,0.0,false,_center + Vector3.UP*data.height*0.5,_size,data.slow_multiplier,data.slow_time)
				_label.hide()
				phase = Phase.ACTIVE
				_remaining = data.active_time
		Phase.ACTIVE:
			if _remaining <= 0.0:
				_reset()

func begin_warning() -> void:
	# La zona NO sigue al jugador una vez aparece. El jugador puede salir o saltar.
	Soundscape.cue(&"Warning", 0.78)
	_center = waves.player.global_position
	_center.y = 0.0
	var foot := data.footprint
	if data.alternate_axis and _count % 2 == 1:
		foot = Vector2(foot.y,foot.x)
	_count += 1
	_size = Vector3(foot.x,data.height,foot.y)
	(_marker.mesh as PlaneMesh).size = foot
	_marker.position = _center + Vector3.UP*0.025
	_marker.show()
	_label.position = _center + Vector3.UP*1.7
	_label.show()
	phase = Phase.WARNING
	_remaining = data.warning_time

func _reset() -> void:
	_hitbox.deactivate()
	_marker.hide()
	_label.hide()
	phase = Phase.WAIT
	_remaining = data.interval

func _on_hazard_hit(zone: Hurtbox) -> void:
	if data.push_speed <= 0.0:
		return
	var player := zone.owner as Player
	if player == null or player.health.is_dead():
		return
	var direction := Vector3.RIGHT if _size.z > _size.x else Vector3.FORWARD
	if _count % 2 == 0:
		direction = -direction
	player.state_machine.transition_to(&"Hurt", {"knockback": direction * data.push_speed})
