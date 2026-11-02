class_name EnemyData
extends Resource
## Parámetros de un tipo de enemigo con IA. El balance vive en data/enemies/*.tres.

@export var id: StringName
@export var display_name := ""
@export var max_health := 60.0
@export var move_speed := 4.2
@export var acceleration := 30.0
@export var turn_speed := 10.0
## Distancia a la que detecta al MECA.
@export var aggro_range := 40.0
## Distancia a la que deja de acercarse.
@export var stop_distance := 1.6
@export var stagger_time := 0.4
## Pausa entre el fin de un ataque y el siguiente.
@export var attack_cooldown := 1.4
@export var attacks: Array[EnemyAttackData] = []
