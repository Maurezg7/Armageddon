class_name LinearHangarStory
extends ArchiveStory
## Primer nivel lineal. Las puertas y los hitos se restauran desde el último punto seguro.

const SECTIONS := ["Hangar de reparación", "Calle de talleres", "Refugio subterráneo",
	"Plaza de carga", "Puerta al barrio", "Corredor de evacuación"]
const PRE_BOSS := 3
const AFTER_BOSS := 4
const LAST_SECTION := 5
const TROOPS := ["neo_babylon_refaita_de_bronce", "neo_babylon_centinela_de_hierro",
	"neo_babylon_hondero_de_gat", "neo_babylon_rastreador_anacita"]
const SIHON := "neo_babylon_1_sihon"

var _district: LinearHangarWorld
var _devices: Array[Node3D] = []
var _door_hurtbox: Hurtbox
var _tool_marker: Node3D
var _relays := 0
var _rescued := 0
var _sihon_defeated := false


func prepare(roster: ArchiveRoster, arena: Level, director: WaveDirector) -> void:
	team = roster
	waves = director
	op = operation(0)
	_district = LinearHangarWorld.new()
	_district.name = "LinearHangar"
	_district.setup()
	world = _district
	arena.add_child(world)
	match team.checkpoint:
		1: point = PRE_BOSS
		2: point = AFTER_BOSS
	if point >= PRE_BOSS:
		_relays = LinearHangarWorld.RELAYS.size()
		_rescued = LinearHangarWorld.TECHNICIANS.size()
	_sihon_defeated = point >= AFTER_BOSS
	var hero := arena.get_node("Player") as Player
	hero.position = world.spawn if point == 0 else world.objectives[point - 1] + Vector3(0, 0, -7)
	waves.set_physics_process(false)


func begin() -> void:
	for index in point:
		_district.open_gate(index)
	_build_objectives()
	super.begin()


func _next() -> void:
	_clear_charge()
	fighting = false
	_marker.show()
	_move_marker()


func _physics_process(delta: float) -> void:
	if finished or waves.player.health.is_dead():
		return
	_speech -= delta
	if _speech <= 0:
		_dialogue.hide()
	var hero := waves.player
	var distance := hero.global_position.distance_to(destination)
	if not fighting and distance <= op.trigger_distance:
		match point:
			1:
				for i in TROOPS.size():
					_spawn(TROOPS[i], i)
			PRE_BOSS:
				_spawn(SIHON, 0)
		fighting = true
	var near := distance < op.radius and hero.is_on_floor() and remaining.is_empty()
	var collecting := point == 1 and _tool_marker.visible and hero.global_position.distance_to(_tool_marker.global_position) < op.radius
	_readout.text = "%d / %d   ·   %s\n%s" % [
		point + 1, SECTIONS.size(), SECTIONS[point],
		"Enemigos en el tramo · %d" % remaining.size() if not remaining.is_empty() else
		("R · Recoger herramientas" if collecting else
			(("Mantené R · " if near else "") + _line + ("   ·   %d m" % ceili(distance) if not near else "")))]
	_bar.visible = near or collecting
	if (near or collecting) and Input.is_action_pressed(&"archive_interact") and hero.state_machine.current_state is MoveState:
		_charge += delta
		if _charge >= op.hold_seconds:
			if collecting:
				_tool_marker.hide()
				team.hangar_tools_recovered = true
				_say("Herramientas recuperadas.")
				_save_checkpoint(false)
				_clear_charge()
			else:
				_confirm()
	else:
		_charge = 0.0
	_bar.value = _charge


func _confirm() -> void:
	_clear_charge()
	if not remaining.is_empty():
		return
	if point == 0 and _relays < LinearHangarWorld.RELAYS.size():
		_devices[_relays].hide()
		_relays += 1
	elif point == 2 and _rescued < LinearHangarWorld.TECHNICIANS.size():
		_devices[LinearHangarWorld.RELAYS.size() + _rescued].hide()
		_rescued += 1
	elif point == LAST_SECTION:
		if _relays != LinearHangarWorld.RELAYS.size() or _rescued != LinearHangarWorld.TECHNICIANS.size() or not _sihon_defeated:
			return
		finished = true
		team.cleared = maxi(team.cleared, 1)
		team.stage = 1
		team.checkpoint = 0
		team.hangar_door_broken = false
		team.hangar_tools_recovered = false
		waves.player.relay.capture(true)
		completed.emit()
		return
	else:
		if point == PRE_BOSS and not _sihon_defeated:
			return
		_district.open_gate(point)
		point += 1
		if point == PRE_BOSS:
			team.checkpoint = 1
			team.unlock_rescue()
			_save_checkpoint()
			_say("Los técnicos están a salvo. Punto de control guardado.")
		elif point == AFTER_BOSS:
			team.checkpoint = 2
			_save_checkpoint()
			_say("La señal de Sihón se hunde bajo la terminal.")
		_next()
		return
	_move_marker()


func _dead(enemy: Node3D) -> void:
	if not remaining.has(enemy):
		return
	remaining.erase(enemy)
	waves.alive = remaining.size()
	if enemy is AIEnemy and (enemy as AIEnemy).data.id == StringName(SIHON):
		_sihon_defeated = true
	if remaining.is_empty():
		_move_marker()


func _move_marker() -> void:
	destination = world.objectives[point]
	_line = "Llegá al acceso del siguiente tramo"
	match point:
		0:
			_line = "Relés activados · %d / 3" % _relays
			if _relays < LinearHangarWorld.RELAYS.size():
				destination = LinearHangarWorld.RELAYS[_relays]
		2:
			_line = "Grupos de técnicos evacuados · %d / 2" % _rescued
			if _rescued < LinearHangarWorld.TECHNICIANS.size():
				destination = LinearHangarWorld.TECHNICIANS[_rescued]
		PRE_BOSS:
			_line = "Cruzá la plaza de carga" if _sihon_defeated else "Vencé a Sihón"
		AFTER_BOSS:
			_line = "Abrí el corredor de carga"
		LAST_SECTION:
			_line = "Extraé al escuadrón"
	_marker.position = destination
	_marker_text.text = "◆   %02d" % (point + 1)


func _build_objectives() -> void:
	for at: Vector3 in LinearHangarWorld.RELAYS:
		var relay := Node3D.new()
		add_child(relay)
		relay.position = at
		_box(relay, Vector3.UP * .65, Vector3(.8, 1.3, .65), Color("#413b30"))
		_box(relay, Vector3(0, 1.12, .34), Vector3(.48, .27, .05), Color("#f4bb71"), true)
		relay.visible = point < PRE_BOSS
		_devices.append(relay)
	for at: Vector3 in LinearHangarWorld.TECHNICIANS:
		var group := Node3D.new()
		add_child(group)
		group.position = at
		for x: float in [-.55, .55]:
			var suit := CapsuleMesh.new()
			suit.radius = .22
			suit.height = 1.13
			_piece(group, suit, Vector3(x, .65, 0), Color("#876751"))
			var helmet := SphereMesh.new()
			helmet.radius = .15
			helmet.height = .30
			_piece(group, helmet, Vector3(x, 1.38, 0), Color("#d0aa67"))
		group.visible = point < PRE_BOSS
		_devices.append(group)
	_tool_marker = Node3D.new()
	add_child(_tool_marker)
	_tool_marker.position = LinearHangarWorld.TOOLS
	_box(_tool_marker, Vector3.UP * .35, Vector3(.8, .7, .46), Color("#b48b52"))
	_tool_marker.visible = not team.hangar_tools_recovered
	_door_hurtbox = Hurtbox.new()
	_door_hurtbox.position = LinearHangarWorld.SERVICE_DOOR
	_door_hurtbox.collision_layer = Layers.ENEMY_HURTBOX
	_door_hurtbox.collision_mask = 0
	_door_hurtbox.monitoring = false
	var hit_shape := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(.65, 3, 4)
	hit_shape.shape = shape
	_door_hurtbox.add_child(hit_shape)
	add_child(_door_hurtbox)
	_door_hurtbox.hit_received.connect(_break_door)
	if team.hangar_door_broken:
		_remove_door()


func _break_door(hit: Hitbox) -> void:
	if team.hangar_door_broken or hit.damage <= 0.0 or hit.source != waves.player:
		return
	team.hangar_door_broken = true
	_remove_door()
	_say("Chapa derribada. El patio de servicio está abierto.")
	_save_checkpoint(false)


func _remove_door() -> void:
	_district.break_service_door()
	_door_hurtbox.set_deferred("monitorable", false)


func _save_checkpoint(repair := true) -> void:
	waves.player.relay.capture(repair)
	recorded.emit()


func _clear_charge() -> void:
	_charge = 0.0
	_bar.hide()
