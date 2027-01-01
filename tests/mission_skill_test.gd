extends Node
## Q se activa por la misma máquina de estados que en el juego.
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
	var seen := {}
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
		var tag := model.title + " · " + hero.mech.ability
		seen[hero.mech.ability] = true
		var spec := relay.power
		check(spec.id == model.id and hero.mech.ability == model.skill.get_slice(":", 0), tag + " / HUD")
		var target := (WaveDirector.ONI if model.id == "merlin" else WaveDirector.SOLDIER).instantiate() as AIEnemy
		target.position = hero.position + hero.camera_rig.get_forward_flat() * 3
		arena.get_node("Enemies").add_child(target)
		target.state_machine.set_physics_process(false)
		target.health.max_health = 1000
		target.health.reset()
		if target is Oni:
			target._phase = Oni.Phase.CLOAKED
		if model.id == "pachacutec":
			hero.apply_slow(.45, 8)
		await ticks(3)
		var start := hero.position
		var base_power := hero.attack_multiplier
		relay.wait = 5
		relay.reserve[1].x = 100
		hero.add_grace(hero.skills.lance_cost)
		var event := InputEventAction.new()
		event.action = &"divine_skill"
		event.pressed = true
		hero.state_machine.current_state.handle_input(event)
		check(hero.state_machine.current_state is LanceState and hero.grace == 0, tag + " / lanzamiento y coste")
		await ticks(19)
		var valid := true
		if spec.guard > 0:
			valid = hero.is_invulnerable()
		if spec.mark > 0:
			valid = valid and target.mark_left > 0
		if spec.projectiles > 0:
			valid = valid and target.health.current < 1000
		if spec.repair > 0:
			valid = valid and relay.reserve[1].x > 100
		if spec.charge > 0:
			valid = valid and relay.reserve[1].y > 0
		if spec.link > 0:
			valid = valid and relay.wait == 0
		if spec.jump > 0:
			valid = valid and hero.state_machine.current_state is AirState and hero.position.y > start.y
		if spec.radius > 0 and spec.damage > 0:
			valid = valid and target.health.current < 1000
		if spec.jump == 0 and (spec.advance != 0 or spec.side != 0):
			valid = valid and hero.position.distance_to(start) > .5
		match model.id:
			"merlin":
				valid = valid and not (target as Oni).is_cloaked()
			"escipion":
				valid = valid and relay.effects[1].x > 0
			"ragnar":
				valid = valid and hero.attack_multiplier > base_power
			"pachacutec":
				valid = valid and hero.get_slow_time_left() == 0
			"rostam":
				await ticks(17)
				valid = valid and hero.state_machine.current_state is PlungeState
			"el_cid", "leonidas", "cuchulainn":
				var incoming := target.hitbox
				incoming.damage = 70
				var hp := target.health.current
				hero.hurtbox.receive_hit(incoming)
				await ticks(7)
				valid = valid and hero.health.current == hero.health.max_health and target.health.current < hp
			"musashi", "lapu_lapu":
				await ticks(13)
				valid = valid and target.health.current <= 1000 - spec.damage * 2
		check(valid, tag + " / efecto")
		if model.id == "ragnar":
			await ticks(15)
			relay.wait = 0
			check(relay.switch_to(1) and is_equal_approx(hero.attack_multiplier, hero.mech.power), "sobrecarga aislada por unidad")
			relay.wait = 0
			check(relay.switch_to(0) and hero.attack_multiplier > hero.mech.power, "sobrecarga al volver")
		arena.queue_free()
		await arena.tree_exited
	check(seen.size() == 24, "24 maniobras de Gracia")
	print("MANIOBRAS: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)
