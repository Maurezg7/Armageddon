class_name EnemyDirector
extends Node
## Coordina a los enemigos con IA: lista plana de vivos (sin consultar grupos por frame)
## y asignación del objetivo. En el siguiente paso reparte las fichas de ataque.

var player: Player
var enemies: Array[AIEnemy] = []


func _ready() -> void:
	EventBus.enemy_spawned.connect(_on_enemy_spawned)
	EventBus.enemy_died.connect(_on_enemy_died)
	# Una sola búsqueda, diferida: el Player se agrega al grupo en su propio _ready.
	_bind_player.call_deferred()


func _bind_player() -> void:
	player = get_tree().get_first_node_in_group(&"player") as Player
	for enemy in enemies:
		enemy.target = player


func _on_enemy_spawned(enemy: Node3D) -> void:
	var ai := enemy as AIEnemy
	if ai == null:
		return
	enemies.append(ai)
	ai.target = player


func _on_enemy_died(enemy: Node3D) -> void:
	var ai := enemy as AIEnemy
	if ai != null:
		enemies.erase(ai)
