class_name MobilityData
extends Resource
## Movilidad aérea del MECA (data/player/mobility.tres).

@export var jump_velocity := 12.5
@export var double_jump_velocity := 11.0
@export var air_acceleration := 30.0
## Saltos extra disponibles en el aire.
@export var air_jumps := 1
## Dashes aéreos por cada vez que se despega.
@export var air_dashes := 1
## Rebote en pared: empuje horizontal y vertical.
@export var wall_jump_push := 11.0
@export var wall_jump_velocity := 11.5
## Fracción de la velocidad del dash que se conserva al cancelarlo con salto.
@export_range(0.0, 1.0) var dash_jump_carry := 0.8
## Velocidad hacia abajo de la caída demoledora.
@export var plunge_speed := 34.0
## Suspensión en el aire antes de caer.
@export var plunge_hang_time := 0.12

@export var launch_velocity := 10.0
@export var aerial_interval := .21
@export var aerial_hits := 3
@export var aerial_lift := 4.6
