class_name EnemyHurtState
extends EnemyState
## Aturdimiento al recibir un golpe: interrumpe el ataque, devuelve la ficha y frena al enemigo.

var _time := 0.0
var _duration := 0.0


func enter(msg: Dictionary = {}) -> void:
	_duration = maxf(_duration - _time, msg.get("duration", enemy.data.stagger_time))
	_time = 0.0
	enemy.move_velocity = Vector3.ZERO
	enemy.release_token()


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= _duration:
		machine.transition_to(&"Circle")
