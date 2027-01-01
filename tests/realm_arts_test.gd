extends Node
## Recorre las artes de Historia con las escenas, el director y los cuerpos físicos reales.
var host: CampaignHost
var hero: Player
var failures := 0
var titles := {}
var motions := {}


func _ready() -> void:
	run.call_deferred()


func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ",label)
	if not ok:
		failures += 1


func run() -> void:
	EventBus.hitstop_requested.disconnect(GameFeel._on_hitstop_requested)
	host = preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	host.start_chapter()
	host.waves.set_physics_process(false)
	hero = host.waves.player
	hero.reaction.hurt_hitstop = 0
	await ticks(6)
	var book := ArchiveRoster.BOOK
	for group in [book.tropas,book.subjefes,book.jefes]:
		for entry in group:
			var profile := load(ArchiveStory.ROOT + entry.id + ".tres") as EnemyData
			var count := 3 if profile is OgData else 1
			for phase in count:
				await exercise(profile,phase)
	check(titles.size() == 92 and motions.size() == 92, "92 poderes y coreografías individuales")
	print("REINOS: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func exercise(profile: EnemyData, phase: int) -> void:
	var scene := ArchiveStory.OFFICER if profile is HumbabaData else ArchiveStory.TROOP
	var art := profile.signature
	if profile is OgData:
		scene = load(ArchiveStory.GUARDIANS + String(profile.id) + ".tscn")
		art = (profile as OgData).arts[phase]
	check(art != null,profile.display_name + " · ficha")
	if art == null:
		return
	titles[art.title] = true
	motions[art.travel] = true
	hero.health.reset()
	hero.global_position = Vector3(0,.05,0)
	hero.velocity = Vector3.ZERO
	var unit := scene.instantiate() as AIEnemy
	unit.data = profile.duplicate()
	if unit is Humbaba:
		(unit.data as HumbabaData).opening_delay = .18
	unit.position = Vector3(0,.05,-minf(art.reach-.3,8.0))
	host.waves.container.add_child(unit)
	await ticks(3)
	if phase == 0:
		var body := unit.visual.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var mat := body.material_override as StandardMaterial3D
		check(mat != null and mat.normal_enabled and mat.normal_texture == FieldMaterials.SCALES
				and mat.albedo_texture == FieldMaterials.HIDE and body.mesh.surface_get_arrays(0)[Mesh.ARRAY_TANGENT] != null,
				profile.display_name + " · relieve orgánico")
	if phase > 0:
		unit.health.take_damage(unit.health.max_health*(.5 if phase==1 else .8))
	var entered := false
	for i in 100:
		if unit.state_machine.current_state is GuardianArtState:
			entered = true
			break
		await ticks(1)
	var label := profile.display_name + " · " + art.title
	check(entered,label + " · la IA decide lanzar")
	if not entered:
		unit.health.take_damage(99999)
		await ticks(30)
		return
	var cast := unit.state_machine.current_state as GuardianArtState
	var start := unit.global_position
	check(cast.art == art and cast.strokes.size() == art.strokes.size() and unit.motion.animator.current_animation == art.clip,label + " · fase, trazos y gesto")
	var ally: AIEnemy
	if art.effect == &"mend":
		ally = ArchiveStory.TROOP.instantiate() as AIEnemy
		ally.data = load(ArchiveStory.ROOT + "basan_guardia_refaita.tres")
		ally.position = unit.position + Vector3.RIGHT*2.4
		host.waves.container.add_child(ally)
		ally.state_machine.set_physics_process(false)
		ally.health.take_damage(40.0)
	var hp := hero.health.current
	var center := cast._field.global_position
	await ticks(floori(art.warning*45))
	check(hero.health.current == hp and not cast.strokes[0].hit.monitoring and cast._field.global_position == center,label + " · aviso fijo sin daño")
	check(unit.global_position.distance_to(start) > .02,label + " · desplazamiento")
	var duration := cast._end + (0.0 if unit is Humbaba else art.recovery)
	await ticks(ceili(duration*60)-floori(art.warning*45)+4)
	check(hero.health.current < hp and cast.strokes.is_empty(),label + " · impacto y salida")
	if is_instance_valid(ally):
		check(ally.health.current > ally.health.max_health - 40, "el custodio cura a la tropa herida")
		ally.health.take_damage(99999)
	if art.effect == &"echo":
		unit.health.take_damage(5)
		unit.health.take_damage(5)
	if art.effect == &"expose":
		check(unit.mark_left > 0,label + " · ventana vulnerable")
	hero.global_position = Vector3(0,.05,0)
	hero.velocity = Vector3.ZERO
	unit.state_machine.transition_to(&"GuardianArt")
	await ticks(6)
	if art.effect == &"echo":
		check(cast.strokes.size() == art.strokes.size()+2 and not (unit as Humbaba).echo_pending, "una sola réplica extra al recibir daño")
	hp = hero.health.current
	hero.global_position = Vector3(19,.05,9)
	# Los reflejos reactivos pueden alargar la segunda descarga.
	duration = cast._end + (0.0 if unit is Humbaba else art.recovery)
	await ticks(ceili(duration*60)+3)
	check(hero.health.current == hp and cast.strokes.is_empty(),label + " · se puede esquivar")
	unit.state_machine.transition_to(&"GuardianArt")
	unit.health.take_damage(99999)
	check(cast.strokes.is_empty() and not unit.has_token,label + " · cancelación al morir")
	await ticks(26)
