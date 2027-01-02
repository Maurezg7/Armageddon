class_name ArchiveStory
extends Node3D
## La partida controla los puntos de encuentro. El combate sigue en cada actor.
signal recorded
signal completed
const BOOK := ArchiveRoster.BOOK
const ROOT := "res://data/archives89/story/"
const TROOP := preload("res://actors/enemies/nephilim_soldier.tscn")
const OFFICER := preload("res://actors/enemies/nephilim_humbaba.tscn")
const GUARDIANS := "res://actors/enemies/archives89/"

var team: ArchiveRoster
var world: ArchiveWorld
var waves: WaveDirector
var op: ArchiveOperation
var point := 0
var fighting := false
var finished := false
var guarded := false
var remaining: Array[AIEnemy] = []
var boss: RealmGuardian
var destination: Vector3
var _marker := Node3D.new()
var _pillar := Node3D.new()
var _marker_text := Label3D.new()
var _readout: Label
var _dialogue: Label
var _bar := ProgressBar.new()
var _convoy: Node3D
var _charge := 0.0
var _speech := 0.0
var _blink := 0.0
var _line := ""


static func operation(index: int) -> ArchiveOperation:
	return load(ROOT + BOOK.escenarios[index].id + ".tres") as ArchiveOperation


func prepare(roster: ArchiveRoster, arena: Level, director: WaveDirector) -> void:
	team = roster
	waves = director
	op = operation(team.stage)
	point = clampi(team.checkpoint, 0, 2)
	world = ArchiveWorld.new()
	world.configure(team.stage)
	arena.add_child(world)
	var hero := arena.get_node("Player") as Player
	hero.position = world.spawn if point == 0 else world.objectives[point-1]
	waves.set_physics_process(false)


func begin() -> void:
	waves.set_physics_process(false)
	EventBus.enemy_died.connect(_dead)
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	_readout = _text(layer, Vector2(-351, 15), Vector2(330, 68), 17)
	_readout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	layer.add_child(_bar)
	_bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_bar.position = Vector2(get_viewport().get_visible_rect().size.x-301, 85)
	_bar.size = Vector2(280, 11)
	_bar.show_percentage = false
	_bar.max_value = op.hold_seconds
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = world.stage.signal_color
	_bar.add_theme_stylebox_override("fill", fill)
	_bar.hide()
	_dialogue = _text(layer, Vector2(-345, -163), Vector2(690, 64), 18, true)
	_dialogue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue.visible = false
	_create_beacon()
	_next()
	_say(op.radio.replace("David,",team.unit(team.active).title + ","), 6.0)
	if op.escort and point > op.rescue_point:
		_escort()


func _text(layer: CanvasLayer, at: Vector2, extent: Vector2, size: int, bottom := false) -> Label:
	var label := Label.new()
	layer.add_child(label)
	label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM if bottom else Control.PRESET_TOP_RIGHT)
	label.position = (get_viewport().get_visible_rect().size * (Vector2(.5, 1) if bottom else Vector2(1, 0))) + at
	label.size = extent
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", Color("#fff1cc"))
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_font_size_override("font_size", size)
	return label


func _say(value: String, seconds := 3.5) -> void:
	_speech = seconds
	_dialogue.text = value
	_dialogue.visible = true


func _piece(parent: Node3D, form: Mesh, at: Vector3, tint: Color, lit := false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = form
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	if lit:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override = mat
	node.position = at
	parent.add_child(node)
	return node


func _box(parent: Node3D, at: Vector3, extent: Vector3, tint: Color, lit := false) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = extent
	return _piece(parent, box, at, tint, lit)


func _create_beacon() -> void:
	add_child(_marker)
	_marker.add_child(_pillar)
	var ring := TorusMesh.new()
	ring.inner_radius = op.radius - .095
	ring.outer_radius = op.radius
	_piece(_marker, ring, Vector3.ZERO, world.stage.signal_color, true)
	var steel := Color("#333b35")
	var light := world.stage.signal_color
	_box(_pillar, Vector3(0,.69,0), Vector3(.37,1.39,.31), steel)
	_box(_pillar, Vector3(0,1.28,0), Vector3(.72,.45,.46), Color("#827662"))
	_box(_pillar, Vector3(0,1.3,.245), Vector3(.56,.27,.03), light, true)
	for i in 3:
		_box(_pillar, Vector3(-.18+.17*i,1.3,.267), Vector3(.1,.045+.06*i,.014), steel)
	for i in 2:
		_box(_pillar, Vector3(.23*i-.12,1.62,0), Vector3(.035,.88+i*.44,.035), steel)
	_marker.add_child(_marker_text)
	_marker_text.position.y = 3.3
	_marker_text.pixel_size = .012
	_marker_text.no_depth_test = true
	_marker_text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker_text.font_size = 32
	_marker_text.outline_size = 12
	_marker_text.modulate = Color("#ffe4a4")


func _escort() -> void:
	_convoy = Node3D.new()
	add_child(_convoy)
	_convoy.position = world.objectives[op.rescue_point]
	_box(_convoy, Vector3(0,.66,0), Vector3(1.52,.86,2.94), Color("#9b8457"))
	_box(_convoy, Vector3(0,1.27,-.76), Vector3(1.47,.76,1.3), Color("#60634e"))
	_box(_convoy, Vector3(0,1.38,-1.43), Vector3(1.23,.32,.05), Color("#1f3141"))
	for s in [-1,1]:
		for k in [-1,1]:
			var tire := CylinderMesh.new()
			tire.top_radius = .37
			tire.bottom_radius = .37
			tire.height = .24
			_piece(_convoy,tire,Vector3(.78*s,.38,k), Color("#242426")).rotation.z = PI/2
		_box(_convoy, Vector3(.53*s,.85,1.49), Vector3(.22,.14,.06), Color.CORAL, true)


func _next() -> void:
	destination = world.objectives[point]
	_marker.position = destination
	_marker.show()
	fighting = false
	_charge = 0
	_bar.hide()
	_line = op.tasks[point]
	_marker_text.text = "◆  %02d" % (point+1)
	if op.seal and point == 2:
		# El ancla es un objeto orgánico, independiente de los terminales humanos.
		for child in _pillar.get_children():
			child.queue_free()
		for i in 9:
			var crystal := CylinderMesh.new()
			crystal.bottom_radius = .245
			crystal.top_radius = .015
			crystal.height = 1.6 + .48 * cos(i*2.2)
			var a := i*TAU/9
			var shard := _piece(_pillar, crystal, Vector3(.34*sin(a),.73,.34*cos(a)), Color("#983a39").lightened(.08*(i%3)))
			shard.rotation = Vector3(.33*cos(a), 0, -.33*sin(a))
		var seed := SphereMesh.new()
		_piece(_pillar,seed,Vector3(0,1.66,0),Color("#ff9354"),true)


func _spawn(id: String, offset: int) -> void:
	var profile := load(ROOT + id + ".tres") as EnemyData
	var scene := OFFICER if profile is HumbabaData else TROOP
	if profile is OgData:
		scene = load(GUARDIANS + id + ".tscn") as PackedScene
	var enemy := scene.instantiate() as AIEnemy
	enemy.data = profile
	# La escala uniforme conserva la correspondencia entre malla, cuerpo y zonas de golpe.
	var encounter_scale := 1.20 if profile is OgData else (1.14 if profile is HumbabaData else 1.0)
	enemy.scale = Vector3.ONE * encounter_scale
	var pos := destination
	for j in 14:
		var angle := offset * 2.4 + j * .73
		var next := destination + Vector3(cos(angle),0,-sin(angle)) * (4.2 if profile is OgData else 3.5)
		if world.is_clear(next, (1.86 if profile is OgData else 1.0) * encounter_scale) and next.distance_to(waves.player.position) > 2.8:
			pos = next
			break
	enemy.position = pos
	enemy.rotation.y = atan2(pos.x-waves.player.position.x,pos.z-waves.player.position.z)
	remaining.append(enemy)
	waves.container.add_child(enemy)
	waves.alive = remaining.size()
	if enemy is RealmGuardian:
		boss = enemy
		boss.phase_changed.connect(_phase)
	elif enemy is Humbaba:
		EventBus.banner_requested.emit(profile.display_name, _line)
	Shockwave.spawn(waves.container, pos, 2.1, world.stage.signal_color)


func _phase(number: int) -> void:
	if team.stage == 26 and number > 1:
		guarded = true
		boss.hurtbox.invulnerable = true
		_line = "Rompé el vínculo del trono"
		destination = world.objectives[2] + Vector3(5 if number == 2 else -5,0,0)
		_marker.position = destination
		_marker.show()
		_marker_text.text = "◆  VÍNCULO"
		_say("Og recupera su coraza. Mantené R junto al vínculo.")
		if number == 2:
			_spawn.call_deferred("basan_guardia_refaita", 2)
	elif team.stage == 14 and number == 3:
		_say("La forja se desborda. Saltá las ondas bajas.")
	elif team.stage == 17:
		if number == 2:
			_say("¡Llegan los oni de guardia! Despejá los flancos.")
			_call_escort.call_deferred()
		else:
			_say("Esperá a que clave el kanabō para contraatacar.")


func _call_escort() -> void:
	# El daño puede haber acabado con el soberano en el mismo tick.
	if not is_instance_valid(boss) or boss.health.is_dead() or not fighting:
		return
	_spawn("japon_aka_oni",1)
	_spawn("japon_ao_oni",2)


func _dead(enemy: Node3D) -> void:
	if not remaining.has(enemy):
		return
	remaining.erase(enemy)
	waves.alive = remaining.size()
	if remaining.is_empty():
		guarded = false
		_marker.position = world.objectives[point]
		destination = _marker.position
		_marker_text.text = "◆   R"
		_marker.show()
		_line = op.tasks[point]


func _physics_process(delta: float) -> void:
	if finished or waves.player.health.is_dead():
		return
	_blink += delta
	_speech -= delta
	if _speech <= 0:
		_dialogue.hide()
	var hero := waves.player
	var distance := hero.position.distance_to(destination)
	if not fighting and distance <= op.trigger_distance:
		fighting = true
		var ids := op.squads[point].split(",")
		for i in ids.size():
			_spawn(ids[i],i)
		_marker.hide()
	if is_instance_valid(_convoy) and remaining.is_empty():
		var target := world.objectives[2]
		if _convoy.position.distance_to(hero.position) < op.escort_radius:
			if _convoy.position.distance_squared_to(target) > .01:
				_convoy.look_at(target, Vector3.UP)
			_convoy.position = _convoy.position.move_toward(target, delta*op.convoy_speed)
	_marker_text.position.y = 3.2 + .14 * sin(_blink*2)
	var ready_here := fighting and (remaining.is_empty() or guarded)
	var near := ready_here and distance < op.radius and hero.is_on_floor()
	var escort_wait := is_instance_valid(_convoy) and _convoy.position.distance_to(world.objectives[2]) > 2.0
	var label := _line
	if not remaining.is_empty() and not guarded:
		label = "Despejá la zona   ·   %d" % remaining.size()
	elif escort_wait and ready_here:
		label = "Acompañá el transporte  ·  %d m" % ceili(hero.position.distance_to(_convoy.position))
		label += _bearing(_convoy.position)
		near = false
	elif near:
		label = "Mantené R   ·   " + _line
	else:
		label = "%s   ·   %d m" % [_line, ceili(distance)] + _bearing(destination)
	if _readout.text != label:
		_readout.text = label
	_bar.visible = near
	if near and Input.is_action_pressed(&"archive_interact") and hero.state_machine.current_state is MoveState:
		_charge += delta
		if _charge >= op.hold_seconds:
			_confirm()
	else:
		_charge = 0
	_bar.value = _charge


func _bearing(target: Vector3) -> String:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return ""
	var at := camera.to_local(target + Vector3.UP)
	if at.z >= 0:
		return "   ·   Atrás"
	var screen := camera.unproject_position(target + Vector3.UP)
	var width := get_viewport().get_visible_rect().size.x
	if screen.x < width * .05:
		return "   ←"
	if screen.x > width * .95:
		return "   →"
	return ""


func _confirm() -> void:
	_charge = 0
	Soundscape.cue(&"Dodge",.65)
	if guarded and is_instance_valid(boss):
		boss.hurtbox.invulnerable = false
		guarded = false
		_marker.hide()
		_say("Vínculo roto. El rey vuelve a ser vulnerable.")
		return
	if not remaining.is_empty():
		return
	if point == op.rescue_point:
		if team.stage == 0:
			team.unlock_rescue()
			_say("Rescate confirmado. El equipo de mantenimiento está a salvo.")
		elif op.escort:
			_escort()
			_say("Mantenete junto al transporte hasta la baliza.")
		else:
			_say("Puesto seguro. Los supervivientes vuelven al corredor.")
	else:
		_say("Punto de control guardado. Avanzá hacia la próxima señal.")
	point += 1
	team.checkpoint = point % 3
	waves.player.relay.capture(true)
	if point == 3:
		finished = true
		team.cleared = maxi(team.cleared, team.stage+1)
		team.stage = mini(team.stage+1,26)
		completed.emit()
		return
	recorded.emit()
	_next()
