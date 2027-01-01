class_name ArchiveOperation
extends Resource
## Objetivos por baliza y encuentros en el orden establecido por el guion.
@export var id: String
@export var briefing: String
@export var radio: String
@export var tasks: PackedStringArray
@export var squads: PackedStringArray
@export var hold_seconds := 0.65
@export var radius := 2.9
@export var trigger_distance := 10.0
@export var rescue_point := -1
@export var escort := false
@export var seal := false
@export var convoy_speed := 4.8
@export var escort_radius := 12.0
