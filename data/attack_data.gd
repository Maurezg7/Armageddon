class_name AttackData
extends Resource
## Definición de un ataque. Todo el balance del combate vive en estos .tres:
## se ajusta sin tocar código.
##
## Línea de tiempo: windup (sin daño) -> active (hitbox encendido) -> recovery.
## Si hay un input en buffer, el combo encadena apenas termina `active`.

@export var id: StringName
@export var display_name := ""
@export var damage := 10.0
@export var windup := 0.10
@export var active := 0.10
@export var recovery := 0.20
@export var lunge_speed := 5.0
@export var hitbox_offset := Vector3(0.0, 1.0, -1.5)
@export var hitbox_size := Vector3(2.4, 1.6, 2.2)
@export var knockback := 4.0
@export var hitstop := 0.05
@export var shake := 0.05
@export var is_heavy := false
@export var next_on_light: StringName
@export var next_on_heavy: StringName


func total_time() -> float:
	return windup + active + recovery


func strike_end() -> float:
	return windup + active
