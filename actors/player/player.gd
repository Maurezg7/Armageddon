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

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var camera_rig: CameraRig = $CameraRig
@onready var state_machine: StateMachine = $StateMachine

var _hurt_iframes_left := 0.0
var _flash_material: StandardMaterial3D
var _flash_tween: Tween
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
	if _hurt_iframes_left <= 0.0:
		return
	_hurt_iframes_left -= delta
	if _hurt_iframes_left <= 0.0:
		# La esquiva y la muerte manejan su propia invulnerabilidad.
		var current := state_machine.current_state.name
		if current != &"Dodge" and current != &"Dead":
			hurtbox.invulnerable = false


## Invulnerabilidad tras un golpe: dura `reaction.invulnerable_time` aunque el aturdimiento termine antes.
func start_hurt_invulnerability() -> void:
	hurtbox.invulnerable = true
	_hurt_iframes_left = reaction.invulnerable_time


## Destello breve sobre todo el modelo del MECA (material_overlay con alfa decreciente).
func play_hit_flash() -> void:
	if _flash_material == null:
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_material.albedo_color = reaction.hurt_flash_color
	for mesh in _visual_meshes:
		mesh.material_overlay = _flash_material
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
	for child in $Visual.get_children():
		var mesh := child as MeshInstance3D
		if mesh != null:
			_visual_meshes.append(mesh)


func _clear_flash() -> void:
	for mesh in _visual_meshes:
		mesh.material_overlay = null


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
	var push := Vector3.ZERO
	if incoming.source != null:
		push = global_position - incoming.source.global_position
		push.y = 0.0
		if push.length_squared() > 0.001:
			push = push.normalized() * incoming.knockback * reaction.knockback_scale
	state_machine.transition_to(&"Hurt", {"knockback": push})


func _on_health_changed(current: float, max_value: float) -> void:
	EventBus.player_health_changed.emit(current, max_value)
