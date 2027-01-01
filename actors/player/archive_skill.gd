class_name ArchiveSkill
extends RefCounted
## Efectos de Q exclusivos de la campaña y el simulador de Archives ’89.
var dodge_left := 0.0
var counter_armed := false
var plunge_left := 0.0
var follow_left := 0.0
var follow_damage := 0.0
var cross_direction := Vector3.ZERO
var rush := Vector3.ZERO
var burst_left := 0.0
var _guard_origin := Vector3.ZERO
var _field_left := 0.0
var _field_radius := 0.0
var _field_time := 0.0


func reset(hero: Player) -> void:
	if burst_left > 0:
		hero.attack_multiplier /= hero.relay.power.boost
	burst_left = 0.0
	counter_armed = false
	cross_direction = Vector3.ZERO
	plunge_left = 0.0
	follow_left = 0.0
	dodge_left = 0.0
	rush = Vector3.ZERO


func overdrive(hero: Player, duration: float) -> void:
	if duration > 0 and burst_left <= 0:
		hero.attack_multiplier *= hero.relay.power.boost
	burst_left = duration


func step(relay: ArchiveRelay, delta: float) -> void:
	var hero := relay.hero
	if hero.shield_left <= 0:
		counter_armed = false
	dodge_left = maxf(0, dodge_left - delta)
	if _field_left > 0:
		_field_left = maxf(0, _field_left - delta)
		if _guard_origin.distance_squared_to(hero.global_position) <= _field_radius * _field_radius:
			_shield(hero, minf(_field_left, _field_time))
	if burst_left > 0:
		burst_left = maxf(0, burst_left - delta)
		if burst_left == 0:
			hero.attack_multiplier /= relay.power.boost
	if follow_left > 0:
		follow_left = maxf(0, follow_left - delta)
		if follow_left == 0 and not hero.health.is_dead():
			if cross_direction != Vector3.ZERO:
				ArchiveArts.zone(hero,cross_direction,"cross",follow_damage,false)
				cross_direction = Vector3.ZERO
			else:
				_pulse(hero, relay.power, follow_damage)
	if plunge_left > 0:
		plunge_left = maxf(0, plunge_left - delta)
		if plunge_left == 0 and hero.state_machine.current_state is AirState:
			hero.state_machine.transition_to(&"Plunge")
			return
	if rush != Vector3.ZERO:
		if not hero.state_machine.current_state is LanceState:
			rush = Vector3.ZERO
			return
		# El barrido de CharacterBody recorta el desplazamiento al primer obstáculo.
		var velocity := rush.normalized() * relay.power.rush_speed
		var travel := (velocity * delta).limit_length(rush.length())
		var collision := hero.move_and_collide(travel)
		rush = Vector3.ZERO if collision != null or rush.is_equal_approx(travel) else rush - travel


func parry(hero: Player) -> bool:
	if not counter_armed or hero.shield_left <= 0:
		return false
	counter_armed = false
	var spec := hero.relay.power
	# El bloqueo nace en el callback de la física. Resolver después del contacto.
	follow_left = maxf(.05,spec.riposte_delay)
	follow_damage = spec.bonus if spec.bonus > 0 else ArchiveArts.RULES.patterns["counter"].x * 1.5
	return true


func cast(relay: ArchiveRelay, dir: Vector3) -> void:
	var hero := relay.hero
	var spec := relay.power
	_shield(hero, spec.guard)
	relay.wait = maxf(0, relay.wait - spec.link)
	counter_armed = spec.id in ["leonidas", "cuchulainn", "el_cid"]
	if spec.repair > 0 or spec.charge > 0 or spec.id == "escipion":
		for i in relay.reserve.size():
			if i == relay.roster.active or relay.reserve[i].x <= 0:
				continue
			relay.reserve[i].x = minf(hero.health.max_health, relay.reserve[i].x + spec.repair)
			relay.reserve[i].y = minf(hero.skills.max_grace, relay.reserve[i].y + spec.charge)
			if spec.id == "escipion":
				relay.effects[i].x = maxf(relay.effects[i].x, spec.guard)
		if spec.id == "juana_de_arco":
			hero.health.heal(spec.repair)
	if spec.jump > 0:
		plunge_left = spec.duration
		hero.state_machine.transition_to(&"Air", {"jump":spec.jump, "momentum":dir * spec.advance})
		return
	if spec.projectiles > 0:
		var aim := hero.find_aim_target(dir)
		for i in spec.projectiles:
			var angle := (i - (spec.projectiles - 1) * .5) * spec.spread
			var damage := spec.damage
			if spec.id == "arjuna" and aim != null and aim.mark_left > 0:
				damage += spec.bonus
			var shot := DivineLance.launch(hero, dir.rotated(Vector3.UP, angle), damage)
			if spec.mark > 0:
				shot.hit_landed.connect(_on_pierce.bind(spec.mark))
		return
	if spec.boost > 1:
		overdrive(hero, spec.duration)
	if spec.id == "ramses":
		_field_left = spec.duration
		_field_radius = spec.radius
		_guard_origin = hero.global_position
		_field_time = spec.field_refresh
	if spec.id == "pachacutec":
		hero.apply_stability()
	if spec.advance != 0 or spec.side != 0:
		var right := dir.cross(Vector3.UP)
		rush = dir * spec.advance + right * spec.side * (-1.0 if hero.get_move_input().dot(right) < 0 else 1.0)
	var damage := spec.damage
	if spec.id == "musashi" and dodge_left > 0:
		damage += spec.bonus
		dodge_left = 0
	if spec.followup > 0:
		follow_left = spec.followup
		follow_damage = damage
	_pulse(hero, spec, damage)


static func _shield(hero: Player, duration: float) -> void:
	if duration > 0 and not hero.health.is_dead():
		hero.shield_left = maxf(hero.shield_left, duration)
		hero.set_invulnerable(true)


static func _on_pierce(zone: Hurtbox, duration: float) -> void:
	var enemy := zone.owner as AIEnemy
	if enemy != null and not enemy.health.is_dead():
		enemy.mark_left = maxf(enemy.mark_left, duration)
		enemy.set_mark(true)


static func _pulse(hero: Player, spec: MissionSkill, damage: float) -> void:
	Shockwave.spawn(hero.get_parent(), hero.global_position, spec.radius, spec.tint)
	if hero.enemy_registry == null:
		return
	# Puede haber bajas durante el recorrido del registro.
	for enemy: AIEnemy in hero.enemy_registry.enemies.duplicate():
		var offset := enemy.global_position - hero.global_position
		if offset.length_squared() > spec.radius * spec.radius or enemy.health.is_dead():
			continue
		if enemy.hurtbox.invulnerable or not ArchiveArts.visible_to(hero,enemy.global_position):
			continue
		if enemy is Oni and spec.id == "merlin":
			enemy.reveal(spec.mark)
		if spec.mark > 0:
			enemy.mark_left = maxf(enemy.mark_left, spec.mark)
			enemy.set_mark(true)
		if not enemy is Humbaba:
			if spec.force != 0:
				enemy.push(offset.normalized() * spec.force)
			if spec.stun > 0:
				enemy.stun(spec.stun)
		if damage > 0 and not enemy.hurtbox.invulnerable:
			EventBus.damage_dealt.emit(enemy.global_position + Vector3.UP, damage, true)
			enemy.health.take_damage(damage, hero)
