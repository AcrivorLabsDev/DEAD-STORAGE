class_name BindingsTable
extends GridContainer
## Shows the current keyboard/mouse and controller inputs for each gameplay action.

signal edit_requested(action: String, slot: int, control: Button)

const BUTTON_NAMES: Dictionary = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "SELECT", JOY_BUTTON_GUIDE: "GUIDE", JOY_BUTTON_START: "START",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "DPAD_UP", JOY_BUTTON_DPAD_DOWN: "DPAD_DOWN",
	JOY_BUTTON_DPAD_LEFT: "DPAD_LEFT", JOY_BUTTON_DPAD_RIGHT: "DPAD_RIGHT",
}
const AXIS_NAMES: Dictionary = {
	JOY_AXIS_LEFT_X: ["LS_LEFT", "LS_RIGHT"], JOY_AXIS_LEFT_Y: ["LS_UP", "LS_DOWN"],
	JOY_AXIS_RIGHT_X: ["RS_LEFT", "RS_RIGHT"], JOY_AXIS_RIGHT_Y: ["RS_UP", "RS_DOWN"],
	JOY_AXIS_TRIGGER_LEFT: ["LT", "LT"], JOY_AXIS_TRIGGER_RIGHT: ["RT", "RT"],
}

var editable: bool = false
var _cells: Dictionary[String, Array] = {}


func _ready() -> void:
	columns = 3
	add_theme_constant_override(&"h_separation", 20)
	add_theme_constant_override(&"v_separation", 4)
	_add_label("UI_ACTION")
	_add_label("UI_KEYBOARD_MOUSE")
	_add_label("UI_CONTROLLER")
	for action: String in ControlBindings.ACTIONS:
		_add_label("ACTION_" + action.to_upper())
		var row: Array[Control] = []
		for slot: int in ControlBindings.INPUT_TYPES:
			if editable:
				var button: Button = Button.new()
				button.custom_minimum_size = Vector2(188, 36)
				button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				button.pressed.connect(edit_requested.emit.bind(action, slot, button))
				add_child(button)
				row.append(button)
			else:
				row.append(_add_label(""))
		_cells[action] = row
	Settings.bindings_changed.connect(refresh)
	refresh()


func refresh() -> void:
	for action: String in _cells:
		for slot: int in ControlBindings.INPUT_TYPES:
			var control: Control = _cells[action][slot]
			var event: InputEvent = ControlBindings.decode(Settings.bindings.current[action][slot])
			var description: String = _describe(event)
			if control is Button:
				control.text = description
				control.tooltip_text = description
			elif control is Label:
				control.text = description


func _describe(event: InputEvent) -> String:
	if event is InputEventKey:
		var system_key: Key = DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode)
		return OS.get_keycode_string(system_key if system_key != KEY_NONE else event.physical_keycode)
	if event is InputEventJoypadButton:
		if BUTTON_NAMES.has(event.button_index):
			return tr("JOY_" + BUTTON_NAMES[event.button_index])
		return tr("JOY_BUTTON") % (event.button_index + 1)
	if event is InputEventJoypadMotion:
		if AXIS_NAMES.has(event.axis):
			return tr("JOY_" + AXIS_NAMES[event.axis][int(event.axis_value > 0.0)])
		return tr("JOY_AXIS") % [event.axis + 1, "+" if event.axis_value > 0.0 else "−"]
	if event is InputEventMouseButton:
		return tr("UI_MOUSE_BUTTON") % event.button_index
	return tr("UI_UNBOUND")


func _add_label(key: String) -> Label:
	var label: Label = Label.new()
	label.text = tr(key) if not key.is_empty() else ""
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(label)
	return label
