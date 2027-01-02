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
var music_volume := 0.7
var effects_volume := 0.7
var sensitivity := 0.0024
var shake := true
var vsync := true
var fullscreen := false
var resolution := Vector2i(1280, 720)
var msaa_3d := Viewport.MSAA_2X
var _voices: Array[AudioStreamPlayer] = []
var _warning_voice: AudioStreamPlayer
var _attack_cache: Dictionary[String, AudioStreamWAV] = {}
var _last_warning := -500
var _last_hit := -100
var _quitting := false


func _ready() -> void:
	vsync = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	var config := ConfigFile.new()
	if config.load(SETTINGS) == OK:
		volume = clampf(config.get_value("audio","volume",volume),0,1)
		music_volume = clampf(config.get_value("audio","music",music_volume),0,1)
		effects_volume = clampf(config.get_value("audio","effects",effects_volume),0,1)
		sensitivity = clampf(config.get_value("mouse","sensitivity",sensitivity),.0005,.006)
		shake = config.get_value("view","shake",true)
		var saved_sync: Variant = config.get_value("view", "vsync", vsync)
		if saved_sync is bool:
			vsync = saved_sync
		fullscreen = bool(config.get_value("display", "fullscreen", fullscreen))
		resolution = Vector2i(int(config.get_value("display", "width", resolution.x)), int(config.get_value("display", "height", resolution.y)))
		msaa_3d = clampi(int(config.get_value("display", "msaa_3d", msaa_3d)), Viewport.MSAA_DISABLED, Viewport.MSAA_8X)
	set_volume(volume)
	set_music_volume(music_volume)
	set_effects_volume(effects_volume)
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		get_viewport().msaa_3d = msaa_3d
		if not fullscreen:
			DisplayServer.window_set_size(resolution)
	if DisplayServer.get_name() == "headless":
		music.free()
		return
	get_tree().auto_accept_quit = false
	add_child(music)
	music.stream = preload("res://audio/babel.ogg")
	music.volume_db = MIX.music_db + linear_to_db(maxf(music_volume * volume, 0.0001))
	music.play()
	for i in 8:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	_warning_voice = AudioStreamPlayer.new()
	add_child(_warning_voice)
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
	config.set_value("audio","music",music_volume)
	config.set_value("audio","effects",effects_volume)
	config.set_value("mouse","sensitivity",sensitivity)
	config.set_value("view","shake",shake)
	config.set_value("view","vsync",vsync)
	config.set_value("display","fullscreen",fullscreen)
	config.set_value("display","width",resolution.x)
	config.set_value("display","height",resolution.y)
	config.set_value("display","msaa_3d",msaa_3d)
	if config.save(SETTINGS) != OK:
		push_warning("No se pudieron guardar los ajustes")


func set_volume(value: float) -> void:
	volume = value
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume,0.0001)))
	AudioServer.set_bus_mute(0, volume == 0.0)
	set_music_volume(music_volume)
	set_effects_volume(effects_volume)


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	if is_instance_valid(music):
		music.volume_db = MIX.music_db + linear_to_db(maxf(music_volume * volume, 0.0001))


func set_effects_volume(value: float) -> void:
	effects_volume = clampf(value, 0.0, 1.0)
	for voice in _voices:
		_apply_effect_level(voice)
	if is_instance_valid(_warning_voice):
		_apply_effect_level(_warning_voice)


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
		if is_instance_valid(_warning_voice):
			_play(_warning_voice, CUES[key], MIX.warning_db, pitch)
		return
	var voice := _free_voice()
	if voice != null:
		_play(voice, CUES[key], MIX.effects_db, pitch)


func mecha_attack(actor: Player, action: String, heavy := false, energy := false) -> void:
	var id := actor.mech.martial_id if not actor.mech.martial_id.is_empty() else String(actor.mech.id)
	var kind: StringName = &"energy" if energy else CombatTimbre.WEAPONS.get(id, &"blade")
	_attack(id, action, kind, heavy, 0.0)


func enemy_attack(actor: AIEnemy, action: String, heavy := false) -> void:
	var id := String(actor.data.id)
	var fallback: StringName = [&"organic", &"hiss", &"staff", &"wind"][id.hash() % 4]
	var kind: StringName = CombatTimbre.SOVEREIGNS.get(id, fallback)
	var camera := get_viewport().get_camera_3d()
	var distance := actor.global_position.distance_to(camera.global_position) if camera != null else 0.0
	_attack(id, action, kind, heavy, -minf(distance * .3, 14.0))


func _attack(id: String, action: String, kind: StringName, heavy: bool, falloff: float) -> void:
	if _quitting or effects_volume <= 0.0:
		return
	var voice := _free_voice()
	if voice == null:
		return
	var key := "%s/%s/%s/%s" % [id, action, kind, heavy]
	if not _attack_cache.has(key):
		if _attack_cache.size() >= 160:
			_attack_cache.erase(_attack_cache.keys()[0])
		_attack_cache[key] = CombatTimbre.render(id, action, kind, heavy)
	_play(voice, _attack_cache[key], MIX.effects_db + falloff)


func _free_voice() -> AudioStreamPlayer:
	for voice in _voices:
		if not voice.playing:
			return voice
	return null


func _play(voice: AudioStreamPlayer, stream: AudioStream, level: float, pitch := 1.0) -> void:
	voice.stream = stream
	voice.set_meta(&"cue_level", level)
	_apply_effect_level(voice)
	voice.pitch_scale = pitch
	voice.play()


func _apply_effect_level(voice: AudioStreamPlayer) -> void:
	var level := float(voice.get_meta(&"cue_level", MIX.effects_db))
	voice.volume_db = level + linear_to_db(maxf(effects_volume * volume, 0.0001))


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
	if is_instance_valid(_warning_voice):
		_warning_voice.stop()
		_warning_voice.stream = null
	for voice in _voices:
		voice.stop()
		voice.stream = null
