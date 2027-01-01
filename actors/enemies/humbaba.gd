class_name Humbaba
extends AIEnemy
## Humbaba: sin IA de decisión. Repite un ciclo fijo de ataques definido en HumbabaData.steps,
## con una pausa larga al final. No circula, no pide fichas y no se aturde al recibir golpes.

## Un paso del ciclo empieza (índice dentro de `steps` y ataque).
signal step_started(index: int, attack: EnemyAttackData)
## Empieza la pausa larga del final del ciclo (ventana para castigar).
signal long_pause_started(duration: float)

## Índice del próximo paso del ciclo.
var step_index := 0
var echo_pending := false
## Pausa que corresponde tras el ataque en curso (la lee el estado Pattern al volver).
var pending_pause := 0.0
var pending_long := false


func _ready() -> void:
	apply_separation = false
	super._ready()
	var boss := data as HumbabaData
	if boss == null or boss.steps.is_empty():
		push_error("Humbaba: faltan HumbabaData o pasos en el ciclo")
		return
	pending_pause = boss.opening_delay
	if data.signature != null and data.signature.effect == &"echo":
		health.health_changed.connect(_on_echo_damaged)


func _on_echo_damaged(current: float, maximum: float) -> void:
	# Una sola réplica pendiente, incluso ante golpes múltiples en el mismo instante.
	echo_pending = current > 0.0 and current < maximum


## Toma el próximo paso del ciclo y fija la pausa que sigue. Lo llama el estado Pattern.
func begin_step() -> EnemyAttackData:
	var boss := data as HumbabaData
	var steps := active_steps()
	var step := steps[step_index]
	var is_last := step_index == steps.size() - 1
	if is_last and data.signature != null:
		signature_ready = true
	pending_long = is_last
	pending_pause = boss.cycle_pause if is_last else step.pause_after
	step_started.emit(step_index, step.attack)
	step_index = 0 if is_last else step_index + 1
	return step.attack


## Ciclo en uso. Los jefes con fases lo sobreescriben.
func active_steps() -> Array[HumbabaStepData]:
	return (data as HumbabaData).steps


func has_pattern() -> bool:
	var boss := data as HumbabaData
	return boss != null and not boss.steps.is_empty()


func state_after_attack() -> StringName:
	return &"Pattern"


## Los ataques para los que hay que preparar el marcador de suelo son los del ciclo.
func _telegraph_attacks() -> Array[EnemyAttackData]:
	var list: Array[EnemyAttackData] = []
	var boss := data as HumbabaData
	if boss != null:
		for step in boss.steps:
			list.append(step.attack)
	return list


## Armadura: el golpe se nota (destello) pero no interrumpe el ciclo ni lo empuja.
func _on_hit_received(_incoming: Hitbox) -> void:
	if not _alive:
		return
	_play_hit_reaction()
