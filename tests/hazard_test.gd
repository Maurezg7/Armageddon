extends Node
var _failures := 0

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	var host := (load("res://levels/campaign/campaign.tscn") as PackedScene).instantiate() as CampaignHost
	host.persist_progress = false
	host.interactive = false
	add_child(host)
	host.chapter_index = 1
	host.start_chapter()
	await _ticks(4)
	var hazard := host.arena.get_node("CampaignHazard") as CampaignHazard
	var player := host.waves.player
	host.waves.alive = 1
	hazard.data = hazard.data.duplicate() as HazardData
	hazard.data.warning_time = 0.4
	hazard.data.active_time = 0.25
	hazard.data.interval = 100.0
	var hp := player.health.current
	hazard.begin_warning()
	await _ticks(7)
	_check(player.health.current == hp and hazard.phase == CampaignHazard.Phase.WARNING,"aviso visible sin daño")
	await _ticks(45)
	_check(player.health.current < hp,"el impacto dentro de la zona daña")
	var new_hp := player.health.current
	await _ticks(80)
	player.set_invulnerable(true)
	hazard.begin_warning()
	await _ticks(45)
	_check(player.health.current == new_hp,"respeta invulnerabilidad")
	player.set_invulnerable(false)
	await _ticks(40)
	hazard.begin_warning()
	player.global_position += Vector3(12,0,12)
	await _ticks(45)
	_check(player.health.current == new_hp,"salir de la zona evita el daño; no persigue")
	print("PELIGROS: "+("PASS" if _failures == 0 else "FAIL"))
	get_tree().quit(0 if _failures == 0 else 1)

func _ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame

func _check(ok: bool,label: String) -> void:
	print(("OK   " if ok else "FAIL ")+label)
	if not ok:
		_failures += 1
