extends Node
## Recorre los avatares y sus habilidades en la escena de campaña real.
var failures := 0


func _ready() -> void:
	run.call_deferred()


func run() -> void:
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	for i in Arsenal.MECAS.size():
		host._select(i)
		host.start_chapter()
		while host._transitioning:
			await get_tree().process_frame
		host.waves.set_physics_process(false)
		var player := host.waves.player
		var spec: MechaData = Arsenal.MECAS[i]
		var target := WaveDirector.SOLDIER.instantiate() as AIEnemy
		target.position = player.position + Vector3.FORWARD * 3
		host.waves.container.add_child(target)
		target.health.max_health = 240
		target.health.reset()
		target.state_machine.set_physics_process(false)
		await _ticks(4)
		var animator := player.motion.animator
		_check(player.mech == spec and animator.get_animation_list().size() == 23, spec.title + " · rig y clips")
		player.health.take_damage(50)
		var hp := player.health.current
		player.add_grace(player.skills.lance_cost)
		player.state_machine.transition_to(&"Lance")
		_check(animator.current_animation == &"lance", spec.ability + " · animación")
		await _ticks(17)
		var ok := target.health.current < target.health.max_health
		match spec.id:
			&"aguas":
				ok = ok and target.velocity.z > 0
			&"legion":
				ok = ok and target.velocity.z < 0
			&"celo", &"olivo":
				ok = ok and player.is_invulnerable()
			&"pectoral":
				ok = ok and player.health.current > hp
			&"sierpe":
				ok = ok and target.state_machine.current_state.name == &"Hurt"
			&"lobo":
				ok = ok and target.hurtbox.incoming_multiplier > 1
		_check(ok, spec.ability + " · impacto")
	var hero := host.waves.player
	var attacker := WaveDirector.SOLDIER.instantiate() as AIEnemy
	attacker.position = hero.position + Vector3.FORWARD * 2
	host.waves.container.add_child(attacker)
	await _ticks(3)
	hero.state_machine.transition_to(&"Dodge")
	var dodge := hero.state_machine.current_state as DodgeState
	dodge._time = hero.reaction.parry_window - .001
	hero.hurtbox.receive_hit(attacker.hitbox)
	_check(attacker.state_machine.current_state.name == &"Hurt" and not dodge.consume_parry(), "desvío único dentro de ventana")
	hero.state_machine.transition_to(&"Dodge")
	dodge._time = hero.reaction.parry_window + .001
	_check(not dodge.consume_parry(), "fuera de la ventana")
	hero.state_machine.transition_to(&"Attack", {"attack_id": &"heavy_1"})
	hero.hitbox.hit_landed.emit(attacker.hurtbox)
	_check(attacker.velocity.y > 0 and (hero.state_machine.current_state as AttackState).can_follow, "lanzamiento")
	hero.state_machine.transition_to(&"Air", {"jump": hero.mobility.jump_velocity})
	var air := hero.state_machine.current_state as AirState
	for i in 3:
		_check(air.try_aerial_cut() and not air.try_aerial_cut(), "corte aéreo %d y espera" % (i+1))
		for tick in 30:
			if air.slash_left <= 0.0:
				break
			await _ticks(1)
	_check(not air.try_aerial_cut(), "límite de golpes aéreos")
	for item: RelicData in Arsenal.RELICS:
		item.equip(hero)
	_check(hero.skills.lance_cost < 40 and hero.mobility.air_jumps > 1, "reliquias acumuladas")
	_check((load("res://data/skills/divine.tres") as SkillData).lance_cost == 40, "datos compartidos intactos")
	print("ARSENAL: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func _ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _check(ok: bool, description: String) -> void:
	print("OK " if ok else "FAIL ", description)
	if not ok:
		failures += 1
