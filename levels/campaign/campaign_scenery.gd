class_name CampaignScenery
extends Node3D
## Escenografía modular con plataformas transitables y decoración exterior por frente.
var chapter: ChapterData
var _stone: StandardMaterial3D
var _accent: StandardMaterial3D
var _dark: StandardMaterial3D
var _boxes: Dictionary[Material, Array] = {}
var _rng := RandomNumberGenerator.new()

func configure(arena: Level, entry: ChapterData) -> void:
	chapter = entry
	_rng.seed = hash(chapter.id)
	_stone = _material(chapter.stone_color)
	_dark = _material(chapter.stone_color.darkened(0.55))
	_accent = _material(chapter.accent_color)
	_accent.emission_enabled = true
	_accent.emission = chapter.accent_color
	_accent.emission_energy_multiplier = 0.42
	var world := arena.get_node("WorldEnvironment") as WorldEnvironment
	var env := world.environment.duplicate() as Environment
	env.sky = env.sky.duplicate() as Sky
	env.sky.sky_material = env.sky.sky_material.duplicate() as Material
	var sky := env.sky.sky_material as ProceduralSkyMaterial
	sky.sky_top_color = chapter.sky_color
	sky.sky_horizon_color = chapter.horizon_color
	sky.ground_horizon_color = chapter.stone_color
	env.ambient_light_color = chapter.horizon_color.lightened(0.35)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.73
	env.fog_enabled = true
	env.fog_density = 0.003
	env.fog_light_color = chapter.horizon_color
	world.environment = env
	var sun := arena.get_node("Sun") as DirectionalLight3D
	sun.light_color = chapter.horizon_color.lightened(0.55)
	sun.light_energy = 1.05
	var ground := arena.get_node("Ground/Mesh") as MeshInstance3D
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/stone_field.gdshader")
	material.set_shader_parameter(&"base_color", chapter.stone_color)
	material.set_shader_parameter(&"inlay_color", chapter.accent_color)
	ground.material_override = material
	for mat: Material in [_dark, _stone, _accent]:
		var transforms: Array[Transform3D] = []
		_boxes[mat] = transforms
	_terrain(arena)
	for group_name: String in ["Walls", "Ziggurats"]:
		for body in arena.get_node(group_name).get_children():
			for node in body.get_children():
				if node is MeshInstance3D:
					(node as MeshInstance3D).material_override = _accent if node.name == &"Beacon" else _stone
				elif node is OmniLight3D:
					(node as OmniLight3D).light_color = chapter.accent_color
					(node as OmniLight3D).light_energy = 0.8

func _ready() -> void:
	_perimeter()
	# Far cliffs: one instanced batch instead of many independent draw calls.
	var cliff := CylinderMesh.new()
	cliff.top_radius = 0.1
	cliff.bottom_radius = 1.0
	cliff.height = 1.0
	cliff.radial_segments = 5
	var transforms: Array[Transform3D] = []
	for i in 26:
		var angle := TAU * float(i) / 26.0
		var height := _rng.randf_range(14.0, 41.0)
		var width := _rng.randf_range(9.0, 24.0)
		var pos := Vector3(sin(angle)*110.0, height*0.32-5.0, cos(angle)*110.0)
		transforms.append(Transform3D(Basis().scaled(Vector3(width,height,width)),pos))
	_batch(cliff, _dark, transforms)
	for side: float in [-1.0, 1.0]:
		for i in 5:
			var p := Vector3(side * 37, 0, -36 + i * 18)
			_column(p, 8.0 + i * 0.8)
	# Silueta propia de cada frente, deliberadamente más allá de la colisión.
	match chapter.landmark:
		"babel":
			for i in 7:
				_box(Vector3(46-i*5,6,35-i*4),Vector3(0,3+i*6,-76),_stone)
				_box(Vector3(46-i*5,0.45,35-i*4),Vector3(0,6+i*6,-76),_accent)
		"storm":
			for side: float in [-1.0,1.0]:
				for i in 5:
					_box(Vector3(4,18-i*2,3),Vector3(side*(8+i*5),9-i,-55),_stone,Vector3(0,0,side*(i*9+12)))
			_gate(Vector3(0,0,-53),18,18)
		"obelisk":
			for i in 5:
				var h := 18.0 + 4.0 * (2-absi(i-2))
				_column(Vector3((i-2)*13,0,-53),h)
				_cone(Vector3((i-2)*13,h+2,-53),2.6,4,_accent,4)
		"forge":
			for side: float in [-1.0,1.0]:
				for i in 4:
					_column(Vector3(side*(7+i*8),0,-46-i*4),16-i)
			_box(Vector3(37,4,8),Vector3(0,16,-57),_stone)
			_box(Vector3(15,11,12),Vector3(0,6,-70),_accent)
		"fjord":
			for i in 11:
				_cone(Vector3((i-5)*8,10,-58),9,20+float(i%3)*8,_stone,5)
			_box(Vector3(5,0.5,50),Vector3(0,0,-66),_accent,Vector3(0,24,0))
		"gates":
			for i in 4:
				_gate(Vector3(0,0,-43-i*13),20-i*3,12+i*3)
		"dam":
			for i in 7:
				_box(Vector3(6,13+float(i%2)*4,10),Vector3((i-3)*7.0,6,-58),_stone)
			_box(Vector3(49,2,8),Vector3(0,15,-58),_dark)
			for i in 6:
				_box(Vector3(1.1,8,0.4),Vector3((i-2.5)*8,7,-52.7),_accent)
		"terraces":
			for i in 5:
				_box(Vector3(52-i*8,5,29-i*4),Vector3(0,2.5+i*5,-65-i*2),_stone)
				_box(Vector3(52-i*8,0.28,1),Vector3(0,5+i*5,-50-i*4),_accent)
			for side: float in [-1.0,1.0]:
				_cone(Vector3(side*16,22,-65),4,14,_dark,6,Vector3(0,0,side*35))
		"hermon":
			for i in 12:
				var angle := TAU*float(i)/12
				_cone(Vector3(sin(angle)*19,14,-66+cos(angle)*11),3,28,_stone,6,Vector3(0,0,-sin(angle)*37))
			_gate(Vector3(0,0,-68),14,28)
			_box(Vector3(2,24,1),Vector3(0,16,-67),_accent)
	# Deck perimeter inlays: repeated columns and lamps without particles or local lights.
	for side: float in [-1.0,1.0]:
		for end: float in [-1.0,1.0]:
			_box(Vector3(6,0.23,0.7),Vector3(side*15,0.12,end*27),_accent)

	# Una sola malla instanciada por material. La colisión de cada plataforma es independiente.
	var cube := BoxMesh.new()
	for mat: Material in _boxes:
		_batch(cube, mat, _boxes[mat])
	_boxes.clear()


func _gate(p: Vector3, width: float, height: float) -> void:
	for side: float in [-1.0,1.0]:
		_box(Vector3(2.3,height,2.5),p+Vector3(side*width*0.5,height*0.5,0),_stone)
	_box(Vector3(width+6,2.1,3.5),p+Vector3(0,height,0),_dark)
	_box(Vector3(width+8,0.5,4),p+Vector3(0,height+1.3,0),_accent)

func _column(p: Vector3,height: float) -> void:
	_box(Vector3(3.2,0.8,3.2),p+Vector3.UP*0.4,_dark)
	_box(Vector3(1.9,height,1.9),p+Vector3.UP*height*0.5,_stone)
	_box(Vector3(3.2,0.6,3.2),p+Vector3.UP*height,_accent)

func _box(size: Vector3,p: Vector3,mat: Material,rot := Vector3.ZERO) -> void:
	var rotation := Basis.from_euler(rot * (PI / 180.0))
	_boxes[mat].append(Transform3D(rotation * Basis.from_scale(size), p))

func _cone(p: Vector3,radius: float,height: float,mat: Material,sides: int,rot := Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius*0.05
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	_piece(mesh,p,mat,rot)

func _piece(mesh: Mesh,p: Vector3,mat: Material,rot: Vector3) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = p
	node.rotation_degrees = rot
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _batch(mesh: Mesh,mat: Material,transforms: Array[Transform3D]) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	return mat


func _terrain(arena: Level) -> void:
	var corners := arena.get_node("Ziggurats")
	if not chapter.platforms.is_empty():
		for old in corners.get_children():
			old.free()
	for i in range(0, chapter.platforms.size(), 2):
		var size := chapter.platforms[i + 1]
		var at := chapter.platforms[i] + Vector3.UP * size.y * 0.5
		var body := StaticBody3D.new()
		body.position = at
		body.collision_mask = 0
		corners.add_child(body)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		_box(size, at, _stone)
		_box(Vector3(size.x+.05, .08, size.z+.05), at + Vector3.UP * (size.y*.5-.19), _accent)
		_box(Vector3(size.x+.10, .13, size.z+.10), at + Vector3.UP * (.08-size.y*.5), _dark)
		if chapter.landmark == "gates":
			_box(Vector3(1.12,.81,1.12), at+Vector3.UP*1.79, _accent)
			_cone(at+Vector3.UP*2.49,1.5,.68,_dark,4,Vector3(0,45,0))
		elif chapter.landmark == "hermon":
			_cone(at+Vector3.UP*1.48,.69,1.8,_accent,6)


func _perimeter() -> void:
	# Bandas de piedra, juntas y contrafuertes agrupados por material.
	var supports: Array[Transform3D] = []
	var inscriptions: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	for j in 4:
		var basis := Basis(Vector3.UP, j * PI * .5)
		for i in range(-5, 6):
			var p := Vector3(i*5.9,0,-31.13)
			var h := 5.5 if i%2 == 0 else 6.9
			supports.append(Transform3D(basis * Basis.from_scale(Vector3(2,h,2.3)), basis * (p+Vector3.UP*h*.5)))
			crowns.append(Transform3D(basis * Basis.from_scale(Vector3(2.6,.48,2.7)), basis * (p+Vector3.UP*h)))
			for k in 3:
				var dim := Vector3(.13, 2.85-k*.45, .12)
				inscriptions.append(Transform3D(basis * Basis.from_scale(dim), basis * (p+Vector3(.35*(k-1),h-1.8,1.16))))
			var span := Vector3(5.86,.2,.24)
			inscriptions.append(Transform3D(basis * Basis.from_scale(span),basis * (p+Vector3(0,3.9,1.19))))
	_boxes[_dark].append_array(supports)
	_boxes[_stone].append_array(crowns)
	_boxes[_accent].append_array(inscriptions)
