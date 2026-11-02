class_name EnemyHurtState
extends EnemyState
## Aturdimiento al recibir un golpe: interrumpe el ataque, devuelve la ficha y frena al enemigo.

var _time := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	enemy.move_velocity = Vector3.ZERO
	enemy.release_token()


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= enemy.data.stagger_time:
		machine.transition_to(&"Circle")
