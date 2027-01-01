class_name WaveDirector
extends Node
## Modo Supervivencia: siete sellos. Spawnea cada oleada, espera a que caiga y abre la siguiente.

signal wave_started(index: int)
signal wave_cleared(index: int)
signal victory

const SOLDIER: PackedScene = preload("res://actors/enemies/nephilim_soldier.tscn")
const ONI: PackedScene = preload("res://actors/enemies/nephilim_oni.tscn")
const HUMBABA: PackedScene = preload("res://actors/enemies/nephilim_humbaba.tscn")
const OG: PackedScene = preload("res://actors/enemies/nephilim_og.tscn")

@export var data: SurvivalData
@export var boss_profile: OgData
@export var victory_title := "BASÁN HA CAÍDO"
@export var victory_subtitle := "Los siete sellos están abiertos"
## Nodo del nivel donde se agregan los enemigos.
@export var container: Node3D
@export var player: Player

var chapter: ChapterData
var route: ArchiveWorld
var wave_index := -1
var alive := 0
var _queue: Array[PackedScene] = []
var _spawn_left := 0.0
var _pause_left := 0.0
var _finished := false


func _ready() -> void:
	# El modo arranca con la arena vacía: se retiran dummies y enemigos puestos a mano.
	for child in container.get_children():
		child.queue_free()
	_pause_left = data.first_wave_delay
	EventBus.enemy_died.connect(_on_enemy_died)


func _physics_process(delta: float) -> void:
	if _finished or player.health.is_dead():
		return
	if not _queue.is_empty():
		_spawn_left -= delta
		if _spawn_left <= 0.0:
			_spawn_left = data.spawn_interval
			_spawn(_queue.pop_back())
		return
	if alive > 0:
		return
	_pause_left -= delta
	if _pause_left <= 0.0:
		start_next_wave()


func start_next_wave() -> void:
	wave_index += 1
	if wave_index >= data.waves.size():
		return
	var wave := data.waves[wave_index]
	_queue.clear()
	for i in wave.soldiers:
		_queue.append(SOLDIER)
	for i in wave.onis:
		_queue.append(ONI)
	for i in wave.humbabas:
		_queue.append(HUMBABA)
	for i in wave.bosses:
		_queue.append(OG)
	alive = _queue.size()
	_spawn_left = 0.0
	EventBus.banner_requested.emit(wave.title, wave.subtitle)
	wave_started.emit(wave_index)


func _spawn(scene: PackedScene) -> void:
	var enemy := scene.instantiate() as AIEnemy
	if scene == OG and boss_profile != null:
		enemy.data = boss_profile
	var at := _spawn_position()
	enemy.position = at
	container.add_child(enemy)
	Shockwave.spawn(container, at, 2.5, Color(0.8, 0.15, 0.08))


func _on_enemy_died(_enemy: Node3D) -> void:
	if wave_index < 0 or alive <= 0 or _enemy.get_parent() != container:
		return
	alive -= 1
	if alive > 0:
		return
	wave_cleared.emit(wave_index)
	if wave_index >= data.waves.size() - 1:
		_finished = true
		EventBus.banner_requested.emit(victory_title, victory_subtitle)
		victory.emit()
		return
	_pause_left = data.between_waves
	player.health.heal(data.heal_between_waves)

func _spawn_position() -> Vector3:
	var center := player.global_position
	center.y = 0.1
	for attempt in 16:
		var angle := randf() * TAU
		var radius := randf_range(data.spawn_min_radius, data.spawn_max_radius)
		var point := center + Vector3(cos(angle), 0.0, sin(angle)) * radius
		if absf(point.x) > 27.0 or absf(point.z) > 27.0:
			continue
		if _open_ground(point):
			return point
	if route != null:
		var fallback := route.spawn
		for candidate in route.objectives:
			if candidate.distance_squared_to(center) > fallback.distance_squared_to(center):
				fallback = candidate
		return fallback
	# El centro queda despejado por diseño, aun en las arenas con plataformas.
	var outward := Vector3(-center.x, 0, -center.z).normalized()
	if outward == Vector3.ZERO:
		outward = Vector3.FORWARD
	return outward.rotated(Vector3.UP, randf_range(-.65,.65)) * 8.0 + Vector3.UP * .1


func _open_ground(point: Vector3) -> bool:
	if route != null:
		return route.is_clear(point, 1.7)
	if chapter == null or chapter.platforms.is_empty():
		return absf(point.x) <= 14.0 or absf(point.z) <= 14.0
	for i in range(0, chapter.platforms.size(), 2):
		var offset := point - chapter.platforms[i]
		var half := chapter.platforms[i+1] * 0.5
		if absf(offset.x) < half.x + 2.3 and absf(offset.z) < half.z + 2.3:
			return false
	return true
