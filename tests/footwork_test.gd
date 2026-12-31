extends Node
var failures := 0


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	await host.start_chapter()
	host.waves.set_physics_process(false)
	host.waves.player.position = Vector3(0, .05, 11)
	var scenes := [WaveDirector.SOLDIER, WaveDirector.ONI, WaveDirector.HUMBABA]
	var routes := {}
	for i in 3 + CampaignHost.CAMPAIGN.chapters.size():
		var scene: PackedScene = scenes[i] if i < 3 else WaveDirector.OG
		var enemy := scene.instantiate() as AIEnemy
		if i >= 3:
			enemy.data = CampaignHost.CAMPAIGN.chapters[i - 3].boss
		enemy.position = Vector3(0, .05, 0)
		host.waves.container.add_child(enemy)
		enemy.apply_separation = false
		enemy.state_machine.set_physics_process(false)
		await ticks(8)
		var tag := enemy.data.display_name + " · "
		var ap := enemy.motion.animator
		check(ap.get_animation_list().size() >= 15, tag + "esqueleto")
		for step in [[Vector3.RIGHT * 2, "strafe_r"], [Vector3.LEFT * 2, "strafe_l"],
				[Vector3.BACK * 2, "backstep"], [Vector3.FORWARD * 1.5, "walk"], [Vector3.FORWARD * 8, "run"]]:
			enemy.move_velocity = enemy.global_basis * step[0]
			await ticks(12)
			check(ap.current_animation == step[1], tag + step[1])
		enemy.move_velocity = Vector3.ZERO
		if enemy is Og:
			var boss := enemy as Og
			boss.circle_sign = 1.0
			var goal := boss.footwork.guardian_goal(boss, Vector3.BACK, 10, 1.5)
			routes[goal.snapped(Vector3.ONE * .01)] = true
			check(boss.footwork.navigating_air() == ((boss.data as OgData).motif in ["storm", "beast"]), tag + "entrada")
			var charge := preload("res://data/enemy_attacks/og_charge.tres")
			boss.show_ground_marker(charge, .1)
			check(boss.ground_marker != null and is_equal_approx((boss.ground_marker.mesh as BoxMesh).size.z, 12.0) and boss.ground_marker.scale == Vector3.ONE, tag + "carril")
			boss.hide_ground_marker()
		if not enemy.footwork.navigating_air():
			enemy.footwork.bound(enemy, 1.25)
		await ticks(10)
		check(ap.current_animation == "bound" and enemy.position.y > .5 and not enemy.hitbox.monitoring, tag + "salto sin golpe")
		await ticks(52)
		check(enemy.is_on_floor() and not enemy.footwork.navigating_air(), tag + "apoyo")
		if enemy is Humbaba:
			enemy.pending_long = true
			enemy.pending_pause = 2.0
			enemy.state_machine.transition_to(&"Pattern")
			await ticks(5)
			check(ap.current_animation == "brace" and enemy.move_velocity.is_zero_approx(), tag + "recuperación")
		enemy.queue_free()
		await ticks(2)
	check(routes.size() == 9, "nueve trayectorias de entrada")
	print("PASOS: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1
