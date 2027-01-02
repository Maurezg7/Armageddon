extends Node
## Monta las etapas y recorre cada control con la interacción de juego.
var failures := 0
var seen := {}
var host: CampaignHost


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	host = preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.interactive = false
	host.persist_progress = false
	add_child(host)
	host._open_history()
	check(host.history_mode and host.sortie.visible and host.campaign_team.available().size() == 24 and host.campaign_team.ids[0] == "david", "historia comienza con David")
	for i in 27:
		if not await stage(i):
			break
	check(seen.size() == 74, "74 identidades orgánicas en ruta")
	check(host.campaign_team.cleared == 27 and host.sortie.mission.text.contains("EPÍLOGO"), "cierre de Og")
	check(host.roster.cleared == 0 and host.chapter_index == 0, "sin tocar simulador ni clásico")
	print("HISTORIA: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func stage(index: int) -> bool:
	host.sortie.start()
	await ticks(6)
	var story := host.story
	if not is_instance_valid(story):
		check(false, "no hay escena %d" % index)
		return false
	var hero := host.waves.player
	var plan := story.op
	check(story.world.stage.stage_id == StringName(plan.id) and story.team.stage == index, plan.id + " ruta")
	check(not host.waves.is_physics_processing() and host.waves.wave_index == -1, plan.id + " sin oleadas clásicas")
	if plan.id == "neo_babylon_2":
		var ramp := story.world.get_node_or_null("EastRoofRamp") as StaticBody3D
		check(ramp != null and ramp.collision_layer == Layers.WORLD, "Gat tiene acceso físico a la azotea")
		check(story.world.is_clear(story.world.spawn, 2.0), "entrada de Gat despejada")
		for objective in story.world.objectives:
			check(story.world.is_clear(objective, 3.0), "plaza de Gat despejada")
	hero.set_invulnerable(true)
	if story is LinearHangarStory:
		return await linear_hangar(story as LinearHangarStory)
	for j in 3:
		var point := story.world.objectives[j]
		hero.position = point
		await ticks(4)
		check(story.fighting and story.remaining.size() == plan.squads[j].split(",").size(), plan.id + " encuentro %d" % j)
		for enemy in story.remaining.duplicate():
			var foe := enemy as AIEnemy
			var title := String(foe.data.id)
			var model := foe.visual.get_child(0) as Node3D
			check(model.scene_file_path.ends_with("/"+title+".glb") and foe.motion.animator.has_animation("run") and foe.motion.animator.has_animation("cleave"), title+" presenta su GLB")
			seen[title] = true
			if foe is RealmGuardian:
				check(foe.scene_file_path.ends_with("/"+title+".tscn") and ((foe is Og) == (index == 26)), title + " escena de soberano")
				check(foe.data.display_name == ArchiveRoster.BOOK.jefes[index/3].title.to_upper(), title + " soberano")
				for phase in [2,3]:
					foe.health.take_damage(foe.health.max_health*.345)
					await ticks(3)
					check(foe.phase == phase, title + " fase %d" % phase)
					if index == 17 and phase == 2:
						check(story.remaining.size() == 3 and story.remaining[1].data.id == &"japon_aka_oni" and story.remaining[2].data.id == &"japon_ao_oni", "escolta de Shuten-dōji")
					if index == 26:
						check(story.guarded and foe.hurtbox.invulnerable, "trono protegido")
						hero.position = story.destination
						await activate()
						check(not story.guarded and not foe.hurtbox.invulnerable, "vínculo cerrado")
			foe.health.take_damage(99999)
		await ticks(2)
		for guard in story.remaining.duplicate():
			guard.health.take_damage(99999)
		check(story.remaining.is_empty(), plan.id + " zona libre")
		if plan.escort and j==2:
			hero.position = point.lerp(story.world.objectives[1], .5)
			await ticks(300)
		hero.position = point
		await activate()
		if j < 2:
			check(story.team.checkpoint == j+1,plan.id + " guardado %d" % j)
			if story.point != j+1:
				return false
		if index==0 and j==1:
			check(story.team.rescued and story.team.available().size()==24, "rescate sin bloquear el hangar")
			var path := "user://test_archives89_story.cfg"
			check(story.team.save(path)==OK, "archivo de historia")
			var saved := ArchiveRoster.new()
			saved.read(path)
			check(saved.stage==0 and saved.checkpoint==2 and saved.rescued and saved.resources.has("david"),"restaurar el rescate")
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await ticks(6)
	check(host.campaign_team.cleared == index+1 and host.sortie.visible and host.story == null, plan.id+" salida")
	return host.story == null


func linear_hangar(story: LinearHangarStory) -> bool:
	var hero := story.waves.player
	check(story.world.objectives.size() == 6, "Hangar lineal: seis tramos")
	check(story._district._gates[0].collision_layer == Layers.WORLD, "el hangar comienza cerrado")
	var old_path := "user://test_hangar_legacy.cfg"
	var old_save := ConfigFile.new()
	old_save.set_value("sim", "stage", 0)
	old_save.set_value("sim", "checkpoint", 2)
	old_save.set_value("sim", "rescued", true)
	check(old_save.save(old_path) == OK, "crear guardado previo de Historia")
	var migrated := ArchiveRoster.new()
	migrated.read(old_path, true)
	check(migrated.stage == 0 and migrated.checkpoint == 0 and migrated.rescued, "guardado anterior retoma el hangar sin perder el rescate")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(old_path))
	var hit := hero.hitbox
	hit.damage = 10.0
	story._door_hurtbox.receive_hit(hit)
	await ticks(2)
	check(story.team.hangar_door_broken and story._district.service_door.collision_layer == 0, "el impacto en la chapa abre el patio")
	for section in story.SECTIONS.size():
		var interactions := 4 if section == 0 else (3 if section == 2 else 1)
		for step in interactions:
			if not await walk_linear(story):
				check(false, "tramo sin acceso: %s" % story.SECTIONS[section])
				return false
			if section == story.PRE_BOSS:
				check(story.remaining.size() == 1 and story.remaining[0].data.id == &"neo_babylon_1_sihon", "Sihón en la plaza de carga")
				await activate()
				check(story.point == section, "la salida de Sihón sigue cerrada durante el combate")
			for enemy in story.remaining.duplicate():
				seen[String(enemy.data.id)] = true
				enemy.health.take_damage(99999)
			if section == 2 and step == 2:
				check(story._rescued == 2, "dos grupos evacuados")
			await ticks(3)
			if section == story.PRE_BOSS and not await walk_linear(story):
				check(false, "acceso a la puerta de la plaza tras Sihón")
				return false
			await activate()
		if section == 2:
			check(story.team.checkpoint == 1, "punto de control anterior a Sihón")
			var path := "user://test_linear_hangar.cfg"
			check(story.team.save(path, true) == OK, "guardar estado lineal")
			var restored := ArchiveRoster.new()
			restored.read(path, true)
			check(restored.stage == 0 and restored.checkpoint == 1 and restored.hangar_door_broken, "restaurar baliza y destrucción")
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			host.start_chapter()
			await ticks(8)
			story = host.story as LinearHangarStory
			hero = story.waves.player
			hero.set_invulnerable(true)
			check(story.point == story.PRE_BOSS and story._rescued == 2, "reinicio en plaza con el rescate confirmado")
			check(story._district._gates[2].collision_layer == 0 and story._district._gates[3].collision_layer == Layers.WORLD, "reinicio restaura puertas abiertas y bloqueadas")
	await ticks(6)
	check(host.campaign_team.cleared == 1 and host.sortie.visible, "el corredor desbloquea Murallas de Gat")
	return host.story == null


func walk_linear(story: LinearHangarStory) -> bool:
	var hero := story.waves.player
	var actions: Array[StringName] = [&"move_left", &"move_right", &"move_forward", &"move_back"]
	var reached := false
	for frame in 480:
		var direction := story.destination - hero.position
		direction.y = 0.0
		if direction.length() <= 2.1 and hero.is_on_floor():
			reached = true
			break
		if story.point == 1:
			for enemy in story.remaining.duplicate():
				seen[String(enemy.data.id)] = true
				enemy.health.take_damage(99999)
		if story.point == story.PRE_BOSS and story.remaining.size() == 1:
			reached = true
			break
		direction = direction.normalized()
		var inputs := [-direction.x, direction.x, -direction.z, direction.z]
		for index in actions.size():
			if inputs[index] > 0.05:
				Input.action_press(actions[index], inputs[index])
			else:
				Input.action_release(actions[index])
		await get_tree().physics_frame
	for action in actions:
		Input.action_release(action)
	await ticks(5)
	return reached


func activate() -> void:
	Input.action_press(&"archive_interact")
	await ticks(49)
	Input.action_release(&"archive_interact")
	await ticks(2)


func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1
