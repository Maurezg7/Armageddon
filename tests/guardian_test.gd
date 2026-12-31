extends Node
## Ejecuta los 27 ataques con física real, al recibir el impacto y al salir de su huella.
var failures := 0
var host: CampaignHost
var hero: Player
var titles := {}
var layouts := {}


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	host = preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	host.start_chapter()
	host.waves.set_physics_process(false)
	hero = host.waves.player
	# El hitstop usa el reloj real. Aislarlo para que --fixed-fps no dilate la prueba.
	hero.reaction.hurt_hitstop = 0.0
	await _ticks(4)
	for chapter: ChapterData in CampaignHost.CAMPAIGN.chapters:
		var profile := chapter.boss
		_check(profile.arts.size() == 3, profile.display_name)
		for phase in range(1, 4):
			var art := profile.arts[phase - 1]
			titles[art.title] = true
			layouts[str(art.strokes)] = true
			await _exercise(profile, phase, art)
	_check(titles.size() == 27 and layouts.size() == 27, "27 técnicas distintas")
	print("GUARDIANES: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func _exercise(profile: OgData, phase: int, art: GuardianArt) -> void:
	hero.health.reset()
	hero.global_position = Vector3(0, 0.05, 0)
	var boss := WaveDirector.OG.instantiate() as Og
	boss.data = profile.duplicate() as OgData
	(boss.data as OgData).opening_delay = 0.10
	boss.position = Vector3(0, 0.05, -11)
	host.waves.container.add_child(boss)
	await _ticks(2)
	if phase > 1:
		boss.health.take_damage(boss.health.max_health * (0.50 if phase == 2 else 0.80))
	await _ticks(13)
	var cast := boss.state_machine.current_state as GuardianArtState
	_check(cast != null and cast.art == art and cast.strokes.size() == art.strokes.size(), art.title + " · fase y trazos")
	if cast == null:
		boss.queue_free()
		return
	var hp := hero.health.current
	var duration := cast._end
	await _ticks(24)
	_check(hero.health.current == hp and not cast.strokes[0].hit.monitoring, art.title + " · aviso seguro")
	await _ticks(ceili(duration * 60.0) + 20)
	_check(hero.health.current < hp and cast.strokes.is_empty(), art.title + " · impacto y recuperación")
	hero.global_position = Vector3(0, 0.05, 0)
	hero.velocity = Vector3.ZERO
	boss.state_machine.transition_to(&"GuardianArt")
	await _ticks(6)
	hp = hero.health.current
	hero.global_position = Vector3(20, 0.05, 8)
	await _ticks(ceili(duration * 60.0) + 5)
	_check(hero.health.current == hp and cast.strokes.is_empty(), art.title + " · evasión")
	boss.state_machine.transition_to(&"GuardianArt")
	boss.health.take_damage(99999.0)
	_check(cast.strokes.is_empty(), art.title + " · interrumpido al morir")
	await _ticks(25)


func _ticks(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _check(ok: bool, message: String) -> void:
	print("OK " if ok else "FAIL ", message)
	if not ok:
		failures += 1
