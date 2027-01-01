extends Node
## Registra las acciones de entrada por código (teclado y mouse).
## Usa teclas físicas: WASD funciona igual en QWERTY, AZERTY o Dvorak.
## Espacio salta; Shift hace dash/esquiva (también en el aire).

func _ready() -> void:
	_bind_keys(&"move_forward", [KEY_W, KEY_UP])
	_bind_keys(&"move_back", [KEY_S, KEY_DOWN])
	_bind_keys(&"move_left", [KEY_A, KEY_LEFT])
	_bind_keys(&"move_right", [KEY_D, KEY_RIGHT])
	_bind_keys(&"jump", [KEY_SPACE])
	_bind_keys(&"dodge", [KEY_SHIFT])
	_bind_keys(&"divine_skill", [KEY_Q])
	_bind_keys(&"special_one", [KEY_Z])
	_bind_keys(&"special_two", [KEY_X])
	_bind_keys(&"special_three", [KEY_C])
	_bind_keys(&"ultimate", [KEY_V])
	_bind_keys(&"next_art", [KEY_TAB])
	_bind_mouse(&"next_art", MOUSE_BUTTON_WHEEL_DOWN)
	_bind_mouse(&"previous_art", MOUSE_BUTTON_WHEEL_UP)
	_bind_keys(&"discipline", [KEY_E])
	_bind_keys(&"execute", [KEY_F])
	_bind_keys(&"archive_interact", [KEY_R])
	_bind_mouse(&"attack_light", MOUSE_BUTTON_LEFT)
	_bind_mouse(&"attack_heavy", MOUSE_BUTTON_RIGHT)


func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)


func _bind_keys(action: StringName, keys: Array[Key]) -> void:
	_ensure_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


func _bind_mouse(action: StringName, button: MouseButton) -> void:
	_ensure_action(action)
	var event := InputEventMouseButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)
