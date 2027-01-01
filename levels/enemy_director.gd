class_name EnemyDirector
extends Node
## Coordina a los enemigos con IA:
## - Registro plano de vivos (sin consultar grupos por frame) y asignación del objetivo.
## - Fichas de ataque: como máximo `max_attackers` enemigos atacan a la vez. Las fichas libres
##   van al que lleva más tiempo esperando (sin starvation).
## - Separación entre enemigos con una grilla espacial (barato con ~100 enemigos).

@export var data: DirectorData

var player: Player
var enemies: Array[AIEnemy] = []
## Enemigos que tienen ficha en este momento.
var holders: Array[AIEnemy] = []

var _assign_timer := 0.0
var _separation_timer := 0.0
var _crowded := false
var _grid := {}
var _next := PackedInt32Array()


func _ready() -> void:
	EventBus.enemy_spawned.connect(_on_enemy_spawned)
	EventBus.enemy_died.connect(_on_enemy_died)
	# Una sola búsqueda, diferida: el Player se agrega al grupo en su propio _ready.
	_bind_player.call_deferred()


func _physics_process(delta: float) -> void:
	if enemies.is_empty():
		return
	if _crowded != (enemies.size() >= data.crowd_threshold):
		_crowded = not _crowded
		for member in enemies:
			_set_crowd_collision(member)
	_assign_timer -= delta
	if _assign_timer <= 0.0:
		_assign_timer = data.assign_interval
		_revoke_stale_tokens()
		_assign_tokens()
	_separation_timer -= delta
	if _separation_timer <= 0.0:
		_separation_timer = data.separation_interval
		_update_separation()


func _set_crowd_collision(member: AIEnemy) -> void:
	if member is Humbaba:
		return
	if _crowded:
		member.collision_mask &= ~Layers.ENEMY_BODY
	else:
		member.collision_mask |= Layers.ENEMY_BODY


func release_token(enemy: AIEnemy) -> void:
	enemy.wants_token = false
	if not enemy.has_token:
		return
	enemy.has_token = false
	holders.erase(enemy)


func _bind_player() -> void:
	player = get_tree().get_first_node_in_group(&"player") as Player
	if player != null:
		player.enemy_registry = self
	for enemy in enemies:
		enemy.target = player


func _on_enemy_spawned(enemy: Node3D) -> void:
	var ai := enemy as AIEnemy
	if ai == null or enemies.has(ai):
		return
	enemies.append(ai)
	ai.director = self
	if _crowded:
		_set_crowd_collision(ai)
	ai.target = player
	ai.tree_exiting.connect(_unregister.bind(ai))
	EventBus.enemies_alive_changed.emit(enemies.size())


func _on_enemy_died(enemy: Node3D) -> void:
	var ai := enemy as AIEnemy
	if ai != null:
		_unregister(ai)


## Idempotente: se llama al morir y de nuevo si el nodo sale del árbol.
func _unregister(ai: AIEnemy) -> void:
	release_token(ai)
	if enemies.has(ai):
		enemies.erase(ai)
		EventBus.enemies_alive_changed.emit(enemies.size())


func _revoke_stale_tokens() -> void:
	var now := Time.get_ticks_msec()
	var timeout_msec := int(data.token_timeout * 1000.0)
	for i in range(holders.size() - 1, -1, -1):
		var holder := holders[i]
		if holder.state_machine.current_state.name not in [&"Attack", &"GuardianArt"] and now - holder.token_granted_msec > timeout_msec:
			release_token(holder)


func _assign_tokens() -> void:
	var range_sq := data.token_request_range * data.token_request_range
	while holders.size() < data.max_attackers:
		var best: AIEnemy = null
		var oldest := 0x7FFFFFFFFFFF
		for enemy in enemies:
			if not enemy.wants_token or enemy.has_token or enemy.target == null:
				continue
			if enemy.wait_since_msec >= oldest or enemy.flat_distance_sq_to_target() > range_sq:
				continue
			oldest = enemy.wait_since_msec
			best = enemy
		if best == null:
			return
		_assign_flank_slot(best)
		best.has_token = true
		best.wants_token = false
		best.token_granted_msec = Time.get_ticks_msec()
		holders.append(best)


## Reparte los lados entre portadores de ficha: cada nuevo flanqueador va al lado menos cargado.
func _assign_flank_slot(enemy: AIEnemy) -> void:
	var left := 0
	var right := 0
	for holder in holders:
		if holder.flank_side > 0.0:
			left += 1
		else:
			right += 1
	if left <= right:
		enemy.flank_side = 1.0
		enemy.flank_rank = left
	else:
		enemy.flank_side = -1.0
		enemy.flank_rank = right


func _update_separation() -> void:
	var count := enemies.size()
	if _next.size() < count:
		_next.resize(count)
	var radius := data.separation_radius
	var radius_sq := radius * radius
	_grid.clear()
	for i in count:
		var pos := enemies[i].global_position
		var key := _cell_key(floori(pos.x / radius), floori(pos.z / radius))
		_next[i] = _grid.get(key, -1)
		_grid[key] = i
	for i in count:
		var enemy := enemies[i]
		var pos := enemy.global_position
		enemy.wait_radius = data.wait_distance
		if _crowded:
			enemy.wait_radius += minf(3.0, floorf(float(i) / data.ring_capacity)) * radius
		var cx := floori(pos.x / radius)
		var cz := floori(pos.z / radius)
		var push := Vector3.ZERO
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var j: int = _grid.get(_cell_key(cx + dx, cz + dz), -1)
				while j != -1:
					if j != i:
						var away := pos - enemies[j].global_position
						away.y = 0.0
						var dist_sq := away.length_squared()
						if dist_sq < radius_sq and dist_sq > 0.000001:
							var dist := sqrt(dist_sq)
							push += away / dist * (1.0 - dist / radius)
					j = _next[j]
		enemy.separation_goal = push.limit_length(1.0) * data.separation_speed


func _cell_key(cx: int, cz: int) -> int:
	return (cx + 4096) * 8192 + (cz + 4096)
