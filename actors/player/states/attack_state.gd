class_name AttackState
extends PlayerState
## Ataques en cadena guiados por datos (AttackData).
## - Buffer de input: un clic durante el ataque encadena apenas termina la fase activa.
## - La esquiva cancela la recuperación.

@export var attacks: Array[AttackData] = []

var current_attack: AttackData
var can_follow := false
var rush_stage := 0
var rush_move := ""
var _trail: StrikeTrail

var _by_id := {}
var _time := 0.0
var _hit_active := false
var _buffered := &""
var _aim_target: AIEnemy


func _ready() -> void:
	for attack in attacks:
		_by_id[attack.id] = attack


func enter(msg: Dictionary = {}) -> void:
	current_attack = _by_id.get(msg.get("attack_id", &"light_1"))
	if current_attack == null:
		push_error("AttackState: ataque inexistente '%s'" % msg.get("attack_id", ""))
		current_attack = _by_id.values()[0]
	rush_stage = 0
	rush_move = ""
	if msg.get("rush", false) and player.mech.rush_moves.size() == 3 and current_attack.id != &"heavy_1":
		rush_stage = int(String(current_attack.id).right(1))
		rush_move = player.mech.rush_moves[rush_stage - 1]
		if player.motion != null:
			_trail = StrikeTrail.new()
			player.add_child(_trail)
			_trail.setup(player, false, rush_move)
	can_follow = false
	_time = 0.0
	_hit_active = false
	_buffered = &""
	var dir := player.get_attack_direction()
	# Auto-apuntado: se busca UNA vez al iniciar el ataque y se corrige el rumbo solo en parte.
	_aim_target = player.find_aim_target(dir)
	if _aim_target != null:
		var to_target := _aim_target.global_position - player.global_position
		to_target.y = 0.0
		dir = AimAssist.corrected_direction(dir, to_target.normalized(), player.aim_assist)
	player.face_direction(dir)


func exit() -> void:
	if is_instance_valid(_trail):
		_trail.hide()
		_trail.queue_free()
		_trail = null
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
		var lunge := _limited_lunge_speed(delta)
		player.velocity.x = forward.x * lunge
		player.velocity.z = forward.z * lunge
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, 45.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0.0, 45.0 * delta)
	player.move_and_slide()

	if _time >= current_attack.strike_end() and _buffered != &"":
		var next_id := current_attack.next_on_light if _buffered == &"light" else current_attack.next_on_heavy
		if next_id != &"" and _by_id.has(next_id):
			machine.transition_to(&"Attack", {"attack_id": next_id, "rush": rush_stage > 0 and _buffered == &"light"})
			return
		_buffered = &""

	if _time >= current_attack.total_time():
		machine.transition_to(&"Move")


func handle_input(event: InputEvent) -> void:
	if not player.is_input_enabled():
		return
	if _time >= current_attack.strike_end() and try_discipline(event):
		return
	if can_follow and try_start_jump(event):
		return
	if event.is_action_pressed(&"attack_light"):
		_buffered = &"light"
	elif event.is_action_pressed(&"attack_heavy"):
		_buffered = &"heavy"
	elif _time >= current_attack.strike_end():
		try_start_dodge(event)


## Velocidad de avance del ataque, frenada para no pasar de la distancia mínima al objetivo.
func _limited_lunge_speed(delta: float) -> float:
	var speed := current_attack.lunge_speed * (1.45 if rush_stage == 1 else 1.0)
	if _aim_target == null or not is_instance_valid(_aim_target) or _aim_target.health.is_dead():
		return speed
	var to_target := _aim_target.global_position - player.global_position
	to_target.y = 0.0
	var room := to_target.length() - player.aim_assist.stop_distance
	return clampf(room / delta, 0.0, speed)


func _begin_strike() -> void:
	_hit_active = true
	player.hitbox.activate(current_attack)
	Soundscape.mecha_attack(player, String(current_attack.id), current_attack.is_heavy)
	player.hitbox.damage *= player.attack_multiplier
	if _trail != null:
		player.hitbox.get_node("SwingFx").hide()
	match rush_move:
		"frame", "drive", "side", "front":
			player.hitbox.knockback *= 1.35
		"low", "body":
			player.hitbox.knockback *= 0.25
		"knee", "elbow", "hook":
			player.hitbox.damage *= 1.12


func _end_strike() -> void:
	if _hit_active:
		_hit_active = false
	player.hitbox.deactivate()
