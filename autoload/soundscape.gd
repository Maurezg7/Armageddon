extends Node

const MIX: AudioSettings = preload("res://audio/mix.tres")
const CUES := {
	&"Attack": preload("res://audio/slash.wav"),
	&"Hurt": preload("res://audio/hit.wav"),
	&"Dodge": preload("res://audio/dash.wav"),
	&"Air": preload("res://audio/jump.wav"),
	&"Lance": preload("res://audio/divine.wav"),
	&"Warning": preload("res://audio/warn.wav"),
}
const SETTINGS := "user://armageddon_settings.cfg"
var music := AudioStreamPlayer.new()
var volume := 0.7
var sensitivity := 0.0024
var shake := true
var vsync := true
var _voices: Array[AudioStreamPlayer] = []
var _last_warning := -500
var _last_hit := -100
var _quitting := false


func _ready() -> void:
	vsync = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	var config := ConfigFile.new()
	if config.load(SETTINGS) == OK:
		volume = clampf(config.get_value("audio","volume",volume),0,1)
		sensitivity = clampf(config.get_value("mouse","sensitivity",sensitivity),.0005,.006)
		shake = config.get_value("view","shake",true)
		var saved_sync: Variant = config.get_value("view", "vsync", vsync)
		if saved_sync is bool:
			vsync = saved_sync
	set_volume(volume)
	if DisplayServer.get_name() == "headless":
		music.free()
		return
	get_tree().auto_accept_quit = false
	add_child(music)
	music.stream = preload("res://audio/babel.ogg")
	music.volume_db = MIX.music_db
	music.play()
	for i in 8:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	EventBus.damage_dealt.connect(_hit)


func set_vsync(enabled: bool) -> void:
	vsync = enabled
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED)
	# Evitar que una escena liviana sature la GPU cuando la sincronización está apagada.
	var refresh := DisplayServer.screen_get_refresh_rate(get_window().current_screen)
	Engine.max_fps = 0 if enabled else maxi(75, ceili(refresh))


func save() -> void:
	var config := ConfigFile.new()
	config.set_value("audio","volume",volume)
	config.set_value("mouse","sensitivity",sensitivity)
	config.set_value("view","shake",shake)
	config.set_value("view","vsync",vsync)
	if config.save(SETTINGS) != OK:
		push_warning("No se pudieron guardar los ajustes")


func set_volume(value: float) -> void:
	volume = value
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume,0.0001)))
	AudioServer.set_bus_mute(0, volume == 0.0)


func _hit(_point: Vector3, _amount: float, heavy: bool) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_hit >= 70:
		cue(&"Hurt", .78 if heavy else 1.0)
		_last_hit = now


func cue(key: StringName, pitch := 1.0) -> void:
	if _quitting or not CUES.has(key):
		return
	if key == &"Warning":
		var now := Time.get_ticks_msec()
		if now - _last_warning < 400:
			return
		_last_warning = now
	for voice in _voices:
		if not voice.playing:
			voice.stream = CUES[key]
			voice.volume_db = MIX.warning_db if key == &"Warning" else MIX.effects_db
			voice.pitch_scale = pitch
			voice.play()
			return


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()


func quit_game() -> void:
	if _quitting:
		return
	_quitting = true
	_stop_audio()
	# Dejar que el mezclador retire el último búfer antes de cerrar el motor.
	await get_tree().create_timer(0.18, true, false, true).timeout
	get_tree().quit()


func _stop_audio() -> void:
	if is_instance_valid(music):
		music.stop()
		music.stream = null
	for voice in _voices:
		voice.stop()
		voice.stream = null
