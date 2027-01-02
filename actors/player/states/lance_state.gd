class_name LanceState
extends PlayerState
## Lanzamiento de artes y de la lanza clásica.
const BOLT_AIM: AimAssistData = preload("res://data/archives89/bolt_aim.tres")

var art := 0
var cast_time := 0.0
var duration := 0.0
var _time := 0.0
var _thrown := false
var _direction := Vector3.FORWARD


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_thrown = false
	art = int(_msg.get("art",0))
	cast_time = player.skills.lance_cast_time
	duration = cast_time + player.skills.lance_recovery
	var cost := player.skills.lance_cost
	if player.relay != null:
		if art < 0:
			cost = 0
			cast_time = .12
			duration = .34
		else:
			cast_time = ArchiveArts.RULES.windups[art]
			duration = cast_time + ArchiveArts.RULES.recovery[art]
			cost = ArchiveArts.RULES.costs[art]
	player.spend_grace(cost)
	if player.relay != null:
		player.relay.arts.update_hud(player.relay)
	_direction = player.camera_rig.get_forward_flat()
	var target := player.find_aim_target(_direction)
	if player.relay != null and player.enemy_registry != null:
		var power := player.relay.power
		if art < 0 or (art > 0 and power.patterns[art-1] in ["fire","fan","battery","pierce"]):
			target = AimAssist.pick_target(player.global_position,_direction,player.enemy_registry.enemies,BOLT_AIM)
	if target != null:
		var to_target := target.global_position - player.global_position
		to_target.y = 0.0
		_direction = to_target.normalized()
	player.face_direction(_direction)


func physics_update(delta: float) -> void:
	_time += delta
	player.velocity = Vector3.ZERO
	player.move_and_slide()
	if not _thrown and _time >= cast_time:
		_thrown = true
		Soundscape.mecha_attack(player, "art_%d" % art, art == 3, true)
		if player.relay != null:
			player.relay.arts.cast(player.relay,_direction,art)
		else:
			MechaSkill.cast(player, _direction)
		if machine.current_state != self:
			return
	if _time >= duration:
		if player.is_on_floor():
			machine.transition_to(&"Move")
		else:
			machine.transition_to(&"Air", {"keep_charges": true})
