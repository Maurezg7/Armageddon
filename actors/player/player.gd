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


func _ready() -> void:
	add_to_group(&"player")
	hitbox.source = self
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)
	hurtbox.hit_received.connect(_on_hit_received)
	_on_health_changed.call_deferred(health.current, health.max_health)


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
