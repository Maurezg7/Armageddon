class_name NetworkParty
extends Node
## Réplica visual de pilotos LAN. El combate y la simulación local conservan los actores del juego.
const AVATAR: PackedScene = preload("res://actors/models/david_avatar.tscn")
var player: Player
var _send_left := 0.0
var _remote: Dictionary = {}
var _names: Dictionary = {}
var _motions: Dictionary = {}


func setup(local_player: Player) -> void:
	player = local_player
	LanSession.lobby_changed.connect(_on_lobby_changed)
	LanSession.pose_received.connect(_on_pose_received)
	_on_lobby_changed(LanSession.current_members())


func _exit_tree() -> void:
	if LanSession.lobby_changed.is_connected(_on_lobby_changed):
		LanSession.lobby_changed.disconnect(_on_lobby_changed)
	if LanSession.pose_received.is_connected(_on_pose_received):
		LanSession.pose_received.disconnect(_on_pose_received)


func _physics_process(delta: float) -> void:
	if player == null or not LanSession.session_active or multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	_send_left -= delta
	if _send_left > 0.0:
		return
	_send_left = 0.09
	var clip := StringName()
	if player.motion != null and player.motion.animator != null:
		clip = player.motion.animator.current_animation
	if LanSession.is_host:
		LanSession.relay_pose(1, player.global_position, player.global_rotation.y, clip)
	else:
		LanSession.submit_pose.rpc_id(1, player.global_position, player.global_rotation.y, clip)


func _on_lobby_changed(people: Array[Dictionary]) -> void:
	var present: Dictionary = {}
	for person in people:
		var id := int(person.get("id", 0))
		if id == multiplayer.get_unique_id():
			continue
		present[id] = true
		_names[id] = str(person.get("name", "Piloto"))
		if not _remote.has(id):
			var root := Node3D.new()
			root.name = "Piloto_%d" % id
			var visual := AVATAR.instantiate() as Node3D
			root.add_child(visual)
			_motions[id] = ActorMotion.new(visual)
			var title := Label3D.new()
			title.name = "Callsign"
			title.text = _names[id]
			title.position.y = 2.62
			title.font_size = 52
			title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			title.modulate = Color("#f0c478")
			root.add_child(title)
			add_child(root)
			_remote[id] = root
	for id in _remote.keys():
		if not present.has(id):
			(_remote[id] as Node3D).queue_free()
			_remote.erase(id)
			_names.erase(id)
			_motions.erase(id)


func _on_pose_received(id: int, position: Vector3, yaw: float, clip: StringName) -> void:
	if not _remote.has(id):
		_on_lobby_changed(LanSession.current_members())
	if not _remote.has(id):
		return
	var actor := _remote[id] as Node3D
	actor.global_position = position
	actor.rotation.y = yaw
	var motion := _motions[id] as ActorMotion
	if motion.animator.has_animation(clip) and motion.animator.current_animation != clip:
		motion.play(clip)
