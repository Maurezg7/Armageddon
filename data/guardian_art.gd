class_name GuardianArt
extends Resource
## Cada trazo está anclado al suelo donde estaba el objetivo al comenzar el aviso.

@export var title: String
@export var tint: Color
@export var size: Vector3
## X local, Z local, giro en grados, demora adicional en segundos.
@export var strokes: PackedVector4Array
@export var warning := 1.35
@export var active := 0.2
@export var recovery := 1.1
@export var damage := 22.0
@export var push := 0.0
@export var slow := 1.0
@export var slow_time := 0.0

@export_group("Coreografía")
@export var clip: StringName = &"slam"
@export var effect: StringName
@export var visual: StringName
## Avance y paso lateral en metros, tiempo de vuelo y giro del modelo en grados.
@export var travel := Vector4.ZERO
@export var reach := 0.0
@export var hint := ""
