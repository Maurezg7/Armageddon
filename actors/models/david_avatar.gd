extends Node3D

const BOLEADORA := preload("res://art/models/archives89/david_game/david_boleadora.glb")


func _ready() -> void:
	var socket := find_child("BoleadoraSocket", true, false) as Node3D
	if socket == null:
		push_error("El avatar de David necesita BoleadoraSocket.")
		return
	socket.add_child(BOLEADORA.instantiate())
