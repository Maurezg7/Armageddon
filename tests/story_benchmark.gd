extends Node
## Prueba gráfica de tres encuentros. Sin leer ni escribir la partida del jugador.
const SAMPLE_FRAMES := 150
const WARMUP := 80


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Esta prueba necesita una ventana con render real.")
		get_tree().quit(2)
		return
	get_window().content_scale_size = Vector2i(1920, 1080)
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	host._open_history()
	for index in [0, 17, 26]:
		host.campaign_team.cleared = index
		host.campaign_team.stage = index
		host.campaign_team.checkpoint = 0 if index == 0 else 2
		host.sortie.open()
		host.sortie.start()
		await get_tree().physics_frame
		var hero := host.waves.player
		hero.set_invulnerable(true)
		hero.position = host.story.destination + Vector3(0,0,5)
		# La muestra requiere que ambos combatientes sigan vivos hasta el último cuadro.
		await get_tree().physics_frame
		await get_tree().physics_frame
		for enemy in host.story.remaining:
			enemy.hurtbox.invulnerable = true
			enemy.health.max_health *= 100.
			enemy.health.reset()
		for i in WARMUP:
			await get_tree().process_frame
		if host.story.remaining.is_empty():
			push_error("Encuentro sin enemigos")
			get_tree().quit(1)
			return
		var times: Array[float] = []
		var calls := 0.0
		var triangles := 0.0
		var physics := 0.0
		var start := Time.get_ticks_usec()
		var previous := start
		for i in SAMPLE_FRAMES:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now - previous) * .001)
			previous = now
			calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			triangles += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			physics += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		if host.story.remaining.is_empty():
			push_error("El encuentro terminó durante la medición")
			get_tree().quit(1)
			return
		times.sort()
		print("STORY %s %s px %s n=%d FPS=%.1f p95_ms=%.1f p99_ms=%.1f draw=%.1f primitives=%.0f physics_ms=%.2f" % [
			host.story.op.id, host.story.remaining[0].data.id, get_viewport().get_texture().get_size(),
			host.story.remaining.size(), 1000000.0 * SAMPLE_FRAMES / (previous - start),
			times[ceili(SAMPLE_FRAMES * .95) - 1], times[ceili(SAMPLE_FRAMES * .99) - 1],
			calls / SAMPLE_FRAMES, triangles / SAMPLE_FRAMES, physics * 1000.0 / SAMPLE_FRAMES])
		await host._return_to_menu()
	Soundscape.quit_game()
