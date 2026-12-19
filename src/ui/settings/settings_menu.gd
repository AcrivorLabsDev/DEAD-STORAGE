extends MenuScreen
## Builds the five preference tabs and owns the temporary display and binding dialogs.

const CALIBRATION: Shader = preload("res://src/ui/settings/calibration.gdshader")
const DISPLAY_TIMEOUT: int = 10
const BIND_BACK_HOLD_MSEC: int = 550

var _section: String = "audio"
var _scroll: ScrollContainer
var _rows: VBoxContainer
var _tabs: Dictionary[String, Button]
var _back_button: Button
var _reset_button: Button
var _resolution: OptionButton
var _calibration: ShaderMaterial
var _capture_overlay: ColorRect
var _capture_timer: Timer
var _capture_action: String
var _capture_slot: int
var _capture_back_pressed_at: int = -1
var _capture_button: Button
var _capture_cancel: Button
var _display_dialog: ConfirmationDialog
var _display_deadline: int


func _ready() -> void:
	make_layout("UI_SETTINGS", 760, Color(0.046, 0.041, 0.04, 0.98))
	var strip: HBoxContainer = HBoxContainer.new()
	body.add_child(strip)
	var tabs_group: ButtonGroup = ButtonGroup.new()
	var selected_style: StyleBoxFlat = StyleBoxFlat.new()
	selected_style.bg_color = Color("#211911")
	selected_style.border_color = FOCUS
	selected_style.border_width_bottom = 2
	for section: String in SettingsDefaults.VALUES:
		var tab: Button = make_button("UI_" + section.to_upper(), strip, _select.bind(section), false)
		tab.toggle_mode = true
		tab.button_group = tabs_group
		tab.add_theme_stylebox_override(&"pressed", selected_style)
		tab.size_flags_horizontal = SIZE_EXPAND_FILL
		_tabs[section] = tab
	_scroll = ScrollContainer.new()
	_scroll.follow_focus = true
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	var footer: HBoxContainer = HBoxContainer.new()
	body.add_child(footer)
	_back_button = make_button("UI_BACK", footer, back, false)
	_back_button.size_flags_horizontal = SIZE_EXPAND_FILL
	_reset_button = make_button("UI_RESET_TAB", footer, _reset_tab, false)
	visibility_changed.connect(_resize)
	get_viewport().size_changed.connect(_resize)
	_resize()
	_select(_section)


func back() -> void:
	if is_instance_valid(_capture_overlay):
		_finish_capture()
		return
	if Settings.display_pending():
		Settings.resolve_display(false)
	Settings.save_settings()
	super.back()


func _resize() -> void:
	var screen: Vector2 = get_viewport_rect().size
	body.custom_minimum_size.x = clampf(screen.x - 96.0, 540.0, 900.0)
	_scroll.custom_minimum_size.y = clampf(screen.y - 230.0, 170.0, 500.0)


func _select(section: String) -> void:
	_section = section
	_first_focus = _tabs[section]
	_tabs[section].set_pressed_no_signal(true)
	if is_instance_valid(_rows):
		_scroll.remove_child(_rows)
		_rows.queue_free()
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = SIZE_EXPAND_FILL
	_rows.add_theme_constant_override(&"separation", 8)
	_scroll.add_child(_rows)
	_scroll.set_deferred(&"scroll_vertical", 0)
	var first: Control = null
	for key: String in SettingsDefaults.VALUES[section]:
		var row_control: Control = _add_setting(key)
		if first == null:
			first = row_control
		if section == "video" and key == "brightness":
			_add_calibration()
		elif section == "accessibility" and key == "psx_intensity":
			_add_psx_preview()
	if section == "controls":
		var bindings: BindingsTable = BindingsTable.new()
		bindings.editable = true
		bindings.edit_requested.connect(_start_capture)
		_rows.add_child(bindings)
	for tab: Button in _tabs.values():
		tab.focus_neighbor_bottom = tab.get_path_to(first)
	first.focus_neighbor_top = first.get_path_to(_tabs[section])


func _add_setting(key: String) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.custom_minimum_size.y = 42.0
	_rows.add_child(row)
	var label: Label = make_label("SETTING_" + key.to_upper(), row)
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	var value: Variant = Settings.preference(_section, key)
	if SettingsDefaults.CHOICES.has(key):
		return _add_choice(row, key, value)
	if value is bool:
		var toggle: CheckButton = CheckButton.new()
		toggle.button_pressed = value
		toggle.text = tr("UI_ON" if value else "UI_OFF")
		toggle.toggled.connect(_toggle.bind(toggle, key))
		row.add_child(toggle)
		return toggle
	var slider: HSlider = HSlider.new()
	var bounds: Vector3 = SettingsDefaults.slider_range(key)
	slider.min_value = bounds.x
	slider.max_value = bounds.y
	slider.step = bounds.z
	slider.value = value
	slider.custom_minimum_size.x = 150
	slider.size_flags_vertical = SIZE_SHRINK_CENTER
	slider.accessibility_name = label.text
	row.add_child(slider)
	var readout: Label = make_label("", row)
	readout.custom_minimum_size.x = 55
	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	readout.text = _format_slider(float(value), key)
	slider.value_changed.connect(_slider_changed.bind(slider, readout, key))
	if _section == "video":
		slider.drag_ended.connect(_slider_released.bind(slider, key))
	return slider


func _add_choice(row: HBoxContainer, key: String, value: Variant) -> OptionButton:
	var picker: OptionButton = OptionButton.new()
	picker.custom_minimum_size.x = 205
	var options: Array = SettingsDefaults.CHOICES[key]
	for option: Variant in options:
		picker.add_item(_format_choice(option))
	picker.select(options.find(value))
	picker.item_selected.connect(_pick.bind(key))
	row.add_child(picker)
	if key == "resolution":
		_resolution = picker
		picker.disabled = Settings.preference("video", "window_mode") != "windowed"
	return picker


func _add_calibration() -> void:
	var instruction: Label = make_label("UI_BRIGHTNESS_INSTRUCTION", _rows)
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var sample: ColorRect = ColorRect.new()
	sample.custom_minimum_size.y = 116
	sample.mouse_filter = MOUSE_FILTER_IGNORE
	_calibration = ShaderMaterial.new()
	_calibration.shader = CALIBRATION
	_calibration.set_shader_parameter(&"brightness", float(Settings.preference("video", "brightness")) / 50.0)
	sample.material = _calibration
	_rows.add_child(sample)


func _add_psx_preview() -> void:
	var presentation: GamePresentation = get_tree().current_scene as GamePresentation
	if presentation != null:
		var preview: TextureRect = TextureRect.new()
		preview.accessibility_name = tr("UI_PSX_PREVIEW")
		preview.texture = presentation.world_preview_texture()
		preview.texture_filter = TEXTURE_FILTER_NEAREST
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		preview.custom_minimum_size.y = 185.0
		preview.mouse_filter = MOUSE_FILTER_IGNORE
		_rows.add_child(preview)
	var help: Label = make_label("UI_PSX_RESOLUTION_HELP", _rows)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _format_choice(option: Variant) -> String:
	if option is Vector2i:
		return tr("UI_NATIVE") if option == Vector2i.ZERO else "%d × %d" % [option.x, option.y]
	if option is int:
		return tr("UI_UNLIMITED") if option == 0 else tr("UI_FPS_VALUE") % option
	return tr("OPTION_" + String(option).to_upper())


func _format_slider(value: float, key: String) -> String:
	if key.ends_with("_sensitivity"):
		return "%.2f" % value
	if key == "fov":
		return "%d°" % value
	return "%d%%" % value


func _toggle(enabled: bool, toggle: CheckButton, key: String) -> void:
	toggle.text = tr("UI_ON" if enabled else "UI_OFF")
	Settings.set_preference(_section, key, enabled)


func _slider_changed(value: float, slider: HSlider, readout: Label, key: String) -> void:
	readout.text = _format_slider(value, key)
	if _section == "video" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	_slider_released(true, slider, key)


func _slider_released(changed: bool, slider: HSlider, key: String) -> void:
	if not changed:
		return
	var value: Variant = slider.value
	if not key.ends_with("_sensitivity"):
		value = roundi(slider.value)
	Settings.set_preference(_section, key, value)
	if key == "brightness":
		_calibration.set_shader_parameter(&"brightness", slider.value / 50.0)


func _pick(index: int, key: String) -> void:
	var value: Variant = SettingsDefaults.CHOICES[key][index]
	if key == "window_mode":
		_preview_display(value, Settings.preference("video", "resolution"))
	elif key == "resolution":
		_preview_display(Settings.preference("video", "window_mode"), value)
	else:
		Settings.set_preference(_section, key, value)


func _reset_tab() -> void:
	if _section == "video":
		var defaults: Dictionary = SettingsDefaults.VALUES["video"]
		var keeps_display: bool = not _preview_display(defaults["window_mode"], defaults["resolution"])
		for key: String in defaults:
			if key not in ["window_mode", "resolution"]:
				Settings.set_preference("video", key, defaults[key])
		if not keeps_display:
			return
	else:
		Settings.restore_tab(_section)
	_select(_section)
	_reset_button.grab_focus()


func _preview_display(mode: String, resolution: Vector2i) -> bool:
	if not Settings.begin_display_preview(mode, resolution):
		return false
	_resolution.disabled = mode != "windowed"
	_display_deadline = Time.get_ticks_msec() + DISPLAY_TIMEOUT * 1000
	_display_dialog = ask(tr("UI_KEEP_DISPLAY") % DISPLAY_TIMEOUT, "UI_KEEP", _finish_display.bind(true), _finish_display.bind(false))
	return true


func _process(_delta: float) -> void:
	if not is_instance_valid(_display_dialog):
		return
	var remaining: int = ceili((_display_deadline - Time.get_ticks_msec()) / 1000.0)
	if remaining <= 0:
		_display_dialog.queue_free()
		_finish_display(false)
	else:
		var message: String = tr("UI_KEEP_DISPLAY") % remaining
		if _display_dialog.dialog_text != message:
			_display_dialog.dialog_text = message


func _finish_display(keep: bool) -> void:
	_display_dialog = null
	Settings.resolve_display(keep)
	_select("video")
	restore_focus()


func _start_capture(action: String, slot: int, button: Button) -> void:
	_capture_action = action
	_capture_slot = slot
	_capture_button = button
	_capture_back_pressed_at = -1
	_capture_overlay = ColorRect.new()
	_capture_overlay.color = Color(0.03, 0.027, 0.025, 0.98)
	_capture_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_capture_overlay)
	body.hide()
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_capture_overlay.add_child(center)
	var box: VBoxContainer = VBoxContainer.new()
	center.add_child(box)
	make_label("UI_PRESS_CONTROLLER" if slot == 1 else "UI_PRESS_KEYBOARD", box)
	_capture_cancel = make_button("UI_CANCEL", box, _finish_capture, false)
	_capture_cancel.focus_mode = FOCUS_NONE
	_capture_timer = Timer.new()
	_capture_timer.one_shot = true
	_capture_timer.timeout.connect(_finish_capture)
	_capture_overlay.add_child(_capture_timer)
	_capture_timer.start(10.0)


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_capture_overlay) or _capture_overlay.is_queued_for_deletion():
		return
	if event is InputEventMouseButton and _capture_cancel.get_global_rect().has_point(event.position):
		return
	if event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if ControlBindings.column(event) != _capture_slot:
		if event.is_action_pressed(&"ui_cancel"):
			_finish_capture()
		return
	if event.is_action(&"ui_cancel"):
		if event.is_echo():
			return
		if event.is_pressed():
			_capture_back_pressed_at = Time.get_ticks_msec()
			return
		if _capture_back_pressed_at < 0 or Time.get_ticks_msec() - _capture_back_pressed_at < BIND_BACK_HOLD_MSEC:
			_finish_capture()
			return
	elif not event is InputEventJoypadMotion and (not event.is_pressed() or event.is_echo()):
		return
	var binding: String = ControlBindings.encode(event)
	if binding.is_empty():
		return
	var action: String = _capture_action
	var slot: int = _capture_slot
	var conflicts: PackedStringArray = Settings.bindings.conflicts(action, slot, binding)
	_finish_capture()
	if conflicts.is_empty():
		_assign(action, slot, binding)
		return
	var names: PackedStringArray = []
	for conflict: String in conflicts:
		names.append(tr("ACTION_" + conflict.to_upper()))
	ask(tr("UI_BINDING_CONFLICT") % ", ".join(names), "UI_SWAP", _assign.bind(action, slot, binding))


func _finish_capture() -> void:
	_capture_overlay.queue_free()
	_capture_overlay = null
	body.show()
	_capture_button.grab_focus.call_deferred()


func _assign(action: String, slot: int, binding: String) -> void:
	Settings.bindings.assign(action, slot, binding, true)
	Settings.apply_bindings()
