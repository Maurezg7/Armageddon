class_name SkillData
extends Resource
## Gracia, Lanza de Belén y ejecuciones (data/skills/divine.tres).

@export_group("Gracia")
@export var max_grace := 120.0
@export var grace_per_hit := 6.0
@export var grace_per_kill := 10.0

@export_group("Lanza de Belén")
@export var lance_cost := 40.0
@export var lance_damage := 70.0
@export var lance_speed := 38.0
@export var lance_lifetime := 0.9
@export var lance_cast_time := 0.22
@export var lance_recovery := 0.2

@export_group("Ejecución")
## Fracción de vida por debajo de la cual un enemigo común puede ser ejecutado.
@export_range(0.0, 1.0) var execute_threshold := 0.35
@export var execute_range := 3.5
@export var execute_time := 0.45
@export var execute_heal := 12.0
@export var execute_grace := 12.0
