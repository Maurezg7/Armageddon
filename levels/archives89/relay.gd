class_name ArchiveRelay
extends Node

var roster: ArchiveRoster
var hero: Player
var power: MissionSkill
var technique := ArchiveSkill.new()
var arts := ArchiveArts.new()
var boosts := PackedFloat32Array()
var hud: Hud
# x integridad, y Gracia, z recarga de disciplina.
var reserve: Array[Vector3] = []
# x escudo, y ralentización, z multiplicador de marcha, w recarga de esquiva.
var effects: Array[Vector4] = []
var wait := 0.0
var _pending_slot := -1
var _out_left := 0.0
var radio := VBoxContainer.new()
var _labels: Array[Label] = []
var _status := Label.new()
var _refresh := 0.0
var _probe := PhysicsShapeQueryParameters3D.new()


func setup(team: ArchiveRoster, player: Player, display: Hud) -> void:
	roster = team
	hero = player
	hud = display
	for id in roster.ids:
		var state := Vector3(hero.health.max_health, ArchiveArts.RULES.opening_grace if roster.full_roster else 0.0, 0)
		var effect := Vector4.ZERO
		if roster.stage >= 0:
			state = roster.resources.get(id, state)
			state.x = clampf(state.x, 0.0, hero.health.max_health)
			state.y = clampf(state.y, 0.0, hero.skills.max_grace)
			effect = roster.effects.get(id, effect)
			wait = roster.relay_left
		reserve.append(state)
		effects.append(effect)
		boosts.append(roster.boosts.get(id, 0.0) if roster.stage >= 0 else 0.0)
	hero.relay = self
	var capsule := hero.get_node("CollisionShape3D") as CollisionShape3D
	# Comprobar penetración real. El pequeño margen evita rechazar un mero contacto con el piso.
	var shape := capsule.shape.duplicate() as CapsuleShape3D
	shape.height -= 0.02
	shape.radius -= 0.01
	_probe.shape = shape
	_probe.collision_mask = hero.collision_mask
	_probe.exclude = [hero.get_rid()]
	_build_radio()
	_restore(roster.active)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and hero.is_input_enabled():
		_request_slot(int(event.keycode) - KEY_1)


func _unhandled_input(event: InputEvent) -> void:
	if hero == null or not hero.is_input_enabled() or hero.health.is_dead():
		return
	if event.is_action_pressed(&"next_art") or event.is_action_pressed(&"previous_art"):
		if hero.state_machine.current_state is MoveState or hero.state_machine.current_state is AirState:
			arts.cycle(self,1 if event.is_action_pressed(&"next_art") else -1)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_DPAD_LEFT: _request_slot(0)
			JOY_BUTTON_DPAD_UP: _request_slot(1)
			JOY_BUTTON_DPAD_RIGHT: _request_slot(2)


func _request_slot(slot: int) -> void:
	if _pending_slot >= 0 or not _ready_to_switch(slot, false):
		return
	get_viewport().set_input_as_handled()
	if power.swap_out_time > 0 and hero.motion.animator.has_animation(&"swap_out") and hero.velocity.length_squared() < .01:
		_pending_slot = slot
		_out_left = power.swap_out_time
		hero.motion.play(&"swap_out", _out_left, true)
	else:
		switch_to(slot)


func _physics_process(delta: float) -> void:
	if _pending_slot >= 0:
		_out_left -= delta
		if not hero.state_machine.current_state is MoveState:
			_pending_slot = -1
		elif _out_left <= 0:
			var slot := _pending_slot
			_pending_slot = -1
			switch_to(slot)
	technique.step(self, delta)
	arts.step(self,delta)
	wait = maxf(0, wait - delta)
	for i in reserve.size():
		if i != roster.active:
			boosts[i] = maxf(0, boosts[i] - delta)
			reserve[i].z = maxf(0, reserve[i].z - delta)
			effects[i].x = maxf(0, effects[i].x - delta)
			effects[i].y = maxf(0, effects[i].y - delta)
			effects[i].w = maxf(0, effects[i].w - delta)
	_refresh -= delta
	if _refresh <= 0:
		_refresh_radio()


func _remember() -> void:
	reserve[roster.active] = Vector3(hero.health.current, hero.grace, hero.form_left)
	effects[roster.active] = hero.relay_effects()
	boosts[roster.active] = technique.burst_left


func _restore(slot: int) -> void:
	power = roster.skill(slot)
	technique.overdrive(hero, boosts[slot])
	hero.health.current = clampf(reserve[slot].x, 0, hero.health.max_health)
	hero.health.health_changed.emit(hero.health.current, hero.health.max_health)
	hero.grace = reserve[slot].y
	hero.add_grace(0)
	hero.form_left = reserve[slot].z
	hero.restore_relay_effects(effects[slot])
	arts.refresh(self)
	_refresh_radio()


## Guardar sólo un punto estable. Un relevo voluntario nunca ejecuta la reparación.
func capture(repair := false) -> void:
	if roster.stage < 0 or hero.health.is_dead():
		return
	_remember()
	roster.relay_left = wait
	for i in roster.ids.size():
		var id := roster.ids[i]
		roster.resources[id] = reserve[i]
		roster.effects[id] = effects[i]
		roster.boosts[id] = boosts[i]
	if not repair:
		return
	for id in roster.ids:
		var state := roster.resources[id]
		var rules := ArchiveRoster.RULES
		if state.x <= 0:
			state.x = hero.health.max_health * rules.checkpoint_revive
		else:
			state.x = minf(hero.health.max_health, state.x + hero.health.max_health * rules.checkpoint_repair)
		roster.resources[id] = state
		roster.effects[id] = Vector4(0, 0, 1, roster.effects[id].w)
	for i in roster.ids.size():
		reserve[i] = roster.resources[roster.ids[i]]
		effects[i] = roster.effects[roster.ids[i]]
	_restore(roster.active)


func rescue() -> bool:
	for i in reserve.size():
		if i != roster.active and reserve[i].x > 0:
			return switch_to(i, true)
	return false


func _ready_to_switch(slot: int, forced: bool) -> bool:
	if slot < 0 or slot >= reserve.size() or slot == roster.active or reserve[slot].x <= 0:
		return false
	if forced != hero.health.is_dead() or get_tree().paused:
		return false
	if not forced and (wait > 0 or not hero.is_on_floor() or not hero.state_machine.current_state is MoveState):
		return false
	return true


func switch_to(slot: int, forced := false) -> bool:
	if not _ready_to_switch(slot, forced):
		return false
	_probe.transform = (hero.get_node("CollisionShape3D") as CollisionShape3D).global_transform
	if not hero.get_world_3d().direct_space_state.intersect_shape(_probe, 1).is_empty():
		return false
	_pending_slot = -1
	_remember()
	technique.reset(hero)
	roster.active = slot
	# El cuerpo y la cámara permanecen donde estaban. El modelo nuevo no controla la física.
	var spec := roster.frame(slot)
	hero.move_speed *= spec.speed / hero.mech.speed
	hero.attack_multiplier *= spec.power / hero.mech.power
	hero.mech = spec
	hero.avatar_scene = spec.avatar
	hero.replace_avatar()
	var swap_time := roster.skill(slot).swap_in_time
	if not forced and swap_time > 0 and hero.motion.animator.has_animation(&"swap_in"):
		hero.motion.play(&"swap_in", swap_time, true)
	hud.ability = spec.ability
	hud._last_form = -1
	wait = ArchiveRoster.RULES.cooldown
	if forced:
		hero.hitbox.deactivate()
		hero.state_machine.transition_to(&"Move")
		hero.start_hurt_invulnerability()
	_restore(slot)
	return true


func _build_radio() -> void:
	radio.position = Vector2(22, 44)
	radio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(radio)
	for i in roster.ids.size():
		var unit := roster.unit(i)
		var portrait := ArchiveRoster.portrait(unit)
		var panel := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#0d1c1ee6")
		style.border_width_left = 3
		style.border_color = Color("#dfb479")
		style.content_margin_left = 6
		style.content_margin_right = 9
		style.content_margin_top = 3
		style.content_margin_bottom = 3
		panel.add_theme_stylebox_override("panel", style)
		radio.add_child(panel)
		var row := HBoxContainer.new()
		panel.add_child(row)
		row.add_theme_constant_override("separation", 8)
		var image := TextureRect.new()
		image.texture = portrait
		image.custom_minimum_size = Vector2(42, 40)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		row.add_child(image)
		var label := Label.new()
		label.custom_minimum_size.x = 174
		label.add_theme_font_size_override("font_size", 13)
		row.add_child(label)
		_labels.append(label)
	_status.add_theme_constant_override("outline_size", 4)
	_status.add_theme_font_size_override("font_size", 14)
	radio.add_child(_status)


func _refresh_radio() -> void:
	_refresh = 0.1
	for i in reserve.size():
		var active := i == roster.active
		var hp := hero.health.current if active else reserve[i].x
		var energy := hero.grace if active else reserve[i].y
		var left := hero.form_left if active else reserve[i].z
		var title := "%s [%d] %s" % ["▶" if active else "  ", i+1, roster.unit(i).title]
		var detail := "%d PV   ·   %d Gracia" % [ceili(hp), int(energy)]
		if left > 0.0:
			detail += "   E %.1f" % left
		if hp <= 0:
			detail = "FUERA DE SERVICIO"
		_labels[i].text = title + "\n" + detail
		_labels[i].modulate = Color("#a2f3c5") if active else Color("#e9d6af")
	_status.text = "RELEVO    %.1f s" % wait if wait > 0 else ""
