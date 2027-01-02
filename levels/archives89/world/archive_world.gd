class_name ArchiveWorld
extends Node3D
## Escenarios modulares en metros. La decoración no crea cuerpos de física.
const ATLAS: ArchiveAtlas = preload("res://levels/archives89/world/routes.tres")
const FLOOR_SHADER := preload("res://levels/archives89/world/ground.gdshader")
const STRUCTURE := preload("res://levels/archives89/world/structure.gdshader")
const STEEL := preload("res://art/surfaces/steel.png")
const MINERAL := preload("res://art/surfaces/mineral.png")
const TIMBER := preload("res://art/surfaces/timber.png")
const CURRENT := preload("res://levels/archives89/world/current.gdshader")
const BOX := 0
const ROUND := 1
const CONE := 2
const GLOW := 3
const ROCK := 4
const SPHERE := 5
const WATER := 6
const LAVA := 7
const BOUGHS := 8
var stage: ArchiveStageMap
var spawn: Vector3
var objectives := PackedVector3Array()
var _index := 0
var _s: Color
var _a: Color
var _d: Color
var _l: Color
var _g: Color
var _rng := RandomNumberGenerator.new()
var _forms: Array[Array] = []
var _colors: Array[PackedColorArray] = []


func configure(index: int) -> void:
	assert(index >= 0 and index < ATLAS.stages.size())
	_index = index
	stage = ATLAS.stages[index]
	spawn = Vector3(stage.route[0].x, 0.08, stage.route[0].y)
	objectives.clear()
	for i in range(1, 4):
		objectives.append(Vector3(stage.route[i].x, 0.08, stage.route[i].y))
	_s = stage.masonry.darkened(.07)
	_d = _s.darkened(.56)
	_l = _s.lightened(.18)
	_a = stage.trim
	_g = stage.signal_color
	_rng.seed = hash(stage.stage_id)


func is_clear(at: Vector3, radius := 1.0) -> bool:
	var point := Vector2(at.x, at.z)
	if maxf(absf(at.x), absf(at.z)) + radius >= 30:
		return false
	for i in stage.cover.size():
		var block := stage.cover[i]
		var extent := stage.spans[i] * .5
		var gap := (point - Vector2(block.x, block.z)).abs() - extent
		if gap.max(Vector2.ZERO).length_squared() < radius * radius or maxf(gap.x, gap.y) <= 0:
			return false
	return true


func _ready() -> void:
	assert(stage != null, "Llamar a configure antes de montar ArchiveWorld")
	for i in BOUGHS + 1:
		_forms.append([])
		_colors.append(PackedColorArray())
	_lighting()
	_terrain()
	_horizon()
	_landmarks()
	_trim()
	_outskirts()
	_dress_edges()
	_flush()


func _lighting(interior := false) -> void:
	var arena := get_parent()
	var world := arena.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world == null:
		return
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = stage.zenith
	sky.sky_horizon_color = stage.horizon
	sky.ground_bottom_color = _d
	sky.ground_horizon_color = stage.horizon
	sky.sky_curve = .12
	sky.sky_energy_multiplier = .78
	var env := world.environment.duplicate() as Environment
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_sky_contribution = .08
	env.fog_enabled = true
	env.fog_light_color = stage.horizon.lerp(stage.zenith, .30).lerp(Color("#b8c5dd"),.23)
	world.environment = env
	var sun := arena.get_node("Sun") as DirectionalLight3D
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = .36
	sun.shadow_bias = .065
	sun.shadow_normal_bias = 1.15
	sun.directional_shadow_max_distance = 46.0
	sun.directional_shadow_blend_splits = true
	# Luz de rebote fría en las siluetas, sin otra pasada de sombras.
	var bounce := DirectionalLight3D.new()
	bounce.light_specular = .26
	add_child(bounce)
	DistrictAtmosphere.apply(self, env, sun, bounce, _index, interior)
	var surface := ShaderMaterial.new()
	surface.shader = FLOOR_SHADER
	surface.set_shader_parameter(&"surface_map",STEEL if _index in [0,19] else MINERAL)
	surface.set_shader_parameter(&"contact_map",FieldGeometry.contact_shade(stage))
	surface.set_shader_parameter(&"stone", _s)
	surface.set_shader_parameter(&"trim", _a)
	surface.set_shader_parameter(&"route", stage.route)
	surface.set_shader_parameter(&"style", _index)
	(arena.get_node("Ground/Mesh") as MeshInstance3D).material_override = surface
	# Se conserva la colisión de los cuatro muros del mapa base.
	var walls := arena.get_node("Walls") as Node3D
	walls.hide()
	# Los saltos encadenados pueden superar el muro clásico de cinco metros.
	# Ajustar sólo el proxy de esta instancia y dejar intactas las escenas antiguas.
	for wall in walls.get_children():
		var limit := wall.get_node("CollisionShape3D") as CollisionShape3D
		var shape := limit.shape.duplicate() as BoxShape3D
		shape.size.y = 24.0
		limit.shape = shape
		limit.position.y = 9.5


func _terrain() -> void:
	var barriers := StaticBody3D.new()
	barriers.name = "Cover"
	barriers.collision_layer = Layers.WORLD
	barriers.collision_mask = 0
	add_child(barriers)
	for i in stage.cover.size():
		var p := stage.cover[i]
		var span := stage.spans[i]
		var size := Vector3(span.x, p.y, span.y)
		var physics := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		physics.shape = shape
		physics.position = Vector3(p.x, p.y*.5, p.z)
		barriers.add_child(physics)
		var center := physics.position
		var h := size.y
		var at := Vector3(p.x, 0, p.z)
		if _index in [4,15,18] and h >= 5:
			_shape(ROCK, center, Vector3(span.x*.51,h,span.y*.51), _d)
			_tree(at, h*1.16, _index == 18)
		elif _index in [7,9,13,26] and h > 3:
			_column(at, h, span.x*.49)
		elif _index in [0,3,6,19,24] and h < 4:
			_crate(at, size)
		else:
			_box(center, size, _s)
			_box(at+Vector3.UP*(h-.16), Vector3(size.x+.08,.3,size.z+.08), _l)
			_box(at+Vector3.UP*(h*.22), Vector3(size.x+.04,.14,size.z+.04), _d)
			for j in maxi(1, int(size.x/1.7)):
				var offset := -.5*size.x+.35+float(j)*1.7
				_box(center+Vector3(offset,0,.5*size.z), Vector3(.07,h*.7,.06),_d)
			if _index in [1,16,25]:
				_box(center + Vector3(0,0,size.z*.5+.04), Vector3(.76,h*.8,.06), _a)
				_box(center + Vector3(0,h*.2,size.z*.5+.08), Vector3(.4,.4,.06),_l,Vector3(0,0,45))
	for side: float in [-1.,1.]:
		for j in 12:
			var x := j*5.0-27.5
			var h := 5.0 if _index in [0,1,5,8,13,16,17,19,20,25,26] else 2.25
			_box(Vector3(x,h*.5,side*30.45),Vector3(4.94,h,.90),_s)
			_box(Vector3(side*30.45,h*.5,x),Vector3(.90,h,4.94),_s)
			_box(Vector3(x,h,side*30.45),Vector3(4.96,.24,1.1),_a)
			_box(Vector3(side*30.45,h,x),Vector3(1.1,.24,4.96),_a)
			if h < 5.0:
				_box(Vector3(x,3.6,side*30.45),Vector3(.27,2.8,.3),_d)
				_box(Vector3(side*30.45,3.6,x),Vector3(.3,2.8,.27),_d)
		if _index not in [0,1,5,8,13,16,17,19,20,25,26]:
			for y: float in [3.2,4.8]:
				_box(Vector3(0,y,side*30.45),Vector3(60,.12,.14),_d)
				_box(Vector3(side*30.45,y,0),Vector3(.14,.12,60),_d)


func _horizon() -> void:
	if _index > 2:
		var ring := MeshInstance3D.new()
		ring.mesh = FieldGeometry.ridges(hash(stage.stage_id),_d,_index in [12,13,22,24,25,26])
		var rock := ShaderMaterial.new()
		rock.shader = STRUCTURE
		rock.set_shader_parameter(&"surface_map",MINERAL)
		rock.set_shader_parameter(&"frequency",.064)
		ring.material_override = rock
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)
		return
	for i in 42:
		var yaw := float(i)*TAU/42
		var depth := _rng.randf_range(65,116)
		var height := _rng.randf_range(14,47)
		var width := _rng.randf_range(9,23)
		var base := Vector3(sin(yaw)*depth,height*.45-3,cos(yaw)*depth)
		_box(base,Vector3(width,height,16),_d)
		_box(base+Vector3.UP*height*.53,Vector3(width*.7,4,10),_s)
		for j in 4:
			_box(base+Vector3.UP*(height*.45-j*1.6),Vector3(width+.1,.4,16.1),_s)


func _box(p: Vector3, size: Vector3, color: Color, rotation_deg := Vector3.ZERO) -> void:
	_shape(BOX,p,size,color,rotation_deg)


func _shape(kind: int, p: Vector3, size: Vector3, color: Color, rotation_deg := Vector3.ZERO) -> void:
	var basis3 := Basis.from_euler(rotation_deg * (PI/180.0)).scaled_local(size)
	_forms[kind].append(Transform3D(basis3,p))
	_colors[kind].append(color)


func _line(a: Vector3, b: Vector3, width: float, color: Color, kind := BOX) -> void:
	var diff := b-a
	var basis3 := Basis(Quaternion(Vector3.UP,diff.normalized())).scaled_local(Vector3(width,diff.length(),width))
	_forms[kind].append(Transform3D(basis3,(a+b)*.5))
	_colors[kind].append(color)


func _flush() -> void:
	for i in _forms.size():
		if _forms[i].is_empty():
			continue
		var primitive: Mesh
		if i == BOX:
			primitive = FieldGeometry.chamfered_box()
		elif i in [GLOW,WATER,LAVA]:
			primitive = BoxMesh.new()
		elif i == BOUGHS:
			primitive = FieldGeometry.boughs()
		elif i == SPHERE:
			var sphere := SphereMesh.new()
			sphere.radial_segments = 24
			sphere.rings = 10
			sphere.radius = 1
			sphere.height = 2
			primitive = sphere
		else:
			var tube := CylinderMesh.new()
			tube.radial_segments = 24 if i == ROUND else 18
			tube.rings = 5 if i == ROCK else 0
			tube.height = 1.0
			tube.bottom_radius = 1.0
			tube.top_radius = 1.0 if i == ROUND else (.4 if i == ROCK else .02)
			primitive = tube
		var surface: Material
		if i in [WATER,LAVA]:
			var stream := ShaderMaterial.new()
			stream.shader = CURRENT
			stream.set_shader_parameter(&"flow_map",MINERAL)
			stream.set_shader_parameter(&"lava",i == LAVA)
			surface = stream
		elif i == GLOW:
			var glow := StandardMaterial3D.new()
			glow.vertex_color_use_as_albedo = true
			glow.vertex_color_is_srgb = true
			glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			surface = glow
		else:
			var mat := ShaderMaterial.new()
			mat.shader = STRUCTURE
			var industrial := _index in [0,19,24] and i in [BOX,ROUND]
			var wood := _index in [4,12,13,15,16,17,18] and i in [ROUND,BOX]
			mat.set_shader_parameter(&"surface_map",STEEL if industrial else (TIMBER if wood else MINERAL))
			mat.set_shader_parameter(&"metal",.42 if industrial else .025)
			mat.set_shader_parameter(&"frequency",.48 if industrial else .32)
			mat.set_shader_parameter(&"relief",.31 if industrial else .52)
			mat.set_shader_parameter(&"rock",i == ROCK)
			mat.set_shader_parameter(&"masonry",i == BOX and not industrial and not wood)
			surface = mat
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.mesh = primitive
		batch.instance_count = _forms[i].size()
		for j in batch.instance_count:
			batch.set_instance_transform(j, _forms[i][j])
			batch.set_instance_color(j, _colors[i][j])
		var group := MultiMeshInstance3D.new()
		group.multimesh = batch
		group.material_override = surface
		if i in [GLOW,WATER,LAVA]:
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(group)
	_forms.clear()
	_colors.clear()


func _crate(base: Vector3, size: Vector3) -> void:
	var h := size.y
	var center := base + Vector3.UP*h*.5
	_box(center,size,_s)
	for side: float in [-1.,1.]:
		for j: float in [-1.,1.]:
			_box(center+Vector3(side*(size.x*.5-.17),0,j*(size.z*.5-.17)),Vector3(.41,h,.41),_d)
		_box(center+Vector3(0,side*(h*.5-.15),0),Vector3(size.x+.09,.24,size.z+.08),_a)
		var front := center + Vector3(0,0,side*(size.z*.5+.05))
		_box(front, Vector3(size.x*.61,h*.59,.12),_d)
		for i in 5:
			_box(front+Vector3(0,h*(i-2)*.095,.085*side), Vector3(size.x*.54,.055,.08),_l)
		_shape(GLOW,front + Vector3(size.x*.37,.16,.05*side),Vector3(.16,.12,.05),_g)


func _column(p: Vector3, h: float, r: float) -> void:
	_shape(ROUND,p+Vector3.UP*h*.5,Vector3(r*.86,h,r*.86),_s)
	for fraction: float in [.06,.86,.96]:
		_box(p+Vector3.UP*(h*fraction),Vector3(2*r,h*.075,2*r),_a if fraction==.86 else _l)
	for j in 8:
		var yaw := j*PI/4.
		_shape(ROUND,p+Vector3(sin(yaw)*r*.8,h*.47,cos(yaw)*r*.8),Vector3(.11*r,h*.74,.11*r),_l)


func _tree(p: Vector3, h: float, broad := false) -> void:
	var foliage := Color("#24453e") if not broad else Color("#206456")
	if _index / 3 == 5 and broad:
		foliage = Color("#a66883")
	elif _index == 15:
		foliage = Color("#323a3a")
	if broad:
		_shape(ROUND,p+Vector3.UP*h*.52,Vector3(h*.093,h*1.04,h*.093),Color("#463231"))
		for i in 5:
			var yaw := i*TAU/5.0 + p.x
			var rise := h*(.91 + .24*cos(yaw*2.))
			var limb := Vector3(cos(yaw)*h*.31,rise,sin(yaw)*h*.31)
			_line(p+Vector3.UP*(h*.48),p+limb,h*.058,Color("#62453b"),ROUND)
			_shape(SPHERE,p+limb,Vector3(.325*h,h*.211,.235*h),foliage.darkened(i*.059),Vector3(i*4,i*27,i*2-12))
			_line(p+limb,p+limb-Vector3(0,h*(.25+.22*sin(yaw)),0),.1,_d,ROUND)
		return
	_shape(ROUND,p+Vector3.UP*h*.53,Vector3(h*.054,h*1.06,h*.054),Color("#493738"))
	for j in 4:
		var r := h*(.56-j*.085)
		var branch := p+Vector3(0,h*(.82+j*.17),0)
		_shape(BOUGHS, branch,Vector3(r,h*.56,r),foliage.lightened(j*.036),Vector3(0,j*36,0))


func _gate(p: Vector3, w: float, h: float, style := 0) -> void:
	var paint := Color("#b6432e") if style == 1 else _a
	for side: float in [-1.,1.]:
		var post := p+Vector3(side*w*.5,0,0)
		_box(post+Vector3.UP*h*.5,Vector3(w*.1,h,3),paint)
		_box(post+Vector3.UP*1.5,Vector3(w*.15,3,4),_d)
		for j in 4:
			_box(post+Vector3.UP*(h*(.38+j*.15)),Vector3(w*.12,.24,3.4),_l)
		if style == 1:
			_box(p+Vector3(w*side*.645,h+.2,0),Vector3(w*.28,1.2,4.2),_d,Vector3(0,0,side*11))
			_box(p+Vector3(w*side*.645,h-.45,0),Vector3(w*.28,.3,4.25),paint,Vector3(0,0,side*11))
	_box(p+Vector3.UP*h,Vector3(w*1.15,1.35,4.15),_d)
	_box(p+Vector3.UP*(h-2.25),Vector3(w*1.23,.64,2),paint)
	_box(p+Vector3.UP*(h-1.42),Vector3(1.4,2.4,2.1),paint)


func _pyramid(at: Vector3, n: int, width: float, step: float) -> void:
	for i in n:
		var w := width*(1.-float(i)*.8/float(n))
		_box(at+Vector3.UP*(step*(i+.5)),Vector3(w,step,w*.75),_s)
		_box(at+Vector3.UP*(step*(i+1)),Vector3(w+.55,.35,w*.75+.55),_a)
	_box(at+Vector3.UP*(n*step+1.5),Vector3(width*.21,3,width*.2),_l)


func _water(p: Vector3, size: Vector3, lava := false) -> void:
	_shape(LAVA if lava else WATER,p,size,Color.WHITE)


func _crane(at: Vector3, side: float) -> void:
	_box(at+Vector3.UP*10,Vector3(2,20,2),_a)
	for j in 7:
		_box(at+Vector3.UP*(2+j*2.5),Vector3(2.3,.18,2.3),_d)
	var arm := at+Vector3(6*side,19,0)
	_box(arm,Vector3(27,1.2,2),_a)
	_box(at+Vector3(-4*side,18,0),Vector3(4,4,3),_d)
	_line(at+Vector3.UP*24,at+Vector3(17*side,19.5,0),.16,_d)
	_box(at+Vector3.UP*22,Vector3(.5,5,.5),_a)
	_line(at+Vector3(16*side,19,0),at+Vector3(16*side,12,0),.09,_d)
	_box(at+Vector3(16*side,11,0),Vector3(1.45,1.7,1.3),_a)


func _hangar() -> void:
	# Dos calles de mantenimiento, conductos de impulsión y tres cerchas de servicio.
	for side: float in [-1.,1.]:
		for j in 7:
			var p := Vector3(side*31,0,-27+j*9)
			_box(p+Vector3(0,9,0),Vector3(1.8,18,8.9),_s)
			_box(p+Vector3(-side*.9,9,0),Vector3(.5,18,.95),_d)
			_box(p+Vector3(-side*.97,9,3),Vector3(.2,4,1.4),_d)
			_shape(GLOW,p+Vector3(-side*1.1,9,3),Vector3(.16,3.6,.25),_g)
			_line(p+Vector3(0,12,0),p+Vector3(-side*9,17,0),.84,_a)
			_box(Vector3(0,17,p.z),Vector3(63,1,1.1),_d)
			for x: float in [6.,19.]:
				_shape(GLOW,Vector3(x*side,16.42,p.z),Vector3(5,.19,.58),Color("#ffdcab"))
		for j in 3:
			_line(Vector3(side*(24+j*1.8),14,31),Vector3(side*(24+j*1.8),14,-31),.72,_a if j == 1 else _d,ROUND)
	_box(Vector3(0,10,-31.5),Vector3(64,22,2),_s)
	_box(Vector3(0,6,-30.45),Vector3(18,12,.4),_d)
	for j in 13:
		_box(Vector3(0,.44+j*.8,-30.1),Vector3(16,.73,.32),_s)
	_shape(GLOW,Vector3(0,11.2,-30.0),Vector3(11,.34,.25),_g)
	for side: float in [-1.,1.]:
		_box(Vector3(side*9,6,-30),Vector3(1.35,12,.5),_a)
		for j in 6:
			_box(Vector3(side*9,1+j*1.8,-29.7),Vector3(1.38,.65,.1),_d,Vector3(0,0,side*26))
		var fan := Vector3(19*side,10,-30)
		_shape(ROUND,fan,Vector3(5,.45,5),_d,Vector3(90,0,0))
		for blade in 10:
			var angle := blade*TAU/10.
			_box(fan+Vector3(2.65*cos(angle),2.65*sin(angle),.35),Vector3(3.5,.89,.22),_l,Vector3(0,0,rad_to_deg(angle)+12))
		_shape(ROUND,fan+Vector3(0,0,.55),Vector3(1,.3,1),_a,Vector3(90,0,0))
	for c in [0,1,2]:
		var block := stage.cover[c]
		var face := block+Vector3(0,-.75,stage.spans[c].y*.5+.09)
		_box(face,Vector3(1.75,1.08,.14),_d)
		_shape(GLOW,face+Vector3(0,0,.08),Vector3(1.53,.82,.04),Color("#236457"))
		for r in 5:
			_shape(GLOW,face+Vector3(-.18,.29-r*.13,.12),Vector3(.5+r*.11,.043,.02),_g)


## Blockout de Murallas de Gat dentro del perímetro del prototipo.
func _gat_district() -> void:
	var market := Vector3(0, 0, 14)
	for side: float in [-1.0, 1.0]:
		var stall := market + Vector3(side * 6, 0, 0)
		for offset: float in [-1.4, 1.4]:
			_column(stall + Vector3(0, 0, offset), 3.0, .12)
		_box(stall + Vector3.UP * 3, Vector3(3.4, .18, 4), _a.darkened(.22))
		_box(stall + Vector3.UP * .9, Vector3(1.6, .16, 3.1), _d)
		var plaza := Vector3(side * 19, 0, 4)
		_box(plaza + Vector3.DOWN * .06, Vector3(10, .14, 13), _l)
		for z: float in [-2.0, 10.0]:
			_column(Vector3(plaza.x + side * 3.8, 0, z), 5.5, .65)
		# El canal conserva dos cruces laterales además del paso central.
		_water(Vector3(side * 16, .018, -9), Vector3(12, .03, 3.2))
		_box(Vector3(side * 16, .055, -9), Vector3(3.6, .16, 5.2), _l)
	_box(Vector3(0, .035, -9), Vector3(8, .14, 5.5), _l)
	_gate(Vector3(0, 0, -24), 13, 9)
	_gat_roof_ramp()


func _gat_roof_ramp() -> void:
	# Subida al edificio oriental del mercado. No invade las plazas de combate.
	var pitch := atan2(4.0, 9.0)
	var center := Vector3(11, 1.85, 25)
	var dimensions := Vector3(3.7, .26, sqrt(97.0))
	var ramp := StaticBody3D.new()
	ramp.name = "EastRoofRamp"
	ramp.collision_layer = Layers.WORLD
	ramp.collision_mask = 0
	ramp.position = center
	ramp.rotation.x = pitch
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	ramp.add_child(collision)
	add_child(ramp)
	_box(center, dimensions, _l, Vector3(rad_to_deg(pitch), 0, 0))


func _temple_steps(at: Vector3, width: float, count: int, rise: float, stone: Color) -> void:
	for step in count:
		var h := rise * (step + 1)
		_box(at + Vector3(0, h * .5, -step * 1.1), Vector3(width, h, 1.13), stone)


func _sovereign_temple() -> void:
	# Anclado detrás del límite norte: el patio existente sigue siendo el espacio de duelo.
	var at := Vector3(0, 0, -45)
	match _index:
		2: # Goliat · capilla fortificada de Gat
			_box(at + Vector3(0, 2, -3), Vector3(31, 4, 18), _s)
			_temple_steps(at + Vector3(0,0,12), 12, 6, .63, _l)
			_gate(at + Vector3(0, 4, 2), 13, 12)
			for side: float in [-1.,1.]:
				_box(at + Vector3(side*12, 8, -3), Vector3(6, 16, 13), _s)
				for merlon in 4:
					_box(at + Vector3(side*12, 16.4, merlon*2.8-7), Vector3(5.9, .85, 1.3), _l)
				_box(at + Vector3(side*8, 9, 3.6), Vector3(1.2, 7, .25), Color("#a44830"))
		5: # Pazuzu · zigurát de terrazas y ladrillo vidriado
			_pyramid(at + Vector3(0,0,-4), 6, 33, 2.9)
			_temple_steps(at + Vector3(0,0,12), 7, 17, 1.0, _l)
			_gate(at + Vector3(0,17.4,-2), 7, 6)
			for side: float in [-1.,1.]:
				for row in 5:
					_box(at + Vector3(side*(8-row*.7), row*2.9+1.7, 8-row*1.6), Vector3(3.2,.72,1.8), Color("#30667a"))
		8: # Apofis · santuario de pilonos y sala hipóstila
			_temple_steps(at + Vector3(0,0,12), 13, 5, .49, _l)
			_box(at + Vector3(0,2,-2), Vector3(29,4,20), _s)
			for side: float in [-1.,1.]:
				for course in 3:
					_box(at + Vector3(side*11,4+course*4,3), Vector3(14-course*1.75,4.2,6-course*.75), _s.lightened(.10))
				_box(at + Vector3(side*11,14.7,3), Vector3(11,.8,5), _a)
				for row in 3:
					_column(at + Vector3(side*4.7,2,-2-row*4), 8.4, 1.2)
			_box(at + Vector3(0,10.6,-6), Vector3(13,1.2,17), _l)
			_shape(SPHERE,at + Vector3(0,13.2,0), Vector3(2.5,2.5,.42), _a)
		11: # Tifón · templo columnado de la caldera
			_box(at + Vector3(0,1,0), Vector3(32,2,19), _s)
			_temple_steps(at + Vector3(0,0,12), 15, 4, .49, _l)
			for i in 7:
				_column(at + Vector3((i-3)*4.25,2,7.2), 9, .86)
			_box(at + Vector3(0,11.8,0), Vector3(32,1.5,18), _l)
			for side: float in [-1.,1.]:
				_box(at + Vector3(side*8,14.4,0), Vector3(17,1.1,19), _a, Vector3(0,0,-side*17.0))
				_water(at + Vector3(side*20,.11,1), Vector3(3,.16,15), true)
			_box(at + Vector3(0,6,-5), Vector3(17,8,6), _s)
		14: # Surtr · salón de madera en la fragua
			_box(at + Vector3(0,4,-3), Vector3(19,8,24), Color("#463128"))
			for side: float in [-1.,1.]:
				_box(at + Vector3(side*5.1,12,-3), Vector3(15,1,25.8), _d, Vector3(0,0,-side*49.0))
				_box(at + Vector3(side*4,6,9), Vector3(.95,12,.96), Color("#55382a"))
				_shape(GLOW,at + Vector3(side*6,2.05,10), Vector3(.7,.94,.7), Color("#ff9a48"))
				_box(at + Vector3(side*9,.55,-3), Vector3(3,1.1,27), _s)
			_box(at + Vector3(0,3,9.2), Vector3(6,6,.4), _d)
		17: # Shuten-dōji · santuario de madera y cubiertas escalonadas
			_gate(at + Vector3(0,0,10), 12, 8, 1)
			for tier in 3:
				var width := 21.0 - tier * 4
				var h := 4.0 + tier * 4.5
				_box(at + Vector3(0,h-1.5,-4), Vector3(width-3,4.5,13-tier*2), Color("#ae8c69"))
				_box(at + Vector3(0,h+1,-4), Vector3(width,1.0,16-tier*2), _d)
				for side: float in [-1.,1.]:
					_box(at + Vector3(side*(width*.48),h+1.27,-4), Vector3(2.5,.6,16-tier*2), _d, Vector3(0,0,side*18))
					_box(at + Vector3(side*(width*.38),h-1.5,1.8-tier), Vector3(.55,4,.9), Color("#79342d"))
			_shape(CONE,at + Vector3(0,16,-4),Vector3(.65,2.6,.65),_a)
		20: # Vritra · santuario de torre esculpida y agua
			_box(at + Vector3(0,2,-3), Vector3(30,4,21), _s)
			_temple_steps(at + Vector3(0,0,12), 11, 7, .56, _l)
			for tier in 8:
				var width := 15.5-tier*1.45
				var h := 5.1+tier*1.95
				_box(at + Vector3(0,h,-4), Vector3(width,1.95,width*.85), _s)
				_box(at + Vector3(0,h+.71,-4), Vector3(width+.8,.24,width*.85+.8), _l)
				for side: float in [-1.,1.]:
					_shape(ROUND,at + Vector3(side*width*.34,h,-3+width*.43),Vector3(.45,1.5,.45),_a)
			_shape(SPHERE,at + Vector3(0,21,-4),Vector3(1.25,1.55,1.25),_a)
			for side: float in [-1.,1.]:
				_water(at + Vector3(side*12,.14,5),Vector3(5,.13,22))
		23: # Cipactli · plataforma ceremonial escalonada
			_pyramid(at + Vector3(0,0,-4), 7, 35, 2.5)
			_temple_steps(at + Vector3(0,0,11), 7.6, 15, 1.17, _l)
			_box(at + Vector3(0,19.2,-2), Vector3(11,3.4,7.5), _s)
			_box(at + Vector3(0,21.2,-2), Vector3(12.3,.6,8), _l)
			for side: float in [-1.,1.]:
				_box(at + Vector3(side*4.7,19.8,1.8), Vector3(1.1,3,.65), _a)
				_shape(ROCK,at + Vector3(side*5,1.4,10),Vector3(2,2.5,2.8),_d)
		26: # Og · recinto megalítico de Basán
			_shape(ROCK,Vector3(0,18,-94),Vector3(40,57,35),_d)
			_box(at + Vector3(0,2.5,-6), Vector3(33,5,18), _d)
			_temple_steps(at + Vector3(0,0,12), 11.5, 7, .71, _s)
			for side: float in [-1.,1.]:
				for row in 4:
					_box(at + Vector3(side*(7+row*2.1),9-row,-2-row*2.8), Vector3(3,18-row*2,4), _s,
						Vector3(0,side*8,0))
				_box(at + Vector3(side*7,9.5,1), Vector3(.75,6.5,.45), _a)
			_box(at + Vector3(0,18.6,-2), Vector3(17.5,2.6,6.2), _d)
			_box(at + Vector3(0,10,-8), Vector3(10.5,14,2.3), _d.darkened(.35))


func _landmarks() -> void:
	if _index % 3 == 2:
		_sovereign_temple()
		return
	var mid := Vector3(0,0,-39)
	match _index:
		0:
			_hangar()
		1:
			_gat_district()
			for p in [Vector3(-23,0,-43),Vector3(21,0,-44),Vector3(0,0,-68)]:
				_pyramid(p,6,32,3.7)
			for side: float in [-1.,1.]:
				_crane(Vector3(side*34,0,side*14),-side)
			_gate(mid,22,14)
		3:
			_crane(mid+Vector3(19,0,1),-1)
			_shape(ROUND,mid+Vector3(0,9,0),Vector3(1.35,18,1.35),_l)
			_shape(SPHERE,mid+Vector3(0,21,0),Vector3(5,5,5),_l)
			for j in 10:
				_box(Vector3(j*7-32,4,-51),Vector3(2,11,3),_s,Vector3(0,0,-15))
		4, 15, 18:
			for j in 44:
				var yaw := j*TAU/44
				var p := Vector3(sin(yaw),0,cos(yaw))*_rng.randf_range(46,64)
				_tree(p,_rng.randf_range(9,25),_index==18)
			if _index == 15:
				_gate(mid,18,15,1)
				for side: float in [-1.,1.]:
					for j in 8:
						var pole := Vector3(side*30.4,0,-26+j*7)
						_box(pole+Vector3.UP*4,Vector3(.28,8,.28),_d)
						_shape(GLOW,pole+Vector3.UP*6,Vector3(1.15,1.7,1.15),_g)
						_box(pole+Vector3.UP*7,Vector3(1.53,.25,1.53),_d)
			elif _index == 18:
				_water(mid,Vector3(60,6,12))
				_crate(mid+Vector3(0,3,0),Vector3(12,6,5))
			else:
				_gate(mid,16,11)
		5:
			_gate(mid,25,22)
			for side: float in [-1.,1.]:
				for j in 8:
					_box(mid+Vector3(side*(17+j*2.6),15+j*.66,0),Vector3(2.45,11+j*1.05,3),_a if j%2 else _l,Vector3(0,0,-side*(20+j*1.7)))
		6, 9, 12, 21:
			_water(Vector3(0,1.8,-46),Vector3(96,1.1,30))
			if _index == 21:
				_pyramid(Vector3(0,0,-65),9,50,3.8)
			elif _index == 12:
				_box(mid+Vector3(0,5,0),Vector3(39,7,10),_d,Vector3(0,0,8))
				_crate(mid+Vector3(6,8,0),Vector3(11,5,9))
				_crane(mid+Vector3(13,0,0),-1)
			elif _index == 9:
				_crane(mid+Vector3(-18,0,0),1)
				for i in 6:
					_column(mid+Vector3(i*6,0,-1),16,1.6)
			else:
				for i in 8:
					var trunk := mid+Vector3(i*8-28,0,0)
					_shape(ROUND,trunk+Vector3.UP*6,Vector3(.7,12,.7),_d)
					for j in 7:
						var rad := TAU*j/7.
						_box(trunk+Vector3(sin(rad)*2,12,cos(rad)*2),Vector3(1,.45,6),Color("#497755"),Vector3(15,rad_to_deg(rad),0))
		7:
			for j in 6:
				var h := 17.0+(_index-7)*6+j%2*4
				var p := mid+Vector3((j-2.5)*11,0,0)
				_box(p+Vector3.UP*h*.5,Vector3(3,h,3),_s)
				_shape(CONE,p+Vector3.UP*(h+2),Vector3(2.2,4,2.2),_a,Vector3(0,45,0))
			_pyramid(Vector3(0,0,-57),5,31,3)
		10:
			_water(Vector3(0,1.9,-44),Vector3(100,1,24),true)
			_crane(mid+Vector3(-12,0,0),1)
			for j in 12:
				var rad := (j+.5)*PI/12.
				_column(Vector3(cos(rad)*48,0,-sin(rad)*48),13,2.1)
		13,19,20:
			for i in 9:
				var p := mid+Vector3((i-4)*8,0,0)
				_column(p,21,2)
				if _index != 13:
					_water(p+Vector3(4,8,0),Vector3(5,16,.5))
			if _index == 19:
				_crane(mid+Vector3(15,6,0),-1)
			else:
				_gate(mid+Vector3(0,0,4),26,23)
		16:
			for i in 4:
				_box(mid+Vector3(0,4+i*6,-8),Vector3(31-i*5,7,19-i*2),_l)
				_box(mid+Vector3(0,6+i*6,-8),Vector3(39-i*5,1.7,22-i*2),_d)
				for side: float in [-1.,1.]:
					_box(mid+Vector3(side*(20-i*2.5),7+i*6,-8),Vector3(5,1.35,22-i*2),_d,Vector3(0,0,side*19))
			_gate(mid+Vector3(0,0,6),22,16,1)
		22:
			for side: float in [-1.,1.]:
				for j in 9:
					_box(Vector3(side*(35+j*2),j*2,-9),Vector3(9,4,64-j*2),_s)
			_gate(mid,12,15)
		24,25:
			_shape(ROCK,Vector3(0,18,-94),Vector3(40,57,35),_d)
			_shape(CONE,Vector3(0,50,-94),Vector3(18,22,15),_l)
			if _index == 25:
				_gate(mid,24,27)
				for side: float in [-1.,1.]:
					_column(mid+Vector3(20*side,0,0),31,5)
			else:
				_crate(mid,Vector3(10,5,8))
				_crane(mid+Vector3(12,0,0),-1)


# Conjuntos ficticios de utilería, en el orden de los reinos del atlas.
const DISTRICT_PROPS := [
	[&"wreck", &"steel", &"cart", &"cargo", &"truck"],
	[&"cart", &"reeds", &"pots", &"stone", &"palm"],
	[&"palm", &"pots", &"stone", &"cart", &"reeds"],
	[&"pots", &"olive", &"stone", &"cart", &"cargo"],
	[&"pine", &"timber", &"sled", &"cargo", &"pine"],
	[&"bamboo", &"cart", &"timber", &"pots", &"broad"],
	[&"bamboo", &"palm", &"cart", &"pots", &"reeds"],
	[&"broad", &"stone", &"pots", &"reeds", &"cargo"],
	[&"wreck", &"stone", &"steel", &"cargo", &"truck"],
]


func _dress_edges() -> void:
	var props: Array = DISTRICT_PROPS[_index / 3]
	for side: float in [-1.0, 1.0]:
		for index in 7:
			var spot := Vector3(side * _rng.randf_range(24.3, 26.6), 0, -24 + index * 8)
			if not is_clear(spot, 2.7) or spot.distance_to(spawn) < 5.0:
				continue
			var by_objective := false
			for objective in objectives:
				if spot.distance_to(objective) < 6.0:
					by_objective = true
					break
			if not by_objective:
				var offset := 1 if side > 0 else 0
				_regional_prop(spot, props[(index + offset + _index % 3) % props.size()], side)


func _regional_prop(at: Vector3, kind: StringName, side: float) -> void:
	var wood := _s.lerp(Color("#725339"), .72)
	var iron := _d.lerp(Color("#393b3c"), .72)
	match kind:
		&"cart":
			_supply_corner(at, 0, side)
		&"cargo":
			_supply_corner(at, 2, side)
		&"truck", &"wreck":
			_vehicle(at, kind == &"wreck", iron)
		&"pine", &"broad", &"olive":
			_tree(at, 3.1 if kind == &"olive" else 4.6, kind != &"pine")
		&"palm":
			_shape(ROUND, at + Vector3.UP * 1.65, Vector3(.12, 3.3, .12), wood)
			for blade in 6:
				var angle := blade * TAU / 6.0
				_line(at + Vector3.UP * 3.3, at + Vector3(cos(angle)*1.37, 2.8, sin(angle)*1.37), .24, Color("#626b3e"), ROUND)
		&"bamboo", &"reeds":
			for stem in 7:
				var h := _rng.randf_range(1.6, 3.3) if kind == &"bamboo" else _rng.randf_range(.3, .85)
				var base := at + Vector3(_rng.randf_range(-.55,.55), 0, _rng.randf_range(-.56,.56))
				var green := Color("#647243").darkened(stem * .04)
				_line(base, base + Vector3(.2, h, -.16), .065, green, ROUND)
				_shape(SPHERE, base + Vector3(.25, h*.81, .03), Vector3(.3, .09, .12), green)
		&"pots":
			var clay := _s.lerp(Color("#a36448"), .65)
			for index in 3:
				var p := at + Vector3((index - 1) * .72, 0, .24 * (index % 2))
				var h := .38 + index * .08
				_shape(SPHERE, p + Vector3.UP * h, Vector3(.30, h, .30), clay.darkened(.08 * index))
				_shape(ROUND, p + Vector3.UP * (h * 1.85), Vector3(.18, .12, .18), _d)
		&"sled":
			_box(at + Vector3.UP*.32, Vector3(1.3,.15,2.2), wood)
			for x: float in [-.49, .49]:
				_box(at + Vector3(x,.14,0), Vector3(.12,.18,2.4), iron)
			_crate(at + Vector3.UP*.4, Vector3(.9,.74,1.4))
		&"stone":
			for block in 3:
				_box(at + Vector3(0,.29,(block-1)*.79), Vector3(.77,.58,.76), _s)
			_box(at + Vector3.UP*.65, Vector3(.72,.17,2.42), _l)
		_:
			var material := iron if kind == &"steel" else wood
			for z: float in [-.91, .91]:
				_box(at + Vector3(0,.48,z), Vector3(.2,.96,.2), material)
			for y: float in [.41, .74]:
				_box(at + Vector3.UP*y, Vector3(.14,.21,2.21), material)
			if kind == &"steel":
				for z: float in [-.62, 0, .62]:
					_box(at + Vector3(-.09,.75,z), Vector3(.035,.16,.29), _a)


func _vehicle(at: Vector3, wreck: bool, iron: Color) -> void:
	var paint := _s.lerp(Color("#545743"), .65)
	if wreck:
		paint = paint.darkened(.35)
	_box(at + Vector3.UP*.45, Vector3(1.59,.31,3.45), iron)
	_box(at + Vector3(0,.74,.34), Vector3(1.57,.32,2.35), paint)
	_box(at + Vector3(0,.96,-1.15), Vector3(1.55,.61,1.0), paint)
	_box(at + Vector3(0,1.29,-.71), Vector3(1.28,.31,.07), iron)
	_box(at + Vector3(0,1.52,-1.13), Vector3(1.63,.12,1.1), paint,
		Vector3(0, 0, 13 if wreck else 0))
	for x: float in [-.82, .82]:
		for z: float in [-1.04, 1.04]:
			if not wreck or x < 0 or z < 0:
				_shape(ROUND, at + Vector3(x,.36,z), Vector3(.33,.22,.33), iron, Vector3(0,0,90))
	if wreck:
		_box(at + Vector3(.65,.93,.57), Vector3(.13,.70,1.0), paint, Vector3(0,34,-21))
		_shape(ROUND, at + Vector3(1.2,.13,1.38), Vector3(.33,.19,.33), iron)


func _supply_corner(at: Vector3, variant: int, side: float) -> void:
	var wood := _s.lerp(Color("#644e37"), 0.65)
	var iron := _d.lerp(Color("#343637"), 0.65)
	match variant:
		0:
			# Carretilla de carga. Las ruedas y el eje se leen de perfil.
			_box(at + Vector3(0, .63, 0), Vector3(1.1, .13, 1.65), wood)
			for rail: float in [-.56, .56]:
				_box(at + Vector3(rail, .82, 0), Vector3(.09, .35, 1.72), wood)
				_box(at + Vector3(rail * .72, .56, .98 * side), Vector3(.08, .09, 1), wood)
				_shape(ROUND, at + Vector3(rail * 1.13, .34, -.37 * side),
					Vector3(.34, .13, .34), iron, Vector3(0, 0, 90))
			_box(at + Vector3(0, .8, -.82 * side), Vector3(1.18, .3, .09), wood)
			_crate(at + Vector3(0, .7, -.35 * side), Vector3(.62, .42, .6))
		1:
			for index in 3:
				var p := at + Vector3((index - 1) * .62, 0, .23 * (index % 2))
				_shape(ROUND, p + Vector3.UP * .42, Vector3(.27, .84, .27), wood)
				for y: float in [.15, .68]:
					_shape(ROUND, p + Vector3.UP * y, Vector3(.28, .07, .28), iron)
		2:
			_crate(at, Vector3(.95, .68, .72))
			_crate(at + Vector3(.14, .68, 0), Vector3(.62, .42, .64))
			_box(at + Vector3(-.87, .17, .2), Vector3(.64, .34, .9), _a.darkened(.35))


func _trim() -> void:
	# Los detalles usan los mismos seis lotes de la escenografía.
	var ember := Color("#ffa84f")
	var ink := _d.darkened(.35)
	var alloy := _s.lerp(Color("#4b504d"), .6)
	if _index <= 2:
		for side: float in [-1., 1.]:
			for i in 9:
				var p := Vector3(31.65*side,0, i*7-28)
				if _index == 0:
					_box(p+Vector3(-1.76*side,5,0),Vector3(.76,.55,7),ink)
					_box(p+Vector3(-1.76*side,5.6,0),Vector3(.59,.15,7),_a)
					for j in 4:
						_box(p+Vector3(-1.75*side,6.6+j*.42,0),Vector3(.57,.12,4),_d)
				else:
					_box(p+Vector3(0,3.7,0),Vector3(3.,7.4,2.4),_s)
					_box(p+Vector3(0,7.6,0),Vector3(3.45,.5,2.85),_d)
					_box(p+Vector3(0,5.46,0),Vector3(3.2,.37,2.6),_a)
		if _index > 0:
			for i in 20:
				var p := Vector3(i*6-57,0,-59-absf(i-9.5))
				var h := 8.+fmod(i*7.,11.)
				_box(p+Vector3.UP*(h*.5),Vector3(5.85,h,6),_d)
				for j in 5:
					_box(p+Vector3(0,h-1.-j*1.5,3.05),Vector3(4.95,.7,.21),ink)
					if (i+j)%3 == 1:
						_shape(GLOW,p+Vector3(-.73,h-1.-j*1.5,3.19),Vector3(2.12,.22,.08),ember)
		else:
			for side: float in [-1.,1.]:
				var p := Vector3(side*12,7,-29.7)
				_box(p,Vector3(3.2,13.6,.45),_d)
				_box(p+Vector3(0,4.75,.27),Vector3(2.65,3,.2),ink)
				for k in 5:
					_shape(GLOW,p+Vector3(0,4.+k*.42,.41),Vector3(1.75,.14,.12),ember)
				for k in 3:
					_line(p+Vector3(k*.7-.8,-6.7,.45),p+Vector3(k*.7-.8,2,.45),.22,alloy,ROUND)
				for i in 9:
					var a := Vector3(side*7,16.3,-29.+7.*i)
					_line(a,a+Vector3(0,0,7),.27,ink)
					_line(a+Vector3(0,-.93,0),a+Vector3(0,-.93,7),.19,_a)
					_line(a+Vector3(0,-.93,0),a+Vector3(0,0,3.5),.16,_a)
					_line(a+Vector3(0,0,3.5),a+Vector3(0,-.93,7),.16,_a)
			for j in 10:
				var p := Vector3(0,.67+j*.8,-29.87)
				_box(p,Vector3(.18,.8,.07),_d)
				_box(p+Vector3(0,0,.01),Vector3(15.72,.077,.065),alloy)
	for i in stage.cover.size():
		var block := stage.cover[i]
		var extent := stage.spans[i] * .5
		var p := Vector3(block.x,0,block.z)
		if _index in [4,15,18]:
			for j in 7:
				var yaw := TAU*j/7.
				var root := Vector3(cos(yaw)*extent.x*.9,.2,sin(yaw)*extent.y*.9)
				_shape(ROCK,p+root,Vector3(.58,.69+.25*sin(yaw*6),.59),_d,Vector3(19,0,j*17))
				if block.y > 4:
					_line(p+root,p+Vector3.UP*(2.7+cos(yaw*3)),.38,_s,ROUND)
			continue
		if _index in [0,3,6,19,24] and block.y < 4:
			for side: float in [-1.,1.]:
				_box(p+Vector3(extent.x*side,block.y*.5,0),Vector3(.07,block.y*.68,extent.y*1.5),ink)
				for j in 5:
					_box(p+Vector3((extent.x+.04)*side,block.y*.5,(j-2)*extent.y*.26),Vector3(.16,block.y*.61,.17),alloy)
			continue
		if _index in [7,9,13,26] and block.y > 3:
			continue
		for side: float in [-1.,1.]:
			for edge: float in [-1.,1.]:
				_box(p+Vector3((extent.x-.145)*side,block.y*.49,(extent.y-.145)*edge),Vector3(.34,block.y*.96,.34),_d)
			for j in range(1,int(block.y)):
				_box(p+Vector3(0,j,extent.y*side),Vector3(extent.x*2,.041,.045),ink)
				_box(p+Vector3(extent.x*side,j,0),Vector3(.045,.041,extent.y*2),ink)
		_box(p+Vector3(0,block.y*.17,0),Vector3(extent.x*2+.06,.095,extent.y*2+.06),_a)
	# El cielo de la necrópolis y el santuario comparte el mismo eclipse.
	if _index in [7,8]:
		_shape(SPHERE,Vector3(0,36,-71),Vector3(12.11,12.11,12.11),Color("#080611"))
		for j in 48:
			var a := j*TAU/48.
			_shape(GLOW,Vector3(12.18*cos(a),36+12.18*sin(a),-71),Vector3(1.74,.39,.36),ember,Vector3(0,0,90+rad_to_deg(a)))
	if _index in [15,16,17]:
		for side: float in [-1.,1.]:
			for j in 12:
				var p := Vector3(-27.5+j*5.,0,side*31.7)
				if absf(p.x) > 6:
					_box(p+Vector3.UP*3,Vector3(.52,6,.52),ink)
					_box(p+Vector3.UP*6,Vector3(2.4,.32,2.4),_d)
					_shape(GLOW,p+Vector3.UP*6.76,Vector3(1.56,1.27,1.56),ember)
					for edge: float in [-1.,1.]:
						_box(p+Vector3(.78*edge,6.73,0),Vector3(.18,1.43,1.8),ink)
					_shape(CONE,p+Vector3.UP*7.96,Vector3(2,1.15,2),ink)


func _outskirts() -> void:
	# Relieve distante: sin cuerpos ni animación que compitan con los avisos.
	for side: float in [-1.,1.]:
		match _index:
			3:
				for j in 3:
					var p := Vector3(side*(15.+j*10.),0,-42.-j*4.)
					var high := 13.+j*4.
					for edge: float in [-1.,1.]:
						_line(p + Vector3(2*edge,0,0),p+Vector3.UP*high,.41,_d)
						_box(p+Vector3(0,high*.81,0),Vector3(7,.22,.4),_d)
					for k in 3:
						_box(p+Vector3(0,high-k*1.,0),Vector3(4.+k,.3,.2),_a)
			5,6,7,8:
				for j in 6:
					var p := Vector3(side*(32.+j*7),0,-34.-j*2.5)
					_pyramid(p, 4+j, 12+j*3, 2.35)
				if _index == 8:
					var p := Vector3(15.*side,0,-33)
					_box(p+Vector3.UP*9,Vector3(10,18,7),_s)
					_box(p+Vector3.UP*18,Vector3(11,1,8),_d)
					_box(p+Vector3.UP*13,Vector3(10.5,.46,7.2),_a)
					for j in 3:
						_box(p+Vector3((j-1)*3.,7.5,3.7),Vector3(.42,10,.5),_d)
			9,10,11:
				for j in 3:
					var p := Vector3(side*(24.+3*j),0,-35.+j*8.)
					_column(p,12+j*2.,1.6)
					_box(p+Vector3.UP*(12.6+j*2.),Vector3(5,1.35,6),_s)
				if _index == 9:
					_box(Vector3(0,17,-40),Vector3(35,2.5,6),_s)
					_box(Vector3(0,18.75,-40),Vector3(39,1.,7),_l)
					for j in 7:
						_box(Vector3(0,19.5+j*.72,-40),Vector3(34-j*5,.85,4),_a)
			12,13:
				for j in 12:
					var h := _rng.randf_range(4.,17.)
					var p := Vector3(side*(33.+_rng.randf_range(0,6)), h*.46, j*5-27)
					_shape(ROCK,p,Vector3(3,h,3.),_s,Vector3(0,j*42,side*9))
					_shape(CONE,p+Vector3.UP*h*.74,Vector3(2,h*.59,2),_l,Vector3(0,j*42,side*9))
			14:
				for j in 4:
					var p := Vector3(side*(19.+j*8),0,-51.+j*2.)
					_shape(ROCK,p+Vector3.UP*10,Vector3(7,21+j*2,7),_d)
					for i in 5:
						_shape(GLOW,p+Vector3(0,3+i*1.6,5.82),Vector3(2.4,.37,.63),Color("#fd6b28"))
			16:
				if _index == 16:
					for j in 4:
						var p := Vector3(34.*side,0,-26.+j*12.)
						_box(p+Vector3.UP*8.,Vector3(5.,16.,11.8),_s)
						_box(p+Vector3.UP*16.,Vector3(7.,.77,12.),_d)
						for i in 4:
							_box(p+Vector3(-side*2.63,11.8,-4.+i*2.),Vector3(.38,4.,1.2),_d)
				else:
					var p := Vector3(14*side,0,-34)
					for i in 8:
						_shape(ROCK,p + Vector3(side*i*2.5,6.-i*.56,0),Vector3(2.7,12.-i*.83,3.7),_d,Vector3(0,0,-side*9.))
						_shape(CONE,p + Vector3(side*i*2.5,13.-i*.93,0),Vector3(1.78,5.5,1.78),_l,Vector3(0,0,-side*17.))
			19,20:
				if _index == 20 and side > 0:
					for j in 12:
						var rad := j*TAU/12.
						var ledge := Vector3(sin(rad)*36,23.+sin(rad*5.)*3.,cos(rad)*36)
						_shape(ROCK,ledge,Vector3(8,12.,12),_d,Vector3(0,rad_to_deg(rad),0))
						_shape(CONE,ledge+Vector3.UP*(-8.),Vector3(3.,10.,3),_d,Vector3(180,0,0))
				var p := Vector3(33*side,0,-32)
				for j in 5:
					_box(p+Vector3.UP*(3.+j*5),Vector3(17.-j*2.,5.,17.-j*2.),_s)
					_box(p+Vector3.UP*(5.6+j*5),Vector3(18.-j*2.,1.1,18.-j*2.),_a)
				_shape(SPHERE,p+Vector3.UP*25.,Vector3(5.,5.,5.),_l)
				_shape(CONE,p+Vector3.UP*32.,Vector3(1.7,6.,1.7),_a)
			21,22:
				for j in 5:
					var p := Vector3(side*(28.+5*j),0,-43+j*3)
					_pyramid(p,4+j,21,1.74)
			23:
				for j in 6:
					var angle := (.14+j*.49)*side
					var p := Vector3(sin(angle)*36,0,cos(angle)*36)
					_shape(ROCK,p+Vector3.UP*2.7,Vector3(6.,5.,5.),_d)
					_shape(CONE,p+Vector3.UP*7.5,Vector3(3.5,8,3.),_l,Vector3(-19,rad_to_deg(angle),0))
			24,25:
				for j in 6:
					var p := Vector3(side*(27.+j*4),0,-47.+j*6.)
					_box(p+Vector3.UP*8,Vector3(6.,16.,7.),_d)
					_box(p+Vector3.UP*15.,Vector3(6.45,2.,7.75),_s)
					for k in 3:
						_box(p+Vector3((k-1)*2.4,16.52,0),Vector3(1.12,1.75,7.1),_a)
					_box(p+Vector3(0,8,3.6),Vector3(1.35,11.,.17),_a)
					_box(p+Vector3(0,11,3.81),Vector3(.75,.75,.12),_d,Vector3(0,0,45))
