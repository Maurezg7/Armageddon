class_name MissionProgress
extends RefCounted
## Foto de la misión al confirmar una reliquia. No retiene nodos de la arena.

var next_wave := 0
var relics: Array[RelicData] = []
var health := 0.0
var grace := 0.0


func capture(waves: WaveDirector, item: RelicData) -> void:
	next_wave = waves.wave_index + 1
	relics.append(item)
	health = waves.player.health.current
	grace = waves.player.grace


func write(config: ConfigFile) -> void:
	if next_wave == 0:
		return
	var ids := PackedStringArray()
	for item in relics:
		ids.append(str(item.stat))
	config.set_value("mission", "wave", next_wave)
	config.set_value("mission", "relics", ids)
	config.set_value("mission", "health", health)
	config.set_value("mission", "grace", grace)


func read(config: ConfigFile, count: int) -> void:
	var index: Variant = config.get_value("mission", "wave", 0)
	var ids: Variant = config.get_value("mission", "relics", PackedStringArray())
	if not index is int or index < 1 or index >= count:
		return
	if not ids is PackedStringArray or ids.size() != index:
		return
	var restored: Array[RelicData] = []
	for id: String in ids:
		for item: RelicData in Arsenal.RELICS:
			if str(item.stat) == id and not restored.has(item):
				restored.append(item)
				break
	if restored.size() != index:
		return
	var hp: Variant = config.get_value("mission", "health", 0.0)
	var energy: Variant = config.get_value("mission", "grace", 0.0)
	if not hp is float or not energy is float or not is_finite(hp) or not is_finite(energy) or hp <= 0:
		return
	next_wave = index
	relics = restored
	health = hp
	grace = energy


func restore(waves: WaveDirector) -> void:
	if next_wave == 0:
		return
	var hero := waves.player
	for relic in relics:
		relic.equip(hero)
	hero.health.current = clampf(health, 1.0, hero.health.max_health)
	hero.health.health_changed.emit(hero.health.current, hero.health.max_health)
	hero.add_grace(grace - hero.grace)
	# El director incrementa el índice al abrir la próxima oleada.
	waves.wave_index = next_wave - 1
