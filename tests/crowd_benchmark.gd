extends Node

const WARMUP := 65
const SAMPLES := 120


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	var target_size := Vector2i(1280, 720) if "720" in OS.get_cmdline_user_args() else Vector2i(1920, 1080)
	get_window().content_scale_size = target_size
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	host.start_chapter()
	var waves := host.waves
	waves.set_physics_process(false)
	waves.player.set_invulnerable(true)
	waves.player.global_position.z = 14
	var count := 0
	for target in [4, 25, 50, 100]:
		while count < target:
			var soldier := WaveDirector.SOLDIER.instantiate() as AIEnemy
			soldier.position = Vector3(((count % 10) - 4.5) * 2, 0.1, 5 - floori(count / 10.0) * 2.3)
			waves.container.add_child(soldier)
			count += 1
		for i in WARMUP:
			await get_tree().process_frame
		var times: Array[float] = []
		var total_ms := 0.0
		var previous := Time.get_ticks_usec()
		for i in SAMPLES:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			var ms := float(now - previous) / 1000.0
			times.append(ms)
			total_ms += ms
			previous = now
		times.sort()
		var p95 := times[ceili(SAMPLES * 0.95) - 1]
		var fps := 1000.0 * SAMPLES / total_ms
		print("BENCH ", get_viewport().get_visible_rect().size,
			" px ", get_viewport().get_texture().get_size(), " n=", target,
			" FPS=", snappedf(fps, 0.1), " p95 ms=", snappedf(p95, 0.1),
			" draw=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	Soundscape.quit_game()
