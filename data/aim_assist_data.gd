class_name AimAssistData
extends Resource
## Parámetros del auto-apuntado suave de los ataques del jugador (data/player/aim_assist.tres).

## Ancho TOTAL del cono, centrado en la dirección de input (o de la cámara si no hay input).
@export_range(0.0, 180.0) var cone_angle_deg := 50.0
## Distancia máxima (metros) a la que busca un objetivo.
@export var range := 6.0
## Fracción del ángulo hacia el objetivo que se corrige (0 = nada, 1 = snap).
@export_range(0.0, 1.0) var correction_strength := 0.6
## Tope angular de la corrección, en grados.
@export_range(0.0, 90.0) var max_correction_deg := 20.0
## Distancia mínima al objetivo: el avance del ataque frena acá y no lo atraviesa.
@export var stop_distance := 1.3
