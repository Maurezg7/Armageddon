class_name DirectorData
extends Resource
## Parámetros del EnemyDirector: fichas de ataque, anillo de espera y separación.

## Máximo de enemigos con ficha (atacando o por atacar) a la vez.
@export var max_attackers := 3
## Cada cuánto el Director reparte fichas libres.
@export var assign_interval := 0.1
## Un enemigo solo puede recibir ficha si está a esta distancia del MECA (evita fichas "dormidas").
@export var token_request_range := 9.0
## Si un portador no ataca en este tiempo, el Director le revoca la ficha.
@export var token_timeout := 4.0
## Radio del anillo donde esperan los que no tienen ficha.
@export var wait_distance := 5.5
@export var wait_tolerance := 0.8
## Separación entre enemigos: radio, velocidad máxima de empuje y qué tan rápido se aplica.
@export var separation_radius := 1.8
@export var separation_speed := 3.0
@export var separation_response := 14.0
@export var separation_interval := 0.1
## Las multitudes se separan con la grilla en lugar de resolver cada par en el motor.
@export var crowd_threshold := 36
@export var ring_capacity := 24
