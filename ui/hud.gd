class_name Hud
extends CanvasLayer
## HUD mínimo de la Fase 1: integridad del MECA, FPS y contador de enemigos.

@onready var _health_bar: ProgressBar = $HealthBar
@onready var _health_label: Label = $HealthLabel
@onready var _debug_label: Label = $DebugLabel

var _kills := 0
var _enemies_alive := 0


func _ready() -> void:
	EventBus.player_health_changed.connect(_on_player_health_changed)
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.enemies_alive_changed.connect(_on_enemies_alive_changed)


func _process(_delta: float) -> void:
	_debug_label.text = "FPS %d   ·   Enemigos: %d   ·   Eliminados: %d" % [
		Engine.get_frames_per_second(),
		_enemies_alive,
		_kills,
	]


func _on_player_health_changed(current: float, max_value: float) -> void:
	_health_bar.max_value = max_value
	_health_bar.value = current
	_health_label.text = "INTEGRIDAD   %d / %d" % [int(current), int(max_value)]


func _on_enemies_alive_changed(count: int) -> void:
	_enemies_alive = count


func _on_enemy_died(_enemy: Node3D) -> void:
	_kills += 1
