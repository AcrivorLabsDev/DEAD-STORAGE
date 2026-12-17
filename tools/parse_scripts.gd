extends SceneTree
## Checks scripts with autoloads registered, including scripts outside the main scene.


func _initialize() -> void:
	_check.call_deferred()


func _check() -> void:
	var checked: int = 0
	var failed: int = 0
	for directory: String in ["res://src", "res://tests", "res://tools"]:
		for path: String in _scripts(directory):
			var script: GDScript = load(path) as GDScript
			if script == null or not script.can_instantiate():
				printerr("ERROR: Script compilation failed for %s" % path)
				failed += 1
			checked += 1
	print("Parse check: %d scripts, %d failed" % [checked, failed])
	quit(1 if failed else 0)


func _scripts(directory: String) -> PackedStringArray:
	var paths: PackedStringArray = []
	for filename: String in DirAccess.get_files_at(directory):
		if filename.ends_with(".gd"):
			paths.append(directory.path_join(filename))
	for child: String in DirAccess.get_directories_at(directory):
		paths.append_array(_scripts(directory.path_join(child)))
	return paths
