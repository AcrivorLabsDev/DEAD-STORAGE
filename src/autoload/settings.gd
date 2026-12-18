extends Node
## Loads and applies preferences independently of the scene that edits them.

signal internal_resolution_changed
signal changed(section: String, key: String)
signal bindings_changed

const ENGLISH_TRANSLATION: String = "res://data/strings/en.en.translation"
const CONFIG_PATH: String = "user://settings.cfg"
const NATIVE: Vector2i = Vector2i.ZERO
const DEFAULT_RESOLUTION: Vector2i = SettingsDefaults.VALUES["video"]["internal_resolution"]
const AUDIO_BUSES: Dictionary = {
	"master": &"Master", "music": &"Music", "sfx": &"SFX", "ambience": &"Ambience", "voice": &"Voice", "ui": &"UI",
}

var internal_resolution: Vector2i:
	get:
		return preference("video", "internal_resolution")
	set(value):
		set_preference("video", "internal_resolution", value)

var bindings: ControlBindings = ControlBindings.new()
var _file: SettingsFile = SettingsFile.new()
var _pending_display: Dictionary = {}
var _prior_window_size: Vector2i
var _prior_window_position: Vector2i


func _ready() -> void:
	get_tree().auto_accept_quit = false
	_add_menu_button(&"ui_accept", JOY_BUTTON_A)
	_add_menu_button(&"ui_cancel", JOY_BUTTON_B)
	if ResourceLoader.exists(ENGLISH_TRANSLATION):
		TranslationServer.add_translation(load(ENGLISH_TRANSLATION) as Translation)
	for action: String in ControlBindings.ACTIONS:
		var pair: Array[String] = [ControlBindings.UNBOUND, ControlBindings.UNBOUND]
		for event: InputEvent in InputMap.action_get_events(action):
			pair[ControlBindings.column(event)] = ControlBindings.encode(event)
		bindings.defaults[action] = pair
	for bus_name: StringName in AUDIO_BUSES.values():
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	load_settings()
	get_window().close_requested.connect(_on_close_requested)
	# The project and command-line window size are authoritative until explicitly changed.
	apply_video.call_deferred(_file.values["video"]["window_mode"] != "windowed" or
		_file.values["video"]["resolution"] != SettingsDefaults.VALUES["video"]["resolution"])


func preference(section: String, key: String) -> Variant:
	return _file.values[section][key]


func set_preference(section: String, key: String, value: Variant) -> void:
	var normalized: Variant = SettingsDefaults.normalize(section, key, value)
	if normalized == _file.values[section][key]:
		return
	_file.values[section][key] = normalized
	_apply_setting(section, key)


func restore_tab(section: String) -> void:
	for key: String in SettingsDefaults.VALUES[section]:
		set_preference(section, key, SettingsDefaults.VALUES[section][key])
	if section == "controls":
		bindings.load_overrides({})
		apply_bindings()


func load_settings() -> void:
	var result: Error = _file.load_from(CONFIG_PATH)
	if result != OK:
		push_warning("Could not load settings: %s" % error_string(result))
	bindings.load_overrides(_file.bindings)
	apply_bindings()
	for key: String in AUDIO_BUSES:
		_apply_setting("audio", key)


func save_settings() -> Error:
	_file.bindings = bindings.current
	var result: Error = _file.save_to(CONFIG_PATH)
	if result != OK:
		push_warning("Could not save settings: %s" % error_string(result))
	return result


func apply_bindings() -> void:
	for action: String in ControlBindings.ACTIONS:
		Input.action_release(action)
		InputMap.action_erase_events(action)
		for encoded: String in bindings.current[action]:
			var event: InputEvent = ControlBindings.decode(encoded)
			if event != null:
				InputMap.action_add_event(action, event)
	bindings_changed.emit()


func display_pending() -> bool:
	return not _pending_display.is_empty()


func begin_display_preview(mode: String, resolution: Vector2i) -> bool:
	if display_pending():
		return false
	if preference("video", "window_mode") == mode and preference("video", "resolution") == resolution:
		return false
	_pending_display = {
		"window_mode": preference("video", "window_mode"),
		"resolution": preference("video", "resolution"),
	}
	_prior_window_size = get_window().size
	_prior_window_position = get_window().position
	set_preference("video", "window_mode", mode)
	set_preference("video", "resolution", resolution)
	apply_video(true)
	return true


func resolve_display(keep: bool) -> void:
	if not display_pending():
		return
	if not keep:
		for key: String in _pending_display:
			set_preference("video", key, _pending_display[key])
		apply_video(true)
		if DisplayServer.get_name() != "headless" and get_window().mode == Window.MODE_WINDOWED:
			get_window().size = _prior_window_size
			get_window().position = _prior_window_position
	_pending_display.clear()


func apply_video(change_display: bool = false) -> void:
	Engine.max_fps = preference("video", "fps_limit")
	if DisplayServer.get_name() == "headless":
		return
	var vsync: bool = preference("video", "vsync")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	if not change_display:
		return
	var window: Window = get_window()
	match String(preference("video", "window_mode")):
		"fullscreen":
			window.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		"borderless":
			window.mode = Window.MODE_FULLSCREEN
		"windowed":
			window.mode = Window.MODE_WINDOWED
			window.borderless = false
			window.size = preference("video", "resolution")


func quit_game() -> void:
	resolve_display(false)
	save_settings()
	get_tree().quit()


func _on_close_requested() -> void:
	quit_game()


func _apply_setting(section: String, key: String) -> void:
	if section == "audio":
		var bus: int = AudioServer.get_bus_index(AUDIO_BUSES[key])
		var level: int = preference(section, key)
		AudioServer.set_bus_volume_db(bus, SettingsFile.volume_db(level))
		AudioServer.set_bus_mute(bus, level == 0)
	elif key == "internal_resolution":
		internal_resolution_changed.emit()
	elif key == "vsync" or key == "fps_limit":
		apply_video()
	changed.emit(section, key)


func _add_menu_button(action: StringName, index: JoyButton) -> void:
	# UI navigation stays available even when the corresponding gameplay inputs change.
	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.device = -1
	button.button_index = index
	InputMap.action_add_event(action, button)
