class_name Og
extends Humbaba
## Jefe Og: reutiliza el ciclo fijo de Humbaba y cambia de ciclo al perder vida.
## Las ondas bajas se esquivan saltando.

signal phase_changed(phase: int)

var phase := 1
var art_pending := true
var _current_speed := 0.0


func _ready() -> void:
	# Copia propia: la velocidad cambia por fase y no debe tocar el recurso compartido.
	data = data.duplicate()
	super._ready()
	health.health_changed.connect(_on_boss_health_changed)
	_on_boss_health_changed.call_deferred(health.current, health.max_health)


func has_art_ready() -> bool:
	return art_pending and (data as OgData).arts.size() >= phase


func begin_step() -> EnemyAttackData:
	var attack := super.begin_step()
	if pending_long:
		art_pending = true
	return attack


func active_steps() -> Array[HumbabaStepData]:
	var og := data as OgData
	match phase:
		2:
			return og.phase_two_steps
		3:
			return og.phase_three_steps
		_:
			return og.steps


func _telegraph_attacks() -> Array[EnemyAttackData]:
	var og := data as OgData
	var list: Array[EnemyAttackData] = []
	for steps: Array[HumbabaStepData] in [og.steps, og.phase_two_steps, og.phase_three_steps]:
		for step in steps:
			list.append(step.attack)
	return list


func _on_boss_health_changed(current: float, max_value: float) -> void:
	EventBus.boss_health_changed.emit(data.display_name, current, max_value)
	var og := data as OgData
	var ratio := current / max_value
	var next := 3 if ratio <= og.phase_three_at else (2 if ratio <= og.phase_two_at else 1)
	if next <= phase or current <= 0.0:
		return
	phase = next
	art_pending = true
	step_index = 0
	data.move_speed = og.phase_two_speed if phase == 2 else og.phase_three_speed
	Shockwave.spawn(get_parent(), global_position, 9.0, Color(0.9, 0.2, 0.1))
	EventBus.camera_shake_requested.emit(0.35, 0.5)
	EventBus.banner_requested.emit(data.display_name, "Fase %d · El núcleo se desestabiliza" % phase)
	phase_changed.emit(phase)
