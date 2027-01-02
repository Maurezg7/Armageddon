class_name Sortie
extends Control
## Hangar de Historia. La selección se confirma al iniciar la misión.
signal deploy(index: int)

const BOOK := ArchiveRoster.BOOK
const AMBER := Color("#ffbe62")
const IVORY := Color("#f5f1e5")
const MUTED := Color("#a9bcc2")
const MINT := Color("#81e1ca")
const DARK := Color("#0c141b")
const CARD := Color("#1a2832")
const EDGE := Color("#354752")
const FIRST := [
	Rect2(6,5,544,249), Rect2(565,5,545,249), Rect2(6,270,544,237),
	Rect2(565,270,545,237), Rect2(1126,270,540,237), Rect2(6,525,544,192),
	Rect2(565,525,545,192), Rect2(6,738,905,194), Rect2(936,738,726,194)
]
var team: ArchiveRoster
var draft := PackedStringArray()
var slot := 0
var index := 0
var preview := Hangar.new()
var launch: Button
var landscape := TextureRect.new()
var mission: Label
var location: Label
var brief: Label
var call_sign: Label
var role: Label
var ability: Label
var detail: Label
var instruction: Label
var _rail := Control.new()
var _bay := Control.new()
var _cards: Array[Button] = []
var _slots: Array[Button] = []
var _clear: Array[Button] = []
var _unit_names: Array[Label] = []
var _unit_numbers: Array[Label] = []
var _selected: StyleBoxFlat
var _standard: StyleBoxFlat
var _reserve: StyleBoxFlat


static func artwork(stage: int) -> AtlasTexture:
	var tile := AtlasTexture.new()
	tile.atlas = load(BOOK.sheets[10 + stage / 9]) as Texture2D
	tile.filter_clip = true
	if stage < 9:
		tile.region = FIRST[stage]
	else:
		var cell := tile.atlas.get_size() / 3.0
		tile.region = Rect2(Vector2(stage % 3, stage % 9 / 3) * cell + Vector2(6, 6), cell - Vector2(12, 12))
	return tile


static func _box(fill: Color, edge: Color, thickness := 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(thickness)
	style.set_corner_radius_all(3)
	return style


func _place(parent: Control, item: Control, x: float, y: float, w: float, h: float) -> void:
	parent.add_child(item)
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)


func _text(parent: Control, value: String, x: float, y: float, w: float, h: float, pt: int, tint: Color, weight := 0.0, tracking := 0) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.clip_text = true
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",pt)
	label.add_theme_color_override("font_color",tint)
	if weight > 0 or tracking > 0:
		var type := FontVariation.new()
		type.base_font = ThemeDB.fallback_font
		type.variation_embolden = weight
		type.spacing_glyph = tracking
		label.add_theme_font_override("font",type)
	_place(parent,label,x,y,w,h)
	return label


func _button(parent: Control, value: String, x: float, y: float, w: float, h: float, action: Callable, pt := 14) -> Button:
	var b := Button.new()
	b.text = value
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("normal", _standard)
	b.add_theme_stylebox_override("hover",_box(Color("#2a404b"),MINT))
	b.add_theme_stylebox_override("pressed",_box(Color("#45513b"),AMBER))
	b.add_theme_stylebox_override("focus",_box(Color.TRANSPARENT,IVORY,2))
	b.add_theme_font_size_override("font_size",pt)
	b.add_theme_color_override("font_color",IVORY)
	b.pressed.connect(action)
	_place(parent,b,x,y,w,h)
	return b


func _shade(parent: Control, vertical: bool, stops: PackedFloat32Array, colors: PackedColorArray) -> void:
	var overlay := TextureRect.new()
	var ramp := GradientTexture2D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.offsets = stops
	ramp.gradient.colors = colors
	ramp.fill_to = Vector2.DOWN if vertical else Vector2.RIGHT
	overlay.texture = ramp
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	parent.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func build(roster: ArchiveRoster) -> void:
	team = roster
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_standard = _box(CARD,EDGE)
	_selected = _box(Color("#483825"),AMBER,2)
	_reserve = _box(Color("#193936"),MINT)
	var backdrop := ColorRect.new()
	backdrop.color = DARK
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	landscape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(landscape)
	landscape.anchor_bottom = 1
	_shade(landscape, false,[0,.54,1],[Color("#08121a35"),Color("#08121a47"),DARK])
	_shade(landscape, true,[0,.24,.63,.85,1],[Color("#080e14ee"),Color("#0912174f"),Color("#08121b63"),Color("#081219f2"),DARK])
	add_child(_bay)
	_bay.add_child(preview)
	preview.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	preview.offset_top = 64
	preview.offset_bottom = -143
	var drag := Control.new()
	drag.mouse_default_cursor_shape = CURSOR_DRAG
	drag.tooltip_text = "Arrastrá para girar el MECA"
	_place(_bay,drag,5,91,510,455)
	drag.gui_input.connect(preview.rotate_preview)
	_text(_bay,"ARMAGEDDON",34,15,480,54,36,IVORY,1.0,3)
	_text(_bay,"///   MECHANICAL ARCHIVES   ’89",36,66,410,21,13,AMBER,.65,2)
	role = _text(_bay,"",36,536,472,26,14,AMBER,.6,2)
	call_sign = _text(_bay,"",33,562,488,60,44,IVORY,.95,1)
	ability = _text(_bay,"",36,623,490,24,17,MINT,.5)
	detail = _text(_bay,"",36,647,482,64,15,IVORY)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_rail)
	_rail.size = Vector2(704,720)
	_text(_rail,"HISTORIA",0,22,145,34,14,MINT,.8,3)
	_button(_rail,"Salir",619,22,85,35,Soundscape.quit_game)
	_button(_rail,"Origen",513,22,94,35,_show_origin)
	location = _text(_rail,"",0,69,700,22,13,AMBER,.65,2)
	mission = _text(_rail,"",0,91,704,43,28,IVORY,.78)
	brief = _text(_rail,"",0,136,704,43,15,MUTED)
	brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text(_rail,"ESCUADRÓN",0,184,182,22,13,MINT,.6,2)
	instruction = _text(_rail,"",168,184,536,22,13,MUTED)
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in 3:
		var b := _button(_rail,"",i*237,213,230,42,focus_slot.bind(i),15)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_slots.append(b)
		var remove := _button(_rail,"×",i*237+192,219,31,30,remove_slot.bind(i),19)
		remove.tooltip_text = "Quitar de la formación"
		_clear.append(remove)
	_text(_rail,"SELECCIÓN DE MECA",0,268,430,20,13,MINT,.65,2)
	_text(_rail,"24 DISPONIBLES",454,268,250,20,12,MUTED,.45,1).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in BOOK.mecas.size():
		var unit := BOOK.mecas[i]
		var b := _button(_rail,"",i%4*178,295+i/4*52,170,46,choose.bind(i))
		var arts := load("res://data/archives89/skills/%s.tres" % unit.id) as MissionSkill
		b.tooltip_text = unit.title + "   ·   " + arts.school + "\n" + "   /   ".join(arts.specials)
		b.accessibility_name = unit.title
		_cards.append(b)
		var image := TextureRect.new()
		image.texture = ArchiveRoster.portrait(unit)
		image.mouse_filter = MOUSE_FILTER_IGNORE
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_place(b,image,3,3,40,40)
		_unit_names.append(_text(b,unit.title,48,0,120,46,15,IVORY,.38))
		_unit_numbers.append(_text(b,"",151,-1,15,18,11,MINT,.7))
	launch = _button(_rail,"Iniciar misión",0,625,704,65,start,21)
	launch.add_theme_stylebox_override("normal",_box(AMBER,AMBER))
	launch.add_theme_stylebox_override("hover",_box(Color("#ffda93"),IVORY))
	launch.add_theme_stylebox_override("pressed",_box(Color("#eea44d"),AMBER))
	launch.add_theme_stylebox_override("focus",_box(Color.TRANSPARENT,IVORY,2))
	for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		launch.add_theme_color_override(state,DARK)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var origin := Vector2((size.x - 1280)*.5,(size.y-720)*.5)
	_rail.position = origin + Vector2(544,0)
	_bay.position = Vector2(origin.x,origin.y)
	_bay.size = Vector2(528,720)
	landscape.offset_right = _rail.position.x + 50


func open() -> void:
	draft = team.ids.duplicate()
	slot = team.active
	index = mini(team.cleared,26)
	var scene := BOOK.escenarios[index]
	landscape.texture = artwork(index)
	if scene.id == "neo_babylon_1":
		var concept := load("res://art/concepts/linear_campaign/neo_babylon.png") as Texture2D
		var banner := AtlasTexture.new()
		banner.atlas = concept
		banner.region = Rect2(Vector2.ZERO, Vector2(concept.get_width(), concept.get_height() / 3.0))
		banner.filter_clip = true
		landscape.texture = banner
	if scene.id == "neo_babylon_2":
		landscape.texture = preload("res://docs/urban_campaign/concepts/neo_babylon_ciudad.png")
	location.text = "MISIÓN  %02d / 27     •     %s" % [index+1,BOOK.reinos[index / 3].title.get_slice(":",0).to_upper()]
	mission.text = scene.title
	var op := ArchiveStory.operation(index)
	brief.text = op.briefing.left(1).to_upper() + op.briefing.substr(1)
	if team.checkpoint > 0:
		brief.text = "Baliza %d de 3    /    %s" % [team.checkpoint+1,op.tasks[team.checkpoint]]
	var action := "CONTINUAR" if team.checkpoint > 0 else "INICIAR MISIÓN"
	if team.cleared == 27:
		mission.text = "EPÍLOGO   /   Silencio en Basán"
		brief.text = "Og ha caído. Las anclas se apagan y las rutas de evacuación vuelven a abrirse.\nEscuadrón   ·   Volvemos a casa."
		action = "REPETIR EL FINAL"
	launch.set_meta("action",action)
	show()
	preview.process_mode = PROCESS_MODE_INHERIT
	_refresh()
	launch.grab_focus()


func focus_slot(i: int) -> void:
	slot = mini(i,draft.size())
	_refresh()


func remove_slot(i: int) -> void:
	if i >= draft.size() or draft.size() < 2:
		return
	draft.remove_at(i)
	slot = mini(slot,draft.size()-1)
	_refresh()


func choose(i: int) -> void:
	var id := BOOK.mecas[i].id
	if draft.has(id):
		slot = draft.find(id)
	elif slot == draft.size():
		draft.append(id)
	else:
		draft[slot] = id
	_refresh()


func _refresh() -> void:
	for i in 3:
		var present := i < draft.size()
		_slots[i].text = "    %d     %s" % [i+1,_by_id(draft[i]).title if present else "+   Añadir"]
		_slots[i].disabled = i > draft.size()
		if _slots[i].disabled:
			_slots[i].text = "    %d     —" % (i+1)
		_slots[i].add_theme_stylebox_override("normal",_selected if i == slot else _standard)
		_clear[i].visible = present and draft.size() > 1
	var current := slot if slot < draft.size() else 0
	instruction.text = "Elegí un MECA para el puesto %d." % (slot+1) if slot >= draft.size() else "Elegí un puesto y después un MECA.   /   Máximo 3"
	for i in _cards.size():
		var at := draft.find(BOOK.mecas[i].id)
		var active := at == slot
		_cards[i].add_theme_stylebox_override("normal",_selected if active else (_reserve if at >= 0 else _standard))
		_unit_names[i].add_theme_color_override("font_color",AMBER if active else IVORY)
		_unit_numbers[i].text = str(at+1) if at >= 0 else ""
	var unit := _by_id(draft[current])
	var spec := team.definition(unit)
	launch.text = "%s    /    %s     →" % [launch.get_meta("action"),unit.title.to_upper()]
	preview.display(spec,unit.height_m)
	role.text = "MECA  %02d    /    %s" % [BOOK.mecas.find(unit)+1,unit.role.to_upper()]
	call_sign.text = unit.title.to_upper()
	var kit := load("res://data/archives89/skills/" + unit.id + ".tres") as MissionSkill
	ability.text = kit.school + "    ·    E   " + spec.technique
	ability.add_theme_font_size_override("font_size",15)
	detail.text = "Z   %s      /      X   %s\nC   %s      /      V   %s" % Array(kit.specials)


func _show_origin() -> void:
	if draft.is_empty():
		return
	var current := slot if slot < draft.size() else 0
	MechaOrigin.show_for(self, _by_id(draft[current]))


func _by_id(id: String) -> ArchiveUnit:
	for unit in BOOK.mecas:
		if unit.id == id:
			return unit
	return null


func start() -> void:
	if not is_visible_in_tree():
		return
	if draft != team.ids and not team.select(draft):
		instruction.text = "Seleccioná por lo menos un MECA operativo."
		return
	var chosen := slot if slot < draft.size() else 0
	if team.resources.get(draft[chosen],Vector3.ONE).x > 0:
		team.active = chosen
	deploy.emit(index)


func _unhandled_key_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			focus_slot(int(event.keycode)-KEY_1)
			get_viewport().set_input_as_handled()
