class_name MechaData
extends Resource
@export var martial_id := ""

@export var id: StringName
@export var title: String
@export var ability: String
@export var description: String
@export var avatar: PackedScene
@export var speed := 1.0
@export var power := 1.0
@export var radius := 8.0
@export var skill_power := 1.0
@export var impulse := 10.0
@export var duration := 2.0
@export var tint := Color.GOLD

@export_group("Disciplina")
@export var discipline: String
@export var technique: String
@export var aerial: String
@export var form_time := 0.8
@export var form_height := 1.5
@export var travel := 4.0
@export var form_damage := 24.0
@export var form_width := 3.0
@export var form_effect: StringName
@export var form_cooldown := 2.5

@export var rush_moves: PackedStringArray
@export var rush_title: String
