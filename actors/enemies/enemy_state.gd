class_name EnemyState
extends State
## Base de los estados de enemigos con IA: acceso tipado al AIEnemy.

var enemy: AIEnemy:
	get:
		return actor as AIEnemy
