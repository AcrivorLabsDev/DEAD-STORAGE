class_name InputGlyphs
extends RefCounted
## Resolves the displayed Kenney glyph from a current keyboard or controller binding.

const ROOT: String = "res://assets/ui/kenney_input_prompts/"
const KEYBOARD: String = "Keyboard & Mouse/Default/"
const XBOX: String = "Xbox Series/Default/"
const DECK: String = "Steam Deck/Default/"
const SWITCH: String = "Nintendo Switch/Default/"
const PS: String = "PlayStation Series/Default/"
const SPECIAL_KEYS: Dictionary = {
	KEY_ESCAPE: "escape", KEY_CTRL: "ctrl", KEY_SHIFT: "shift", KEY_ALT: "alt",
	KEY_META: "command", KEY_ENTER: "enter", KEY_TAB: "tab", KEY_BACKSPACE: "backspace",
	KEY_SPACE: "space", KEY_UP: "arrow_up", KEY_DOWN: "arrow_down",
	KEY_LEFT: "arrow_left", KEY_RIGHT: "arrow_right", KEY_PAGEUP: "page_up",
	KEY_PAGEDOWN: "page_down", KEY_PERIOD: "period", KEY_COMMA: "comma",
	KEY_MINUS: "minus", KEY_EQUAL: "equals", KEY_APOSTROPHE: "apostrophe",
	KEY_BRACKETLEFT: "bracket_open", KEY_BRACKETRIGHT: "bracket_close",
	KEY_SLASH: "slash_forward", KEY_BACKSLASH: "slash_back",
}
const MOUSE: Array[String] = ["", "left", "right", "scroll", "scroll_up", "scroll_down",
	"horizontal", "horizontal", "side_back", "side_forward"]
const XBOX_BUTTONS: Array[String] = ["button_a", "button_b", "button_x", "button_y", "button_view",
	"guide", "button_menu", "ls", "rs", "lb", "rb", "dpad_up", "dpad_down", "dpad_left", "dpad_right", "button_share"]
const DECK_BUTTONS: Array[String] = ["button_a", "button_b", "button_x", "button_y", "button_view",
	"button_guide", "button_options", "stick_l_press", "stick_r_press", "button_l1", "button_r1", "dpad_up",
	"dpad_down", "dpad_left", "dpad_right", "button_quickaccess", "button_r4", "button_r5", "button_l4", "button_l5"]
const PS_BUTTONS: Array[String] = ["button_cross", "button_circle", "button_square", "button_triangle", "",
	"", "", "button_l3", "button_r3", "trigger_l1", "trigger_r1", "dpad_up", "dpad_down",
	"dpad_left", "dpad_right"]
const SWITCH_BUTTONS: Array[String] = ["button_b", "button_a", "button_y", "button_x", "button_minus",
	"button_home", "button_plus", "stick_l_press", "stick_r_press", "button_l", "button_r", "dpad_up",
	"dpad_down", "dpad_left", "dpad_right"]


static func texture_path(binding: String, controller_name: String = "") -> String:
	var event: InputEvent = ControlBindings.decode(binding)
	var basename: String
	if event is InputEventKey:
		var key: Key = _layout_key(event.physical_keycode)
		var key_name: String = OS.get_keycode_string(key).to_lower()
		basename = KEYBOARD + "keyboard_" + String(SPECIAL_KEYS.get(key, key_name))
	elif event is InputEventMouseButton:
		basename = KEYBOARD + "mouse_" + MOUSE[event.button_index]
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		var model: String = controller_name.to_lower()
		if "steam deck" in model:
			basename = _pad_basename(event, DECK, "steamdeck_", DECK_BUTTONS)
		elif "switch" in model:
			basename = _pad_basename(event, SWITCH, "switch_", SWITCH_BUTTONS)
		elif "playstation" in model or "dualsense" in model or "dualshock" in model or "ps4" in model:
			basename = _pad_basename(event, PS, "playstation_", PS_BUTTONS)
			if event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_BACK, JOY_BUTTON_START]:
				var ps5: bool = "dualsense" in model or "playstation 5" in model
				var variant: String = "5" if ps5 else "4"
				var share: String = "create" if ps5 else "share"
				basename = PS + "playstation%s_button_%s" % [variant, share if event.button_index == JOY_BUTTON_BACK else "options"]
		if basename.is_empty() or not ResourceLoader.exists(ROOT + basename + ".png"):
			basename = _pad_basename(event, XBOX, "xbox_", XBOX_BUTTONS)
	if basename.is_empty():
		return ""
	var path: String = ROOT + basename + ".png"
	return path if ResourceLoader.exists(path) else ""


static func _pad_basename(event: InputEvent, folder: String, prefix: String, buttons: Array[String]) -> String:
	var icon: String
	if event is InputEventJoypadButton:
		if event.button_index >= buttons.size():
			return ""
		icon = buttons[event.button_index]
	elif event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		var left: bool = event.axis == JOY_AXIS_TRIGGER_LEFT
		match folder:
			XBOX: icon = "lt" if left else "rt"
			DECK: icon = "button_l2" if left else "button_r2"
			PS: icon = "trigger_l2" if left else "trigger_r2"
			SWITCH: icon = "button_zl" if left else "button_zr"
	elif event.axis <= JOY_AXIS_RIGHT_Y:
		var stick: String = "l" if event.axis <= JOY_AXIS_LEFT_Y else "r"
		var positive: bool = event.axis_value > 0
		var horizontal: bool = event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_RIGHT_X]
		var direction: String = ("right" if positive else "left") if horizontal else ("down" if positive else "up")
		icon = "stick_%s_%s" % [stick, direction]
	return folder + prefix + icon if not icon.is_empty() else ""


static func text_label(binding: String) -> String:
	var event: InputEvent = ControlBindings.decode(binding)
	if event is InputEventKey:
		return OS.get_keycode_string(_layout_key(event.physical_keycode))
	if event is InputEventMouseButton:
		return TranslationServer.translate("HUD_MOUSE_BUTTON") % event.button_index
	if event is InputEventJoypadButton:
		return TranslationServer.translate("HUD_PAD_BUTTON") % event.button_index
	if event is InputEventJoypadMotion:
		return TranslationServer.translate("HUD_PAD_AXIS") % event.axis
	return TranslationServer.translate("UI_UNBOUND")


static func _layout_key(physical: Key) -> Key:
	if DisplayServer.get_name() == "headless":
		return physical
	var current: Key = DisplayServer.keyboard_get_keycode_from_physical(physical)
	return physical if current == KEY_NONE else current
