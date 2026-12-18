extends SceneTree
## Discovers unit tests after the project's autoloads are ready.

const ROOT: String = "res://tests/unit"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var passed: int = 0
	var failed: int = 0
	for path: String in _test_paths(ROOT):
		var suite_script: GDScript = load(path) as GDScript
		if suite_script == null or not suite_script.can_instantiate():
			printerr("FAIL %s: cannot instantiate suite" % path)
			failed += 1
			continue
		var suite_size: int = 0
		for entry: Dictionary in suite_script.get_script_method_list():
			var method: String = entry["name"]
			if not method.begins_with("test_"):
				continue
			var suite: TestCase = suite_script.new() as TestCase
			if suite == null:
				printerr("FAIL %s: suite must extend TestCase" % path)
				failed += 1
				break
			suite_size += 1
			await suite.call(method)
			if suite.failures.is_empty():
				passed += 1
			else:
				failed += 1
				printerr("FAIL %s::%s: %s" % [path, method, "; ".join(suite.failures)])
		if suite_size == 0:
			printerr("FAIL %s: no test methods were run" % path)
			failed += 1
	if passed + failed == 0:
		printerr("FAIL no unit tests found")
		failed += 1
	print("Unit tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _test_paths(directory: String) -> PackedStringArray:
	var paths: PackedStringArray = []
	for filename: String in DirAccess.get_files_at(directory):
		if filename.begins_with("test_") and filename.ends_with(".gd"):
			paths.append(directory.path_join(filename))
	for subdirectory: String in DirAccess.get_directories_at(directory):
		if not subdirectory.begins_with("."):
			paths.append_array(_test_paths(directory.path_join(subdirectory)))
	return paths
