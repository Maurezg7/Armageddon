class_name Player
extends CharacterBody3D
## MECA jugable (Adán David). Acá solo viven los datos y utilidades de movimiento;
## las acciones (mover, atacar, esquivar) son estados de la StateMachine.

@export var move_speed := 7.5
@export var acceleration := 48.0
@export var deceleration := 60.0
@export var turn_speed := 16.0
@export var gravity := 32.0

## Reacciones al daño y a la muerte (balance en data/player/reaction.tres).
@export var reaction: PlayerReactionData
## Auto-apuntado de los ataques (data/player/aim_assist.tres).
@export var aim_assist: AimAssistData

## Registro de enemigos vivos: lo asigna el EnemyDirector. Sin él no hay auto-apuntado.
var enemy_registry: EnemyDirector

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var camera_rig: CameraRig = $CameraRig
@onready var state_machine: StateMachine = $StateMachine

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
	hitbox.source = self
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)
	_setup_flash()
	hurtbox.hit_received.connect(_on_hit_received)
	_on_health_changed.call_deferred(health.current, health.max_health)


func _physics_process(delta: float) -> void:
	if _slow_left > 0.0:
		_slow_left -= delta
		_update_slow_tint()
	if _hurt_iframes_left <= 0.0:
		return
	_hurt_iframes_left -= delta
	if _hurt_iframes_left <= 0.0:
		# La esquiva y la muerte manejan su propia invulnerabilidad.
		var current := state_machine.current_state.name
		if current != &"Dodge" and current != &"Dead":
			set_invulnerable(false)


## Único punto de escritura de la invulnerabilidad del MECA. Los estados no tocan el hurtbox.
func set_invulnerable(value: bool) -> void:
	hurtbox.invulnerable = value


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
	for child in $Visual.get_children():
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
	state_machine.transition_to(&"Dead")


func _on_hit_received(incoming: Hitbox) -> void:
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
