class_name ChapterData
extends Resource
## Datos editables de cada misión de campaña.
@export var id: StringName
@export var title: String
@export_multiline var briefing: String
@export var objective: String
@export_multiline var debriefing: String
@export var allies: String
@export var landmark: String
@export var sky_color: Color
@export var horizon_color: Color
@export var stone_color: Color
@export var accent_color: Color
@export var survival: SurvivalData
@export var boss: OgData
@export var hazard: HazardData
## Pares de vectores por plataforma. Centro en planta y dimensiones de la colisión.
@export var platforms := PackedVector3Array()
@export_multiline var radio: String
