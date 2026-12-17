extends Node
## Provides the game's internal resolution independently of the window size.

signal internal_resolution_changed

const ENGLISH_TRANSLATION: String = "res://data/strings/en.en.translation"
const CONFIG_PATH: String = "user://settings.cfg"
const NATIVE: Vector2i = Vector2i.ZERO
const RESOLUTIONS: Array[Vector2i] = [Vector2i(480, 270), Vector2i(640, 360), Vector2i(960, 540), NATIVE]
const DEFAULT_RESOLUTION: Vector2i = Vector2i(640, 360)

var internal_resolution: Vector2i = DEFAULT_RESOLUTION:
	set(value):
		if RESOLUTIONS.has(value) and value != internal_resolution:
			internal_resolution = value
			internal_resolution_changed.emit()


func _ready() -> void:
	# The editor imports this translation from CSV before running the game.
	if ResourceLoader.exists(ENGLISH_TRANSLATION):
		var translation: Translation = load(ENGLISH_TRANSLATION) as Translation
		TranslationServer.add_translation(translation)
	load_settings()


func load_settings() -> void:
	## Use the default when the settings file is missing or its value is invalid.
	var config: ConfigFile = ConfigFile.new()
	if config.load(CONFIG_PATH) == OK:
		var resolution: Variant = config.get_value("video", "internal_resolution", DEFAULT_RESOLUTION)
		if resolution is Vector2i:
			internal_resolution = resolution


func save_settings() -> Error:
	## Preserve other settings in the file while saving the current resolution.
	var config: ConfigFile = ConfigFile.new()
	var result: Error = config.load(CONFIG_PATH)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	config.set_value("video", "internal_resolution", internal_resolution)
	return config.save(CONFIG_PATH)
