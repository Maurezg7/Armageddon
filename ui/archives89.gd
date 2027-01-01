class_name ArchiveDesk
extends ColorRect

signal deploy(index: int)
signal closed
const BOOK := ArchiveRoster.BOOK
const GROUPS := ["mecas", "reinos", "escenarios", "jefes", "subjefes", "tropas"]
var team: ArchiveRoster
var _header: Label
var category := OptionButton.new()
var entries := OptionButton.new()
var page := TextureRect.new()
var notes := RichTextLabel.new()
var slots: Array[OptionButton] = []
var launch := Button.new()
var status := Label.new()
var prompt := CheckButton.new()


func build(roster: ArchiveRoster) -> void:
	team = roster
	color = Color("#10161a")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 25)
	center.add_child(layout)
	page.custom_minimum_size = Vector2(688, 645)
	page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	layout.add_child(page)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 485
	col.add_theme_constant_override("separation", 10)
	layout.add_child(col)
	_header = _label(col, "ARK    /    MECHANICAL ARCHIVES  ’89", 22)
	for label in ["MECAS", "Reinos", "Etapas", "Soberanos", "Subjefes", "Tropas"]:
		category.add_item(label)
	col.add_child(category)
	entries.fit_to_longest_item = false
	entries.clip_text = true
	col.add_child(entries)
	prompt.text = "Leer ficha de producción"
	col.add_child(prompt)
	notes.custom_minimum_size = Vector2(480, 212)
	notes.selection_enabled = true
	col.add_child(notes)
	_label(col, "ESCUADRÓN    /    RELEVO  1 · 2 · 3", 16)
	var row := HBoxContainer.new()
	col.add_child(row)
	for i in 3:
		var option := OptionButton.new()
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.fit_to_longest_item = false
		option.clip_text = true
		option.item_selected.connect(_validate)
		row.add_child(option)
		slots.append(option)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.y = 50
	col.add_child(status)
	launch.custom_minimum_size.y = 44
	launch.pressed.connect(_launch)
	col.add_child(launch)
	var back := Button.new()
	back.text = "Volver al hangar"
	back.pressed.connect(_close)
	col.add_child(back)
	category.item_selected.connect(_group)
	entries.item_selected.connect(_show_entry)
	prompt.toggled.connect(func(_on: bool): _show_entry(entries.selected))


func _label(parent: Control, text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color("#efbf79"))
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func open() -> void:
	_header.text = "SIMULADOR    /    ARCHIVES  ’89"
	prompt.button_pressed = false
	for i in 3:
		var option := slots[i]
		option.clear()
		option.add_item("— Libre —")
		for id in team.available():
			for item in BOOK.mecas:
				if item.id == id:
					option.add_item(item.title)
					option.set_item_metadata(option.item_count - 1, id)
		option.select(team.available().find(team.ids[i])+1 if i < team.ids.size() else 0)
	category.select(2)
	_group(2)
	entries.select(mini(team.cleared, 26))
	_show_entry(entries.selected)
	show()
	launch.grab_focus()


func _group(index: int) -> void:
	entries.clear()
	for entry in BOOK.get(GROUPS[index]):
		entries.add_item(entry.title)
	entries.select(0)
	_show_entry(0)


func _show_entry(index: int) -> void:
	var item: Resource = BOOK.get(GROUPS[category.selected])[index]
	page.texture = Sortie.artwork(index) if item is ArchiveStage else load(BOOK.sheets[item.sheet-1])
	prompt.disabled = item.prompt.is_empty()
	var body := ""
	if item is ArchiveRealm:
		body = item.premise + "\n\nAlianza · " + item.allies + "\n\n" + item.revelation
	elif item is ArchiveStage:
		var realm := index / 3
		var operation := ArchiveStory.operation(index)
		var names := PackedStringArray()
		for band in operation.squads:
			var members := band.split(",")
			for sub in BOOK.subjefes:
				if members.has(sub.id):
					names.append(sub.title)
			if members.has(BOOK.jefes[realm].id):
				names.append(BOOK.jefes[realm].title)
		body = "%02d / 27    ·    %s\n\n%s\n\n%s" % [index+1, BOOK.reinos[realm].title, operation.briefing.capitalize().left(1)+operation.briefing.substr(1), "   ·   ".join(names) if not names.is_empty() else item.description]
	elif item is ArchiveUnit:
		body = item.role + "    /    " + item.tradition + "\n\n" + item.silhouette + "\n\n" + item.equipment + "\n\n" + item.skill
	elif item is ArchiveBoss:
		body = item.visual + "\n\n" + item.attack + "\n\n" + item.counter
	elif item is ArchiveLieutenant:
		body = item.visual + "\n\n" + item.mechanic
	else:
		body = item.visual + "\n\n" + item.role
	if prompt.button_pressed and not prompt.disabled:
		var source: String = item.prompt
		notes.text = source.get_slice("```text", 1).get_slice("```", 0).strip_edges() if source.contains("```text") else source
	else:
		notes.text = body
	notes.scroll_to_line(0)
	_validate()


func _team_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for option in slots:
		if option.selected > 0:
			ids.append(option.get_selected_metadata())
	return ids


func _stage() -> int:
	return entries.selected if category.selected == 2 else mini(team.cleared, 26)


func _validate(_index := 0) -> void:
	var preview := ArchiveRoster.new()
	preview.full_roster = team.full_roster
	preview.cleared = team.cleared
	preview.rescued = team.rescued
	launch.text = "Simular   /   " + BOOK.escenarios[_stage()].title
	launch.disabled = true
	if slots[0].selected <= 0 or (slots[1].selected <= 0 and slots[2].selected > 0):
		status.text = "Ocupá las ranuras en orden, empezando por la primera."
	elif not preview.select(_team_ids()):
		status.text = "Elegí de uno a tres MECAS distintos."
	elif not team.can_enter(_stage()):
		status.text = "Completá primero la etapa %02d." % (team.cleared+1)
	else:
		status.text = "Rivales clásicos   ·   %d / 27 superadas\n" % team.cleared
		status.text += "Equipo completo disponible" if team.available().size() == 24 else "Próximo desbloqueo   /   " + _next_unit()
		launch.disabled = false


func _next_unit() -> String:
	var id := BOOK.unlocks[team.available().size()]
	for unit in BOOK.mecas:
		if unit.id == id:
			return unit.title
	return ""


func _launch() -> void:
	if not launch.disabled and team.can_enter(_stage()):
		if team.ids != _team_ids() and not team.select(_team_ids()):
			status.text = "Elegí al menos una unidad disponible."
			return
		deploy.emit(_stage())


func _close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
