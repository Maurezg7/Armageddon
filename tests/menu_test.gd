extends Node
var failures := 0

func _ready() -> void:
	var scene := load("res://ui/main_menu.tscn") as PackedScene
	_check(scene != null, "menú principal cargado")
	var menu := scene.instantiate()
	add_child(menu)
	await get_tree().process_frame
	_check(menu is Control and menu.get_script() != null, "interfaz principal compilada")
	_check(LanSession.PORT > 1024 and LanSession.MAX_GUESTS == 3, "sala LAN con cuatro plazas")
	_check(Soundscape.music_volume >= 0.0 and Soundscape.effects_volume >= 0.0, "ajustes de audio disponibles")
	menu.call("_show_repertoire")
	var repertoire := menu.get("_repertoire") as Repertoire
	var units := repertoire.get("_units") as OptionButton
	_check(units.item_count == 24, "repertorio de los 24 MECAS")
	var selector := repertoire.get("_attacks") as ItemList
	for index in units.item_count:
		units.item_selected.emit(index)
		_check(selector.item_count == 4, "artes de " + units.get_item_text(index))
	menu.call("_show_options")
	await get_tree().process_frame
	_check(menu.get("_page").get_child_count() >= 12, "pantalla de opciones construida")
	menu.call("_show_lan")
	menu.call("_show_lobby")
	await get_tree().process_frame
	_check(menu.get("_page").find_child("Members", false, false) != null, "lobby con lista de pilotos")
	menu.call("_leave_lobby")
	print("MENÚ/LAN: " + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	get_tree().quit(0 if failures == 0 else 1)

func _check(ok: bool, message: String) -> void:
	print(("OK   " if ok else "FAIL ") + message)
	if not ok:
		failures += 1
