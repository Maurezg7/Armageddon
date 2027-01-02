class_name Player
extends CharacterBody3D
## MECA jugable (Adán David). Acá solo viven los datos y utilidades de movimiento;
## las acciones (mover, atacar, esquivar) son estados de la StateMachine.

@export var avatar_scene: PackedScene

@export var move_speed := 7.5
@export var acceleration := 48.0
@export var deceleration := 60.0
@export var turn_speed := 16.0
@export var gravity := 32.0

## Reacciones al daño y a la muerte (balance en data/player/reaction.tres).
@export var reaction: PlayerReactionData
## Salto, dash aéreo y caída (data/player/mobility.tres).
@export var mobility: MobilityData
## Gracia, Lanza de Belén y ejecuciones (data/skills/divine.tres).
@export var skills: SkillData
## Auto-apuntado de los ataques (data/player/aim_assist.tres).
@export var aim_assist: AimAssistData

## Registro de enemigos vivos: lo asigna el EnemyDirector. Sin él no hay auto-apuntado.
var enemy_registry: EnemyDirector

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var camera_rig: CameraRig = $CameraRig
@onready var state_machine: StateMachine = $StateMachine

var relay: ArchiveRelay
var mech: MechaData = Arsenal.MECAS[0]
var shield_left := 0.0
var attack_multiplier := 1.0
var motion: ActorMotion
var form_left := 0.0
var form_used_air := false
var grace := 0.0
## Enemigo que se puede ejecutar ahora (null si ninguno).
var execute_candidate: AIEnemy

var _execute_scan_left := 0.0
var _execute_marker: Label3D
var _hurt_iframes_left := 0.0
var _slow_multiplier := 1.0
var _slow_left := 0.0
var _flash_material: StandardMaterial3D
var _flash_tween: Tween
var _flash_active := false
var _slow_material: StandardMaterial3D
var _slow_tint_on := false
var _visual_meshes: Array[MeshInstance3D] = []


func _ready() -> void:
	add_to_group(&"player")
	skills = skills.duplicate()
	reaction = reaction.duplicate()
	mobility = mobility.duplicate()
	move_speed *= mech.speed
	attack_multiplier = mech.power
	hurtbox.blocked.connect(_on_blocked)
	hitbox.hit_landed.connect(_on_melee_hit)
	state_machine.state_changed.connect(_sound_state)
	hitbox.source = self
	hitbox.hit_landed.connect(func(_hurtbox: Hurtbox) -> void: add_grace(skills.grace_per_hit))
	EventBus.enemy_died.connect(func(_enemy: Node3D) -> void: add_grace(skills.grace_per_kill))
	if avatar_scene == null:
		MechaModel.build($Visual)
	else:
		replace_avatar()
		state_machine.state_changed.connect(_animate_state)
	_setup_execute_marker()
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)
	_setup_flash()
	hurtbox.hit_received.connect(_on_hit_received)
	_broadcast_health.call_deferred()
	add_grace.call_deferred(0.0)


func _broadcast_health() -> void:
	_on_health_changed(health.current, health.max_health)


func relay_effects() -> Vector4:
	var dodge := state_machine.get_state(&"Dodge") as DodgeState
	var cooldown := maxf(0, (dodge._ready_at_msec - Time.get_ticks_msec()) / 1000.0)
	return Vector4(shield_left, get_slow_time_left(), get_speed_multiplier(), cooldown)


func restore_relay_effects(effects: Vector4) -> void:
	shield_left = effects.x
	_slow_left = effects.y
	_slow_multiplier = clampf(effects.z, 0, 1) if _slow_left > 0 else 1.0
	var dodge := state_machine.get_state(&"Dodge") as DodgeState
	dodge._ready_at_msec = Time.get_ticks_msec() + ceili(effects.w * 1000)
	set_invulnerable(_hurt_iframes_left > 0)
	_update_slow_tint()


func replace_avatar() -> void:
	_visual_meshes.clear()
	for child in $Visual.get_children():
		$Visual.remove_child(child)
		child.free()
	var model := avatar_scene.instantiate() as Node3D
	$Visual.add_child(model)
	FieldMaterials.armor(model)
	motion = ActorMotion.new(model, mech.martial_id if not mech.martial_id.is_empty() else String(mech.id))
	if _flash_material != null:
		_setup_flash()
		_refresh_overlay()


func _sound_state(previous: StringName, current: StringName) -> void:
	if relay != null and previous == &"Dodge" and relay.power.id == "musashi":
		relay.technique.dodge_left = relay.power.duration
	if current == &"Execute":
		Soundscape.mecha_attack(self, "execute", true)
	elif current not in [&"Hurt", &"Attack", &"Lance"] and not (previous == &"Dodge" and current == &"Air"):
		Soundscape.cue(current)


func _animate_state(previous: StringName, current: StringName) -> void:
	if current == &"Move" and previous in [&"Air", &"Discipline"] and is_on_floor():
		motion.play(&"land", 0.16 if get_move_input().length_squared() > 0.01 else 0.25, true)
		return
	motion.player_state(self, current)


func _physics_process(delta: float) -> void:
	form_left = maxf(0.0, form_left - delta)
	if is_on_floor() and not state_machine.current_state is DisciplineState:
		form_used_air = false
	if motion != null and state_machine.current_state != null:
		match state_machine.current_state.name:
			&"Move", &"Air":
				var swapping := relay != null and motion.animator.current_animation in [&"swap_in", &"swap_out"]
				if not swapping or not motion.animator.is_playing() or velocity.length_squared() > 0.01:
					motion.player_state(self, state_machine.current_state.name)
	if shield_left > 0.0:
		shield_left = maxf(0.0, shield_left - delta)
		if shield_left == 0.0 and _hurt_iframes_left <= 0.0 and state_machine.current_state.name not in [&"Dodge", &"Execute", &"Dead"]:
			set_invulnerable(false)
	_update_execute_candidate(delta)
	if _slow_left > 0.0:
		_slow_left -= delta
		_update_slow_tint()
	if _hurt_iframes_left <= 0.0:
		return
	_hurt_iframes_left -= delta
	if _hurt_iframes_left <= 0.0:
		# La esquiva y la muerte manejan su propia invulnerabilidad.
		var current := state_machine.current_state.name
		if current not in [&"Dodge", &"Dead", &"Execute"]:
			set_invulnerable(false)


func add_grace(amount: float) -> void:
	grace = clampf(grace + amount, 0.0, skills.max_grace)
	EventBus.grace_changed.emit(grace, skills.max_grace)


func spend_grace(amount: float) -> void:
	add_grace(-amount)


## Onda expansiva visual (sin daño: el daño lo hace el hitbox).
func spawn_shockwave(radius: float) -> void:
	Shockwave.spawn(get_parent(), global_position, radius, Color(1.0, 0.75, 0.3))


func _setup_execute_marker() -> void:
	_execute_marker = Label3D.new()
	_execute_marker.text = "F"
	_execute_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_execute_marker.no_depth_test = true
	_execute_marker.font_size = 120
	_execute_marker.outline_size = 24
	_execute_marker.pixel_size = 0.006
	_execute_marker.modulate = Color(1.0, 0.8, 0.25)
	_execute_marker.top_level = true
	_execute_marker.visible = false
	add_child(_execute_marker)


## Recorre el registro 10 veces por segundo (no por frame). Los jefes no se ejecutan.
func _update_execute_candidate(delta: float) -> void:
	_execute_scan_left -= delta
	if _execute_scan_left <= 0.0:
		_execute_scan_left = 0.1
		execute_candidate = find_execute_target()
	var shown := is_instance_valid(execute_candidate) and not execute_candidate.health.is_dead()
	_execute_marker.visible = shown
	if shown:
		_execute_marker.global_position = execute_candidate.global_position + Vector3.UP * 2.7


func find_execute_target() -> AIEnemy:
	if enemy_registry == null:
		return null
	var best: AIEnemy = null
	var best_sq := skills.execute_range * skills.execute_range
	for enemy in enemy_registry.enemies:
		if enemy is Humbaba or enemy.health.is_dead():
			continue
		if enemy.health.current > enemy.health.max_health * skills.execute_threshold:
			continue
		var distance_sq := global_position.distance_squared_to(enemy.global_position)
		if distance_sq <= best_sq:
			best_sq = distance_sq
			best = enemy
	return best


## Único punto de escritura de la invulnerabilidad del MECA. Los estados no tocan el hurtbox.
func set_invulnerable(value: bool) -> void:
	hurtbox.invulnerable = value or shield_left > 0.0


func is_invulnerable() -> bool:
	return hurtbox.invulnerable


## Invulnerabilidad tras un golpe: dura `reaction.invulnerable_time` aunque el aturdimiento termine antes.
func start_hurt_invulnerability() -> void:
	set_invulnerable(true)
	_hurt_iframes_left = reaction.invulnerable_time


## Slow de movimiento. Un slow nuevo nunca multiplica al activo: se queda el más fuerte
## y la duración se refresca. No afecta a la esquiva ni a los avances de los ataques.
func apply_slow(multiplier: float, duration: float) -> void:
	if duration <= 0.0 or multiplier >= 1.0:
		return
	multiplier = maxf(multiplier, 0.0)
	_slow_multiplier = minf(_slow_multiplier, multiplier) if _slow_left > 0.0 else multiplier
	_slow_left = maxf(_slow_left, duration)
	_update_slow_tint()


func apply_stability() -> void:
	_slow_left = 0
	_slow_multiplier = 1.0
	_update_slow_tint()


## Factor aplicado a la velocidad de carrera (1.0 sin slow).
func get_speed_multiplier() -> float:
	return _slow_multiplier if _slow_left > 0.0 else 1.0


func get_slow_time_left() -> float:
	return maxf(_slow_left, 0.0)


## ¿Se está mostrando el tinte de slow sobre el MECA?
func is_slow_tint_visible() -> bool:
	return _slow_tint_on


## Destello breve sobre todo el modelo del MECA (material_overlay con alfa decreciente).
func play_hit_flash() -> void:
	if _flash_material == null:
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_material.albedo_color = reaction.hurt_flash_color
	_flash_active = true
	_refresh_overlay()
	var faded := reaction.hurt_flash_color
	faded.a = 0.0
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash_material, "albedo_color", faded, reaction.hurt_flash_time)
	_flash_tween.tween_callback(_clear_flash)


func _setup_flash() -> void:
	_flash_material = StandardMaterial3D.new()
	_flash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash_material.no_depth_test = false
	_slow_material = StandardMaterial3D.new()
	_slow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_slow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for child in $Visual.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if mesh != null:
			_visual_meshes.append(mesh)


func _clear_flash() -> void:
	_flash_active = false
	_refresh_overlay()


## Tinte del slow: alfa pleno mientras dura y se apaga en los últimos `slow_tint_fade_time` s.
func _update_slow_tint() -> void:
	var left := maxf(_slow_left, 0.0)
	if left <= 0.0:
		if _slow_tint_on:
			_slow_tint_on = false
			_refresh_overlay()
		return
	var color := reaction.slow_tint_color
	if reaction.slow_tint_fade_time > 0.0:
		color.a *= clampf(left / reaction.slow_tint_fade_time, 0.0, 1.0)
	_slow_material.albedo_color = color
	if not _slow_tint_on:
		_slow_tint_on = true
		_refresh_overlay()


## Un solo overlay por malla: el destello de daño tiene prioridad sobre el tinte del slow.
func _refresh_overlay() -> void:
	var overlay: Material = null
	if _flash_active:
		overlay = _flash_material
	elif _slow_tint_on:
		overlay = _slow_material
	for mesh in _visual_meshes:
		mesh.material_overlay = overlay


## Objetivo del auto-apuntado para una dirección de ataque (null si no hay). Una vez por ataque.
func find_aim_target(aim_dir: Vector3) -> AIEnemy:
	if aim_assist == null or enemy_registry == null:
		return null
	return AimAssist.pick_target(global_position, aim_dir, enemy_registry.enemies, aim_assist)


## Dirección de movimiento en el mundo, relativa a la cámara. Cero si no hay input.
func get_move_input() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	return camera_rig.get_move_basis() * Vector3(input.x, 0.0, input.y)


## Hacia dónde apunta un ataque: el input actual, o hacia donde mira la cámara.
func get_attack_direction() -> Vector3:
	var dir := get_move_input()
	if dir.length_squared() > 0.01:
		return dir.normalized()
	return camera_rig.get_forward_flat()


func is_input_enabled() -> bool:
	return camera_rig.captured


func face_direction(dir: Vector3) -> void:
	rotation.y = atan2(-dir.x, -dir.z)


func turn_toward(dir: Vector3, delta: float) -> void:
	var target := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, target, clampf(turn_speed * delta, 0.0, 1.0))


func apply_gravity(delta: float) -> void:
	if is_on_floor():
		velocity.y = maxf(velocity.y, 0.0)
	else:
		velocity.y -= gravity * delta


## Orden en Hurtbox.receive_hit: take_damage (puede emitir died) y recién después hit_received.
func _on_died() -> void:
	if relay != null and relay.rescue():
		return
	state_machine.transition_to(&"Dead")


func _on_hit_received(incoming: Hitbox) -> void:
	# El golpe letal se resolvió en la unidad anterior antes de esta señal.
	if relay != null and is_invulnerable() and _hurt_iframes_left > 0:
		return
	play_hit_flash()
	if health.is_dead():
		return
	if incoming.on_hit_slow_time > 0.0:
		apply_slow(incoming.on_hit_slow_multiplier, incoming.on_hit_slow_time)
	var push := Vector3.ZERO
	if incoming.source != null:
		push = global_position - incoming.source.global_position
		push.y = 0.0
		if push.length_squared() > 0.001:
			push = push.normalized() * incoming.knockback * reaction.knockback_scale
	state_machine.transition_to(&"Hurt", {"knockback": push})


func _on_health_changed(current: float, max_value: float) -> void:
	EventBus.player_health_changed.emit(current, max_value)


func _on_blocked(incoming: Hitbox) -> void:
	if relay != null and relay.technique.parry(self):
		return
	var dodge := state_machine.current_state as DodgeState
	var enemy := incoming.source as AIEnemy
	if dodge == null or enemy == null or not dodge.consume_parry():
		return
	if not enemy is Humbaba:
		enemy.stun(reaction.parry_stun)
	add_grace(reaction.parry_grace)
	spawn_shockwave(2.5)
	EventBus.hitstop_requested.emit(0.08)
	EventBus.banner_requested.emit("DESVÍO PERFECTO", "+%d Gracia" % int(reaction.parry_grace))


func _on_melee_hit(zone: Hurtbox) -> void:
	var enemy := zone.owner as AIEnemy
	if enemy == null or enemy is Humbaba or enemy.health.is_dead():
		return
	var state := state_machine.current_state
	if state is AttackState and (state as AttackState).rush_move in ["trip", "drive"]:
		enemy.stun(0.95)
	elif state is AttackState and (state as AttackState).rush_move in ["upper", "knee"]:
		enemy.launch(mobility.launch_velocity * 0.85)
		(state as AttackState).can_follow = true
	elif state is AttackState and (state as AttackState).current_attack.id == &"heavy_1":
		enemy.launch(mobility.launch_velocity)
		(state as AttackState).can_follow = true
	elif state is AirState:
		enemy.launch(mobility.aerial_lift)
