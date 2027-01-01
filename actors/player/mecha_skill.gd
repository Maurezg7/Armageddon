class_name MechaSkill
extends RefCounted


static func cast(player: Player, direction: Vector3) -> void:
	if player.relay != null:
		player.relay.technique.cast(player.relay, direction)
		return
	var spec := player.mech
	var damage := player.skills.lance_damage * spec.skill_power
	match spec.id:
		&"adan_david":
			DivineLance.launch(player, direction)
		&"nave", &"arquero", &"gacela":
			var count := 7 if spec.id == &"arquero" else 3
			if spec.id == &"gacela":
				count = 2
				var air := player.state_machine.get_state(&"Air") as AirState
				air.air_jumps_left = player.mobility.air_jumps
				air.air_dashes_left = player.mobility.air_dashes
			for i in count:
				var angle := (i - (count - 1) * 0.5) * 0.16
				DivineLance.launch(player, direction.rotated(Vector3.UP, angle), damage)
		_:
			if spec.id in [&"celo", &"olivo"]:
				player.shield_left = spec.duration
				player.set_invulnerable(true)
			if spec.id in [&"pectoral", &"olivo"]:
				player.health.heal(damage)
			Shockwave.spawn(player.get_parent(), player.global_position, spec.radius, spec.tint)
			if player.enemy_registry == null:
				return
			# Las bajas retiran unidades del registro durante la iteración.
			for enemy: AIEnemy in player.enemy_registry.enemies.duplicate():
				var offset := enemy.global_position - player.global_position
				if offset.length_squared() > spec.radius * spec.radius:
					continue
				if spec.id == &"lobo":
					enemy.mark_left = spec.duration
					enemy.set_mark(true)
				elif not enemy is Humbaba:
					if spec.id == &"sierpe":
						enemy.stun(spec.duration)
					elif spec.id in [&"aguas", &"legion"]:
						enemy.push(offset.normalized() * spec.impulse * (-1 if spec.id == &"aguas" else 1))
				EventBus.damage_dealt.emit(enemy.global_position + Vector3.UP, damage, true)
				enemy.health.take_damage(damage, player)
