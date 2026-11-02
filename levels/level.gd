class_name Level
extends Node3D
## Nivel: conecta los eventos de daño con los números flotantes y reinicia al morir el MECA.

## Se emite cuando el nivel pide reiniciarse (los tests lo escuchan).
signal restart_requested

## false en tests: evita recargar la escena que contiene al propio test.
@export var auto_restart := true


func _ready() -> void:
	EventBus.damage_dealt.connect(_on_damage_dealt)
	EventBus.player_died.connect(_on_player_died)


func _on_damage_dealt(world_position: Vector3, amount: float, is_heavy: bool) -> void:
	DamagePopup.spawn(self, world_position + Vector3.UP * 0.9, amount, is_heavy)


func _on_player_died(restart_delay: float) -> void:
	await get_tree().create_timer(restart_delay).timeout
	restart_requested.emit()
	if auto_restart:
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()
