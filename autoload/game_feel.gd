extends Node
## Hitstop: congela casi todo el juego unos milisegundos al conectar un golpe.
## Es lo que da "peso" al combate. Se mide en tiempo real (no escalado).
##
## Si llega un pedido mientras hay uno activo, gana el de mayor duración restante.
## Una cadena continua de hitstops nunca supera `max_total_hitstop` (data/game_feel.tres).

const DATA: GameFeelData = preload("res://data/game_feel.tres")

var _until_msec := 0
var _chain_start_msec := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	EventBus.hitstop_requested.connect(_on_hitstop_requested)


func _on_hitstop_requested(duration: float) -> void:
	if duration <= 0.0:
		return
	var now := Time.get_ticks_msec()
	var requested_until := now + int(duration * 1000.0)
	if now >= _until_msec:
		# No había hitstop: empieza una cadena nueva.
		_chain_start_msec = now
		_until_msec = requested_until
	else:
		_until_msec = maxi(_until_msec, requested_until)
	_until_msec = mini(_until_msec, _chain_start_msec + int(DATA.max_total_hitstop * 1000.0))
	Engine.time_scale = DATA.frozen_scale
	set_process(true)


func _process(_delta: float) -> void:
	if Time.get_ticks_msec() >= _until_msec:
		Engine.time_scale = 1.0
		set_process(false)
