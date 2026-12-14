extends Node
## Einstellungen (getrennt vom Spielstand): Lautstärken, Vollbild, Sprache.

const PATH := "user://settings.cfg"
const LANGUAGES: Array[String] = ["en", "de"]

var music_volume: float = 0.55
var sfx_volume: float = 0.8
var fullscreen: bool = false
var language: String = ""
## Steuerung und Kamera
var mouse_sensitivity: float = 1.0
var invert_y: bool = false
var head_bob: float = 1.0
var fov_scale: float = 1.0
## Figur für die Ansicht von hinten (Rocketbox-Name)
var player_avatar: String = ""


func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")
	load_settings()
	apply()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, &"Master")


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		music_volume = clampf(float(cfg.get_value("audio", "music", music_volume)), 0.0, 1.0)
		sfx_volume = clampf(float(cfg.get_value("audio", "sfx", sfx_volume)), 0.0, 1.0)
		fullscreen = bool(cfg.get_value("display", "fullscreen", fullscreen))
		language = str(cfg.get_value("general", "language", ""))
		mouse_sensitivity = clampf(float(cfg.get_value("controls", "mouse_sensitivity", mouse_sensitivity)), 0.2, 3.0)
		invert_y = bool(cfg.get_value("controls", "invert_y", invert_y))
		head_bob = clampf(float(cfg.get_value("controls", "head_bob", head_bob)), 0.0, 1.5)
		fov_scale = clampf(float(cfg.get_value("controls", "fov_scale", fov_scale)), 0.85, 1.25)
		player_avatar = str(cfg.get_value("general", "player_avatar", ""))
	if not LANGUAGES.has(language):
		language = "de" if OS.get_locale_language() == "de" else "en"


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("general", "language", language)
	cfg.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("controls", "invert_y", invert_y)
	cfg.set_value("controls", "head_bob", head_bob)
	cfg.set_value("controls", "fov_scale", fov_scale)
	cfg.set_value("general", "player_avatar", player_avatar)
	cfg.save(PATH)


func apply() -> void:
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)
	if DisplayServer.get_name() != "headless":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want:
			DisplayServer.window_set_mode(want)
	if TranslationServer.get_locale() != language:
		TranslationServer.set_locale(language)
		Events.language_changed.emit()
	Events.settings_changed.emit()


func _set_bus_volume(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, value <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(value, 0.001)))
