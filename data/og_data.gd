class_name OgData
extends HumbabaData
## Og, rey de Basán: tres fases. `steps` es la fase 1.

@export var phase_two_steps: Array[HumbabaStepData] = []
@export var phase_three_steps: Array[HumbabaStepData] = []
## Fracción de vida a la que entra cada fase.
@export_range(0.0, 1.0) var phase_two_at := 0.66
@export_range(0.0, 1.0) var phase_three_at := 0.33
@export var phase_two_speed := 3.0
@export var phase_three_speed := 3.8

@export var armor_color := Color(0.2, 0.12, 0.13)
@export var motif := "crown"

## Una técnica propia por fase. Las variantes sin técnicas conservan el ciclo original.
@export var arts: Array[GuardianArt] = []

@export_group("Desplazamiento")
@export var orbit := 0.4
@export var spacing := 4.0
