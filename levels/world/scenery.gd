class_name Scenery
extends Node3D
## Decorado de Neo-Babylon generado por código: no tiene colisión ni toca la jugabilidad.
## Las piezas repetidas usan MultiMesh para no sumar draw calls.

@export var seed_value := 7
@export var environment: WorldEnvironment

var _rng := RandomNumberGenerator.new()
var _braziers: Array[OmniLight3D] = []
var _clock := 0.0


func _ready() -> void:
	_rng.seed = seed_value
	_setup_atmosphere()
	_build_colonnade()
	_build_gardens()
	_build_babel()
	_build_hermon()
	_build_moon()
	_build_braziers()
	_build_embers()


func _process(delta: float) -> void:
	_clock += delta
	for i in _braziers.size():
		_braziers[i].light_energy = 2.0 + sin(_clock * 9.0 + i * 1.7) * 0.25 + sin(_clock * 23.0 + i) * 0.15


func _setup_atmosphere() -> void:
	var env := environment.environment
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.05
	env.fog_density = 0.006
	env.fog_sky_affect = 0.25
	env.fog_light_color = Color(0.17, 0.09, 0.16)
	# Ambiente frío y contraluz azul: separa al MECA y a los gigantes del fondo rojo.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34, 0.37, 0.55)
	env.ambient_light_energy = 0.75
	var sky := env.sky.sky_material as ProceduralSkyMaterial
	sky.sky_top_color = Color(0.025, 0.03, 0.09)
	sky.sky_horizon_color = Color(0.42, 0.13, 0.14)
	sky.ground_horizon_color = Color(0.2, 0.08, 0.1)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color(0.45, 0.62, 1.0)
	fill.light_energy = 0.55
	fill.rotation_degrees = Vector3(-28, 145, 0)
	add_child(fill)


## Doce columnas por lado (las doce tribus) fuera de los muros.
func _build_colonnade() -> void:
	var shaft: Array[Transform3D] = []
	var cap: Array[Transform3D] = []
	for i in 12:
		var t := -33.0 + i * 6.0
		for at: Vector3 in [Vector3(t, 0, -34), Vector3(t, 0, 34), Vector3(-34, 0, t), Vector3(34, 0, t)]:
			var height := _rng.randf_range(7.0, 13.0)
			shaft.append(Transform3D(Basis().scaled(Vector3(1, height, 1)), at + Vector3.UP * height * 0.5))
			cap.append(Transform3D(Basis(), at + Vector3.UP * (height + 0.35)))
	var column := CylinderMesh.new()
	column.top_radius = 0.75
	column.bottom_radius = 0.95
	column.height = 1.0
	column.radial_segments = 10
	_multimesh(column, _stone(Color(0.26, 0.19, 0.15)), shaft)
	var capital := BoxMesh.new()
	capital.size = Vector3(2.2, 0.7, 2.2)
	_multimesh(capital, _stone(Color(0.55, 0.4, 0.16)), cap)


## Terrazas de los jardines colgantes: formas orgánicas sobre geometría recta.
func _build_gardens() -> void:
	var leaves: Array[Transform3D] = []
	var terrace := BoxMesh.new()
	terrace.size = Vector3(14, 1.4, 6)
	var slabs: Array[Transform3D] = []
	for side: float in [-1.0, 1.0]:
		for level in 3:
			var at := Vector3(side * (42.0 + level * 4.0), 3.0 + level * 4.5, -6.0)
			slabs.append(Transform3D(Basis(Vector3.UP, PI * 0.5), at))
			for end: float in [-5.5, 5.5]:
				var pier := BoxMesh.new()
				pier.size = Vector3(1.6, at.y, 1.6)
				_single(pier, _stone(Color(0.22, 0.16, 0.13)), Vector3(at.x, at.y * 0.5, at.z + end))
			for i in 40:
				var offset := Vector3(_rng.randf_range(-3, 3), _rng.randf_range(-1.6, 1.2), _rng.randf_range(-7, 7))
				var size := _rng.randf_range(0.4, 1.1)
				leaves.append(Transform3D(Basis().scaled(Vector3(size, size * 1.6, size)), at + offset))
	_multimesh(terrace, _stone(Color(0.3, 0.22, 0.16)), slabs)
	var leaf := SphereMesh.new()
	leaf.radial_segments = 6
	leaf.rings = 3
	_multimesh(leaf, _stone(Color(0.12, 0.22, 0.11)), leaves)


## La torre de Babel inconclusa: siete niveles.
func _build_babel() -> void:
	for level in 7:
		var width := 40.0 - level * 4.6
		var tier := CylinderMesh.new()
		tier.top_radius = width * 0.46
		tier.bottom_radius = width * 0.5
		tier.height = 7.0
		tier.radial_segments = 8
		_single(tier, _stone(Color(0.2, 0.12, 0.1)), Vector3(0, 3.5 + level * 7.0, -105))
		var band := TorusMesh.new()
		band.inner_radius = width * 0.455
		band.outer_radius = width * 0.475
		_single(band, _glow(Color(0.95, 0.45, 0.12), 1.4), Vector3(0, 7.0 + level * 7.0, -105))


func _build_hermon() -> void:
	for i in 9:
		var peak := CylinderMesh.new()
		peak.top_radius = 0.5
		peak.bottom_radius = _rng.randf_range(22.0, 36.0)
		peak.height = _rng.randf_range(24.0, 50.0)
		peak.radial_segments = 7
		var x := -160.0 + i * 40.0
		_single(peak, _stone(Color(0.09, 0.05, 0.06)), Vector3(x, peak.height * 0.4, _rng.randf_range(-185.0, -160.0)))


## Luna de sangre del sexto sello.
func _build_moon() -> void:
	var moon := SphereMesh.new()
	moon.radius = 11.0
	moon.height = 22.0
	var material := _glow(Color(0.85, 0.2, 0.08), 1.6)
	material.disable_fog = true
	_single(moon, material, Vector3(-75, 72, -150))


func _build_braziers() -> void:
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.7
	bowl.bottom_radius = 0.3
	bowl.height = 1.2
	var flame := SphereMesh.new()
	flame.radius = 0.38
	flame.height = 1.1
	for at: Vector3 in [Vector3(-12, 0, -28), Vector3(12, 0, -28), Vector3(-28, 0, 0), Vector3(28, 0, 0), Vector3(-12, 0, 28), Vector3(12, 0, 28)]:
		_single(bowl, _stone(Color(0.3, 0.2, 0.09)), at + Vector3.UP * 0.6)
		_single(flame, _glow(Color(1.0, 0.5, 0.1), 3.0), at + Vector3.UP * 1.55)
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.55, 0.2)
		light.omni_range = 11.0
		light.position = at + Vector3.UP * 2.2
		add_child(light)
		_braziers.append(light)


func _build_embers() -> void:
	var embers := CPUParticles3D.new()
	var spark := BoxMesh.new()
	spark.size = Vector3(0.07, 0.07, 0.07)
	spark.material = _glow(Color(1.0, 0.5, 0.15), 2.5)
	embers.mesh = spark
	embers.amount = 160
	embers.lifetime = 9.0
	embers.preprocess = 9.0
	embers.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	embers.emission_box_extents = Vector3(30, 0.5, 30)
	embers.direction = Vector3.UP
	embers.spread = 25.0
	embers.gravity = Vector3(0.15, 0.1, 0.0)
	embers.initial_velocity_min = 0.3
	embers.initial_velocity_max = 1.1
	add_child(embers)


func _single(mesh: Mesh, material: Material, at: Vector3) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _multimesh(mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _stone(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var material := _stone(color)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material
