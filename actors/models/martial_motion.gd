class_name MartialMotion
extends RefCounted
## Dirección de animación ficticia por chasis. Los ángulos son ajustes de pose del rig.
# Guardia, recogida de piernas y contrapeso de torso, en grados.
const PROFILES := {
	"david": Vector3(13, 16, 6), "ragnar": Vector3(21, 7, 4),
	"merlin": Vector3(9, 12, -9), "leonidas": Vector3(24, 8, -5),
	"ramses": Vector3(17, 10, 4), "musashi": Vector3(8, 23, 13),
	"arjuna": Vector3(6, 19, -14), "gilgamesh": Vector3(25, 9, 3),
	"rostam": Vector3(20, 8, 9), "sun_wukong": Vector3(6, 29, -17),
	"cuauhtemoc": Vector3(16, 17, -12), "san_martin": Vector3(12, 20, 10),
	"cuchulainn": Vector3(10, 24, -9), "juana_de_arco": Vector3(16, 13, 5),
	"el_cid": Vector3(23, 11, -8), "escipion": Vector3(24, 9, 7),
	"ilya_muromets": Vector3(24, 5, 3), "yi_sun_sin": Vector3(18, 9, -4),
	"lapu_lapu": Vector3(11, 22, -13), "pachacutec": Vector3(22, 8, 6),
	"sundiata": Vector3(11, 18, 8), "nzinga": Vector3(10, 19, -10),
	"taytu": Vector3(19, 10, 5), "zumbi": Vector3(7, 27, -18),
}
const AIR: Array[StringName] = [&"jump", &"vault", &"double_jump", &"wall_jump", &"land"]
const COMBAT: Array[StringName] = [&"light_1", &"light_2", &"light_3", &"heavy_1", &"technique", &"aerial", &"special_1", &"special_2", &"special_3", &"ultimate"]


static func apply(animator: AnimationPlayer, id: String) -> void:
	id = "david" if id == "adan_david" else id
	if animator == null or not PROFILES.has(id) or not animator.has_animation_library(&""):
		return
	var profile: Vector3 = PROFILES[id]
	var library := animator.get_animation_library(&"").duplicate() as AnimationLibrary
	for clip in AIR + COMBAT:
		if not library.has_animation(clip):
			continue
		var animation := library.get_animation(clip).duplicate() as Animation
		_shape(animation, profile, clip in AIR, clip == &"land")
		library.remove_animation(clip)
		library.add_animation(clip, animation)
	animator.remove_animation_library(&"")
	animator.add_animation_library(&"", library)


static func _shape(animation: Animation, profile: Vector3, airborne: bool, landing: bool) -> void:
	for track in animation.get_track_count():
		if animation.track_get_type(track) != Animation.TYPE_ROTATION_3D:
			continue
		var path := animation.track_get_path(track)
		if path.get_subname_count() == 0:
			continue
		var bone := String(path.get_subname(path.get_subname_count() - 1))
		var side := -1.0 if bone.ends_with(".L") else 1.0
		var degrees := Vector3.ZERO
		if bone == "Spine":
			degrees = Vector3(6.0 if landing else -3.0, 0, profile.z)
		elif bone.begins_with("Forearm"):
			degrees.x = profile.x
		elif bone.begins_with("Arm"):
			degrees.z = side * profile.x * 0.40
		elif airborne and bone.begins_with("Thigh"):
			degrees.x = profile.y * (1.0 if side > 0 else 0.55)
		elif airborne and bone.begins_with("Shin"):
			degrees.x = -profile.y * 0.75
		else:
			continue
		for key in animation.track_get_key_count(track):
			var phase := animation.track_get_key_time(track, key) / maxf(animation.length, 0.001)
			var weight := sin(PI * clampf(phase, 0.0, 1.0))
			if not airborne:
				weight *= 0.5
			var offset := Quaternion.from_euler(degrees * (PI / 180.0) * weight)
			var pose: Quaternion = animation.track_get_key_value(track, key)
			animation.track_set_key_value(track, key, (pose * offset).normalized())
