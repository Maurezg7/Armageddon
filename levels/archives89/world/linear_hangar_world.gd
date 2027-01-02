class_name LinearHangarWorld
extends ArchiveWorld

const LANDMARKS := "res://art/models/archives89/linear_hangar/"
const WIDTH := 36.0
const LENGTH := 164.0
const START := Vector3(0, 0.08, 23)
const STOPS := [Vector3(0, 0.08, 2), Vector3(0, 0.08, -21),
	Vector3(0, 0.08, -46), Vector3(0, 0.08, -67),
	Vector3(0, 0.08, -90), Vector3(0, 0.08, -112)]
const RELAYS := [Vector3(-7, 0.08, 17), Vector3(7, 0.08, 15), Vector3(0, 0.08, 7)]
const TECHNICIANS := [Vector3(-6, 0.08, -33), Vector3(6, 0.08, -40)]
const SERVICE_DOOR := Vector3(10, 1.5, -10)
const TOOLS := Vector3(14, 0.08, -10)
var _solids: StaticBody3D
var _gates: Array[StaticBody3D] = []
var service_door: StaticBody3D
var _building_material: StandardMaterial3D


func setup() -> void:
	configure(0)
	spawn = START
	objectives = PackedVector3Array(STOPS)


func _ready() -> void:
	for i in BOUGHS + 1:
		_forms.append([])
		_colors.append(PackedColorArray())
	_s = Color("#885940")
	_a = Color("#b88c54")
	_l = Color("#b69a80")
	_d = Color("#3b3734")
	_building_material = StandardMaterial3D.new()
	_building_material.albedo_color = _d
	_lighting(true)
	_resize_base()
	_solids = StaticBody3D.new()
	_solids.collision_layer = Layers.WORLD
	_solids.collision_mask = 0
	add_child(_solids)
	_district()
	var props: Array[StringName] = [&"cart", &"steel", &"cargo", &"wreck", &"truck", &"cart"]
	var positions := [24, -15, -30, -57, -81, -103]
	for index in props.size():
		var side := -1.0 if index % 2 == 0 else 1.0
		_regional_prop(Vector3(7.65 * side, 0, positions[index]), props[index], side)
	_flush()


func is_clear(at: Vector3, radius := 1.0) -> bool:
	return absf(at.x) + radius < 9.0 and at.z < 27.0 and at.z > -117.0


func _resize_base() -> void:
	var arena := get_parent()
	var ground := arena.get_node("Ground/CollisionShape3D") as CollisionShape3D
	var slab := BoxShape3D.new()
	slab.size = Vector3(WIDTH + 4, 1, LENGTH)
	ground.shape = slab
	ground.position.z = -42
	var floor := arena.get_node("Ground/Mesh") as MeshInstance3D
	var plane := PlaneMesh.new()
	plane.size = Vector2(WIDTH + 4, LENGTH)
	floor.mesh = plane
	floor.position.z = -42
	var boundaries := arena.get_node("Walls") as Node3D
	boundaries.queue_free()


func _district() -> void:
	for side: float in [-1.0, 1.0]:
		_solid(Vector3(side * 18, 9.5, -42), Vector3(1, 19, LENGTH), _d)
		_building(Vector3(side * 13, 0, 17), Vector3(8, 7, 22), true)
		if side < 0:
			_building(Vector3(-14, 0, -12), Vector3(6, 6, 15))
		_building(Vector3(side * 13, 0, -37), Vector3(8, 5, 23), true)
		_building(Vector3(side * 14, 0, -64), Vector3(6, 7, 18))
		_building(Vector3(side * 14, 0, -86), Vector3(6, 8, 14))
		_building(Vector3(side * 14, 0, -106), Vector3(6, 6, 17))
		for z: float in [7.0, -6.0, -27.0, -52.0, -76.0, -100.0]:
			_column(Vector3(side * 9, 0, z), 5.5, .35)
			_shape(GLOW, Vector3(side * 9, 5.2, z), Vector3(.65, .35, .65), _a)
	_solid(Vector3(0, 9.5, 34), Vector3(WIDTH, 19, 1), _d)
	_solid(Vector3(0, 9.5, -119), Vector3(WIDTH, 19, 1), _d)
	_solid(Vector3(0, 7.4, 17), Vector3(19, .5, 23), _d)
	_solid(Vector3(0, 7.4, -37), Vector3(18, .5, 22), _s)
	for z: float in [8.0, 15.0, 22.0]:
		_box(Vector3(0, 7.0, z), Vector3(18, .4, .4), _d)
		for x: float in [-4.4, 4.4]:
			_shape(GLOW, Vector3(x, 6.76, z), Vector3(2.3, .09, .28), _a)
	var lighting := get_parent().get_node("WorldEnvironment") as WorldEnvironment
	lighting.environment.ambient_light_energy = .78
	for index in STOPS.size() - 1:
		var z: float = STOPS[index].z - 5.0
		for side: float in [-1.0, 1.0]:
			_solid(Vector3(side * 12, 9.5, z), Vector3(12, 19, 1.2), _s)
		_gate(Vector3(0, 0, z), 13, 9)
		_gates.append(_moving_barrier(Vector3(0, 9.5, z), Vector3(12.2, 19, .8), _d))
	_place_landmark("freight_terminal.glb", Vector3(0, 0, -116))
	_place_landmark("ziggurat_east.glb", Vector3(49, 0, -115))
	_crane(Vector3(-13, 0, -65), 1)
	# La chapa abre un patio lateral que vuelve al mismo tramo.
	for z: float in [-8.0, -12.0]:
		_solid(Vector3(14, 1.5, z), Vector3(8, 3, .25), _s)
	service_door = _moving_barrier(SERVICE_DOOR, Vector3(.35, 3, 4), _a)


func _place_landmark(asset: String, at: Vector3) -> void:
	var scene := load(LANDMARKS + asset) as PackedScene
	var model := scene.instantiate() as Node3D
	model.position = at
	add_child(model)


func _building(at: Vector3, size: Vector3, reinforced := false) -> void:
	_solid(at + Vector3.UP * size.y * .5, size, _s if reinforced else _s.darkened(.13))
	_box(at + Vector3.UP * size.y, Vector3(size.x + .6, .45, size.z + .5), _l)
	var face := -signf(at.x) * size.x * .5
	for row in range(1, floori(size.y / 1.8)):
		for column in range(-floori(size.z / 4), floori(size.z / 4) + 1):
			var p := at + Vector3(face, row * 1.8, column * 1.7)
			_box(p, Vector3(.18, .88, .94), _d)
			_box(p + Vector3(0, -.53, 0), Vector3(.27, .16, 1.13), _a)
	_box(at + Vector3(face, 1.42, 0), Vector3(.22, 2.75, 2.6), _d)


func _solid(at: Vector3, extent: Vector3, tint: Color) -> void:
	var shape := _collision(extent)
	shape.position = at
	_solids.add_child(shape)
	_box(at, extent, tint)


func _collision(extent: Vector3) -> CollisionShape3D:
	var node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = extent
	node.shape = shape
	return node


func _moving_barrier(at: Vector3, extent: Vector3, tint: Color) -> StaticBody3D:
	var barrier := StaticBody3D.new()
	barrier.position = at
	barrier.collision_layer = Layers.WORLD
	barrier.collision_mask = 0
	barrier.add_child(_collision(extent))
	var model := MeshInstance3D.new()
	model.mesh = FieldGeometry.chamfered_box()
	model.scale = Vector3(extent.x, minf(extent.y, 8.5), extent.z)
	model.position.y = (model.scale.y - extent.y) * .5
	var material := _building_material.duplicate() as StandardMaterial3D
	material.albedo_color = tint
	model.material_override = material
	barrier.add_child(model)
	add_child(barrier)
	return barrier


func open_gate(index: int) -> void:
	if index < _gates.size() and is_instance_valid(_gates[index]):
		var gate := _gates[index]
		gate.set_deferred("collision_layer", 0)
		gate.hide()


func break_service_door() -> void:
	service_door.set_deferred("collision_layer", 0)
	service_door.hide()
