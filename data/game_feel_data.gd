class_name GameFeelData
extends Resource
## Parámetros del hitstop global. Se ajustan en data/game_feel.tres.

## Máximo de congelamiento acumulado en una cadena de hitstops continua.
@export var max_total_hitstop := 0.15
## Escala de tiempo durante el congelamiento.
@export var frozen_scale := 0.04
