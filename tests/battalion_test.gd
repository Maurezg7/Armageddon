extends Node
## El contrato compara alturas de casco a suelas, excluyendo equipo, antenas en
## mochilas, lanzas y estandartes. La revisión de siluetas se realiza aparte.
const CLIPS := preload("res://tests/pilot_test.gd").CLIPS
var failures := 0
var geometry := {}


func _ready() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func run() -> void:
	var team := ArchiveRoster.new()
	team.cleared = 24
	for unit in ArchiveRoster.BOOK.mecas:
		var david := unit.id == "david"
		var path := "res://actors/models/david_avatar.tscn" if david else "res://art/models/archives89/%s.glb" % unit.id
		check(team.select([unit.id]) and team.frame(0).avatar.resource_path == path, unit.title + " · GLB propio")
		if not ResourceLoader.exists(path):
			continue
		var model := team.frame(0).avatar.instantiate() as Node3D
		add_child(model)
		FieldMaterials.armor(model)
		var hull := model.find_child("Armor_Spine" if david else "Hull", true, false) as MeshInstance3D
		var mat := hull.get_active_material(0) as StandardMaterial3D if hull != null else null
		var texture_ok := false
		if mat != null and david:
			texture_ok = mat.albedo_texture != null and mat.albedo_texture != FieldMaterials.ENAMEL and mat.metallic_texture != null
		elif mat != null:
			texture_ok = mat.normal_texture == FieldMaterials.MACHINING and mat.roughness_texture == FieldMaterials.WEAR and mat.albedo_texture == FieldMaterials.ENAMEL
		check(texture_ok and mat.normal_enabled and hull.mesh.surface_get_arrays(0)[Mesh.ARRAY_TANGENT] != null,
			unit.title + " · relieve y esmalte")
		var base_player := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var base_jump := base_player.get_animation(&"double_jump")
		var motion := ActorMotion.new(model, team.frame(0).martial_id)
		check(_pose_changed(base_jump, motion.animator.get_animation(&"double_jump")), unit.title + " · coreografía propia")
		motion.animator.advance(.1)
		await get_tree().physics_frame
		var skeletons := model.find_children("*","Skeleton3D",true,false)
		check(skeletons.size() == 1 and (skeletons[0] as Skeleton3D).get_bone_count() == 17, unit.title + " · esqueleto")
		var ap := motion.animator
		var valid := true
		var clips := Array(CLIPS) + ["special_1","special_2","special_3","ultimate"]
		if unit.id == "merlin":
			clips.append_array(["hover","glide"])
		for clip: String in clips:
			if ap == null or not ap.has_animation(clip) or ap.get_animation(clip).get_track_count() == 0:
				valid = false
		check(valid, unit.title + " · %d clips" % clips.size())
		if valid and skeletons.size() == 1:
			_measure(model, skeletons[0] as Skeleton3D, unit)
		model.queue_free()
		await model.tree_exited
	check(geometry.size() == 24, "24 geometrías diferentes")
	print("BATALLÓN: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func _pose_changed(base: Animation, changed: Animation) -> bool:
	for track in base.get_track_count():
		if base.track_get_type(track) != Animation.TYPE_ROTATION_3D:
			continue
		for key in base.track_get_key_count(track):
			var before: Quaternion = base.track_get_key_value(track, key)
			var after: Quaternion = changed.track_get_key_value(track, key)
			if absf(before.dot(after)) < 0.999:
				return true
	return false


func _measure(model: Node3D, skeleton: Skeleton3D, unit: ArchiveUnit) -> void:
	var floor_y := INF
	var top := -INF
	var minimum := INF
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	var shape := PackedInt64Array()
	var materials := true
	for mesh: MeshInstance3D in meshes:
		if mesh.skin == null:
			continue
		var tr := model.global_transform.affine_inverse() * mesh.global_transform
		for surface in mesh.mesh.get_surface_count():
			var arrays := mesh.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var stride := bones.size() / vertices.size()
			shape.append(hash(vertices))
			materials = materials and mesh.get_active_material(surface) != null and arrays[Mesh.ARRAY_TEX_UV] != null
			for i in vertices.size():
				var strongest := i * stride
				for offset in range(1, stride):
					if weights[i*stride+offset] > weights[strongest]:
						strongest = i*stride+offset
				var bind := bones[strongest]
				var joint := skeleton.find_bone(mesh.skin.get_bind_name(bind))
				if joint < 0:
					joint = mesh.skin.get_bind_bone(bind)
				var name_of_bone := skeleton.get_bone_name(joint)
				# La malla ya incluye la escala de exportación. Aplicar la inversa de enlace también en reposo.
				var rest := tr * skeleton.get_bone_global_rest(joint) * mesh.skin.get_bind_pose(bind) * vertices[i]
				if name_of_bone == &"Head":
					top = maxf(top, rest.y)
				elif name_of_bone.begins_with("Foot"):
					floor_y = minf(floor_y, rest.y)
				var posed := tr * skeleton.get_bone_global_pose(joint) * mesh.skin.get_bind_pose(bind) * vertices[i]
				minimum = minf(minimum, posed.y)
	geometry[hash(shape)] = unit.id
	print("MÉTRICA ", unit.id, " casco=", top, " piso=", floor_y, " reposo=", minimum)
	check(materials and not meshes.is_empty(), unit.title + " · materiales y UV")
	var visible_height := 2.51 if unit.id == "david" else unit.height_m
	check(absf(floor_y) < .02 and absf(top-floor_y-visible_height) < .08, unit.title + " · altura")
	check(absf(minimum) < .025, unit.title + " · apoyo en reposo")
