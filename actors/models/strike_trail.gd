class_name StrikeTrail
extends MeshInstance3D
## Cinta de posiciones reales del esqueleto, en coordenadas del mundo.
const LIFETIME := 0.15
var _rig: Skeleton3D
var _bone := -1
var _ribbon := ImmediateMesh.new()
var _points: Array[Vector3] = []
var _ages: Array[float] = []
var _tint: Color
var _extend := 0.0


func setup(hero: Player, aerial: bool, move := "") -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	_rig = hero.get_node("Visual").find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var foot := hero.mech.id in [&"gacela", &"arquero", &"sierpe"]
	var left := hero.mech.id == &"gacela" or (hero.mech.id == &"arquero" and aerial)
	if not move.is_empty():
		foot = move in ["low","front","side","heel","spin","knee","trip"]
		left = move in ["jab","frame","hook"]
	_bone = _rig.find_bone(("Foot" if foot else "Hand") + (".L" if left else ".R"))
	_extend = 0.20 if foot else 0.43
	_tint = hero.mech.tint
	mesh = _ribbon
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material_override = mat


func _physics_process(delta: float) -> void:
	if _bone < 0:
		return
	for i in _ages.size():
		_ages[i] += delta
	while not _ages.is_empty() and _ages[0] >= LIFETIME:
		_ages.pop_front()
		_points.pop_front()
	var bone := _rig.global_transform * _rig.get_bone_global_pose(_bone)
	_points.append(bone.origin + bone.basis.y * _extend)
	_ages.append(0.0)
	_ribbon.clear_surfaces()
	if _points.size() < 2:
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var normal := camera.global_basis.z
	_ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _points.size():
		var t := 1.0 - _ages[i] / LIFETIME
		var tangent := _points[mini(i+1, _points.size()-1)] - _points[maxi(0, i-1)]
		var span := tangent.cross(normal).normalized() * (0.025 + t * 0.11)
		_ribbon.surface_set_color(Color(_tint, 0.08 * t))
		_ribbon.surface_add_vertex(_points[i] - span)
		_ribbon.surface_set_color(Color(_tint.lightened(0.48), t * 0.93))
		_ribbon.surface_add_vertex(_points[i] + span)
	_ribbon.surface_end()
