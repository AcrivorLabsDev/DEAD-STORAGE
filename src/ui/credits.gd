extends MenuScreen
## Scrolls game attributions and displays notices from the running engine build.

var _text: RichTextLabel
var _licenses_button: Button
var _license_view: bool
var _elapsed: float = 0.0
var _manual_scroll: bool


func _ready() -> void:
	make_layout("UI_CREDITS", 880, Color(0.043, 0.035, 0.038, 0.97))
	_text = RichTextLabel.new()
	_text.focus_mode = FOCUS_ALL
	_text.selection_enabled = true
	_text.add_theme_constant_override(&"line_separation", 7)
	var content: Array = Data.table("credits")["paragraphs"]
	_text.text = "\n\n".join(content)
	body.add_child(_text)
	enable_scroll_navigation(_text, _text.get_v_scroll_bar())
	var footer: HBoxContainer = HBoxContainer.new()
	body.add_child(footer)
	var back_button: Button = make_button("UI_BACK", footer, back, false)
	_text.focus_neighbor_right = _text.get_path_to(back_button)
	back_button.focus_neighbor_top = back_button.get_path_to(_text)
	_licenses_button = make_button("UI_LICENSES", footer, _show_licenses, false)
	_first_focus = _licenses_button
	get_viewport().size_changed.connect(_resize)
	_resize()


func back() -> void:
	if _license_view:
		_license_view = false
		var content: Array = Data.table("credits")["paragraphs"]
		_text.text = "\n\n".join(content)
		_text.scroll_to_line(0)
		_licenses_button.show()
		_licenses_button.grab_focus()
		return
	super.back()


func _resize() -> void:
	var screen: Vector2 = get_viewport_rect().size
	body.custom_minimum_size.x = clampf(screen.x - 96.0, 540.0, 900.0)
	_text.custom_minimum_size.y = clampf(screen.y - 212.0, 150.0, 530.0)


func _process(delta: float) -> void:
	if _license_view or _manual_scroll:
		return
	_elapsed += delta
	if _elapsed > 1.8:
		_text.get_v_scroll_bar().value = (_elapsed - 1.8) * 24.0


func _input(event: InputEvent) -> void:
	if _text != null and (event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down") or
		(event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN])):
		_manual_scroll = true


func _show_licenses() -> void:
	_license_view = true
	var notices: PackedStringArray = [Engine.get_license_text()]
	for component: Dictionary in Engine.get_copyright_info():
		notices.append(component["name"])
		for part: Dictionary in component["parts"]:
			notices.append("%s\n%s" % ["\n".join(part["copyright"]), part["license"]])
	var licenses: Dictionary = Engine.get_license_info()
	for license_name: String in licenses:
		notices.append("%s\n%s" % [license_name, licenses[license_name]])
	_text.text = "\n\n".join(notices)
	_licenses_button.hide()
	_text.scroll_to_line(0)
	_text.grab_focus()
