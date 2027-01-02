class_name ArchiveRoster
extends RefCounted

const BOOK: Archives89 = preload("res://data/archives89/catalog.tres")
const RULES: RelayRules = preload("res://data/archives89/relay_rules.tres")
const PATH := "user://archives89.cfg"
const STORY_PATH := "user://archives89_story.cfg"
const SAVE_VERSION := 2
# Adaptadores de entrenamiento en orden del manifiesto. No son los modelos definitivos.
const FRAMES := [0, 11, 9, 3, 4, 5, 10, 8, 2, 5, 7, 1, 11, 7, 2, 3, 8, 9, 4, 6, 0, 1, 10, 6]
var full_roster := false
var cleared := 0
var stage := -1
var checkpoint := 0
var ids := PackedStringArray(["david"])
var active := 0
var rescued := false
var hangar_door_broken := false
var hangar_tools_recovered := false
# Datos persistentes por ID, independientes de la posición en el escuadrón.
var resources: Dictionary[String, Vector3] = {}
var effects: Dictionary[String, Vector4] = {}
var relay_left := 0.0
var boosts: Dictionary[String, float] = {}
var _frames: Dictionary[String, MechaData] = {}
var _incompatible_path := ""


static func portrait(unit: ArchiveUnit) -> Texture2D:
	return load("res://art/portraits/" + unit.id + ".png") as Texture2D


func unlock_rescue() -> void:
	rescued = true


func available() -> PackedStringArray:
	if full_roster:
		return BOOK.unlocks
	if cleared == 0 and not rescued:
		return BOOK.unlocks.slice(0, 1)
	return BOOK.unlocks.slice(0, clampi(3 * (cleared / 3), 3, BOOK.mecas.size()))


func select(team: PackedStringArray) -> bool:
	if team.is_empty() or team.size() > 3:
		return false
	var unlocked := available()
	var ready_slot := -1
	for i in team.size():
		var id := team[i]
		if not unlocked.has(id) or team.count(id) != 1:
			return false
		if ready_slot < 0 and (not resources.has(id) or resources[id].x > 0):
			ready_slot = i
	if ready_slot < 0:
		return false
	ids = team.duplicate()
	active = ready_slot
	return true


func reset_resources() -> void:
	resources.clear()
	effects.clear()
	boosts.clear()
	relay_left = 0.0


func can_enter(index: int) -> bool:
	return index >= 0 and index < BOOK.escenarios.size() and index <= cleared


func unit(slot: int) -> ArchiveUnit:
	for item in BOOK.mecas:
		if item.id == ids[slot]:
			return item
	return null


func skill(slot: int) -> MissionSkill:
	return load("res://data/archives89/skills/%s.tres" % ids[slot]) as MissionSkill


func frame(slot: int) -> MechaData:
	return definition(unit(slot))


func definition(model: ArchiveUnit) -> MechaData:
	var id := model.id
	if not _frames.has(id):
		var base := Arsenal.MECAS[FRAMES[BOOK.mecas.find(model)]] as MechaData
		var spec := base.duplicate() as MechaData
		var power := load("res://data/archives89/skills/%s.tres" % id) as MissionSkill
		spec.title = model.title
		spec.martial_id = id
		spec.ability = model.skill.get_slice(":", 0)
		spec.description = model.skill
		spec.speed = power.speed
		spec.power = power.power
		spec.tint = power.tint
		# Mantener el ID interno de combate del adaptador, el guardado usa el ID del manifiesto.
		var path := "res://art/models/archives89/%s.glb" % id
		if id != "david" and ResourceLoader.exists(path):
			var scene := load(path) as PackedScene
			if scene != null:
				spec.avatar = scene
		_frames[id] = spec
	return _frames[id]


func read(path := PATH, linear_story := false) -> void:
	var cfg := ConfigFile.new()
	var error := cfg.load(path)
	if error != OK:
		if error != ERR_FILE_NOT_FOUND:
			_incompatible_path = path
		return
	var version: Variant = cfg.get_value("sim", "version", 1)
	if not version is int or version < 1 or version > SAVE_VERSION:
		_incompatible_path = path
		return
	_incompatible_path = ""
	reset_resources()
	var progress: Variant = cfg.get_value("sim", "cleared", 0)
	cleared = progress if progress is int and progress >= 0 and progress <= BOOK.escenarios.size() else 0
	var saved_stage: Variant = cfg.get_value("sim", "stage", -1)
	stage = saved_stage if saved_stage is int and can_enter(saved_stage) else -1
	var point: Variant = cfg.get_value("sim", "checkpoint", 0)
	checkpoint = point if stage >= 0 and point is int and point >= 0 and point < 3 else 0
	if stage == 0 and linear_story:
		if cfg.get_value("linear_hangar", "active", false) != true:
			checkpoint = 0
	hangar_door_broken = cfg.get_value("linear_hangar", "door", false) == true
	hangar_tools_recovered = cfg.get_value("linear_hangar", "tools", false) == true
	var saved_rescue: Variant = cfg.get_value("sim", "rescued", false)
	rescued = saved_rescue is bool and saved_rescue
	if stage >= 0:
		var lock: Variant = cfg.get_value("sim", "relay", 0.0)
		relay_left = clampf(lock, 0, RULES.cooldown) if lock is float and is_finite(lock) else 0.0
		for id in available():
			var state: Variant = cfg.get_value("units", id, false)
			if state is Vector3 and state.is_finite() and state.x >= 0:
				resources[id] = state.max(Vector3.ZERO)
				var boost: Variant = cfg.get_value("boosts", id, 0.0)
				if id == "ragnar" and boost is float and boost > 0 and is_finite(boost):
					boosts[id] = boost
				var effect: Variant = cfg.get_value("effects", id, false)
				if effect is Vector4 and effect.is_finite():
					effects[id] = effect.max(Vector4.ZERO)
	var team: Variant = cfg.get_value("sim", "team", PackedStringArray(["david"]))
	if team is PackedStringArray:
		for i in team.size():
			if team[i] == "adan_david":
				team[i] = "david"
		if select(team):
			var slot: Variant = cfg.get_value("sim", "active", 0)
			if slot is int and slot >= 0 and slot < ids.size():
				var id := ids[slot]
				if not resources.has(id) or resources[id].x > 0:
					active = slot
			return
	# Una formación corrupta no debe dejar al único MECA de reserva destruido.
	reset_resources()
	select(PackedStringArray(["david"]))


func save(path := PATH, linear_story := false) -> Error:
	if path == _incompatible_path:
		return ERR_FILE_UNRECOGNIZED
	var cfg := ConfigFile.new()
	cfg.set_value("sim", "version", SAVE_VERSION)
	cfg.set_value("sim", "cleared", cleared)
	cfg.set_value("sim", "rescued", rescued)
	cfg.set_value("sim", "team", ids)
	cfg.set_value("sim", "active", active)
	cfg.set_value("sim", "unlocked", available())
	cfg.set_value("sim", "stage", stage)
	cfg.set_value("sim", "checkpoint", checkpoint)
	cfg.set_value("sim", "relay", relay_left)
	if stage == 0 and linear_story:
		cfg.set_value("linear_hangar", "active", true)
		cfg.set_value("linear_hangar", "door", hangar_door_broken)
		cfg.set_value("linear_hangar", "tools", hangar_tools_recovered)
	for id in resources:
		cfg.set_value("units", id, resources[id])
		cfg.set_value("boosts", id, boosts.get(id, 0.0))
		cfg.set_value("effects", id, effects.get(id, Vector4.ZERO))
	var error := cfg.save(path + ".tmp")
	if error != OK:
		return error
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))


func drill(index: int) -> SurvivalData:
	if not can_enter(index):
		return null
	var encounter := WaveData.new()
	encounter.title = BOOK.escenarios[index].title
	encounter.subtitle = "Simulador   /   " + BOOK.reinos[index / 3].title
	encounter.soldiers = RULES.training_soldiers + index / 3
	encounter.onis = index % 3
	encounter.humbabas = RULES.training_bruisers if index % 3 == 2 else 0
	var result := SurvivalData.new()
	result.waves.append(encounter)
	return result
