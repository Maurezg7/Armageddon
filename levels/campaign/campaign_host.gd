class_name CampaignHost
extends Node
## Monta una arena de combate por capítulo y conserva un checkpoint local.
const CAMPAIGN: CampaignData = preload("res://data/campaign/campaign.tres")
var roster := ArchiveRoster.new()
var campaign_team := ArchiveRoster.new()
var story_path := ArchiveRoster.STORY_PATH
var story: ArchiveStory
var history_mode := false
var entry_mode := "campaign"
var _playing_story := false
var desk: ArchiveDesk
var sortie: Sortie
var drill_index := -1
var selected := 0
var _selection: OptionButton
var _ability: Label
var _hangar: Hangar
var _controls: VBoxContainer
var _survival := false
var _show_intro := true
var _backdrop: TextureRect
var _confirm: ConfirmationDialog
@export var interactive := true
const ARENA: PackedScene = preload("res://levels/survival.tscn")
const SAVE := "user://armageddon_campaign.cfg"
@export var persist_progress := true
var chapter_index := 0
var save_path := SAVE
var mission := MissionProgress.new()
var arena: Level
var waves: WaveDirector
var _panel: CanvasLayer
const LANDSCAPES: Texture2D = preload("res://art/concepts/frentes.png")
var _heading: Label
var _description: Label
var _detail: Label
var _continue: Button
var _restart: Button
var _is_debrief := false
var _completed := false
var _transitioning := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	roster.full_roster = true
	campaign_team.full_roster = true
	if persist_progress:
		if interactive and "--disable-vsync" not in OS.get_cmdline_args():
			Soundscape.set_vsync(Soundscape.vsync)
		campaign_team.read(story_path, true)
	_build_interface()
	_open_history()
	match entry_mode:
		"simulator": open_simulator()
		"survival": open_survival.call_deferred()

func _load_checkpoint() -> void:
	if not persist_progress:
		return
	var config := ConfigFile.new()
	if config.load(save_path) == OK:
		chapter_index = clampi(int(config.get_value("campaign","next",0)),0,CAMPAIGN.chapters.size()-1)
		_completed = bool(config.get_value("campaign","completed",false))
		selected = clampi(int(config.get_value("campaign","mecha",0)),0,Arsenal.MECAS.size()-1)
		if not _completed:
			mission.read(config, CAMPAIGN.chapters[chapter_index].survival.waves.size())


func _relic_chosen(item: RelicData) -> void:
	mission.capture(waves, item)
	_save_checkpoint()


func _save_checkpoint() -> void:
	if not persist_progress:
		return
	var config := ConfigFile.new()
	config.set_value("campaign","mecha",selected)
	config.set_value("campaign","next",chapter_index)
	config.set_value("campaign","completed",_completed)
	mission.write(config)
	# Escribir el archivo completo antes de reemplazar el punto de control anterior.
	var pending := save_path + ".tmp"
	var result := config.save(pending)
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(pending), ProjectSettings.globalize_path(save_path))
	if result != OK:
		push_warning("No se pudo guardar el progreso: %s" % error_string(result))
		_show_save_failure()


func _show_save_failure() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 70
	add_child(layer)
	var alert := Label.new()
	alert.text = "No se pudo guardar. Revisá el espacio y los permisos de la carpeta."
	alert.add_theme_color_override("font_color", Color("#ffbb83"))
	alert.add_theme_constant_override("outline_size", 5)
	alert.position = Vector2(24, 48)
	layer.add_child(alert)
	get_tree().create_timer(6.0, true, false, true).timeout.connect(layer.queue_free)

func _show_briefing() -> void:
	_ensure_legacy_interface()
	history_mode = false
	_hide_sortie()
	desk.hide()
	_panel.get_node("Center").show()
	_survival = false
	_show_intro = true
	_show_art(chapter_index)
	_controls.show()
	_restart.visible = (chapter_index > 0 or mission.next_wave > 0) and not _completed
	_select(selected)
	if _completed:
		_heading.text = "ARMAGEDDON · La última alianza"
		_description.text = "La Torre quedó muda. La humanidad conserva sus memorias. La campaña ha terminado."
		_detail.text = "Campaña completada · 9 capítulos\n\nARMAGEDDON    /    Maurezg7\nDesarrollado con Godot y Blender    ·    Música y efectos originales con Sound"
		_continue.text = "Volver a empezar"
	else:
		var current := CAMPAIGN.chapters[chapter_index]
		_heading.text = current.title
		_description.text = current.briefing
		_detail.text = "CAPÍTULO %02d / %02d     ·     %s\n\n%s" % [chapter_index+1,CAMPAIGN.chapters.size(),current.allies,current.objective]
		_continue.text = "Comenzar misión"
		if mission.next_wave > 0:
			_continue.text = "Continuar · %d/%d" % [mission.next_wave + 1, current.survival.waves.size()]
	_is_debrief = false
	_panel.show()
	_continue.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func start_chapter() -> void:
	if _transitioning:
		return
	if not _playing_story:
		_ensure_legacy_interface()
	_transitioning = true
	if is_instance_valid(arena):
		arena.queue_free()
		await arena.tree_exited
	var simulation := drill_index >= 0
	var deployed := campaign_team if _playing_story else roster
	story = null
	var current := CAMPAIGN.chapters[drill_index / 3 if simulation else (0 if _survival else chapter_index)]
	arena = ARENA.instantiate() as Level
	arena.auto_restart = false
	var player := arena.get_node("Player") as Player
	player.mech = deployed.frame(deployed.active) if simulation else Arsenal.MECAS[selected]
	player.avatar_scene = player.mech.avatar
	var hud := arena.get_node("HUD") as Hud
	hud.ability = player.mech.ability
	hud.fighter = player
	# Eliminar decorado y enemigos de práctica ANTES de entrar al árbol.
	var old := arena.get_node("Scenery")
	arena.remove_child(old)
	old.free()
	var container := arena.get_node("Enemies")
	for enemy in container.get_children():
		container.remove_child(enemy)
		enemy.free()
	waves = arena.get_node("WaveDirector") as WaveDirector
	if simulation:
		var ruins := arena.get_node("Ziggurats")
		arena.remove_child(ruins)
		ruins.free()
	if _playing_story:
		story = LinearHangarStory.new() if drill_index == 0 else ArchiveStory.new()
		story.prepare(campaign_team, arena, waves)
		story.recorded.connect(_save_story)
		story.completed.connect(_story_won)
		arena.add_child(story)
	elif simulation:
		var world := ArchiveWorld.new()
		world.configure(drill_index)
		waves.route = world
		player.position = world.spawn
		arena.add_child(world)
	else:
		var scenery := CampaignScenery.new()
		scenery.name = &"CampaignScenery"
		scenery.configure(arena,current)
		arena.add_child(scenery)
	waves.chapter = current
	waves.data = deployed.drill(drill_index) if simulation else current.survival
	waves.boss_profile = current.boss
	waves.victory_title = "SIMULACIÓN COMPLETADA" if simulation else "FRENTE LIBERADO"
	waves.victory_subtitle = ArchiveRoster.BOOK.escenarios[drill_index].title if simulation else current.title
	if (not simulation or _playing_story) and current.hazard != null:
		var hazard := CampaignHazard.new()
		hazard.name = &"CampaignHazard"
		hazard.data = current.hazard
		hazard.waves = waves
		arena.add_child(hazard)
	waves.victory.connect(_on_victory)
	arena.restart_requested.connect(_on_restart)
	arena.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(arena)
	if LanSession.session_active:
		var party := NetworkParty.new()
		party.name = "NetworkParty"
		arena.add_child(party)
		party.setup(player)
	if simulation:
		var relay := ArchiveRelay.new()
		arena.add_child(relay)
		relay.setup(deployed, player, hud)
		if _playing_story:
			story.begin()
	_hide_sortie()
	_panel.hide()
	if _hangar != null:
		_hangar.process_mode = Node.PROCESS_MODE_DISABLED
		_hangar.hide()
	if not _survival:
		mission.restore(waves)
	if interactive and _show_intro and not _survival and mission.next_wave == 0:
		var arrival := Arrival.new()
		arena.add_child(arrival)
		arrival.begin(arena, current)
		await arrival.finished
		_show_intro = false
	if interactive:
		var menu := FieldMenu.new()
		arena.add_child(menu)
		menu.setup(waves, _playing_story)
		if not _survival:
			menu.restore_relics(mission.relics)
			menu.relic_chosen.connect(_relic_chosen)
		menu.return_requested.connect(_return_to_menu)
	_transitioning = false

func _save_story() -> void:
	if persist_progress and campaign_team.save(story_path, true) != OK:
		_show_save_failure()


func _story_won() -> void:
	_save_story()
	_return_to_menu.call_deferred()


func _hide_sortie() -> void:
	sortie.hide()
	sortie.preview.process_mode = Node.PROCESS_MODE_DISABLED


func _open_history() -> void:
	history_mode = true
	if desk != null:
		desk.hide()
		_panel.get_node("Center").hide()
		_hangar.process_mode = Node.PROCESS_MODE_DISABLED
		_panel.move_child(sortie, -1)
	_panel.show()
	sortie.open()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _open_archive() -> void:
	_ensure_legacy_interface()
	history_mode = false
	_hide_sortie()
	desk.team = roster
	_panel.get_node("Center").hide()
	_hangar.process_mode = Node.PROCESS_MODE_DISABLED
	_panel.show()
	desk.open()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _deploy(index: int) -> void:
	var deployed := campaign_team if history_mode else roster
	if not deployed.can_enter(index) or _transitioning:
		return
	_playing_story = history_mode
	if _playing_story:
		if index != mini(campaign_team.cleared,26):
			return
		if campaign_team.stage != index:
			campaign_team.checkpoint = 0
		campaign_team.stage = index
		_save_story()
	drill_index = index
	_survival = true
	_show_intro = false
	if not _playing_story and persist_progress and roster.save() != OK:
		_show_save_failure()
	start_chapter()


func _on_restart() -> void:
	if not _transitioning:
		start_chapter.call_deferred()

func _on_victory() -> void:
	if drill_index >= 0:
		roster.cleared = maxi(roster.cleared, drill_index + 1)
		if not _playing_story and persist_progress and roster.save() != OK:
			_show_save_failure()
	# Salir del callback de la física antes de eliminar la escena.
	if _survival:
		_return_to_menu.call_deferred()
	else:
		_show_debrief.call_deferred()

func _show_debrief() -> void:
	if _transitioning:
		return
	_hide_sortie()
	_panel.get_node("Center").show()
	var current := CAMPAIGN.chapters[chapter_index]
	if interactive and chapter_index == CAMPAIGN.chapters.size()-1:
		_transitioning = true
		var ending := Arrival.new()
		arena.add_child(ending)
		ending.begin(arena, current, true)
		await ending.finished
		_transitioning = false
	_show_art(chapter_index)
	_select(selected)
	_heading.text = "Frente liberado · "+current.title
	_description.text = current.debriefing
	_detail.text = "ALIANZA · "+current.allies
	_controls.hide()
	_restart.hide()
	_is_debrief = true
	_completed = chapter_index == CAMPAIGN.chapters.size()-1
	if not _completed:
		chapter_index += 1
	mission = MissionProgress.new()
	_save_checkpoint()
	_continue.text = "Ver epílogo" if _completed else "Siguiente capítulo"
	_panel.show()
	_continue.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(arena):
		arena.queue_free()

func _return_to_menu() -> void:
	if _transitioning:
		return
	_transitioning = true
	if is_instance_valid(arena):
		arena.queue_free()
		await arena.tree_exited
	# La señal se emite antes de liberar la instancia. Evitar esperar dos veces su salida.
	arena = null
	waves = null
	_transitioning = false
	if drill_index >= 0:
		drill_index = -1
		story = null
		_playing_story = false
		if history_mode:
			_open_history()
		else:
			_open_archive()
	else:
		_show_briefing()


func _select(index: int) -> void:
	_ensure_legacy_interface()
	selected = index
	var spec: MechaData = Arsenal.MECAS[index]
	_selection.select(index)
	_ability.text = "%s    /    [E]  %s    ·    En el aire  %s\n[Q]  %s    ·    %s" % [
		spec.discipline, spec.technique, spec.aerial, spec.ability, spec.description]
	_ability.text += "\nEn carrera    /    " + spec.rush_title
	_hangar.process_mode = Node.PROCESS_MODE_INHERIT
	_hangar.show()
	_hangar.display(spec)


func _on_continue() -> void:
	if _is_debrief:
		_show_briefing()
	elif _completed:
		_confirm_restart()
	else:
		_save_checkpoint()
		start_chapter()

func _new_campaign() -> void:
	chapter_index = 0
	mission = MissionProgress.new()
	_completed = false
	_save_checkpoint()
	_show_briefing()

func _build_interface() -> void:
	_panel = CanvasLayer.new()
	_panel.layer = 30
	add_child(_panel)
	sortie = Sortie.new()
	_panel.add_child(sortie)
	sortie.build(campaign_team)
	sortie.deploy.connect(_deploy)


## El prototipo y el simulador se conservan para las pruebas de regresión.
## Historia no construye sus menús ni abre sus archivos de progreso.
func _ensure_legacy_interface() -> void:
	if desk != null:
		return
	_load_checkpoint()
	if persist_progress:
		roster.read()
	_backdrop = TextureRect.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_panel.add_child(_backdrop)
	var fade := TextureRect.new()
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var ramp := GradientTexture2D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.offsets = PackedFloat32Array([0,.32,.56,1])
	ramp.gradient.colors = PackedColorArray([Color("#0c101648"), Color("#10131a9d"), Color("#0d1016f7"), Color("#0d1016")])
	fade.texture = ramp
	_panel.add_child(fade)
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(center)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 40)
	center.add_child(layout)
	_hangar = Hangar.new()
	_hangar.custom_minimum_size = Vector2(515,545)
	layout.add_child(_hangar)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(590,0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation",17)
	layout.add_child(col)
	var logo := _make_label(20,col)
	logo.text = "A R M A G E D D O N"
	logo.add_theme_color_override("font_color",Color("#E9B974"))
	_heading = _make_label(34,col)
	_description = _make_label(20,col)
	_detail = _make_label(16,col)
	_detail.add_theme_color_override("font_color",Color("#E9B974"))
	_controls = VBoxContainer.new()
	_controls.add_theme_constant_override("separation",12)
	col.add_child(_controls)
	_selection = OptionButton.new()
	_selection.custom_minimum_size.y = 46
	_selection.add_theme_font_size_override("font_size",18)
	for spec: MechaData in Arsenal.MECAS:
		_selection.add_item("MECA     /     " + spec.title)
	_selection.item_selected.connect(_select)
	_controls.add_child(_selection)
	_ability = _make_label(16,_controls)
	var archive_buttons := HBoxContainer.new()
	archive_buttons.add_theme_constant_override("separation", 12)
	_controls.add_child(archive_buttons)
	var story_button := _button("Volver al hangar   /   24 MECAS", archive_buttons, _open_history)
	story_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story_button.add_theme_color_override("font_color", Color("#94e5c4"))
	var library := _button("Catálogo y simulador", archive_buttons, _open_archive)
	library.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desk = ArchiveDesk.new()
	_panel.add_child(desk)
	desk.hide()
	desk.build(roster)
	desk.closed.connect(_open_history)
	desk.deploy.connect(_deploy)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation",12)
	col.add_child(buttons)
	_continue = _button("", buttons, _on_continue)
	_continue.custom_minimum_size.x = 215
	_continue.add_theme_color_override("font_color",Color("#1a1612"))
	_continue.add_theme_color_override("font_hover_color",Color("#1a1612"))
	_continue.add_theme_color_override("font_pressed_color",Color("#1a1612"))
	for state: String in ["normal","hover","pressed","hover_pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#e2b575") if state == "normal" else Color("#ffe1a3")
		_continue.add_theme_stylebox_override(state,style)
	_button("Supervivencia",buttons,_start_survival)
	_restart = _button("Nueva campaña",buttons,_confirm_restart)
	_button("Salir",buttons,Soundscape.quit_game)
	_confirm = ConfirmationDialog.new()
	_confirm.title = "Nueva campaña"
	_confirm.dialog_text = "¿Reiniciar la campaña desde Neo-Babylon? Se reemplazará el punto de guardado."
	_confirm.ok_button_text = "Reiniciar"
	_confirm.cancel_button_text = "Cancelar"
	_confirm.confirmed.connect(_new_campaign)
	_panel.add_child(_confirm)


func _confirm_restart() -> void:
	_confirm.popup_centered()


func _start_survival() -> void:
	_survival = true
	start_chapter()


func open_simulator() -> void:
	_ensure_legacy_interface()
	_open_archive()


func open_survival() -> void:
	_start_survival()


func _button(value: String, row: Control, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 50
	button.pressed.connect(callback)
	row.add_child(button)
	return button


func _make_label(size: int,parent: Control) -> Label:
	var label := Label.new()
	label.custom_minimum_size = Vector2(595,0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size",size)
	label.add_theme_color_override(&"font_color",Color("#E5DED0"))
	parent.add_child(label)
	return label

func _show_art(index: int) -> void:
	var tile := AtlasTexture.new()
	tile.atlas = LANDSCAPES
	var cell := LANDSCAPES.get_size() / 3.0
	tile.region = Rect2(Vector2(float(index % 3),floorf(float(index) / 3.0))*cell+Vector2(3,3),cell-Vector2(6,6))
	_backdrop.texture = tile
