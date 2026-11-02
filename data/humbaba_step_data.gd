class_name HumbabaStepData
extends Resource
## Un paso del ciclo fijo de Humbaba: qué ataque lanza y cuánto espera después.

@export var attack: EnemyAttackData
## Pausa tras este ataque antes del siguiente. En el último paso del ciclo se usa
## `HumbabaData.cycle_pause` en su lugar.
@export var pause_after := 1.2
