class_name AttackState
extends PlayerState
## Ataques en cadena guiados por datos (AttackData).
## - Buffer de input: un clic durante el ataque encadena apenas termina la fase activa.
## - La esquiva cancela la recuperación.

@export var attacks: Array[AttackData] = []

var current_attack: AttackData

var _by_id := {}
var _time := 0.0
var _hit_active := false
var _buffered := &""


func _ready() -> void:
	for attack in attacks:
		_by_id[attack.id] = attack


func enter(msg: Dictionary = {}) -> void:
	current_attack = _by_id.get(msg.get("attack_id", &"light_1"))
	if current_attack == null:
		push_error("AttackState: ataque inexistente '%s'" % msg.get("attack_id", ""))
		current_attack = _by_id.values()[0]
	_time = 0.0
	_hit_active = false
	_buffered = &""
	player.face_direction(player.get_attack_direction())


func exit() -> void:
	_end_strike()


func physics_update(delta: float) -> void:
	_time += delta
	var striking := _time >= current_attack.windup and _time < current_attack.strike_end()
	if striking and not _hit_active:
		_begin_strike()
	elif not striking and _hit_active:
		_end_strike()

	player.apply_gravity(delta)
	if _time < current_attack.strike_end():
		var forward := -player.global_basis.z
		player.velocity.x = forward.x * current_attack.lunge_speed
		player.velocity.z = forward.z * current_attack.lunge_speed
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, 45.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0.0, 45.0 * delta)
	player.move_and_slide()

	if _time >= current_attack.strike_end() and _buffered != &"":
		var next_id := current_attack.next_on_light if _buffered == &"light" else current_attack.next_on_heavy
		if next_id != &"" and _by_id.has(next_id):
			machine.transition_to(&"Attack", {"attack_id": next_id})
			return
		_buffered = &""

	if _time >= current_attack.total_time():
		machine.transition_to(&"Move")


func handle_input(event: InputEvent) -> void:
	if not player.is_input_enabled():
		return
	if event.is_action_pressed(&"attack_light"):
		_buffered = &"light"
	elif event.is_action_pressed(&"attack_heavy"):
		_buffered = &"heavy"
	elif _time >= current_attack.strike_end():
		try_start_dodge(event)


func _begin_strike() -> void:
	_hit_active = true
	player.hitbox.activate(current_attack)


func _end_strike() -> void:
	if _hit_active:
		_hit_active = false
	player.hitbox.deactivate()
