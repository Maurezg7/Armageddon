class_name EnemyDeadState
extends EnemyState
## Enemigo muerto: sin movimiento ni daño. La animación de salida la hace BaseEnemy.

func enter(_msg: Dictionary = {}) -> void:
	enemy.move_velocity = Vector3.ZERO
	enemy.release_token()
	enemy.hitbox.deactivate()
	enemy.set_telegraph(0.0, Color.BLACK)
