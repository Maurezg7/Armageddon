class_name HumbabaData
extends EnemyData
## Datos de Humbaba: lo de EnemyData más el ciclo fijo de ataques. Balance en data/enemies/humbaba.tres.
## No usa `attacks` ni `attack_cooldown`: la secuencia sale solo de `steps`.

## Orden exacto del ciclo. Al terminar el último paso empieza la pausa larga y se repite desde el primero.
@export var steps: Array[HumbabaStepData] = []
## Espera antes del primer ataque, una vez que el MECA entró en su rango de aggro.
@export var opening_delay := 1.5
## Pausa larga al final del ciclo: Humbaba se queda quieto (ventana para castigar).
@export var cycle_pause := 3.5
