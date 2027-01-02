class_name ActorMotion
extends RefCounted
## Los clips mueven el esqueleto. La física y el daño siguen en los estados.

var animator: AnimationPlayer
var _clip: StringName


func _init(model: Node3D, martial_id := "") -> void:
	animator = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	MartialMotion.apply(animator, martial_id)
	if animator != null:
		animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
		for clip: StringName in [&"idle", &"run", &"walk", &"backstep", &"strafe_l", &"strafe_r", &"hover", &"glide"]:
			if animator.has_animation(clip):
				animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		play(&"idle")


func play(clip: StringName, duration := 0.0, restart := false) -> void:
	if animator == null or not animator.has_animation(clip):
		return
	if _clip == clip and not restart:
		return
	if _clip == clip:
		animator.stop(true)
	_clip = clip
	var rate := animator.get_animation(clip).length / duration if duration > 0.0 else 1.0
	animator.speed_scale = 1.0
	animator.play(clip, 0.055, rate)


func locomotion(velocity: Vector3, scale := 1.0) -> void:
	var speed_sq := velocity.x * velocity.x + velocity.z * velocity.z
	if speed_sq < 0.08:
		play(&"idle")
	elif animator != null:
		play(&"run")
		animator.speed_scale = clampf(sqrt(speed_sq) / (7.5 * scale), 0.26, 1.55)


func player_state(player: Player, state: StringName) -> void:
	match state:
		&"Move":
			if _clip == &"land" and animator.is_playing():
				return
			if player.relay != null and player.relay.power.id == "merlin":
				play(&"glide" if player.velocity.length_squared() > .09 else &"hover")
				return
			locomotion(player.velocity)
		&"Attack":
			var state_node := player.state_machine.current_state as AttackState
			var attack := state_node.current_attack
			var clip := StringName("rush_%d" % state_node.rush_stage) if state_node.rush_stage > 0 else attack.id
			play(clip, attack.total_time(), true)
		&"Dodge":
			play(&"dash", player.reaction.dodge_duration)
		&"Air":
			var air := player.state_machine.current_state as AirState
			if air.slash_left <= 0.0 and air.flight_left <= 0.0:
				play(&"fall")
		&"Plunge":
			play(&"plunge")
		&"Lance":
			var casting := player.state_machine.current_state as LanceState
			var name_of_clip: StringName = &"lance" if player.relay == null else (ArchiveArts.CLIPS[casting.art] if casting.art >= 0 else &"light_1")
			play(name_of_clip, casting.duration, true)
		&"Execute":
			play(&"execute", player.skills.execute_time)
		&"Hurt":
			play(&"hurt", player.reaction.stagger_time, true)
		&"Dead":
			play(&"dead")
