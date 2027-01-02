class_name DistrictAtmosphere
extends RefCounted
## Luz principal, rebote y partículas de ambiente para los nueve reinos.

# Tintado de luz, rebote, partículas, altura solar, densidad de niebla y efecto.
const PROFILES := [
	["#ffcca1", "#9cb7d2", "#e8bd95", 34.0, .004, &"dust"],
	["#ffe1ad", "#a5bbb6", "#c6a77a", 27.0, .006, &"dust"],
	["#ffdfae", "#979fb7", "#d8b783", 46.0, .005, &"dust"],
	["#ffead6", "#a3c4e1", "#dcab74", 39.0, .004, &"embers"],
	["#ccdcff", "#a6cde8", "#e1ebf7", 24.0, .006, &"snow"],
	["#ffe0cf", "#b2badf", "#efa8bf", 31.0, .005, &"sakura"],
	["#d9e2d0", "#9cbfbe", "#9abcca", 40.0, .007, &"rain"],
	["#f9e5b3", "#a7c9bd", "#b4bc69", 48.0, .005, &"leaves"],
	["#ffb499", "#a4a8c8", "#e5ac93", 23.0, .007, &"embers"],
]


static func apply(world: Node3D, env: Environment, sun: DirectionalLight3D,
		bounce: DirectionalLight3D, index: int, interior: bool) -> void:
	var profile: Array = PROFILES[index / 3]
	var chapter := index % 3
	sun.light_color = Color(profile[0])
	sun.light_energy = (0.91 if index / 3 == 5 else 1.10) - .10 * chapter
	sun.rotation_degrees = Vector3(-float(profile[3]) + chapter * 6.0, -48 + (index % 9) * 15, 0)
	bounce.light_color = Color(profile[1])
	bounce.rotation_degrees = Vector3(-18, sun.rotation_degrees.y + 150, 0)
	bounce.light_energy = .23 + .04 * chapter
	env.ambient_light_color = bounce.light_color.lerp(Color.WHITE, .64)
	env.ambient_light_energy = .61 + .05 * chapter
	env.tonemap_exposure = .99 - .035 * chapter
	env.fog_density = float(profile[4]) + .0006 * chapter
	if interior:
		env.ambient_light_color = Color("#ccc6bf")
		env.fog_density = .003
	# Los efectos de ambiente no participan en el combate ni necesitan simulación en headless.
	if DisplayServer.get_name() != "headless":
		_weather(world, profile[5], Color(profile[2]), chapter, interior)


static func _weather(world: Node3D, kind: StringName, tint: Color, chapter: int, interior: bool) -> void:
	var field := CPUParticles3D.new()
	field.name = "DistrictWeather"
	field.position = Vector3(0, 8, -43 if interior else 0)
	field.amount = 100 if kind == &"rain" else (100 if kind == &"sakura" else 52)
	field.lifetime = 2.2 if kind == &"rain" else 8.0
	field.preprocess = field.lifetime
	field.local_coords = true
	field.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	field.emission_box_extents = Vector3(25, 7, 68 if interior else 27)
	field.direction = Vector3(.35, -.85, .12)
	field.spread = 27.0
	field.gravity = Vector3(0, -.18, 0)
	field.initial_velocity_min = .45
	field.initial_velocity_max = 1.2 + chapter * .2
	field.angular_velocity_min = -65.0
	field.angular_velocity_max = 65.0
	field.angle_max = 360.0
	var finish := StandardMaterial3D.new()
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	finish.albedo_color = tint
	var mesh := QuadMesh.new()
	match kind:
		&"sakura", &"leaves":
			# Malla ovalada por partícula, de doble cara para que se vea al girar.
			var petal := SphereMesh.new()
			petal.radial_segments = 6
			petal.rings = 3
			petal.radius = .088 if kind == &"sakura" else .065
			petal.height = .028
			petal.material = finish
			field.mesh = petal
		&"rain":
			field.gravity.y = -4.0
			field.direction = Vector3(.15, -1, 0)
			field.spread = 6.0
			field.initial_velocity_min = 6.0
			field.initial_velocity_max = 9.0
			field.angular_velocity_min = 0.0
			field.angular_velocity_max = 0.0
			field.angle_max = 0.0
			mesh.size = Vector2(.012, .22)
		_:
			mesh.size = Vector2(.038, .038) if kind == &"snow" else Vector2(.025, .025)
			if kind == &"embers":
				field.direction.y = .7
				field.gravity.y = -.03
	if field.mesh == null:
		finish.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mesh.material = finish
		field.mesh = mesh
	field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(field)
