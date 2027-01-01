extends Node
## Sesión directa de red para equipos conectados a la misma LAN.
signal lobby_changed(members: Array[Dictionary])
signal status_changed(message: String)
signal pose_received(id: int, position: Vector3, yaw: float, clip: StringName)

const PORT := 27841
const MAX_GUESTS := 3
const MATCH_SCENE := "res://levels/campaign/campaign.tscn"
var peer: ENetMultiplayerPeer
var members: Dictionary = {}
var nickname := "Piloto"
var is_host := false
var session_active := false
var _busy := false


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func host(display_name: String) -> Error:
	if _busy:
		return ERR_ALREADY_IN_USE
	_busy = true
	nickname = _clean_name(display_name)
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_server(PORT, MAX_GUESTS)
	if result != OK:
		_busy = false
		status_changed.emit("No se pudo abrir el puerto %d (%s)." % [PORT, error_string(result)])
		return result
	multiplayer.multiplayer_peer = peer
	is_host = true
	session_active = true
	members.clear()
	members[1] = {"id": 1, "name": nickname}
	_publish_lobby()
	status_changed.emit("Sala abierta · puerto %d" % PORT)
	return OK


func join(address: String, display_name: String) -> Error:
	if _busy:
		return ERR_ALREADY_IN_USE
	var target := address.strip_edges()
	if target.is_empty():
		status_changed.emit("Escribí la IP del anfitrión.")
		return ERR_INVALID_PARAMETER
	_busy = true
	nickname = _clean_name(display_name)
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_client(target, PORT)
	if result != OK:
		_busy = false
		status_changed.emit("No se pudo iniciar la conexión (%s)." % error_string(result))
		return result
	multiplayer.multiplayer_peer = peer
	is_host = false
	session_active = true
	members.clear()
	status_changed.emit("Conectando con %s:%d…" % [target, PORT])
	return OK


func start_match() -> void:
	if not is_host or members.size() < 1:
		return
	launch_match.rpc()
	await _enter_match()


@rpc("any_peer", "call_remote", "reliable")
func register_player(display_name: String) -> void:
	if not is_host:
		return
	var sender := multiplayer.get_remote_sender_id()
	members[sender] = {"id": sender, "name": _clean_name(display_name)}
	_publish_lobby()


@rpc("authority", "call_remote", "reliable")
func lobby_snapshot(snapshot: Array) -> void:
	members.clear()
	for item in snapshot:
		if item is Dictionary:
			members[int(item.get("id", 0))] = item
	_emit_lobby()


@rpc("authority", "call_remote", "reliable")
func launch_match() -> void:
	await _enter_match()


func _enter_match() -> void:
	var result := get_tree().change_scene_to_file(MATCH_SCENE)
	if result != OK:
		status_changed.emit("No se pudo cargar la partida (%s)." % error_string(result))
		return
	await get_tree().process_frame
	var host := get_tree().current_scene as CampaignHost
	if host != null:
		host.open_survival()


func leave() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	peer = null
	is_host = false
	session_active = false
	_busy = false
	members.clear()
	_emit_lobby()
	status_changed.emit("Desconectado")


func _on_peer_connected(_id: int) -> void:
	status_changed.emit("Un piloto está entrando…")


func _on_peer_disconnected(id: int) -> void:
	if is_host:
		members.erase(id)
		_publish_lobby()
		status_changed.emit("Un piloto salió de la sala.")


func _on_connected() -> void:
	_busy = false
	register_player.rpc_id(1, nickname)
	status_changed.emit("Conectado · esperando la sala")


func _on_connection_failed() -> void:
	leave()
	status_changed.emit("No hubo respuesta. Revisá la IP y que el anfitrión tenga abierta la sala.")


func _on_server_disconnected() -> void:
	leave()
	status_changed.emit("El anfitrión cerró la sala.")


func _publish_lobby() -> void:
	var snapshot: Array = members.values()
	lobby_snapshot.rpc(snapshot)
	_emit_lobby()


@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func submit_pose(position: Vector3, yaw: float, clip: StringName) -> void:
	if not is_host:
		return
	var sender := multiplayer.get_remote_sender_id()
	if not members.has(sender):
		return
	relay_pose(sender, position, yaw, clip)


func relay_pose(id: int, position: Vector3, yaw: float, clip: StringName) -> void:
	if not is_host:
		return
	pose_received.emit(id, position, yaw, clip)
	receive_pose.rpc(id, position, yaw, clip)


@rpc("authority", "call_remote", "unreliable_ordered", 1)
func receive_pose(id: int, position: Vector3, yaw: float, clip: StringName) -> void:
	pose_received.emit(id, position, yaw, clip)


func current_members() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for value in members.values():
		result.append(value)
	return result


func local_address() -> String:
	for address in IP.get_local_addresses():
		var value := str(address)
		if value.contains(".") and not value.begins_with("127.") and not value.begins_with("169.254."):
			return value
	return "No se detectó una IP local"


func _emit_lobby() -> void:
	var snapshot: Array[Dictionary] = []
	for id in members:
		snapshot.append(members[id])
	snapshot.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.id) < int(b.id))
	lobby_changed.emit(snapshot)


func _clean_name(value: String) -> String:
	var result := value.strip_edges().left(18)
	return result if not result.is_empty() else "Piloto"
