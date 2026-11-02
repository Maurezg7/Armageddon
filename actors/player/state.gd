class_name State
extends Node
## Estado base. Un estado nunca se llama a sí mismo: pide transiciones a la máquina.

var machine: StateMachine
var actor: Node3D


func enter(_msg: Dictionary = {}) -> void:
	pass


func exit() -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass
