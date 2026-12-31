class_name Arrival
extends CanvasLayer
## Plano de llegada y cierre de Hermón. Se puede saltar aun con la arena detenida.

signal finished
var _camera := Camera3D.new()
var _game_camera: Camera3D
var _hud: CanvasLayer
var _caption := Label.new()
var _arena: Level
var _tween: Tween
var _done := false


func begin(arena: Level, chapter: ChapterData, finale := false) -> void:
	_arena = arena
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 55
	_game_camera = get_viewport().get_camera_3d()
	_hud = arena.get_node("HUD")
	_hud.hide()
	get_tree().paused = true
	arena.add_child(_camera)
	_camera.current = true
	var band := ColorRect.new()
	band.color = Color(.023, .03, .048, .85)
	band.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	band.offset_top = -112
	add_child(band)
	_caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.offset_bottom = -20
	_caption.add_theme_font_size_override("font_size",22)
	_caption.add_theme_color_override("font_color",Color("#f4e5c7"))
	band.add_child(_caption)
	var skip := Label.new()
	skip.text = "Espacio para omitir"
	skip.add_theme_font_size_override("font_size",14)
	skip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	skip.position -= Vector2(28,12)
	band.add_child(skip)
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if finale:
		_ending()
	else:
		_camera.position = Vector3(-12,13,24)
		_camera.look_at(Vector3(0,6,-30))
		_caption.text = tr(chapter.radio)
		var end := Transform3D(Basis.IDENTITY, Vector3(3,3.8,15)).looking_at(Vector3(0,1.35,9))
		_tween.tween_property(_camera,"global_transform",end,3.9).set_trans(Tween.TRANS_SINE)
		_tween.tween_property(_camera,"global_transform",_game_camera.global_transform,.9).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(_finish)


func _ending() -> void:
	_arena.get_node("Player/Visual").hide()
	_arena.get_node("Enemies").hide()
	_camera.position = Vector3(-7,4,15)
	_camera.look_at(Vector3(0,1.6,0))
	_caption.text = tr("REACTOR    Una sola historia. Un solo futuro.")
	for i in Arsenal.MECAS.size():
		var spec: MechaData = Arsenal.MECAS[i]
		var model := spec.avatar.instantiate() as Node3D
		_arena.add_child(model)
		model.process_mode = Node.PROCESS_MODE_ALWAYS
		var angle := (i-5.5)*.236
		model.position = Vector3(sin(angle)*10,0,7.0-cos(angle)*10)
		model.rotation.y = PI - angle*.75
		ActorMotion.new(model)
		model.hide()
		_tween.tween_callback(model.show).set_delay(.24)
	_tween.tween_callback(func() -> void: _caption.text = tr("ELÍAS    Doce voces. Nadie queda atrás."))
	_tween.tween_property(_camera, "global_transform", Transform3D(Basis.IDENTITY, Vector3(0,8,21)).looking_at(Vector3(0,1,1)),3.6)
	_tween.tween_callback(func() -> void: _caption.text = tr("MARA    La señal es libre."))
	_tween.tween_interval(2.5)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"jump") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	_tween.kill()
	_game_camera.current = true
	_camera.queue_free()
	_hud.show()
	get_tree().paused = false
	finished.emit()
	queue_free()
