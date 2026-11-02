class_name Oni
extends AIEnemy
## Oni: se camufla cada `cloak_interval` segundos y prefiere barrer las piernas del MECA.
## Camuflado sigue siendo golpeable: la invisibilidad es solo visual. Se revela al recibir un
## golpe y al empezar cualquier ataque; su telegrafiado (marcador en el suelo) siempre se ve.

enum Phase { VISIBLE, CLOAKED }

var _phase := Phase.VISIBLE
var _phase_left := 0.0
var _reveal_left := 0.0
var _alpha := 1.0
var _oni_data: OniData


func _ready() -> void:
	super._ready()
	_oni_data = data as OniData
	assert(_oni_data != null, "Oni requiere un OniData")
	if _material != null:
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_phase_left = _oni_data.cloak_interval


func is_cloaked() -> bool:
	return _phase == Phase.CLOAKED and _reveal_left <= 0.0


func current_alpha() -> float:
	return _alpha


## Se deja ver durante `duration` segundos (si ya estaba revelado, conserva el mayor tiempo).
func reveal(duration: float) -> void:
	_reveal_left = maxf(_reveal_left, duration)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not _alive:
		return
	_phase_left -= delta
	if _phase_left <= 0.0:
		if _phase == Phase.VISIBLE:
			_phase = Phase.CLOAKED
			_phase_left = _oni_data.cloak_duration
		else:
			_phase = Phase.VISIBLE
			_phase_left = _oni_data.cloak_interval
	_reveal_left = maxf(_reveal_left - delta, 0.0)
	var goal := _oni_data.cloak_alpha if is_cloaked() else 1.0
	if not is_equal_approx(_alpha, goal):
		_alpha = move_toward(_alpha, goal, _oni_data.fade_speed * delta)
		_apply_alpha()


func _on_hit_received(incoming: Hitbox) -> void:
	if _alive:
		reveal(_oni_data.reveal_on_hit_time)
	super._on_hit_received(incoming)


func _on_attack_started(attack: EnemyAttackData) -> void:
	reveal(attack.total_time() + _oni_data.reveal_after_attack_time)


func _on_died() -> void:
	reveal(INF)
	_alpha = 1.0
	_apply_alpha()
	await super._on_died()


func _apply_alpha() -> void:
	if _material != null:
		var color := _material.albedo_color
		color.a = _alpha
		_material.albedo_color = color
