class_name BaseEnemy
extends CharacterBody3D
## Enemigo base: vida, knockback, reacción al golpe y respawn opcional.
## La IA de combate se agrega en la Fase 2 sobre esta misma base.

@export var respawn_delay := 2.5
@export var knockback_friction := 22.0
@export var gravity := 32.0

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var visual: MeshInstance3D = $Visual

var _spawn_position := Vector3.ZERO
## Velocidad horizontal propia (la fija la IA). Se suma al knockback. Los dummies la dejan en cero.
var move_velocity := Vector3.ZERO
## Empuje de separación entre enemigos (lo fija el EnemyDirector). Los dummies lo dejan en cero.
var separation := Vector3.ZERO
var _knockback := Vector3.ZERO
var _material: StandardMaterial3D
var _alive := true
var _scale_tween: Tween


func _ready() -> void:
	add_to_group(&"enemies")
	_spawn_position = global_position
	# Material propio por instancia para poder hacer flash sin afectar a los demás.
	var base := visual.material_override as StandardMaterial3D
	if base != null:
		_material = base.duplicate() as StandardMaterial3D
		visual.material_override = _material
	hurtbox.hit_received.connect(_on_hit_received)
	health.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	if not _alive:
		return
	if is_on_floor():
		velocity.y = maxf(velocity.y, 0.0)
	else:
		velocity.y -= gravity * delta
	_knockback = _knockback.move_toward(Vector3.ZERO, knockback_friction * delta)
	velocity.x = _knockback.x + move_velocity.x + separation.x
	velocity.z = _knockback.z + move_velocity.z + separation.z
	move_and_slide()


func _on_hit_received(hitbox: Hitbox) -> void:
	if not _alive:
		return
	if hitbox.source != null:
		var away := global_position - hitbox.source.global_position
		away.y = 0.0
		if away.length_squared() > 0.001:
			_knockback = away.normalized() * hitbox.knockback
	_play_hit_reaction()


func _play_hit_reaction() -> void:
	if _material != null:
		_material.emission_enabled = true
		_material.emission = Color(1.0, 0.25, 0.1)
		_material.emission_energy_multiplier = 3.0
		create_tween().tween_property(_material, "emission_energy_multiplier", 0.0, 0.18)
	_restart_scale_tween(Vector3(1.22, 0.8, 1.22), 0.22, Tween.TRANS_ELASTIC, Tween.EASE_OUT, Vector3.ONE)


func _on_died() -> void:
	_alive = false
	EventBus.enemy_died.emit(self)
	set_deferred(&"collision_layer", 0)
	hurtbox.set_deferred(&"monitorable", false)
	_restart_scale_tween(visual.scale, 0.3, Tween.TRANS_BACK, Tween.EASE_IN, Vector3.ZERO)
	await _scale_tween.finished
	if respawn_delay > 0.0:
		await get_tree().create_timer(respawn_delay).timeout
		_respawn()


func _respawn() -> void:
	global_position = _spawn_position
	velocity = Vector3.ZERO
	_knockback = Vector3.ZERO
	move_velocity = Vector3.ZERO
	health.reset()
	collision_layer = Layers.ENEMY_BODY
	hurtbox.monitorable = true
	_alive = true
	_restart_scale_tween(Vector3.ZERO, 0.35, Tween.TRANS_BACK, Tween.EASE_OUT, Vector3.ONE)


func _restart_scale_tween(from: Vector3, duration: float, trans: Tween.TransitionType, ease_type: Tween.EaseType, to: Vector3) -> void:
	if _scale_tween != null and _scale_tween.is_valid():
		_scale_tween.kill()
	visual.scale = from
	_scale_tween = create_tween()
	_scale_tween.tween_property(visual, "scale", to, duration).set_trans(trans).set_ease(ease_type)
