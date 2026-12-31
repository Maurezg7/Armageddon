class_name SurvivalData
extends Resource
## Configuración del modo Supervivencia (data/survival.tres).

@export var waves: Array[WaveData] = []
@export var first_wave_delay := 2.5
@export var between_waves := 5.0
## Vida recuperada al cerrar un sello.
@export var heal_between_waves := 45.0
@export var spawn_interval := 0.35
@export var spawn_min_radius := 12.0
@export var spawn_max_radius := 24.0
