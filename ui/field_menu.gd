class_name FieldMenu
extends CanvasLayer
## Un menú por arena. La pausa y las elecciones comparten el foco y la captura.

signal return_requested
signal relic_chosen(item: RelicData)
var player: Player
var waves: WaveDirector
var _choices: Array[RelicData] = []
var _owned: Array[RelicData] = []
var _list: VBoxContainer
var _choosing := false
var _story_mode := false


func setup(director: WaveDirector, story_mode := false) -> void:
	_story_mode = story_mode
	waves = director
	player = waves.player
	waves.wave_cleared.connect(_wave_cleared)
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shade := ColorRect.new()
	shade.color = Color(0.026, 0.032, 0.047, .92)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	_list = VBoxContainer.new()
	_list.custom_minimum_size.x = 555
	_list.add_theme_constant_override("separation", 9)
	center.add_child(_list)
	hide()


func restore_relics(items: Array[RelicData]) -> void:
	_owned.assign(items)


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"ui_cancel") or player.health.is_dead() or (get_tree().paused and not visible):
		return
	get_viewport().set_input_as_handled()
	if _choosing:
		return
	if visible:
		resume()
	else:
		pause_game()


func _open(title: String) -> void:
	for node in _list.get_children():
		_list.remove_child(node)
		node.queue_free()
	get_tree().paused = true
	player.camera_rig._set_captured(false)
	show()
	_label(title, 30, Color("#F1C47E"))
	if not _owned.is_empty():
		var names := PackedStringArray()
		for relic in _owned:
			names.append(relic.title)
		_label("Equipadas · " + "  /  ".join(names), 15)


func pause_game() -> void:
	_open("PAUSA    /    " + player.mech.title.to_upper())
	var magic := player.relay != null and player.relay.power.id == "merlin"
	var primary := "Magia elemental" if magic else "Combo"
	var active := player.mech.ability
	if player.relay != null:
		active = player.relay.power.specials[player.relay.arts.selected[player.relay.roster.active]]
	_label("WASD   Mover     ·     Espacio   Saltar     ·     Shift   Esquivar / desviar\nClic izquierdo   %s     ·     Clic derecho   Lanzar / caer\nQ   %s     ·     F   Ejecutar" % [primary,active], 17)
	_label("%s   ·   E   %s   /   E en el aire   %s" % [
		player.mech.discipline, player.mech.technique, player.mech.aerial], 16)
	if not magic:
		_label("En carrera   ·   Clic izquierdo ×3\n" + player.mech.rush_title, 16)
	if player.relay != null:
		var kit := player.relay.power
		_label("1 / 2 / 3   Relevo    ·    Rueda o Tab   Alternar    ·    Q   Usar", 15)
		var labels := PackedStringArray()
		for i in kit.specials.size():
			labels.append("%s   ·   %d" % [kit.specials[i], ArchiveArts.RULES.costs[i]])
		_label("Z   %s    /    X   %s\nC   %s    /    V   %s" % Array(labels),15,Sortie.MINT)
		if kit.id == "merlin":
			_label("Clic izquierdo   Proyectil del elemento activo   ·   Genera Gracia",14)
		if _story_mode:
			_label("Mantené R en la baliza. Al salir retomás desde la última activada.", 15)
	_label("Sensibilidad del mouse", 16, Sortie.MINT)
	var mouse := _slider(.0005, .006, .0001, Soundscape.sensitivity)
	mouse.value_changed.connect(func(value: float) -> void:
		Soundscape.sensitivity = value
		player.camera_rig.mouse_sensitivity = value)
	_label("Volumen", 16, Sortie.MINT)
	_slider(0, 1, .01, Soundscape.volume).value_changed.connect(Soundscape.set_volume)
	var shake := CheckButton.new()
	shake.text = "Sacudida de cámara"
	shake.button_pressed = Soundscape.shake
	shake.toggled.connect(func(value: bool) -> void: Soundscape.shake = value)
	var display := HBoxContainer.new()
	display.add_theme_constant_override("separation", 22)
	_list.add_child(display)
	display.add_child(shake)
	var sync := CheckButton.new()
	sync.text = "Sincronización vertical"
	sync.button_pressed = Soundscape.vsync
	sync.toggled.connect(Soundscape.set_vsync)
	display.add_child(sync)
	_button("Continuar", resume).grab_focus()
	_button("Volver al hangar" if _story_mode else "Volver al menú", _return_to_menu)


func _return_to_menu() -> void:
	resume()
	return_requested.emit()


func resume() -> void:
	if not _choosing:
		Soundscape.save()
	_choosing = false
	hide()
	get_tree().paused = false
	player.camera_rig._set_captured(true)


func _wave_cleared(index: int) -> void:
	if index < waves.data.waves.size() - 1:
		_offer.call_deferred()


func _offer() -> void:
	if player.health.is_dead():
		return
	_choices.clear()
	for relic: RelicData in Arsenal.RELICS:
		if not _owned.has(relic):
			_choices.append(relic)
	_choices.shuffle()
	if _choices.is_empty():
		return
	_choosing = true
	_open("Elegí una reliquia")
	_label("La mejora dura hasta el final de esta misión.", 17)
	for i in mini(3, _choices.size()):
		var item := _choices[i]
		var button := _button(item.title + "   ·   " + item.description, _equip.bind(item))
		if i == 0:
			button.grab_focus()


func _equip(item: RelicData) -> void:
	if not _choosing or _owned.has(item):
		return
	item.equip(player)
	_owned.append(item)
	relic_chosen.emit(item)
	resume()
	EventBus.banner_requested.emit(item.title, item.description)


func _label(value: String, size: int, color := Color("#E4D9C3")) -> Label:
	var result := Label.new()
	result.text = value
	result.custom_minimum_size.x = 560
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	_list.add_child(result)
	return result


func _button(value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 48
	button.pressed.connect(action)
	button.add_theme_stylebox_override("normal",Sortie._box(Sortie.CARD,Sortie.EDGE))
	button.add_theme_stylebox_override("hover",Sortie._box(Color("#293e4b"),Sortie.MINT))
	button.add_theme_stylebox_override("focus",Sortie._box(Color.TRANSPARENT,Sortie.AMBER,2))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_list.add_child(button)
	return button


func _slider(low: float, high: float, increment: float, value: float) -> HSlider:
	var control := HSlider.new()
	control.min_value = low
	control.max_value = high
	control.step = increment
	control.value = value
	_list.add_child(control)
	return control
