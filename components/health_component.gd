class_name HealthComponent
extends Node
## Vida reutilizable: jugador, enemigos y jefes usan el mismo componente.

signal health_changed(current: float, max_value: float)
signal damaged(amount: float, source: Node)
signal died

@export var max_health := 100.0

var current: float


func _ready() -> void:
	current = max_health


func take_damage(amount: float, source: Node = null) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = maxf(current - amount, 0.0)
	damaged.emit(amount, source)
	health_changed.emit(current, max_health)
	if current <= 0.0:
		died.emit()


func heal(amount: float) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = minf(current + amount, max_health)
	health_changed.emit(current, max_health)


func reset() -> void:
	current = max_health
	health_changed.emit(current, max_health)


func is_dead() -> bool:
	return current <= 0.0
