class_name Hangar
extends SubViewportContainer
## Vista previa del mismo GLB que se instancia al iniciar la misión.

var _stage: SubViewport
var _model: Node3D
var _motion: ActorMotion


func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage = SubViewport.new()
	_stage.own_world_3d = true
	_stage.transparent_bg = true
	_stage.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_stage.msaa_3d = Viewport.MSAA_2X
	add_child(_stage)
	var camera := Camera3D.new()
	_stage.add_child(camera)
	camera.position = Vector3(-1.65, 1.7, -5.2)
	camera.look_at(Vector3(0, 1.18, 0))
	camera.fov = 33
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(.79,.84,.97)
	environment.ambient_light_energy = .68
	camera.environment = environment
	_light(Vector3(-38, 144, 0), Color("#fff1dc"), 1.42)
	_light(Vector3(-26, -43, 0), Color("#ebb478"), 2.25)


func _light(angles: Vector3, color: Color, energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = angles
	light.light_color = color
	light.light_energy = energy
	_stage.add_child(light)


func display(spec: MechaData) -> void:
	if _model != null:
		_model.free()
	_model = spec.avatar.instantiate() as Node3D
	_stage.add_child(_model)
	_motion = ActorMotion.new(_model)


func _process(_delta: float) -> void:
	if _model != null and is_visible_in_tree():
		_model.rotation.y = sin(Time.get_ticks_msec() * 0.00055) * .33
