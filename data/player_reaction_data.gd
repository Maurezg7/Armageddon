class_name PlayerReactionData
extends Resource
## Reacciones del MECA al recibir daño y al morir. Todo el balance vive en el .tres.

## Duración del aturdimiento (estado Hurt).
@export var stagger_time := 0.35
## Tramo inicial del aturdimiento en el que el MECA es invulnerable (evita stunlock).
@export var invulnerable_time := 0.45
## Desde qué momento del aturdimiento se puede cancelar con una esquiva.
@export var dodge_cancel_time := 0.22
## Qué tan rápido se frena el empuje del golpe recibido.
@export var knockback_friction := 30.0
## Multiplicador del knockback del golpe al aplicarlo al MECA (el MECA es pesado).
@export var knockback_scale := 0.6
## Destello del MECA al recibir un golpe (color con alfa inicial y duración).
@export var hurt_flash_color := Color(1.0, 0.25, 0.15, 0.55)
@export var hurt_flash_time := 0.25
## Tinte del MECA mientras dura un slow (color con su alfa máximo). En los últimos
## `slow_tint_fade_time` segundos el alfa baja hasta apagarse justo cuando expira el slow.
@export var slow_tint_color := Color(0.25, 0.55, 1.0, 0.4)
@export var slow_tint_fade_time := 0.4
@export var hurt_hitstop := 0.06
@export var hurt_shake := 0.18
@export var death_shake := 0.35
## Segundos entre la muerte y el reinicio del nivel.
@export var restart_delay := 2.0

@export_group("Dodge")
@export var dodge_duration := 0.30
@export var dodge_speed := 18.0
## Tramo inicial de la esquiva con invulnerabilidad total.
@export var dodge_invulnerable_time := 0.22
@export var dodge_cooldown := 0.50

@export var parry_window := 0.09
@export var parry_stun := 1.1
@export var parry_grace := 16.0
