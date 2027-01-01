extends Node
## Prueba de integración: monta los 9 capítulos, genera los enemigos, derrota cada oleada y comprueba el final.
var failures := 0
var host: CampaignHost

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	host = (load("res://levels/campaign/campaign.tscn") as PackedScene).instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	for i in CampaignHost.CAMPAIGN.chapters.size():
		_check(host.chapter_index == i,"checkpoint %d" % i)
		host.start_chapter()
		await get_tree().process_frame
		var chapter := CampaignHost.CAMPAIGN.chapters[i]
		var waves := host.waves
		_check(waves.boss_profile == chapter.boss and waves.data == chapter.survival,"datos: "+str(chapter.id))
		_check(host.arena.has_node("CampaignScenery"),"paisaje: "+chapter.landmark)
		_check(host.arena.has_node("CampaignHazard") == (i>0),"peligro del frente: "+str(chapter.id))
		_check(waves.player.avatar_scene != null and not waves.player._visual_meshes.is_empty()
			and waves.player.motion != null and waves.player.motion.animator.has_animation(&"idle"),
			"MECA con malla y animación")
		waves.data = waves.data.duplicate() as SurvivalData
		waves.data.spawn_interval = 0.0
		waves.data.between_waves = 0.0
		waves.player.set_invulnerable(true)
		waves.start_next_wave()
		var last_wave := -1
		var saw_boss := false
		for tick in 250:
			await get_tree().physics_frame
			if not is_instance_valid(waves):
				break
			for node in waves.container.get_children():
				if node is AIEnemy:
					var enemy := node as AIEnemy
					if enemy is Og:
						saw_boss = true
						_check(enemy.data.display_name == chapter.boss.display_name,"jefe: "+chapter.boss.display_name)
					if not enemy.health.is_dead():
						enemy.health.take_damage(99999)
			last_wave = maxi(last_wave,waves.wave_index)
			if waves.wave_index == waves.data.waves.size()-1 and waves.alive == 0:
				break
		await get_tree().process_frame
		await get_tree().process_frame
		_check(saw_boss and last_wave == chapter.survival.waves.size()-1,"todas las oleadas: "+str(chapter.id))
	_check(host._completed,"epílogo desbloqueado")
	print("CAMPAÑA: "+("PASS" if failures == 0 else "FAIL (%d)" % failures))
	get_tree().quit(0 if failures == 0 else 1)

func _check(ok: bool,message: String) -> void:
	print(("OK   " if ok else "FAIL ")+message)
	if not ok:
		failures += 1
