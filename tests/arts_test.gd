extends Node
## Lanza las artes por la máquina de estados y verifica impactos sobre cuerpos de la arena.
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
	for model in ArchiveRoster.BOOK.mecas:
		var team := ArchiveRoster.new()
		team.cleared = 24
		team.stage = 24
		var backup := "david" if model.id != "david" else "escipion"
		team.select([model.id, backup])
		var arena := preload("res://levels/survival.tscn").instantiate() as Level
		arena.auto_restart = false
		var hero := arena.get_node("Player") as Player
		hero.mech = team.frame(0)
		hero.avatar_scene = hero.mech.avatar
		var hud := arena.get_node("HUD") as Hud
		hud.fighter = hero
		hud.ability = hero.mech.ability
		add_child(arena)
		arena.get_node("WaveDirector").set_physics_process(false)
		var relay := ArchiveRelay.new()
		arena.add_child(relay)
		relay.setup(team, hero, hud)
		await ticks(8)
		hero.camera_rig.captured = true
		var target := WaveDirector.SOLDIER.instantiate() as AIEnemy
		var start := hero.position
		var front := hero.camera_rig.get_forward_flat()
		target.position = start + front * 3
		arena.get_node("Enemies").add_child(target)
		target.state_machine.set_physics_process(false)
		target.set_physics_process(false)
		target.health.max_health = 1000
		target.health.reset()
		await ticks(3)
		var kit := relay.power
		check(kit.specials.size() == 4 and kit.patterns.size() == 3 and not kit.school.is_empty(), model.title + " · repertorio")
		press(hero, &"ultimate")
		check(hero.state_machine.current_state is MoveState, model.title + " · V sin Gracia")
		if model.id == "merlin":
			check(hero.motion.animator.current_animation == "hover", "Merlin · levitación")
			target.position = start + front * 9 + Vector3.RIGHT * 1.5
			await ticks(3)
			for i in 3:
				var before := target.health.current
				var balance := hero.grace
				if i == 2:
					hero.health.take_damage(20, target)
				var hp := hero.health.current
				press(hero, &"attack_light")
				await ticks(38)
				check(target.health.current < before and hero.grace > balance, "Merlin · proyectil " + ArchiveArts.ELEMENTS[i])
				if i == 1:
					check(target.burn_left > 0, "Merlin · ignición")
				if i == 2:
					check(hero.health.current > hp, "Merlin · drenaje")
				relay.arts.cycle(relay, 1)
			target.burn_left = 0
			target.position = start + front * 3
			await ticks(3)
		for i in [1,2,3]:
			hero.position = start
			hero.velocity = Vector3.ZERO
			hero.add_grace(120)
			var hp := target.health.current
			var tag := model.title + " · " + kit.specials[i]
			press(hero, ArchiveArts.KEYS[i])
			check(hero.state_machine.current_state is LanceState and hero.grace == hero.skills.max_grace - ArchiveArts.RULES.costs[i], tag + " · coste")
			await ticks(5)
			check(hero.motion.animator.current_animation == ArchiveArts.CLIPS[i], tag + " · animación")
			await ticks(65)
			check((not is_instance_valid(target) or target.health.is_dead()) if i == 3 else target.health.current < hp, tag + " · impacto")
		if model.id == "merlin":
			var boss := WaveDirector.OG.instantiate() as Og
			boss.data = CampaignHost.CAMPAIGN.chapters[0].boss.duplicate()
			boss.position = start + front * 6
			arena.get_node("Enemies").add_child(boss)
			await ticks(3)
			boss.hurtbox.invulnerable = true
			check(not ArchiveArts.strike(hero,boss,10000,"eclipse",front,0,true) and boss.health.current == boss.health.max_health, "V respeta el escudo")
			boss.hurtbox.invulnerable = false
			ArchiveArts.strike(hero,boss,10000,"eclipse",front,0,true)
			check(boss.phase == 2 and not boss.health.is_dead(), "V respeta las fases")
		arena.queue_free()
		await arena.tree_exited
	print("ARTES: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func press(hero: Player, action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	hero.state_machine.current_state.handle_input(event)
