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
	hero.set_invulnerable(true)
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
