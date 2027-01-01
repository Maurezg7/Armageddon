class_name ArtEffect
extends Node3D
## Efectos locales de corta duración. Sin luces por partícula ni colisiones nuevas.
const ICE := Color("#74eaff")
const FIRE := Color("#ff641b")
const DARK := Color("#ae65ff")
const ELEMENTS := [ICE,FIRE,DARK]
var _spin := 0.0
var _age := 0.0
var _life := 0.0
var _radius := 1.0
var _fade: StandardMaterial3D


static func material(tint: Color, alpha := 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(tint,alpha)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat


static func piece(parent: Node3D, shape: Mesh, mat: Material, at: Vector3) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = shape
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	mesh.position = at
	return mesh


static func ring(parent: Node3D, radius: float, mat: Material) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius = radius*.953
	torus.outer_radius = radius
	torus.rings = 42
	torus.ring_segments = 5
	return piece(parent,torus,mat,Vector3.ZERO)


static func sigil(parent: Node3D, tint: Color) -> Node3D:
	var seal := Node3D.new()
	parent.add_child(seal)
	seal.position.y = .09
	var mat := material(tint,.86)
	ring(seal,.79,mat)
	ring(seal,.61,mat)
	var needle := BoxMesh.new()
	needle.size = Vector3(.045,.025,.21)
	for i in 12:
		var a := i*TAU/12
		piece(seal,needle,mat,Vector3(sin(a),0,cos(a))*.78).rotation.y = a
	return seal


static func burst(parent: Node, at: Vector3, tint: Color, radius: float, kind: String, dir: Vector3, ultimate := false) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var fx := ArtEffect.new()
	parent.add_child(fx)
	fx.global_position = at + Vector3.UP*.12
	fx.rotation.y = atan2(-dir.x,-dir.z)
	fx._radius = radius
	fx._life = .72 if ultimate else .40
	fx._fade = material(tint,.92)
	var mat := fx._fade
	if kind in ["cut","sweep","cross","counter","spin","cleave","storm","thrust","lunge","bash","oblique","gladius","testudo"]:
		var span := ArchiveArts.RULES.patterns[kind].z
		var stripe := ImmediateMesh.new()
		stripe.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 41:
			var t := float(i)/40.0
			var a := deg_to_rad(span)*(t-.5)
			var axis := Vector3(sin(a),0,-cos(a))
			stripe.surface_add_vertex(axis)
			stripe.surface_add_vertex(axis*(1.0-.15*sin(t*PI)))
		stripe.surface_end()
		piece(fx,stripe,mat,Vector3.UP*.95).rotation.z = .14
		if kind in ["cross","storm","cleave"]:
			piece(fx,stripe,mat,Vector3.UP*1.12).rotation.z = -.22
		fx._spin = 4.0 if span >= 300 else 0.0
	else:
		ring(fx,1.0,mat)
		var spike := CylinderMesh.new()
		spike.radial_segments = 5
		spike.top_radius = .002
		spike.bottom_radius = .061 if ultimate else .041
		spike.height = 2.6 if ultimate else 1.28
		var count := 16 if ultimate else 9
		for i in count:
			var a := TAU*i/count
			var shard := piece(fx,spike,mat,Vector3(sin(a)*.88,spike.height*.33,cos(a)*.88))
			shard.rotation = Vector3(.44*cos(a),0,-.44*sin(a))
			if kind in ["void","eclipse","tether"]:
				shard.rotation += Vector3(0,a,1.35)
				fx._spin = 5
			if kind in ["rain","star"]:
				shard.rotation.z = PI
				shard.position.y += 4.0
				shard.create_tween().tween_property(shard,"position:y",.2,.42)
	if ultimate:
		ring(fx,.76,mat).rotation.x = .18
		ring(fx,.51,mat).rotation.z = -.22
		EventBus.camera_shake_requested.emit(.2,.28)


func _process(delta: float) -> void:
	_age += delta
	var t := clampf(_age/_life,0,1)
	var r := maxf(.01,_radius*(1.0-pow(1.0-t,3)))
	scale = Vector3(r,sin(t*PI)*.8+.2,r)
	rotation.y += delta * _spin
	_fade.albedo_color.a = 1.0-t*t
	if t >= 1:
		queue_free()
