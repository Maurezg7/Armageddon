extends SceneTree
## godot --path . --script res://tools/render_portraits.gd
## Retratos a partir del GLB del juego. No requiere capturar la ventana del editor.
const BOOK := preload("res://data/archives89/catalog.tres")
const DAVID := preload("res://actors/models/david_avatar.tscn")
const OUTPUT := "res://art/portraits/"


func _initialize() -> void:
	render.call_deferred()


func render() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var stage := SubViewport.new()
	stage.size = Vector2i(160, 160)
	stage.transparent_bg = true
	stage.own_world_3d = true
	stage.msaa_3d = Viewport.MSAA_4X
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#c4d2ed")
	env.ambient_light_energy = .54
	camera.environment = env
	for spec in [[Vector3(-35, 140, 0), "#fff2da", 1.23], [Vector3(-12, -53, 0), "#ffd098", 1.65], [Vector3(-8, -119, 0), "#b0eaff", .51]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = spec[0]
		light.light_color = Color(spec[1])
		light.light_energy = spec[2]
		stage.add_child(light)
	var selected := OS.get_cmdline_user_args()
	for unit: ArchiveUnit in BOOK.mecas:
		if not selected.is_empty() and not selected.has(unit.id):
			continue
		var avatar := DAVID if unit.id == "david" else load("res://art/models/archives89/" + unit.id + ".glb") as PackedScene
		var model := avatar.instantiate() as Node3D
		stage.add_child(model)
		FieldMaterials.armor(model)
		var skeleton := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var head := skeleton.to_global(skeleton.get_bone_global_rest(skeleton.find_bone("Head")).origin)
		var target := head + Vector3.UP * .058 * unit.height_m
		camera.size = unit.height_m * .335
		camera.position = target + Vector3(1.7, .46, -5.4)
		camera.look_at(target)
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := stage.get_texture().get_image()
		if img.get_used_rect().size.x < 30 or img.save_png(OUTPUT + unit.id + ".png") != OK:
			push_error(unit.id)
			quit(1)
			return
		print(unit.id, " ", head)
		model.free()
	stage.free()
	root.get_node("Soundscape").quit_game()
