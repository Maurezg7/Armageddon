class_name OniData
extends EnemyData
## Datos del Oni: todo lo de EnemyData más el camuflaje. Balance en data/enemies/oni.tres.

@export_group("Camuflaje")
## Cada cuánto se camufla (segundos de juego entre el fin de un camuflaje y el siguiente).
@export var cloak_interval := 20.0
@export var cloak_duration := 8.0
## Opacidad mientras está camuflado (nunca 0: queda un rastro mínimo).
@export_range(0.0, 1.0) var cloak_alpha := 0.06
## Velocidad del fundido (opacidad por segundo).
@export var fade_speed := 4.0
## Cuánto se deja ver tras recibir un golpe.
@export var reveal_on_hit_time := 1.5
## Tiempo extra que sigue visible al terminar un ataque.
@export var reveal_after_attack_time := 0.4
