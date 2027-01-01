class_name ArtRules
extends Resource

@export var costs := PackedFloat32Array([40, 30, 35, 100])
@export var windups := PackedFloat32Array([.22, .26, .3, .56])
@export var recovery := PackedFloat32Array([.20, .28, .33, .48])
@export var bolt_damage: PackedFloat32Array = PackedFloat32Array([13, 19, 15])
@export var bolt_speed := 26.0
@export var bolt_range := 27.0
@export var burn_damage := 9.0
@export var siphon := 5.0
@export var opening_grace := 40.0
@export var ultimate_guard := .8
@export var cast_guard := 1.2
@export var rush_speed := 22.0
@export var patterns: Dictionary[String, Vector4]
