extends Node
## Valida las 27 rutas con el suelo y las colisiones reales del nivel.
const ARENA := preload("res://levels/survival.tscn")
const CATALOG := preload("res://data/archives89/catalog.tres")
var failures := 0


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	var seen := {}
	var compare := {}
	check(ArchiveWorld.ATLAS.stages.size() == CATALOG.escenarios.size(), "27 rutas del manifiesto")
	for index in ArchiveWorld.ATLAS.stages.size():
		var arena := ARENA.instantiate() as Level
		var body := arena.get_node("Player/CollisionShape3D") as CollisionShape3D
		var capsule := PhysicsShapeQueryParameters3D.new()
		capsule.shape = body.shape
		capsule.collision_mask = Layers.WORLD
		var offset := body.position
		for child in ["Player", "Scenery", "Ziggurats", "Enemies", "EnemyDirector", "HUD", "WaveDirector"]:
			if arena.has_node(child):
				arena.get_node(child).free()
		var world := ArchiveWorld.new()
		world.configure(index)
		var tag := str(world.stage.stage_id)
		check(tag == CATALOG.escenarios[index].id and not seen.has(tag), tag + " · identidad")
		seen[tag] = true
		var signature := str(world.stage.route)
		check(not compare.has(signature) and world.objectives.size() == 3, tag + " · trazado propio")
		compare[signature] = true
		arena.add_child(world)
		add_child(arena)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var state := world.get_world_3d().direct_space_state
		check(world.get_node("Cover").get_child_count() == world.stage.cover.size(), tag + " · coberturas")
		check(world.is_clear(world.objectives[2], 9.0), tag + " · centro de combate")
		var at := world.spawn
		for j in world.objectives.size():
			var destination := world.objectives[j]
			capsule.transform = Transform3D(Basis.IDENTITY, at + offset)
			capsule.motion = destination - at
			var cast := state.cast_motion(capsule)
			var passable := cast.size() == 2 and is_equal_approx(cast[0], 1.0)
			for sample in range(31):
				var p := at.lerp(destination, float(sample)/30.0)
				if not world.is_clear(p, 2.35):
					passable = false
					break
				var ray := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 9.0, p + Vector3.DOWN, Layers.WORLD)
				var contact := state.intersect_ray(ray)
				if contact.is_empty() or contact.collider != arena.get_node("Ground"):
					passable = false
					break
			check(passable, tag + " · tramo %d" % (j + 1))
			at = destination
		var blocked := true
		for p in world.stage.cover:
			if world.is_clear(p):
				blocked = false
				break
		check(blocked and not world.is_clear(Vector3(0,0,30)), tag + " · exclusión de aparición")
		arena.queue_free()
		await get_tree().process_frame
	print("WORLD: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1
