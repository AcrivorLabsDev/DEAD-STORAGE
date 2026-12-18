extends TestCase
## Exercises preferences using isolated paths beside the test process.

const TEST_PATH: String = "user://m01_settings_test.cfg"


func test_round_trip_typed_values_and_bindings() -> void:
	var written: SettingsFile = SettingsFile.new()
	written.values["audio"]["master"] = 34
	written.values["controls"]["mouse_sensitivity"] = 1.75
	written.values["accessibility"]["subtitles"] = false
	written.values["video"]["internal_resolution"] = Vector2i(960, 540)
	written.values["gameplay"]["hud_layout"] = "compact"
	written.bindings["interact"] = ["key:81", "button:2"]
	assert_eq(written.save_to(TEST_PATH), OK)
	var loaded: SettingsFile = SettingsFile.new()
	assert_eq(loaded.load_from(TEST_PATH), OK)
	assert_eq(loaded.values, written.values)
	assert_eq(loaded.bindings, written.bindings)
	DirAccess.remove_absolute(TEST_PATH)


func test_legacy_resolution_upgrade_and_missing_keys() -> void:
	var legacy: ConfigFile = ConfigFile.new()
	legacy.set_value("video", "internal_resolution", Vector2i(480, 270))
	legacy.set_value("video", "unknown", true)
	legacy.set_value("audio", "master", "invalid")
	assert_eq(legacy.save(TEST_PATH), OK)
	var store: SettingsFile = SettingsFile.new()
	assert_eq(store.load_from(TEST_PATH), OK)
	assert_eq(store.values["video"]["internal_resolution"], Vector2i(480, 270))
	assert_false(store.values["video"].has("unknown"))
	assert_eq(store.values["audio"]["master"], 80)
	assert_eq(store.values["controls"]["mouse_sensitivity"], 1.0)
	assert_eq(store.save_to(TEST_PATH), OK)
	var upgraded: ConfigFile = ConfigFile.new()
	assert_eq(upgraded.load(TEST_PATH), OK)
	assert_eq(upgraded.get_value("settings", "version"), SettingsFile.VERSION)
	DirAccess.remove_absolute(TEST_PATH)


func test_missing_and_corrupt_files_restore_defaults() -> void:
	var store: SettingsFile = SettingsFile.new()
	store.values["video"]["internal_resolution"] = Vector2i(480, 270)
	assert_eq(store.load_from(TEST_PATH + ".absent"), OK)
	assert_eq(store.values, SettingsDefaults.VALUES)
	var backup: String = TEST_PATH + ".corrupt"
	if FileAccess.file_exists(backup):
		DirAccess.remove_absolute(backup)
	var broken: String = "[video\ninternal_resolution=???"
	var file: FileAccess = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string(broken)
	file.close()
	assert_eq(store.load_from(TEST_PATH), OK)
	assert_eq(FileAccess.get_file_as_string(backup), broken)
	var valid: ConfigFile = ConfigFile.new()
	assert_eq(valid.load(TEST_PATH), OK)
	assert_eq(valid.get_value("settings", "version"), SettingsFile.VERSION)
	DirAccess.remove_absolute(TEST_PATH)
	DirAccess.remove_absolute(backup)


func test_volume_curve_has_correct_endpoints_and_increases() -> void:
	assert_eq(SettingsFile.volume_db(0), -96.0)
	assert_almost_eq(SettingsFile.volume_db(100), 0.0)
	for value: int in range(1, 101):
		assert_true(SettingsFile.volume_db(value) > SettingsFile.volume_db(value - 1))
