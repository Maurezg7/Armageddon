class_name Hangar
extends SubViewportContainer
## Vista previa del mismo GLB que se instancia al iniciar la misión.

var _stage: SubViewport
var _camera: Camera3D
var _asset: PackedScene
var _model: Node3D
var _motion: ActorMotion
var _angle := 0.0
var _manual := false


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
	_camera = camera
	_stage.add_child(camera)
	camera.position = Vector3(-1.65, 1.7, -5.2)
	camera.look_at(Vector3(0, 1.18, 0))
	camera.fov = 33
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(.79,.84,.97)
	environment.ambient_light_energy = .48
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.05
	environment.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("#7a91b4")
	sky.sky_horizon_color = Color("#d0d5df")
	sky.ground_horizon_color = Color("#645347")
	sky.ground_bottom_color = Color("#121921")
	environment.sky.sky_material = sky
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	camera.environment = environment
	_light(Vector3(-38, 144, 0), Color("#fff1dc"), 1.75)
	_light(Vector3(-14, -123, 0), Color("#84caff"), .68)
	_light(Vector3(-26, -43, 0), Color("#ebb478"), 2.25)


func _light(angles: Vector3, color: Color, energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = angles
	light.light_color = color
	light.light_energy = energy
	_stage.add_child(light)


func display(spec: MechaData, height := 2.36) -> void:
	if _asset == spec.avatar:
		return
	_asset = spec.avatar
	_manual = false
	_angle = 0.0
	var ratio := height / 2.36
	_camera.position = Vector3(-1.65, 1.7, -5.62) * ratio
	_camera.look_at(Vector3(0, height*.5, 0))
	if _model != null:
		_model.free()
	_model = spec.avatar.instantiate() as Node3D
	_stage.add_child(_model)
	FieldMaterials.armor(_model)
	_motion = ActorMotion.new(_model)
	if _motion.animator.has_animation(&"hover"):
		_motion.play(&"hover")


func _process(_delta: float) -> void:
	if _model != null and is_visible_in_tree():
		_model.rotation.y = _angle if _manual else sin(Time.get_ticks_msec() * 0.00055) * .24


func rotate_preview(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) and is_instance_valid(_model):
		_angle = _model.rotation.y + event.relative.x * .014
		_manual = true
		_model.rotation.y = _angle
