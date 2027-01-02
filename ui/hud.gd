class_name Hud
extends CanvasLayer
## HUD: integridad, Gracia, jefe, anuncios de oleada y contador.

@onready var _health_bar: ProgressBar = $HealthBar
@onready var _health_label: Label = $HealthLabel
@onready var _debug_label: Label = $DebugLabel

var fighter: Player
var _form_label: Label
var _last_form := -1
var _last_air := false
var ability := "Lanza de Belén"
var _kills := 0
var _enemies_alive := 0
var _displayed_fps := -1
var _debug_dirty := true
var _grace_bar: ProgressBar
var _grace_label: Label
var _boss_bar: ProgressBar
var _boss_label: Label
var _art_label: Label
var _title: Label
var _subtitle: Label
var _banner: VBoxContainer
var _banner_tween: Tween
var _portrait: TextureRect
var _formation: Label
var _pilot_id := ""
var _formation_text := ""
var _guardian: RealmGuardian
const DAVID_PORTRAIT := preload("res://art/ui/archives89/david_head.png")


func _ready() -> void:
	_build_grace()
	_build_pilot_plate()
	_debug_label.hide()
	var controls := get_node("ControlsLabel") as Label
	controls.text = "WASD   Mover      /      Espacio   Saltar      /      Shift   Esquivar\nClic izq.   Combo      /      Clic der.   Lanzar      /      Esc   Pausa"
	controls.add_theme_color_override("font_color",Color("#d5e5e8"))
	controls.add_theme_constant_override("outline_size",4)
	_health_bar.add_theme_stylebox_override("background",Sortie._box(Color("#101d23e6"),Color("#34454a")))
	_health_bar.add_theme_stylebox_override("fill",Sortie._box(Sortie.AMBER,Sortie.AMBER,0))
	_health_bar.offset_top = -72
	_health_bar.offset_bottom = -57
	_health_label.add_theme_color_override("font_color",Sortie.IVORY)
	_form_label = _label(16)
	_form_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_form_label.offset_left = 32
	_form_label.offset_top = -155
	_form_label.hide()
	_build_boss()
	_build_banner()
	EventBus.player_health_changed.connect(_on_player_health_changed)
	EventBus.enemy_spawned.connect(_watch_guardian)
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.enemies_alive_changed.connect(_on_enemies_alive_changed)
	EventBus.grace_changed.connect(_on_grace_changed)
	EventBus.boss_health_changed.connect(_on_boss_health_changed)
	EventBus.banner_requested.connect(show_banner)
	EventBus.guardian_art.connect(_show_art)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_F3 and event.pressed and not event.echo:
		_debug_label.visible = not _debug_label.visible


func _process(_delta: float) -> void:
	if is_instance_valid(fighter):
		_update_formation()
		var tenth := ceili(fighter.form_left * 10.0)
		var state := fighter.state_machine.current_state
		var aerial: bool = state is AirState or (state is DisciplineState and (state as DisciplineState).aerial)
		if tenth != _last_form or _last_air != aerial:
			_last_form = tenth
			_last_air = aerial
			var skill := fighter.mech.aerial if aerial else fighter.mech.technique
			var wait := "   ·   %.1f s" % (tenth * 0.1) if tenth > 0 else ""
			if aerial and fighter.form_used_air and tenth == 0:
				wait = "   ·   Aterrizá"
			_form_label.text = "[E]  " + skill + wait
			_form_label.modulate = Color.WHITE if wait.is_empty() else Color(0.76, 0.81, 0.88)
			_form_label.show()
	if not _debug_label.visible:
		return
	var fps := Engine.get_frames_per_second()
	if fps == _displayed_fps and not _debug_dirty:
		return
	_displayed_fps = fps
	_debug_dirty = false
	_debug_label.text = "FPS %d   ·   Enemigos: %d   ·   Eliminados: %d" % [
		fps,
		_enemies_alive,
		_kills,
	]


func show_banner(title: String, subtitle: String) -> void:
	if _art_label.visible:
		return
	_title.text = title
	_subtitle.text = subtitle
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.25)
	_banner_tween.tween_interval(2.2)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.6)


func _on_player_health_changed(current: float, max_value: float) -> void:
	_health_bar.max_value = max_value
	_health_bar.value = current
	_health_label.text = "INTEGRIDAD   %d / %d" % [int(current), int(max_value)]


func _on_grace_changed(current: float, max_value: float) -> void:
	_grace_bar.max_value = max_value
	_grace_bar.value = current
	_grace_label.text = "GRACIA   %d / %d   [Q] %s" % [int(current), int(max_value), ability]
	if fighter != null and fighter.relay != null and fighter.relay.power != null:
		var relay := fighter.relay
		show_arts(relay.power,relay.arts.selected[relay.roster.active],current,"")


func _on_boss_health_changed(boss_name: String, current: float, max_value: float) -> void:
	_boss_bar.max_value = max_value
	_boss_bar.value = current
	_boss_label.text = boss_name
	if is_instance_valid(_guardian) and _guardian.data.display_name == boss_name:
		_boss_label.text += "   ·   FASE %d" % _guardian.phase
	_boss_bar.visible = current > 0.0
	_boss_label.visible = current > 0.0


func _on_enemies_alive_changed(count: int) -> void:
	_enemies_alive = count
	_debug_dirty = true


func _on_enemy_died(_enemy: Node3D) -> void:
	_kills += 1
	_debug_dirty = true


func _watch_guardian(enemy: Node3D) -> void:
	if enemy is RealmGuardian:
		_guardian = enemy as RealmGuardian
		_guardian.phase_changed.connect(_show_guardian_phase.bind(_guardian))


func _show_guardian_phase(phase: int, guardian: RealmGuardian) -> void:
	if guardian == _guardian and _boss_label.visible:
		_boss_label.text = "%s   ·   FASE %d" % [guardian.data.display_name, phase]


func _build_pilot_plate() -> void:
	var plate := Panel.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel", Sortie._box(Color("#1b1712e8"), Color("#86673e")))
	add_child(plate)
	move_child(plate, 0)
	plate.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	plate.offset_left = 20
	plate.offset_top = -127
	plate.offset_right = 474
	plate.offset_bottom = -12
	_portrait = TextureRect.new()
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.position = Vector2(6, 20)
	_portrait.size = Vector2(90, 88)
	plate.add_child(_portrait)
	_formation = _label(12, plate)
	_formation.position = Vector2(100, 7)
	_formation.size.x = 346
	_formation.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for control: Control in [_health_bar, _health_label, _grace_bar, _grace_label]:
		control.offset_left = 120
		control.offset_right = 456
	_health_label.offset_top = -94
	_grace_label.offset_top = -45
	_grace_label.add_theme_font_size_override("font_size", 13)
	_grace_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_grace_bar.offset_top = -24


func _update_formation() -> void:
	var id := "david" if fighter.mech.id == &"adan_david" else String(fighter.mech.id)
	var formation := fighter.mech.title
	if fighter.relay != null:
		var team := fighter.relay.roster
		if team == null or team.ids.is_empty():
			return
		id = team.ids[team.active]
		var slots := PackedStringArray()
		for i in team.ids.size():
			var title := team.unit(i).title
			slots.append("%d %s%s" % [i + 1, "▶ " if i == team.active else "", title])
		formation = "  /  ".join(slots)
	if id != _pilot_id:
		_pilot_id = id
		var path := "res://art/portraits/%s.png" % id
		_portrait.texture = DAVID_PORTRAIT if id == "david" else (load(path) as Texture2D if ResourceLoader.exists(path) else null)
	if formation != _formation_text:
		_formation_text = formation
		_formation.text = formation


func _build_grace() -> void:
	_grace_bar = _bar(Sortie.MINT)
	_grace_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_grace_bar.position = Vector2.ZERO
	_grace_bar.offset_left = 32.0
	_grace_bar.offset_right = 332.0
	_grace_bar.offset_top = -30.0
	_grace_bar.offset_bottom = -18.0
	_grace_label = _label(15)
	_grace_label.add_theme_color_override("font_color",Sortie.MINT)
	_grace_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_grace_label.offset_left = 342.0
	_grace_label.offset_top = -37.0
	_grace_label.offset_right = 700.0
	_grace_label.offset_bottom = -14.0


func _build_boss() -> void:
	_boss_bar = _bar(Color(0.64, 0.11, 0.06))
	_boss_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_bar.offset_left = -260.0
	_boss_bar.offset_right = 260.0
	_boss_bar.offset_top = 52.0
	_boss_bar.offset_bottom = 70.0
	_boss_label = _label(20)
	_boss_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_label.offset_left = -320.0
	_boss_label.offset_right = 320.0
	_boss_label.offset_top = 22.0
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_art_label = _label(17)
	_art_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_art_label.offset_left = -390.0
	_art_label.offset_right = 390.0
	_art_label.offset_top = 76.0
	_art_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_art_label.hide()
	_boss_bar.visible = false
	_boss_label.visible = false


func _show_art(title: String, hint: String) -> void:
	_art_label.visible = not title.is_empty()
	if _art_label.visible:
		if _banner_tween != null and _banner_tween.is_valid():
			_banner_tween.kill()
		_banner.modulate.a = 0.0
	_art_label.text = title.to_upper() + "    /    " + hint


func _build_banner() -> void:
	_banner = VBoxContainer.new()
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner)
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.offset_left = -500.0
	_banner.offset_right = 500.0
	_banner.offset_top = 110.0
	_title = _label(46, _banner)
	_subtitle = _label(20, _banner)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.modulate.a = 0.0


func _bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color("#101d23e6")
	back.border_color = Color("#354752")
	back.set_border_width_all(1)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override(&"background", back)
	bar.add_theme_stylebox_override(&"fill", fill)
	add_child(bar)
	return bar


func _label(size: int, parent: Node = self) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_color", Color(0.93, 0.84, 0.6))
	label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.0, 0.0))
	label.add_theme_constant_override(&"outline_size", 6)
	parent.add_child(label)
	return label


func show_arts(kit: MissionSkill, selected: int, energy: float, feedback: String) -> void:
	var label := get_node("ControlsLabel") as Label
	var keys := ["Z","X","C","V"]
	var lines := PackedStringArray()
	for i in 4:
		var prefix := "▶ " if i == selected else ""
		lines.append("%s%s   %s   %d" % [prefix,keys[i],kit.specials[i],int(ArchiveArts.RULES.costs[i])])
	var hint := "Rueda / Tab   Alternar     ·     Q   Usar     ·     Esc   Pausa"
	if kit.id == "merlin":
		hint = "Clic   Magia     ·     Rueda / Tab   Alternar     ·     Q   Usar"
	if not feedback.is_empty():
		hint = feedback
	elif energy >= ArchiveArts.RULES.costs[3]:
		hint = "V    DEFINITIVA LISTA"
	label.offset_top = -124
	label.offset_left = -604
	label.text = hint + "\n" + lines[0] + "       /       " + lines[1] + "\n" + lines[2] + "       /       " + lines[3]
	label.add_theme_font_size_override("font_size",16)
