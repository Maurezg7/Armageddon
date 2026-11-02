class_name EnemyAttackData
extends Resource
## Definición de un ataque enemigo. Mismo estilo que AttackData: todo el balance en .tres.
##
## Línea de tiempo: windup (telegrafiado, sin daño) -> active (hitbox encendido) -> recovery.

@export var id: StringName
@export var display_name := ""
@export var damage := 10.0
## Tiempo de telegrafiado: el jugador lee el golpe y puede esquivar.
@export var windup := 0.5
@export var active := 0.12
@export var recovery := 0.5
## Fracción del windup en la que el enemigo sigue rotando hacia el jugador; después fija el rumbo.
@export_range(0.0, 1.0) var track_ratio := 0.6
@export var lunge_speed := 3.0
## Distancia horizontal máxima al objetivo para poder iniciar este ataque.
@export var trigger_range := 2.4
@export var hitbox_offset := Vector3(0.0, 1.0, -1.4)
@export var hitbox_size := Vector3(2.2, 1.6, 2.0)
@export var knockback := 6.0
@export var is_heavy := false
@export var telegraph_color := Color(1.0, 0.2, 0.1)


func total_time() -> float:
	return windup + active + recovery


func strike_end() -> float:
	return windup + active
