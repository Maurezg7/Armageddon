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
## Velocidad al circular esperando, como fracción de move_speed.
@export_range(0.0, 1.0) var circle_speed_ratio := 0.55
@export var stagger_time := 0.4
## Pausa entre el fin de un ataque y el siguiente.
@export var attack_cooldown := 1.4
@export var attacks: Array[EnemyAttackData] = []

@export_group("Flanqueo")
## Si la vida del MECA (fracción de 0 a 1) es menor o igual a esto, los soldados con ficha flanquean.
@export_range(0.0, 1.0) var flank_health_threshold := 0.5
## Ángulo respecto del frente del MECA donde se ubica el flanqueador (90 = lateral, 180 = detrás).
@export_range(0.0, 180.0) var flank_angle_deg := 110.0
## Separación angular extra por cada flanqueador previo del mismo lado (para que no se apilen).
@export_range(0.0, 90.0) var flank_angle_step_deg := 35.0
## Distancia al MECA a la que se ubica el flanqueador.
@export var flank_distance := 2.0
## Solo ataca flanqueando si ya está al menos a este ángulo del frente del MECA.
@export_range(0.0, 180.0) var flank_min_attack_angle_deg := 75.0

@export_group("Historia")
## Las tropas alternan con un golpe básico. Los subjefes la recuperan al cerrar su ciclo.
@export var signature: GuardianArt
