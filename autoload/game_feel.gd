extends Node
## Hitstop: congela casi todo el juego unos milisegundos al conectar un golpe.
## Es lo que da "peso" al combate. Se mide en tiempo real (no escalado).

const FROZEN_SCALE := 0.04

var _until_msec := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	EventBus.hitstop_requested.connect(_on_hitstop_requested)


func _on_hitstop_requested(duration: float) -> void:
	# Un hitstop activo no se extiende: evita que golpes seguidos encadenen congelamientos.
	if duration <= 0.0 or Time.get_ticks_msec() < _until_msec:
		return
	_until_msec = Time.get_ticks_msec() + int(duration * 1000.0)
	Engine.time_scale = FROZEN_SCALE
	set_process(true)


func _process(_delta: float) -> void:
	if Time.get_ticks_msec() >= _until_msec:
		Engine.time_scale = 1.0
		set_process(false)
