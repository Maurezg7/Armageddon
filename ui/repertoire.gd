class_name Repertoire
extends VBoxContainer

signal art_changed(texture: Texture2D)

const ATTACK_ART := preload("res://art/ui/archives89/david_lanza_de_belen.png")
const ACTIONS: Array[StringName] = [&"special_one", &"special_two", &"special_three", &"ultimate"]

var _units := OptionButton.new()
var _attacks := ItemList.new()
var _school := Label.new()
var _detail := Label.new()
var _moves := Label.new()
var _roster := ArchiveRoster.new()
var _kit: MissionSkill


func build() -> void:
	add_theme_constant_override("separation", 12)
	var title := Label.new()
	title.text = "Repertorio"
	title.add_theme_font_size_override("font_size", 28)
	add_child(title)
	_units.accessibility_name = "Elegir MECA"
	for unit in ArchiveRoster.BOOK.mecas:
		_units.add_item(unit.title)
	add_child(_units)
	var origin := Button.new()
	origin.text = "Origen"
	origin.name = "OriginButton"
	origin.pressed.connect(func() -> void:
		MechaOrigin.show_for(self, ArchiveRoster.BOOK.mecas[_units.selected])
	)
	add_child(origin)
	_school.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_school)
	_attacks.custom_minimum_size.y = 160
	_attacks.auto_height = true
	_attacks.accessibility_name = "Artes de arma"
	add_child(_attacks)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_detail)
	_moves.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_moves)
	_units.item_selected.connect(_select_unit)
	_attacks.item_selected.connect(_select_attack)
	_units.select(0)
	_select_unit(0)
	_units.grab_focus()


func _select_unit(index: int) -> void:
	var unit := ArchiveRoster.BOOK.mecas[index]
	_kit = load("res://data/archives89/skills/%s.tres" % unit.id) as MissionSkill
	_school.text = "%s · %s\n%s" % [unit.tradition, _kit.school, unit.equipment]
	var frame := _roster.definition(unit)
	_moves.text = "Disciplina · %s\nEn el aire · %s\nEn carrera · %s" % [frame.technique, frame.aerial, frame.rush_title]
	_attacks.clear()
	for attack in _kit.specials:
		_attacks.add_item(attack)
	if _attacks.item_count > 0:
		_attacks.select(0)
		_select_attack(0)


func _select_attack(index: int) -> void:
	var unit := ArchiveRoster.BOOK.mecas[_units.selected]
	var bindings := PackedStringArray()
	for event in InputMap.action_get_events(ACTIONS[index]):
		if event is InputEventKey:
			bindings.append(event.as_text().trim_suffix(" (Physical)"))
	var shortcut := "  ·  ".join(bindings)
	_detail.text = "%s\n%s  ·  %s de Gracia" % [
		_kit.specials[index], shortcut, str(ArchiveArts.RULES.costs[index])
	]
	if unit.id == "david" and index == 0:
		_detail.text += "\nProyectil perforante a distancia."
		art_changed.emit(ATTACK_ART)
	else:
		art_changed.emit(ArchiveRoster.portrait(unit))
