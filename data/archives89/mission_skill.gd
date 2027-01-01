class_name MissionSkill
extends Resource
## Perfil de combate, escuela y artes de la unidad. El ID de la unidad es estable aunque su modelo se reemplace.
@export var id: String
@export var speed := 1.0
@export var power := 1.0
@export var tint := Color.GOLD
@export var damage := 0.0
@export var radius := 0.0
@export var guard := 0.0
@export var force := 0.0
@export var mark := 0.0
@export var stun := 0.0
@export var advance := 0.0
@export var side := 0.0
@export var repair := 0.0
@export var charge := 0.0
@export var link := 0.0
@export var boost := 1.0
@export var duration := 0.0
@export var followup := 0.0
@export var bonus := 0.0
@export var jump := 0.0
@export var projectiles := 0
@export var rush_speed := 40.0
@export var spread := 0.15
@export var riposte_delay := 0.08
@export var field_refresh := 0.15
@export_range(0.0, 0.3) var swap_out_time := 0.12
@export_range(0.0, 0.3) var swap_in_time := 0.16

@export_group("Artes de arma")
@export var school: String
@export var specials: PackedStringArray
@export var patterns: PackedStringArray
