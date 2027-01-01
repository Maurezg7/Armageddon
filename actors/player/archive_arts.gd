class_name ArchiveArts
extends RefCounted
## Z/X/C eligen y lanzan, Q repite la seleccionada y V ejecuta la definitiva.
const RULES: ArtRules = preload("res://data/archives89/art_rules.tres")
const KEYS := [&"special_one",&"special_two",&"special_three",&"ultimate"]
const CLIPS := [&"special_1",&"special_2",&"special_3",&"ultimate"]
const ELEMENTS := ["ice","fire","void"]
var selected := PackedInt32Array([0,0,0])
var sigil: Node3D
var _feedback := 0.0
var _feedback_text := ""


func color(relay: ArchiveRelay, index: int) -> Color:
	if relay.power.id == "merlin":
		return ArtEffect.ELEMENTS[index] if index < 3 else Color("#f1bcff")
	return relay.power.tint


func refresh(relay: ArchiveRelay) -> void:
	var slot := relay.roster.active
	if is_instance_valid(sigil):
		sigil.queue_free()
		sigil = null
	if relay.power.id == "merlin" and DisplayServer.get_name() != "headless":
		sigil = ArtEffect.sigil(relay.hero,color(relay,selected[slot]))
	_feedback = 0
	update_hud(relay)


func update_hud(relay: ArchiveRelay) -> void:
	var index := selected[relay.roster.active]
	relay.hud.ability = relay.power.specials[index]
	relay.hud._on_grace_changed(relay.hero.grace,relay.hero.skills.max_grace)
	relay.hud.show_arts(relay.power,index,relay.hero.grace,_feedback_text if _feedback > 0 else "")


func step(relay: ArchiveRelay, delta: float) -> void:
	if is_instance_valid(sigil):
		sigil.rotation.y += delta*1.35
		sigil.visible = relay.hero.is_on_floor() and not relay.hero.health.is_dead()
	if _feedback > 0:
		_feedback -= delta
		if _feedback <= 0:
			update_hud(relay)


func cycle(relay: ArchiveRelay, change: int) -> void:
	var slot := relay.roster.active
	selected[slot] = posmod(selected[slot]+change,3)
	refresh(relay)


func request(relay: ArchiveRelay, event: InputEvent) -> bool:
	var slot := relay.roster.active
	var index := -1
	if event.is_action_pressed(&"divine_skill"):
		index = selected[slot]
	else:
		for i in KEYS.size():
			if event.is_action_pressed(KEYS[i]):
				index = i
				break
	if index == -1:
		return false
	if index < 3 and selected[slot] != index:
		selected[slot] = index
		refresh(relay)
	var price := RULES.costs[index]
	if relay.hero.grace < price:
		_feedback_text = "%s    /    Faltan %d de Gracia" % [relay.power.specials[index],ceili(price-relay.hero.grace)]
		_feedback = 1.4
		update_hud(relay)
		return true
	_feedback_text = relay.power.specials[index].to_upper()
	_feedback = 1.15
	relay.hero.state_machine.transition_to(&"Lance", {"art":index})
	return true


func cast(relay: ArchiveRelay, dir: Vector3, index: int) -> void:
	var hero := relay.hero
	var power := relay.power
	if index == -1:
		var element := selected[relay.roster.active]
		var rules: ArtRules = RULES
		ArcaneBolt.fire(hero,dir,ELEMENTS[element],rules.bolt_damage[element],color(relay,element),RULES.bolt_range,true)
		return
	if index == 0:
		if power.id == "merlin":
			ArtEffect.burst(hero.get_parent(),hero.global_position,ArtEffect.ICE,power.radius,"ice",dir)
		relay.technique.cast(relay,dir)
		return
	var kind := power.patterns[index-1]
	var spec := RULES.patterns[kind]
	var tint := color(relay,index)
	var ultimate := index == 3
	var damage := spec.x * hero.attack_multiplier
	if kind == "fire":
		ArcaneBolt.fire(hero,dir,kind,damage,tint,spec.y)
		return
	if kind == "battery":
		for side in [-1,1]:
			var bolt := ArcaneBolt.fire(hero,dir,kind,damage,tint,spec.y)
			bolt.global_position += dir.cross(Vector3.UP) * side * .23
		return
	if kind == "fan":
		for i in range(-2,3):
			ArcaneBolt.fire(hero,dir.rotated(Vector3.UP,i*deg_to_rad(spec.z)*.25),kind,damage,tint,spec.y)
		return
	if kind == "frost":
		tint = ArtEffect.ICE
	elif kind == "flare":
		tint = ArtEffect.FIRE
	if ultimate or kind in ["ward","bash","counter","wall"]:
		ArchiveSkill._shield(hero,RULES.ultimate_guard if ultimate else RULES.cast_guard)
	if kind == "counter":
		relay.technique.counter_armed = true
	if kind == "oblique":
		var right := dir.cross(Vector3.UP)
		var side := -1.0 if hero.get_move_input().dot(right) < 0 else 1.0
		relay.technique.rush = (dir + right * side * .64).normalized() * spec.y * .5
	if kind in ["lunge","thrust","bash","gladius"]:
		relay.technique.rush = dir * spec.y * .53
	if kind == "cross":
		relay.technique.follow_left = .14
		relay.technique.follow_damage = damage
		relay.technique.cross_direction = dir
	var origin := hero.global_position
	ArtEffect.burst(hero.get_parent(),origin,tint,spec.y,kind,dir,ultimate)
	zone(hero,dir,kind,damage,ultimate)
	if kind == "ward":
		hero.health.heal(power.repair*.5)


static func visible_to(hero: Player, at: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(hero.global_position+Vector3.UP*1.25,at+Vector3.UP*1.25,Layers.WORLD)
	return hero.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


static func zone(hero: Player, dir: Vector3, kind: String, damage: float, ultimate: bool) -> void:
	if hero.enemy_registry == null:
		return
	var shape := RULES.patterns[kind]
	var cone := cos(deg_to_rad(shape.z*.5))
	for enemy: AIEnemy in hero.enemy_registry.enemies.duplicate():
		if not is_instance_valid(enemy) or enemy.health.is_dead():
			continue
		var delta := enemy.global_position-hero.global_position
		if delta.length_squared() > shape.y*shape.y:
			continue
		delta.y = 0
		var axis := delta.normalized()
		if delta.length_squared() > .25 and axis.dot(dir) < cone:
			continue
		if visible_to(hero,enemy.global_position):
			strike(hero,enemy,damage,kind,axis,shape.w,ultimate)


static func splash(hero: Player, main: AIEnemy, amount: float) -> void:
	if hero.enemy_registry == null:
		return
	for enemy: AIEnemy in hero.enemy_registry.enemies.duplicate():
		if enemy != main and not enemy.health.is_dead() and enemy.global_position.distance_squared_to(main.global_position) < 12.25 and visible_to(hero,enemy.global_position):
			strike(hero,enemy,amount,"flare",Vector3.ZERO,0,false)


static func strike(hero: Player, enemy: AIEnemy, damage: float, kind: String, axis: Vector3, force: float, ultimate: bool) -> bool:
	if enemy.health.is_dead() or enemy.hurtbox.invulnerable:
		return false
	var elite := enemy is Humbaba
	var dealt := damage * enemy.hurtbox.incoming_multiplier
	if ultimate and not elite:
		dealt = enemy.health.current
	if enemy is RealmGuardian:
		# Nunca saltar una fase, incluso contra un objetivo marcado con poca vida.
		var profile := enemy.data as OgData
		var fraction := profile.phase_two_at if enemy.phase == 1 else (profile.phase_three_at if enemy.phase == 2 else 0.0)
		var threshold := floorf(enemy.health.max_health * fraction)
		dealt = minf(dealt,maxf(0.0,enemy.health.current-threshold))
	dealt = minf(dealt,enemy.health.current)
	if dealt <= 0:
		return false
	EventBus.damage_dealt.emit(enemy.global_position+Vector3.UP,dealt,ultimate)
	enemy.health.take_damage(dealt,hero)
	if kind == "void" and not hero.health.is_dead():
		hero.health.heal(RULES.siphon)
	if enemy.health.is_dead():
		return true
	if kind in ["pierce","tether","fracture"]:
		enemy.mark_left = maxf(enemy.mark_left,3.0)
		enemy.set_mark(true)
	if kind == "fire":
		enemy.burn_left = 2.1
		enemy.burn_tick = .68
	if not elite:
		if force != 0:
			enemy.push(axis*force)
		if kind == "launch":
			enemy.launch(9.0)
		elif kind in ["ice","frost","bash","slam","tether","fracture"]:
			enemy.stun(.45 if kind == "ice" else 1.0)
	return true
