class_name PlungeState
extends PlayerState
## Caída demoledora: suspensión breve, descenso vertical y onda de daño al tocar el suelo.

@export var attack: AttackData

var _time := 0.0
var _landed := false
var _impact_time := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_landed = false
	_impact_time = 0.0
	player.velocity = Vector3.ZERO


func exit() -> void:
	player.hitbox.deactivate()


func physics_update(delta: float) -> void:
	if not _landed:
		_time += delta
		player.velocity = Vector3.ZERO
		if _time >= player.mobility.plunge_hang_time:
			player.velocity.y = -player.mobility.plunge_speed
		player.move_and_slide()
		if player.is_on_floor():
			_landed = true
			Soundscape.mecha_attack(player, "plunge", true)
			if player.motion != null:
				player.motion.play(&"land", attack.total_time())
			player.hitbox.activate(attack)
			EventBus.camera_shake_requested.emit(attack.shake, 0.25)
			player.spawn_shockwave(attack.hitbox_size.x * 0.5)
		return
	_impact_time += delta
	player.velocity = Vector3.ZERO
	player.apply_gravity(delta)
	player.move_and_slide()
	if _impact_time >= attack.active:
		player.hitbox.deactivate()
	if _impact_time >= attack.total_time():
		machine.transition_to(&"Move")
