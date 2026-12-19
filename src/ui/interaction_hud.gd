class_name InteractionHud
extends Control
## Draws a small crosshair and binding-aware interact and drop prompts over the world.

signal input_device_changed(device: int)

const DOT: Texture2D = preload("res://assets/ui/kenney_crosshair/crosshair-000.png")
const FONT: Font = preload("res://assets/fonts/special_elite/SpecialElite-Regular.ttf")
const STICK_INTENT: float = 0.3

var _controller: int = -1
var _key: StringName
var _hold: bool
var _high_contrast: bool
var _hints: bool
var _drop_key: StringName
var _line: HBoxContainer
var _drop_line: HBoxContainer
var _progress: ProgressBar
var _stethoscope: Label


func _ready() -> void:
	var center: CenterContainer = CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	center.offset_top = -218.0
	center.offset_bottom = -158.0
	var rows: VBoxContainer = VBoxContainer.new()
	rows.mouse_filter = MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override(&"separation", 4)
	center.add_child(rows)
	_line = _add_prompt(rows)
	_progress = ProgressBar.new()
	_progress.mouse_filter = MOUSE_FILTER_IGNORE
	_progress.show_percentage = false
	_progress.max_value = 1.0
	_progress.custom_minimum_size = Vector2(116, 4)
	_progress.size_flags_horizontal = SIZE_SHRINK_CENTER
	rows.add_child(_progress)
	_drop_line = _add_prompt(rows)
	_stethoscope = Label.new()
	_stethoscope.text = tr("HUD_STETHOSCOPE_EQUIPPED")
	_stethoscope.mouse_filter = MOUSE_FILTER_IGNORE
	_stethoscope.add_theme_font_override(&"font", FONT)
	_stethoscope.add_theme_font_size_override(&"font_size", 20)
	_stethoscope.add_theme_color_override(&"font_outline_color", Color("#151212"))
	_stethoscope.add_theme_constant_override(&"outline_size", 4)
	_stethoscope.hide()
	add_child(_stethoscope)
	_stethoscope.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	_stethoscope.offset_left = 30.0
	_stethoscope.offset_top = -67.0
	_stethoscope.offset_bottom = -37.0
	Settings.bindings_changed.connect(_refresh)
	Settings.changed.connect(_settings_changed)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_settings_changed("", "")


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		if absf(event.axis_value) >= STICK_INTENT:
			_set_device(event.device)
	elif event is InputEventJoypadButton:
		if event.pressed:
			_set_device(event.device)
	elif event is InputEventMouseMotion:
		if event.screen_relative.length_squared() >= 1.0:
			_set_device(-1)
	elif event is InputEventKey or event is InputEventMouseButton:
		if event.is_pressed() and not event.is_echo():
			_set_device(-1)


func _draw() -> void:
	var center: Vector2 = (size * 0.5).floor()
	if _key.is_empty():
		draw_texture_rect_region(DOT, Rect2(center - Vector2(4, 4), Vector2(8, 8)),
			Rect2(33, 33, 8, 8))
	else:
		draw_arc(center, 6.0, 0.0, TAU, 32, Color(0.04, 0.035, 0.03), 3.5, true)
		draw_arc(center, 6.0, 0.0, TAU, 32, Color(1.0, 0.96, 0.88), 1.5, true)


func set_prompt(key: StringName, hold: bool) -> void:
	_key = key
	_hold = hold
	_refresh()
	queue_redraw()


func set_hold_progress(fraction: float) -> void:
	_progress.value = fraction


func set_carrying(item: Carryable) -> void:
	_drop_key = item.drop_prompt_key if item != null else &""
	_refresh()


func set_equipped_tool(tool: StringName) -> void:
	_stethoscope.visible = tool == &"stethoscope"


func _set_device(device: int) -> void:
	if device == _controller:
		return
	_controller = device
	_refresh()
	input_device_changed.emit(device)


func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if not connected and _controller == device:
		_set_device(-1)


func _settings_changed(_section: String, _setting: String) -> void:
	_high_contrast = bool(Settings.preference("accessibility", "high_contrast_prompts"))
	_hints = bool(Settings.preference("gameplay", "hints"))
	_refresh()


func _refresh() -> void:
	_update_row(_line, "interact", _key, _hold)
	_update_row(_drop_line, "drop", _drop_key, false)
	_progress.visible = _line.visible and _hold


func _update_row(row: HBoxContainer, action: String, key: StringName, hold: bool) -> void:
	row.get_parent().visible = _hints and not key.is_empty()
	if not row.get_parent().visible:
		row.hide()
		return
	row.show()
	var panel: PanelContainer = row.get_parent() as PanelContainer
	var style: StyleBoxFlat = panel.get_theme_stylebox(&"panel") as StyleBoxFlat
	style.bg_color.a = 1.0 if _high_contrast else 0.68
	var slot: int = int(_controller >= 0)
	var binding: String = Settings.bindings.current[action][slot]
	var path: String = InputGlyphs.texture_path(binding, Input.get_joy_name(_controller) if slot == 1 else "")
	var icon: TextureRect = row.get_child(0) as TextureRect
	if path.is_empty():
		icon.texture = null
	else:
		icon.texture = load(path) as Texture2D
	icon.visible = icon.texture != null
	var fallback: Label = row.get_child(1) as Label
	fallback.text = "[" + InputGlyphs.text_label(binding) + "]" if path.is_empty() else ""
	fallback.visible = path.is_empty()
	var label: Label = row.get_child(2) as Label
	label.text = tr("HUD_HOLD_PROMPT") % tr(key) if hold else tr(key)


func _add_prompt(parent: VBoxContainer) -> HBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	panel.size_flags_horizontal = SIZE_SHRINK_CENTER
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.03, 0.028, 0.68)
	style.set_content_margin_all(8.0)
	panel.add_theme_stylebox_override(&"panel", style)
	parent.add_child(panel)
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 10)
	panel.add_child(row)
	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(30, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(icon)
	for index: int in 2:
		var label: Label = Label.new()
		label.mouse_filter = MOUSE_FILTER_IGNORE
		label.add_theme_font_override(&"font", FONT)
		label.add_theme_font_size_override(&"font_size", 23)
		row.add_child(label)
	return row
