class_name SettingsFile
extends RefCounted
## Serializes typed player preferences and upgrades the original resolution-only file.

const VERSION: int = 2

var values: Dictionary = SettingsDefaults.VALUES.duplicate(true)
var bindings: Dictionary = {}


func load_from(path: String) -> Error:
	values = SettingsDefaults.VALUES.duplicate(true)
	bindings = {}
	if not FileAccess.file_exists(path):
		return OK
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var source: String = file.get_as_text()
	file.close()
	var config: ConfigFile = ConfigFile.new()
	# ConfigFile reports malformed syntax to the engine log. Inspect it without polluting
	# normal boot logs when the file can be backed up and recovered.
	var print_errors: bool = Engine.print_error_messages
	Engine.print_error_messages = false
	var result: Error = config.parse(source)
	Engine.print_error_messages = print_errors
	if result != OK:
		return _recover(path)
	if not config.has_section("video") and not config.has_section("settings"):
		return _recover(path)
	var version: Variant = config.get_value("settings", "version", 1)
	if not version is int or version < 1:
		return _recover(path)
	for section: String in values:
		for key: String in values[section]:
			values[section][key] = SettingsDefaults.normalize(
				section, key, config.get_value(section, key, values[section][key])
			)
	if version >= VERSION and config.has_section("bindings"):
		for action: String in config.get_section_keys("bindings"):
			var record: Variant = config.get_value("bindings", action)
			if record is Array and record.size() == 2:
				bindings[action] = record
	return OK


func save_to(path: String) -> Error:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("settings", "version", VERSION)
	for section: String in values:
		for key: String in values[section]:
			config.set_value(section, key, values[section][key])
	for action: String in bindings:
		config.set_value("bindings", action, bindings[action])
	var temp_path: String = path + ".tmp"
	var result: Error = config.save(temp_path)
	if result != OK:
		return result
	return DirAccess.rename_absolute(temp_path, path)


func _recover(path: String) -> Error:
	var backup: String = path + ".corrupt"
	var suffix: int = 1
	while FileAccess.file_exists(backup):
		backup = "%s.corrupt.%d" % [path, suffix]
		suffix += 1
	var result: Error = DirAccess.copy_absolute(path, backup)
	if result != OK:
		return result
	return save_to(path)


static func volume_db(percent: int) -> float:
	return -96.0 if percent <= 0 else linear_to_db(pow(minf(percent, 100) / 100.0, 2.0))
