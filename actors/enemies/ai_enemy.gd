class_name AIEnemy
extends BaseEnemy
## Enemigo con IA: BaseEnemy + datos (EnemyData) + StateMachine propia + Hitbox de ataque.
## La IA no busca nodos: el EnemyDirector le asigna `target` al registrarlo.

@export var data: EnemyData

var target: Node3D
var director: EnemyDirector
## Sentido en el que circula alrededor del MECA mientras espera (1 o -1).
var circle_sign := 1.0
## Fichas de ataque (las reparte el EnemyDirector).
var has_token := false
var wants_token := false
var wait_since_msec := 0
var token_granted_msec := 0
var separation_goal := Vector3.ZERO
## Instante (msec) desde el cual puede volver a atacar.
var attack_ready_at_msec := 0

@onready var state_machine: StateMachine = $StateMachine
@onready var hitbox: Hitbox = $Hitbox


func _ready() -> void:
	super._ready()
	health.max_health = data.max_health
	health.reset()
	hitbox.source = self
	hitbox.broadcast_feedback = false
	circle_sign = 1.0 if randf() < 0.5 else -1.0
	# Diferido: el EnemyDirector ya terminó su _ready y está escuchando.
	_announce.call_deferred()


func _physics_process(delta: float) -> void:
	if _alive and director != null:
		separation = separation.move_toward(separation_goal, director.data.separation_response * delta)
	super._physics_process(delta)


## Devuelve la ficha de ataque (si la tiene) y deja de pedirla. Es idempotente.
func release_token() -> void:
	if director != null:
		director.release_token(self)
	else:
		has_token = false
		wants_token = false


## Se pone en la cola de espera de fichas conservando el instante si ya estaba esperando.
func queue_for_token() -> void:
	if not wants_token:
		wants_token = true
		wait_since_msec = Time.get_ticks_msec()


func _announce() -> void:
	EventBus.enemy_spawned.emit(self)


## Distancia horizontal al cuadrado hasta el objetivo (sin raíz ni allocations).
func flat_distance_sq_to_target() -> float:
	var dx := target.global_position.x - global_position.x
	var dz := target.global_position.z - global_position.z
	return dx * dx + dz * dz


func flat_direction_to_target() -> Vector3:
	var dir := target.global_position - global_position
	dir.y = 0.0
	return dir.normalized() if dir.length_squared() > 0.0001 else Vector3.ZERO


func turn_toward(dir: Vector3, delta: float) -> void:
	var goal := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, goal, clampf(data.turn_speed * delta, 0.0, 1.0))


func forward() -> Vector3:
	return -global_basis.z


func can_attack() -> bool:
	return Time.get_ticks_msec() >= attack_ready_at_msec


## Primer ataque cuyo rango alcanza al objetivo, o null si ninguno.
func pick_attack(distance_sq: float) -> EnemyAttackData:
	for attack in data.attacks:
		if distance_sq <= attack.trigger_range * attack.trigger_range:
			return attack
	return null


## Brillo de aviso del ataque (0 = apagado, 1 = máximo). Es el telegrafiado visual.
func set_telegraph(amount: float, color: Color) -> void:
	if _material == null:
		return
	_material.emission_enabled = amount > 0.0
	_material.emission = color
	_material.emission_energy_multiplier = amount * 4.0


func _on_hit_received(incoming: Hitbox) -> void:
	if not _alive:
		return
	super._on_hit_received(incoming)
	state_machine.transition_to(&"Hurt")


func _on_died() -> void:
	state_machine.transition_to(&"Dead")
	await super._on_died()
	if respawn_delay <= 0.0:
		queue_free()
