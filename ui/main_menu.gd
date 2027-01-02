extends Control
## Menú principal con navegación simple, foco de teclado y opciones persistentes.
const BG := Color("#17130f")
const PANEL := Color("#211d18")
const EDGE := Color("#574632")
const BONE := Color("#e5ddc9")
const GOLD := Color("#c59a55")
const MUTED := Color("#a59b89")
const RESOLUTIONS := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080)]
var _page: VBoxContainer
var _status: Label
var _illustration: TextureRect
var _repertoire: Repertoire
var _exit_dialog: ConfirmationDialog
var _name: LineEdit
var _address: LineEdit
var _ready_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_show_home()


func _build() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = BG
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(backdrop)
	var image := TextureRect.new()
	image.texture = preload("res://art/ui/archives89/main_menu_neo_babylon.png")
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.modulate = Color(0.87, 0.82, 0.77, 1.0)
	image.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(image)
	var shade := ColorRect.new()
	shade.color = Color("#100d0b18")
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 58)
	margin.add_theme_constant_override("margin_right", 58)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)
	var logo := _label("A R M A G E D D O N", 25, GOLD)
	layout.add_child(logo)
	var line := HSeparator.new()
	line.add_theme_color_override("separator", EDGE)
	layout.add_child(line)
	var content := HBoxContainer.new()
	content.size_flags_vertical = SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 28)
	layout.add_child(content)
	var left := PanelContainer.new()
	left.custom_minimum_size.x = 460
	left.size_flags_vertical = SIZE_EXPAND_FILL
	left.add_theme_stylebox_override("panel", _box(PANEL, EDGE, 1))
	content.add_child(left)
	var inset := MarginContainer.new()
	inset.add_theme_constant_override("margin_left", 30)
	inset.add_theme_constant_override("margin_right", 30)
	inset.add_theme_constant_override("margin_top", 25)
	inset.add_theme_constant_override("margin_bottom", 25)
	left.add_child(inset)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	inset.add_child(scroll)
	_page = VBoxContainer.new()
	_page.size_flags_horizontal = SIZE_EXPAND_FILL
	_page.add_theme_constant_override("separation", 10)
	scroll.add_child(_page)
	var art_space := Control.new()
	art_space.size_flags_horizontal = SIZE_EXPAND_FILL
	content.add_child(art_space)
	_illustration = TextureRect.new()
	_illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_illustration.mouse_filter = MOUSE_FILTER_IGNORE
	art_space.add_child(_illustration)
	_illustration.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_exit_dialog = ConfirmationDialog.new()
	_exit_dialog.title = "Salir de Armageddon"
	_exit_dialog.dialog_text = "¿Querés cerrar el juego?"
	_exit_dialog.ok_button_text = "Salir"
	_exit_dialog.cancel_button_text = "Volver"
	_exit_dialog.confirmed.connect(Soundscape.quit_game)
	add_child(_exit_dialog)


func _show_home() -> void:
	_clear_page()
	_page.add_child(_label("EL ÚLTIMO MECA", 31, BONE))
	_page.add_child(_label("Una alianza frente a los Nephilim.\nElegí una ruta para comenzar.", 17, MUTED))
	_spacer(10)
	_add_card("JUGAR", "Campaña, simulador y supervivencia", _show_play, true).grab_focus()
	_add_card("MULTIPLAYER LAN", "Supervivencia en grupo · hasta 4 pilotos", _show_lan)
	_add_card("OPCIONES", "Pantalla, sonido y controles", _show_options)
	_add_card("REPERTORIO", "Consultar los ataques de los 24 MECAS", _show_repertoire)
	_add_action("SALIR", func() -> void: _exit_dialog.popup_centered())
	_status = _label("", 14, GOLD)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_page.add_child(_status)


func _show_repertoire() -> void:
	_clear_page()
	_repertoire = Repertoire.new()
	_page.add_child(_repertoire)
	_repertoire.art_changed.connect(func(texture: Texture2D) -> void:
		_illustration.texture = texture
		_illustration.show()
	)
	_repertoire.build()
	_add_action("VOLVER", _show_home)


func _show_play() -> void:
	_clear_page()
	_page.add_child(_label("ELEGÍ TU PARTIDA", 28, BONE))
	_page.add_child(_label("Las rutas clásicas siguen disponibles en el hangar.", 15, MUTED))
	_spacer(12)
	_add_card("CAMPAÑA", "Continuar la historia y sus capítulos", _open_campaign, true)
	_add_card("SIMULADOR", "Elegir etapa, escuadrón y adversarios", _open_simulator)
	_add_card("SUPERVIVENCIA", "Resistir las siete oleadas", _open_survival)
	_spacer(8)
	_add_action("VOLVER", _show_home)


func _open_campaign() -> void:
	_open_campaign_mode("campaign")


func _open_simulator() -> void:
	_open_campaign_mode("simulator")


func _open_survival() -> void:
	_open_campaign_mode("survival")


func _open_campaign_mode(mode: String) -> void:
	var host := (load("res://levels/campaign/campaign.tscn") as PackedScene).instantiate() as CampaignHost
	host.entry_mode = mode
	var error := get_tree().change_scene_to_node(host)
	if error != OK:
		host.free()
		_page.add_child(_label("No se pudo abrir la partida.", 15, GOLD))


func _show_options() -> void:
	_clear_page()
	_page.add_child(_label("OPCIONES", 28, BONE))
	_page.add_child(_label("Los cambios se guardan al volver.", 15, MUTED))
	_page.add_child(_label("Sonido", 18, GOLD))
	_add_slider("Volumen general", Soundscape.volume, Soundscape.set_volume)
	_add_slider("Música", Soundscape.music_volume, Soundscape.set_music_volume)
	_add_slider("Efectos", Soundscape.effects_volume, Soundscape.set_effects_volume)
	_page.add_child(_label("Gráficos", 18, GOLD))
	_add_resolution()
	_add_antialiasing()
	_add_toggle("Pantalla completa", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, _set_fullscreen)
	_add_toggle("Sincronización vertical", Soundscape.vsync, Soundscape.set_vsync)
	_page.add_child(_label("Controles", 18, GOLD))
	_add_slider("Sensibilidad del mouse", Soundscape.sensitivity, func(value: float) -> void: Soundscape.sensitivity = value, .0005, .006, .0001)
	_add_toggle("Sacudida de cámara", Soundscape.shake, func(value: bool) -> void: Soundscape.shake = value)
	_spacer(5)
	_add_action("GUARDAR Y VOLVER", func() -> void:
		Soundscape.save()
		_show_home()
	, true)
	_add_status_if_needed()


func _add_resolution() -> void:
	_page.add_child(_label("Resolución", 15, BONE))
	var row := HBoxContainer.new()
	var picker := OptionButton.new()
	picker.size_flags_horizontal = SIZE_EXPAND_FILL
	for item in RESOLUTIONS:
		picker.add_item("%d × %d" % [item.x, item.y])
	var current := Soundscape.resolution
	var selected := 0
	for i in RESOLUTIONS.size():
		if RESOLUTIONS[i] == current:
			selected = i
	picker.select(selected)
	picker.item_selected.connect(func(index: int) -> void:
		_set_resolution(index)
	)
	row.add_child(picker)
	_page.add_child(row)


func _add_antialiasing() -> void:
	_page.add_child(_label("Suavizado 3D", 15, BONE))
	var picker := OptionButton.new()
	for title in ["Desactivado", "MSAA 2×", "MSAA 4×", "MSAA 8×"]:
		picker.add_item(title)
	picker.select(clampi(Soundscape.msaa_3d, Viewport.MSAA_DISABLED, Viewport.MSAA_8X))
	picker.item_selected.connect(func(index: int) -> void:
		Soundscape.msaa_3d = index
		get_viewport().msaa_3d = index
	)
	_page.add_child(picker)


func _set_fullscreen(value: bool) -> void:
	Soundscape.fullscreen = value
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED)
	if not value:
		_center_window()


func _set_resolution(index: int) -> void:
	Soundscape.resolution = RESOLUTIONS[index]
	if not Soundscape.fullscreen:
		DisplayServer.window_set_size(Soundscape.resolution)
		_center_window()


func _center_window() -> void:
	var screen := DisplayServer.window_get_current_screen()
	var origin := DisplayServer.screen_get_position(screen)
	var available := DisplayServer.screen_get_size(screen)
	DisplayServer.window_set_position(origin + (available - DisplayServer.window_get_size()) / 2)


func _show_lan() -> void:
	_clear_page()
	_page.add_child(_label("MULTIPLAYER LAN", 28, BONE))
	_page.add_child(_label("Supervivencia en grupo por red local · hasta cuatro pilotos.", 15, MUTED))
	_page.add_child(_label("Nombre", 15, GOLD))
	_name = LineEdit.new()
	_name.text = "Piloto"
	_name.max_length = 18
	_name.placeholder_text = "Tu nombre en la sala"
	_page.add_child(_name)
	_page.add_child(_label("IP del anfitrión", 15, GOLD))
	_address = LineEdit.new()
	_address.text = "127.0.0.1"
	_address.placeholder_text = "Ejemplo · 192.168.1.20"
	_page.add_child(_address)
	_add_action("CREAR SALA", func() -> void:
		if LanSession.host(_name.text) == OK:
			_show_lobby()
	)
	_add_action("UNIRSE", func() -> void:
		if LanSession.join(_address.text, _name.text) == OK:
			_show_lobby()
	)
	_status = _label("Puerto 27841 · el anfitrión comparte su IP local.", 14, MUTED)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_page.add_child(_status)
	_add_action("VOLVER", _show_home)


func _show_lobby() -> void:
	_clear_page()
	_page.add_child(_label("SALA DE PILOTOS", 28, BONE))
	_page.add_child(_label("SUPERVIVENCIA · PARTIDA EN RED · MÁXIMO 4", 14, GOLD))
	var members := VBoxContainer.new()
	members.name = "Members"
	members.add_theme_constant_override("separation", 9)
	_page.add_child(members)
	_ready_button = _make_button("INICIAR PARTIDA", func() -> void: LanSession.start_match())
	_ready_button.visible = LanSession.is_host
	_status = _label("", 14, MUTED)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_page.add_child(_status)
	if not LanSession.lobby_changed.is_connected(_refresh_lobby):
		LanSession.lobby_changed.connect(_refresh_lobby)
	if not LanSession.status_changed.is_connected(_on_network_status):
		LanSession.status_changed.connect(_on_network_status)
	_refresh_lobby(_current_members())
	_status.text = "Anfitrión · %s:%d" % [LanSession.local_address(), LanSession.PORT] if LanSession.is_host else "Conectando con el anfitrión…"
	_add_action("SALIR DE LA SALA", _leave_lobby)


func _current_members() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for value in LanSession.members.values():
		result.append(value)
	return result


func _refresh_lobby(people: Array[Dictionary]) -> void:
	if not is_instance_valid(_page) or _page.find_child("Members", false, false) == null:
		return
	var list := _page.get_node("Members") as VBoxContainer
	for child in list.get_children():
		child.queue_free()
	for person in people:
		list.add_child(_label("PILOTO %02d     ·     %s%s" % [int(person.id), str(person.name), "  /  ANFITRIÓN" if int(person.id) == 1 else ""], 17, GOLD if int(person.id) == 1 else BONE))
	if people.is_empty():
		list.add_child(_label("Esperando conexión…", 16, MUTED))


func _on_network_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message


func _leave_lobby() -> void:
	LanSession.lobby_changed.disconnect(_refresh_lobby)
	LanSession.status_changed.disconnect(_on_network_status)
	LanSession.leave()
	_show_lan()


func _add_toggle(title: String, active: bool, action: Callable) -> void:
	var toggle := CheckButton.new()
	toggle.text = title
	toggle.button_pressed = active
	toggle.toggled.connect(action)
	_page.add_child(toggle)


func _add_slider(title: String, value: float, action: Callable, low := 0.0, high := 1.0, step := .01) -> void:
	_page.add_child(_label(title, 15, BONE))
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	slider.value = value
	slider.value_changed.connect(action)
	_page.add_child(slider)


func _add_status_if_needed() -> void:
	_status = _label("Ajustes visuales del renderer GL Compatibility.", 13, MUTED)
	_page.add_child(_status)


func _spacer(height: int) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = height
	_page.add_child(spacer)


func _clear_page() -> void:
	_illustration.hide()
	for child in _page.get_children():
		_page.remove_child(child)
		child.queue_free()


func _add_card(title: String, subtitle: String, action: Callable, primary := false) -> Button:
	var button := _make_button(title, action, primary)
	button.tooltip_text = subtitle
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text = title + "\n" + subtitle
	button.custom_minimum_size.y = 66
	button.add_theme_font_size_override("font_size", 17)
	return button


func _add_action(title: String, action: Callable, primary := false) -> Button:
	return _make_button(title, action, primary)


func _make_button(title: String, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 48
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", BG if primary else BONE)
	button.add_theme_stylebox_override("normal", _box(GOLD if primary else Color("#2a241c"), GOLD if primary else EDGE, 1))
	button.add_theme_stylebox_override("hover", _box(Color("#ddbb7a") if primary else Color("#393126"), BONE, 1))
	button.add_theme_stylebox_override("focus", _box(Color.TRANSPARENT, Color("#fff0cf"), 2))
	button.pressed.connect(action)
	_page.add_child(button)
	return button


func _label(value: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _box(fill: Color, stroke: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = stroke
	style.set_border_width_all(width)
	style.set_corner_radius_all(4)
	style.content_margin_left = 14
	style.content_margin_right = 14
	return style
