class_name MenuScreen
extends Control
## Supplies the shared typography, focus treatment, and navigation for menus.

const SPECIAL_ELITE: Font = preload("res://assets/fonts/special_elite/SpecialElite-Regular.ttf")
const INK: Color = Color("#eee3d0")
const FOCUS: Color = Color("#eebb7b")

signal backed_out

var body: VBoxContainer
var _first_focus: Control


func make_layout(title: String, width: float, dim: Color, left: bool = false) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var menu_theme: Theme = Theme.new()
	menu_theme.default_font_size = 22
	for kind: StringName in [&"Label", &"Button", &"CheckButton", &"OptionButton", &"LineEdit", &"RichTextLabel"]:
		menu_theme.set_color(&"font_color", kind, INK)
	var outline: StyleBoxFlat = StyleBoxFlat.new()
	outline.draw_center = false
	outline.set_border_width_all(2)
	outline.border_color = FOCUS
	for kind: StringName in [&"Button", &"CheckButton", &"OptionButton", &"HSlider", &"LineEdit", &"ScrollContainer", &"RichTextLabel"]:
		menu_theme.set_stylebox(&"focus", kind, outline)
	theme = menu_theme
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = dim
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(backdrop)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24 if side in ["top", "bottom"] else 48)
	add_child(margin)
	var alignment: BoxContainer = HBoxContainer.new()
	alignment.alignment = BoxContainer.ALIGNMENT_BEGIN if left else BoxContainer.ALIGNMENT_CENTER
	margin.add_child(alignment)
	body = VBoxContainer.new()
	body.custom_minimum_size.x = width
	body.size_flags_vertical = SIZE_SHRINK_CENTER
	body.add_theme_constant_override(&"separation", 8)
	alignment.add_child(body)
	var heading: Label = make_label(title, body)
	heading.add_theme_font_override(&"font", SPECIAL_ELITE)
	heading.add_theme_font_size_override(&"font_size", 56 if title == "TITLE_NAME" else 36)


func make_label(key: String, parent: Control) -> Label:
	var label: Label = Label.new()
	label.text = tr(key)
	parent.add_child(label)
	return label


func make_button(key: String, parent: Control, callback: Callable, title_font: bool = true) -> Button:
	var button: Button = Button.new()
	button.text = tr(key)
	button.custom_minimum_size.y = 40.0
	if title_font:
		button.flat = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_override(&"font", SPECIAL_ELITE)
	parent.add_child(button)
	if callback.is_valid():
		button.pressed.connect(_activate.bind(callback))
	return button


func enable_scroll_navigation(control: Control, scrollbar: VScrollBar) -> void:
	control.gui_input.connect(_scroll_by_action.bind(control, scrollbar))


func _scroll_by_action(event: InputEvent, control: Control, scrollbar: VScrollBar) -> void:
	if event.is_action_pressed(&"ui_down", true):
		scrollbar.value += 42
	elif event.is_action_pressed(&"ui_up", true):
		scrollbar.value -= 42
	else:
		return
	control.accept_event()


func restore_focus() -> void:
	if is_instance_valid(_first_focus) and _first_focus.is_visible_in_tree():
		_first_focus.grab_focus()


func back() -> void:
	Audio.play_one_shot(&"ui/back")
	backed_out.emit()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


func ask(message: String, accept_key: String, accepted: Callable, canceled: Callable = Callable()) -> ConfirmationDialog:
	var dialog: ConfirmationDialog = ConfirmationDialog.new()
	dialog.title = tr("UI_CONFIRM")
	dialog.dialog_text = message
	dialog.theme = theme
	dialog.ok_button_text = tr(accept_key)
	dialog.cancel_button_text = tr("UI_CANCEL")
	dialog.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dialog)
	var previous_focus: Control = get_viewport().gui_get_focus_owner()
	dialog.confirmed.connect(_dismiss_dialog.bind(dialog, accepted, previous_focus))
	dialog.canceled.connect(_dismiss_dialog.bind(dialog, canceled, previous_focus))
	dialog.popup_centered()
	dialog.get_cancel_button().grab_focus.call_deferred()
	return dialog


func _dismiss_dialog(dialog: ConfirmationDialog, callback: Callable, previous_focus: Control) -> void:
	if dialog.is_queued_for_deletion():
		return
	dialog.queue_free()
	if callback.is_valid():
		callback.call()
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus.call_deferred()


func _activate(callback: Callable) -> void:
	Audio.play_one_shot(&"ui/click")
	callback.call()
