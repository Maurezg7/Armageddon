class_name AIEnemy
extends BaseEnemy
## Enemigo con IA: BaseEnemy + datos (EnemyData) + StateMachine propia + Hitbox de ataque.
## La IA no busca nodos: el EnemyDirector le asigna `target` al registrarlo.

@export var data: EnemyData

var target: Node3D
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
	# Diferido: el EnemyDirector ya terminó su _ready y está escuchando.
	_announce.call_deferred()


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
