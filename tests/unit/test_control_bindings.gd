extends TestCase
## Covers keyboard and controller rebinding, including the shared default action.

func test_conflict_and_keyboard_swap_leave_controller_column_intact() -> void:
	var model: ControlBindings = _model()
	assert_eq(model.conflicts("interact", 0, "key:70"), PackedStringArray(["flashlight"]))
	assert_false(model.assign("interact", 0, "key:70"))
	assert_eq(model.current["interact"][0], "key:69")
	assert_true(model.assign("interact", 0, "key:70", true))
	assert_eq(model.current["interact"], ["key:70", "button:0"])
	assert_eq(model.current["flashlight"], ["key:69", "button:2"])


func test_controller_swap_keeps_contextual_share() -> void:
	var model: ControlBindings = _model()
	assert_true(model.assign("flashlight", 1, "button:0", true))
	assert_eq(model.current["flashlight"][1], "button:0")
	assert_eq(model.current["interact"][1], "button:2")
	assert_eq(model.current["bid"][1], "button:2")


func test_restore_validates_type_and_keeps_unbound_option() -> void:
	var model: ControlBindings = _model()
	model.load_overrides({"interact": ["mouse:2", "bad"], "flashlight": ["", "axis:4:1"]})
	assert_eq(model.current["interact"], ["mouse:2", "button:0"])
	assert_eq(model.current["flashlight"], ["", "axis:4:1"])
	assert_eq(ControlBindings.encode(ControlBindings.decode("mouse:2")), "mouse:2")
	assert_eq(ControlBindings.encode(ControlBindings.decode("axis:4:1")), "axis:4:1")
	model.load_overrides({})
	assert_eq(model.current, model.defaults)


func _model() -> ControlBindings:
	var model: ControlBindings = ControlBindings.new()
	model.defaults = {
		"interact": ["key:69", "button:0"],
		"flashlight": ["key:70", "button:2"],
		"bid": ["key:32", "button:0"],
	}
	model.load_overrides({})
	return model
