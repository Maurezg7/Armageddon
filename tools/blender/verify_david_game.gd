extends SceneTree

var failures := 0


func _initialize() -> void:
	verify.call_deferred()


func require(condition: bool, label: String) -> void:
	print("PASS " if condition else "FAIL ", label)
	if not condition:
		failures += 1


func load_glb(path: String) -> Node3D:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(path, state) != OK:
		return null
	return document.generate_scene(state)


func mesh_triangles(model: Node3D) -> int:
	var count := 0
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface: int in part.mesh.get_surface_count():
			var arrays := part.mesh.surface_get_arrays(surface)
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			count += (vertices.size() if indices.is_empty() else indices.size()) / 3
	return count


func verify() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1:
		push_error("Pass the absolute directory containing both David GLBs.")
		quit(2)
		return
	var model := load_glb(arguments[0].path_join("david.glb"))
	var projectile := load_glb(arguments[0].path_join("david_boleadora.glb"))
	require(model != null and projectile != null, "Character and projectile import independently")
	if model == null or projectile == null:
		quit(1)
		return
	root.add_child(model)
	root.add_child(projectile)
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	require(skeletons.size() == 1, "One skeleton")
	require(players.size() == 1, "One animation library")
	if skeletons.size() == 1:
		var skeleton := skeletons[0] as Skeleton3D
		require(skeleton.get_bone_count() == 17, "17 mechanical joints")
		require(skeleton.find_bone("Hand.R") != -1, "Right hand exists")
	var socket := model.find_child("BoleadoraSocket", true, false) as Node3D
	require(socket != null and projectile.find_children("*", "Skeleton3D", true, false).is_empty(),
		"Hand socket and standalone unskinned projectile")
	if socket != null and players.size() == 1:
		var animator := players[0] as AnimationPlayer
		var clips := animator.get_animation_list()
		require(clips.size() == 30 and animator.has_animation("run") and animator.has_animation("light_1"),
			"30 clips with locomotion and attack")
		var release_before := projectile.global_position
		animator.play("light_1")
		animator.advance(0.04)
		await process_frame
		var pose_a := socket.global_position
		# The release offsets below the hand, with forward-facing geometry in -Z.
		projectile.global_transform = socket.global_transform
		var launched_from := projectile.global_position
		animator.advance(0.31)
		await process_frame
		require(socket.global_position.distance_to(pose_a) > 0.01 and projectile.global_position == launched_from
			and launched_from.distance_to(release_before) > 0.1,
			"Attack animates hand socket independently of projectile")
	var body := mesh_triangles(model)
	var bolo := mesh_triangles(projectile)
	require(body + bolo >= 30000 and body + bolo <= 60000,
		"Budget: %d character + %d projectile triangles" % [body, bolo])
	require(model.find_child("Sword", true, false) != null and model.find_child("Launcher", true, false) != null,
		"Named sword and launcher meshes")
	require(model.find_child("Cape", true, false) is MeshInstance3D, "Separate skinned mantle")
	var textured := true
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface: int in part.mesh.get_surface_count():
			var mat := part.mesh.surface_get_material(surface) as BaseMaterial3D
			textured = textured and mat != null and mat.albedo_texture != null and mat.normal_texture != null 				and mat.roughness_texture != null and mat.metallic_texture != null and mat.emission_texture != null
	require(textured, "Baked albedo, normal, roughness, metallic and emission")
	print("DAVID: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
