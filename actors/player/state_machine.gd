class_name StateMachine
extends Node
## Máquina de estados por nodos: cada hijo que extienda State es un estado.
## Convención: después de llamar a transition_to() el estado hace `return`.

signal state_changed(from_state: StringName, to_state: StringName)

@export var initial_state: State

var current_state: State
var _states := {}


func _ready() -> void:
	for child in get_children():
		if child is State:
			var state := child as State
			state.machine = self
			state.actor = owner as Node3D
			_states[state.name] = state
	# Diferido: el dueño (jugador/enemigo) debe terminar su _ready antes del primer enter().
	_start.call_deferred()


func _start() -> void:
	if initial_state != null:
		transition_to(initial_state.name)


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state != null:
		current_state.handle_input(event)


func get_state(state_name: StringName) -> State:
	return _states.get(state_name)


func transition_to(state_name: StringName, msg: Dictionary = {}) -> void:
	if not _states.has(state_name):
		push_error("StateMachine: no existe el estado '%s'" % state_name)
		return
	var previous := current_state
	if previous != null:
		previous.exit()
	current_state = _states[state_name]
	current_state.enter(msg)
	state_changed.emit(previous.name if previous != null else &"", state_name)
