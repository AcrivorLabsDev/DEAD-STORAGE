extends SceneTree
## Reports startup data validation as a standalone check step.


func _initialize() -> void:
	_report.call_deferred()


func _report() -> void:
	var data: Node = root.get_node("Data")
	var errors: PackedStringArray = data.get("validation_errors")
	if not errors.is_empty():
		quit(1)
		return
	print("Data validation passed.")
	quit()
