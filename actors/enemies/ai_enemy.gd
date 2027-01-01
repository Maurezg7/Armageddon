class_name AIEnemy
extends BaseEnemy
## Enemigo con IA: BaseEnemy + datos (EnemyData) + StateMachine propia + Hitbox de ataque.
## La IA no busca nodos: el EnemyDirector le asigna `target` al registrarlo.

@export var data: EnemyData

var signature_ready := true
var mark_left := 0.0
var burn_left := 0.0
var burn_tick := 0.0
var _unmarked_color: Color
var motion: ActorMotion
var footwork := EnemyFootwork.new()
var target: Node3D
var director: EnemyDirector
## Sentido en el que circula alrededor del MECA mientras espera (1 o -1).
var circle_sign := 1.0
## Fichas de ataque (las reparte el EnemyDirector).
var has_token := false
var wait_radius := 0.0
var wants_token := false
var wait_since_msec := 0
var token_granted_msec := 0
var separation_goal := Vector3.ZERO
## Lado (1 o -1) y posición dentro del lado que le asigna el Director al dar la ficha.
var flank_side := 1.0
var flank_rank := 0
## true mientras el estado Chase lo está llevando a una posición de flanqueo.
var is_flanking := false
## Marcador plano del telegrafiado GROUND_MARKER (solo existe si algún ataque lo usa).
var ground_marker: MeshInstance3D
var _marker_material: StandardMaterial3D
## false = ignora el empuje de separación del Director (jefes).
var apply_separation := true
## Instante (msec) desde el cual puede volver a atacar.
var attack_ready_at_msec := 0

@onready var state_machine: StateMachine = $StateMachine
@onready var hitbox: Hitbox = $Hitbox


func _enter_tree() -> void:
	# Sólo Historia necesita este estado en tropas y oficiales. Se registra antes
	# del _ready de la máquina, sin precargar las escenas de los tres arquetipos.
	if data != null and data.signature != null and not $StateMachine.has_node("GuardianArt"):
		var cast := load("res://actors/enemies/states/guardian_art_state.gd").new() as State
		cast.name = &"GuardianArt"
		$StateMachine.add_child(cast)


func _ready() -> void:
	super._ready()
	health.max_health = data.max_health
	health.reset()
	hitbox.source = self
	hitbox.broadcast_feedback = false
	circle_sign = 1.0 if randf() < 0.5 else -1.0
	_setup_ground_marker()
	motion = EnemyModel.build(visual, _material, data)
	_unmarked_color = _material.albedo_color
	state_machine.state_changed.connect(_animate_state)
	# Diferido: el EnemyDirector ya terminó su _ready y está escuchando.
	_announce.call_deferred()


func _physics_process(delta: float) -> void:
	if burn_left > 0.0 and _alive:
		burn_left -= delta
		burn_tick -= delta
		if burn_tick <= 0:
			burn_tick += .68
			if not hurtbox.invulnerable and target is Player:
				ArchiveArts.strike(target as Player,self,ArchiveArts.RULES.burn_damage,"burn",Vector3.ZERO,0,false)
				Shockwave.spawn(get_parent(),global_position,.83,ArtEffect.FIRE)
	if mark_left > 0.0:
		mark_left = maxf(0.0, mark_left - delta)
		if mark_left == 0.0:
			set_mark(false)
	if _alive and director != null and apply_separation:
		separation = separation.move_toward(separation_goal, director.data.separation_response * delta)
	super._physics_process(delta)
	if _alive:
		footwork.update(self, delta)


func _animate_state(_previous: StringName, current: StringName) -> void:
	match current:
		&"Hurt":
			motion.play(&"hurt", data.stagger_time, true)
		&"Dead":
			motion.play(&"dead", 0.30)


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


## ¿El MECA está lo bastante dañado como para flanquearlo?
func should_flank() -> bool:
	var player := target as Player
	if player == null:
		return false
	return player.health.current <= player.health.max_health * data.flank_health_threshold


## Posición lateral/trasera asignada, relativa al frente actual del MECA.
func flank_slot() -> Vector3:
	var player := target as Player
	var front := -player.global_basis.z
	front.y = 0.0
	front = front.normalized()
	var angle := minf(data.flank_angle_deg + data.flank_angle_step_deg * flank_rank, 175.0)
	var offset := front.rotated(Vector3.UP, deg_to_rad(angle) * flank_side) * data.flank_distance
	return player.global_position + offset


## Ángulo (grados) entre el frente del MECA y la dirección hacia este enemigo.
func angle_from_player_front() -> float:
	var player := target as Player
	var front := -player.global_basis.z
	front.y = 0.0
	var from_player := global_position - player.global_position
	from_player.y = 0.0
	if front.length_squared() < 0.0001 or from_player.length_squared() < 0.0001:
		return 0.0
	return rad_to_deg(front.normalized().angle_to(from_player.normalized()))


func turn_toward(dir: Vector3, delta: float) -> void:
	var goal := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, goal, clampf(data.turn_speed * delta, 0.0, 1.0))


func forward() -> Vector3:
	return -global_basis.z


func can_use_signature(distance_sq: float) -> bool:
	var art := data.signature
	if not signature_ready or art == null or distance_sq > art.reach * art.reach:
		return false
	# El blanco debe estar a la vista al fijar las marcas.
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.25,
			target.global_position + Vector3.UP * 1.25, Layers.WORLD)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func can_attack() -> bool:
	return Time.get_ticks_msec() >= attack_ready_at_msec


## Ataque elegido al azar (según `weight`) entre los que alcanzan al objetivo, o null si ninguno.
func pick_attack(distance_sq: float) -> EnemyAttackData:
	var total := 0.0
	for attack in data.attacks:
		if distance_sq <= attack.trigger_range * attack.trigger_range:
			total += attack.weight
	if total <= 0.0:
		return null
	var roll := randf() * total
	for attack in data.attacks:
		if distance_sq <= attack.trigger_range * attack.trigger_range:
			roll -= attack.weight
			if roll <= 0.0:
				return attack
	return null


## Brillo de aviso del ataque (0 = apagado, 1 = máximo). Es el telegrafiado visual.
func set_telegraph(amount: float, color: Color) -> void:
	if _material == null:
		return
	_material.emission_enabled = amount > 0.0
	_material.emission = color
	_material.emission_energy_multiplier = amount * 4.0


## Estado al que vuelve el enemigo cuando termina un ataque.
func state_after_attack() -> StringName:
	return &"Circle"


## Ataques que pueden telegrafiarse con marcador de suelo (los de `data.attacks` salvo que la subclase cambie la fuente).
func _telegraph_attacks() -> Array[EnemyAttackData]:
	return data.attacks


## Hook para subclases: se llama al empezar cualquier ataque (inicio del windup).
func _on_attack_started(_attack: EnemyAttackData) -> void:
	pass


## Marcador en el suelo derivado de hitbox_offset y hitbox_size del ataque. `amount` va de 0 a 1.
func show_ground_marker(attack: EnemyAttackData, amount: float) -> void:
	if ground_marker == null:
		return
	var charge := attack.id == &"og_charge"
	if not ground_marker.visible:
		var travel := attack.lunge_speed * attack.active if charge else 0.0
		(ground_marker.mesh as BoxMesh).size = Vector3(attack.hitbox_size.x, 0.02, attack.hitbox_size.z + travel)
		ground_marker.position = Vector3(attack.hitbox_offset.x, 0.04, attack.hitbox_offset.z - travel * .5)
		ground_marker.visible = true
	var color := attack.telegraph_color
	color.a = lerpf(0.15, 0.75, amount)
	_marker_material.albedo_color = color
	ground_marker.scale = Vector3.ONE if charge else Vector3.ONE * lerpf(0.6, 1.0, amount)


func hide_ground_marker() -> void:
	if ground_marker != null:
		ground_marker.visible = false


func _setup_ground_marker() -> void:
	var needed := false
	for attack in _telegraph_attacks():
		if attack.telegraph_style == EnemyAttackData.TelegraphStyle.GROUND_MARKER:
			needed = true
	if not needed:
		return
	_marker_material = StandardMaterial3D.new()
	_marker_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_marker_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_marker_material.no_depth_test = true
	ground_marker = MeshInstance3D.new()
	ground_marker.mesh = BoxMesh.new()
	ground_marker.material_override = _marker_material
	ground_marker.visible = false
	add_child(ground_marker)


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


func launch(speed: float) -> void:
	_knockback = Vector3.ZERO
	velocity.y = maxf(velocity.y, speed)
	stun(2.0 * speed / gravity)


func push(impulse: Vector3) -> void:
	_knockback = impulse


func stun(duration: float) -> void:
	state_machine.transition_to(&"Hurt", {"duration": duration})


func set_mark(active: bool) -> void:
	hurtbox.incoming_multiplier = 1.6 if active else 1.0
	var color := Color(1.0, .46, .21) if active else _unmarked_color
	color.a = _material.albedo_color.a
	_material.albedo_color = color
