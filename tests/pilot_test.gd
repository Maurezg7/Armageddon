extends Node
## Prueba de importación y uso del GLB real en el controlador de combate.
const CLIPS := [
	"idle","run","walk","jump","fall","land","dash","light_1","light_2","light_3",
	"heavy_1","double_jump","execute","hurt","dead","wall_jump","vault","plunge",
	"technique","aerial","lance","rush_1","rush_2","rush_3","swap_in","swap_out"
]
var failures := 0


func _ready() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func run() -> void:
	EventBus.hitstop_requested.disconnect(GameFeel._on_hitstop_requested)
	var team := ArchiveRoster.new()
	team.unlock_rescue()
	team.select(["david", "escipion", "juana_de_arco"])
	var arena := preload("res://levels/survival.tscn").instantiate() as Level
	arena.auto_restart = false
	var hero := arena.get_node("Player") as Player
	hero.mech = team.frame(0)
	hero.avatar_scene = hero.mech.avatar
	var hud := arena.get_node("HUD") as Hud
	hud.fighter = hero
	add_child(arena)
	arena.get_node("WaveDirector").set_physics_process(false)
	var relay := ArchiveRelay.new()
	arena.add_child(relay)
	relay.setup(team, hero, hud)
	await ticks(12)
	check(hero.avatar_scene.resource_path == "res://actors/models/david_avatar.tscn", "piloto David de Archives ’89")
	var visual := hero.get_node("Visual")
	var rig := visual.find_child("*", true, false)
	var skeletons := visual.find_children("*", "Skeleton3D", true, false)
	check(rig != null and skeletons.size() == 1 and (skeletons[0] as Skeleton3D).get_bone_count() == 17, "esqueleto humanoide")
	var socket := visual.find_child("BoleadoraSocket", true, false)
	check(socket != null and socket.find_child("Boleadora", true, false) is MeshInstance3D,
		"boleadora independiente equipada en la mano")
	var spine := visual.find_child("Armor_Spine", true, false) as MeshInstance3D
	var material := spine.get_active_material(0) as StandardMaterial3D if spine != null else null
	check(material != null and material.albedo_texture != FieldMaterials.ENAMEL
		and material.normal_texture != null and material.metallic_texture != null,
		"atlas PBR de David")
	# El equipo desmontable no tiene piel. Medir el cuerpo y equipo rígido del rig.
	var skeleton := skeletons[0] as Skeleton3D
	var floor_y := INF
	var top := -INF
	var lowest := INF
	for mesh: MeshInstance3D in hero._visual_meshes:
		if mesh.skin == null:
			continue
		var to_local := hero.global_transform.affine_inverse() * mesh.global_transform
		for surface in mesh.mesh.get_surface_count():
			var arrays := mesh.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var stride := bones.size() / vertices.size()
			for i in vertices.size():
				var bind := bones[i * stride]
				var joint := skeleton.find_bone(mesh.skin.get_bind_name(bind))
				if joint < 0:
					joint = mesh.skin.get_bind_bone(bind)
				var rest := to_local * skeleton.get_bone_global_rest(joint) * mesh.skin.get_bind_pose(bind) * vertices[i]
				top = maxf(top, rest.y)
				if skeleton.get_bone_name(joint).begins_with("Foot"):
					floor_y = minf(floor_y, rest.y)
				var posed := to_local * skeleton.get_bone_global_pose(joint) * mesh.skin.get_bind_pose(bind) * vertices[i]
				lowest = minf(lowest, posed.y)
	print("DAVID · piso / altura / mínimo en idle  ", floor_y, " / ", top, " / ", lowest)
	check(absf(floor_y) <= .03 and absf(top - floor_y - 2.51) <= .05, "escala métrica y apoyo")
	check(absf(lowest) <= .03, "apoyo y despeje del equipo en idle")
	var ap := hero.motion.animator
	for clip: String in CLIPS:
		check(ap.has_animation(clip) and ap.get_animation(clip).length > 0 and ap.get_animation(clip).get_track_count() > 0, "clip " + clip)
	var original_collision := (hero.get_node("CollisionShape3D") as CollisionShape3D).shape
	var original_machine := hero.state_machine
	hero.camera_rig.captured = true
	Input.action_press(&"move_forward")
	await ticks(15)
	check(ap.current_animation == &"run" and hero.get_real_velocity().length() > 1, "desplazamiento")
	Input.action_release(&"move_forward")
	await ticks(20)
	hero.state_machine.transition_to(&"Air", {"jump": hero.mobility.jump_velocity})
	await ticks(6)
	check(ap.current_animation == &"jump" and hero.velocity.y > 0 and not relay.switch_to(1), "salto y bloqueo en vuelo")
	await ticks(60)
	var target := WaveDirector.SOLDIER.instantiate() as AIEnemy
	target.position = hero.position - hero.global_basis.z * 1.9
	arena.get_node("Enemies").add_child(target)
	target.state_machine.set_physics_process(false)
	await ticks(3)
	hero.state_machine.transition_to(&"Attack")
	await ticks(3)
	check(ap.current_animation == &"light_1", "ataque activo")
	await ticks(36)
	check(target.health.current < target.health.max_health, "impacto real contra soldado")
	target.queue_free()
	await ticks(8)
	hero.velocity = Vector3.ZERO
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_2
	relay._unhandled_key_input(key)
	check(ap.current_animation == &"swap_out", "salida de David por teclado")
	await ticks(9)
	check(team.active == 1 and hero.motion.animator.current_animation == &"swap_in", "entrada de Escipión")
	check(hero.avatar_scene.resource_path.ends_with("/escipion.glb"), "modelo de Escipión")
	relay.wait = 0
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_DPAD_RIGHT
	relay._unhandled_input(pad)
	await ticks(15)
	check(team.active == 2 and hero.avatar_scene.resource_path.ends_with("/juana_de_arco.glb"), "cruceta derecha despliega a Juana")
	relay.wait = 0
	check(relay.switch_to(0) and hero.motion.animator.has_animation("swap_in"), "regreso de David")
	check(hero.state_machine == original_machine and (hero.get_node("CollisionShape3D") as CollisionShape3D).shape == original_collision and visual.get_child_count() == 1, "misma lógica, cuerpo y colisión")
	print("PILOTO: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)
