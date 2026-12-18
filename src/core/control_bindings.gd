class_name ControlBindings
extends RefCounted
## Stores one binding per input type and swaps conflicting inputs as one operation.

const INPUT_TYPES: int = 2
const ACTIONS: Array[String] = [
	"move_forward", "move_back", "move_left", "move_right",
	"look_up", "look_down", "look_left", "look_right",
	"sprint", "crouch", "interact", "flashlight", "use_tool", "secondary", "drop", "clipboard",
	"bid", "pass_unit", "tool_1", "tool_2", "tool_3", "tool_4", "tool_next", "tool_prev", "pause",
]
const UNBOUND: String = ""

var defaults: Dictionary = {}
var current: Dictionary = {}


func load_overrides(records: Dictionary) -> void:
	current = defaults.duplicate(true)
	for action: String in defaults:
		if not records.has(action):
			continue
		var record: Array = records[action]
		for slot: int in INPUT_TYPES:
			if record[slot] is String:
				var event: InputEvent = decode(record[slot])
				if record[slot] == UNBOUND or (event != null and column(event) == slot):
					current[action][slot] = record[slot]


func conflicts(action: String, slot: int, binding: String) -> PackedStringArray:
	var found: PackedStringArray = []
	if binding == UNBOUND or binding == current[action][slot]:
		return found
	for other: String in current:
		if other != action and current[other][slot] == binding:
			found.append(other)
	return found


func assign(action: String, slot: int, binding: String, swap: bool = false) -> bool:
	var conflicting: PackedStringArray = conflicts(action, slot, binding)
	if not conflicting.is_empty() and not swap:
		return false
	var previous: String = current[action][slot]
	if not conflicting.is_empty():
		# Exchange both input groups. The default A button serves two distinct contexts.
		for other: String in current:
			if current[other][slot] == binding:
				current[other][slot] = previous
			elif previous != UNBOUND and current[other][slot] == previous:
				current[other][slot] = binding
	current[action][slot] = binding
	return true


static func column(event: InputEvent) -> int:
	return int(event is InputEventJoypadButton or event is InputEventJoypadMotion)


static func encode(event: InputEvent) -> String:
	if event is InputEventKey:
		var code: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		return "key:%d" % code if code != KEY_NONE else UNBOUND
	if event is InputEventMouseButton:
		return "mouse:%d" % event.button_index
	if event is InputEventJoypadButton:
		return "button:%d" % event.button_index
	if event is InputEventJoypadMotion and absf(event.axis_value) >= 0.7:
		return "axis:%d:%d" % [event.axis, signf(event.axis_value)]
	return UNBOUND


static func decode(binding: String) -> InputEvent:
	var parts: PackedStringArray = binding.split(":")
	if parts.size() < 2 or not parts[1].is_valid_int():
		return null
	var code: int = parts[1].to_int()
	match parts[0]:
		"key":
			if code > 0 and not OS.get_keycode_string(code as Key).is_empty():
				var key: InputEventKey = InputEventKey.new()
				key.physical_keycode = code as Key
				return key
		"mouse":
			if code >= MOUSE_BUTTON_LEFT and code <= MOUSE_BUTTON_XBUTTON2:
				var mouse: InputEventMouseButton = InputEventMouseButton.new()
				mouse.button_index = code as MouseButton
				return mouse
		"button":
			if code >= 0 and code < JOY_BUTTON_MAX:
				var button: InputEventJoypadButton = InputEventJoypadButton.new()
				button.device = -1
				button.button_index = code as JoyButton
				return button
		"axis":
			if code >= 0 and code < JOY_AXIS_MAX and parts.size() == 3 and parts[2] in ["-1", "1"]:
				var motion: InputEventJoypadMotion = InputEventJoypadMotion.new()
				motion.device = -1
				motion.axis = code as JoyAxis
				motion.axis_value = parts[2].to_float()
				return motion
	return null
