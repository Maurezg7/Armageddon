extends Node
## La ruta real de F5 debe ofrecer las 24 unidades sin modificar el avance de etapas.
var failures := 0


func _ready() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FAIL ",label)
	if not ok:
		failures += 1


func run() -> void:
	var host := preload("res://levels/campaign/campaign.tscn").instantiate() as CampaignHost
	host.persist_progress = false
	add_child(host)
	var menu := host.sortie
	var book := ArchiveRoster.BOOK
	check(menu.visible and not host.desk.visible and not host._panel.get_node("Center").visible, "arranque en Historia sin menús superpuestos")
	check(menu._cards.size() == 24 and host.campaign_team.available().size() == 24, "24 disponibles desde la misión inicial")
	for i in book.mecas.size():
		var unit := book.mecas[i]
		menu._cards[i].pressed.emit()
		check(menu.draft[0] == unit.id and menu.call_sign.text == unit.title.to_upper() and menu.preview._model.scene_file_path.ends_with("/" + unit.id + ".glb") and ArchiveRoster.portrait(unit) != null, "retrato, nombre y modelo de " + unit.title)
	var tiles := {}
	for i in 27:
		var tile := Sortie.artwork(i)
		var key := tile.atlas.resource_path + str(tile.region)
		check(not tiles.has(key) and Rect2(Vector2.ZERO,tile.atlas.get_size()).encloses(tile.region) and tile.region.size.x < tile.atlas.get_width()*.6, "único fondo de etapa %d" % (i+1))
		tiles[key] = true
	var drag := InputEventMouseMotion.new()
	drag.relative = Vector2(50,0)
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	var original := menu.preview._model.rotation.y
	menu.preview.rotate_preview(drag)
	check(menu.preview._model.rotation.y != original,"vista 3D giratoria")
	menu._cards[1].pressed.emit()
	menu._slots[1].pressed.emit()
	menu._cards[11].pressed.emit()
	menu._slots[2].pressed.emit()
	menu._cards[13].pressed.emit()
	menu._cards[11].pressed.emit()
	check(menu.draft == PackedStringArray(["ragnar","san_martin","juana_de_arco"]) and menu.slot == 1, "orden y selección sin duplicar")
	menu._clear[2].pressed.emit()
	check(menu.draft.size()==2 and menu.draft[1]=="san_martin","quitar reserva")
	menu.launch.pressed.emit()
	await ticks(12)
	var player := host.waves.player
	check(player.mech.title == "San Martín" and player.avatar_scene.resource_path.ends_with("/san_martin.glb") and player.relay.power.id == "san_martin","despliegue de San Martín")
	check(host.story._dialogue.text.begins_with("San Martín,"), "llamada de radio del MECA activo")
	check(host.story.world.stage.stage_id == &"neo_babylon_1" and not host.arena.has_node("Ziggurats") and not host.arena.has_node("CampaignScenery"),"una sola ambientación")
	check(not host.campaign_team.can_enter(1) and not host.roster.can_enter(1), "unidades libres sin adelantar la campaña")
	check(player.relay.switch_to(0) and player.mech.title=="Ragnar" and player.avatar_scene.resource_path.ends_with("/ragnar.glb") and player.relay.power.id=="ragnar", "relevo con Ragnar")
	var path := "user://sortie_%d.cfg" % OS.get_process_id()
	var reloaded := ArchiveRoster.new()
	reloaded.full_roster = true
	check(host.campaign_team.save(path)==OK, "guardar escuadrón")
	reloaded.read(path)
	check(reloaded.ids == host.campaign_team.ids and reloaded.cleared == 0 and not reloaded.rescued,"restaurar formación antes del rescate")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await host._return_to_menu()
	check(menu.visible and menu.draft == reloaded.ids,"regreso desde combate")
	menu.simulator.emit()
	check(not menu.visible and host.desk.visible and host.desk.page.texture is AtlasTexture,"simulador con una sola ilustración")
	check(host.desk.slots[0].item_count == 25, "simulador con plantilla completa y puesto libre")
	host.desk._close()
	menu.classic.emit()
	check(not menu.visible and host._panel.get_node("Center").visible and host._hangar.visible,"acceso a modo clásico")
	host._open_history()
	check(menu.visible and not host._hangar.is_visible_in_tree(),"recuperar hangar principal")
	print("HANGAR: ", "PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
