extends MenuScreen
## Holds pause-only pages while the gameplay tree is suspended.

signal resumed

const SETTINGS_MENU: PackedScene = preload("res://src/ui/settings/settings_menu.tscn")

var _seed_button: Button
var _resume_button: Button
var _child_page: MenuScreen


func _ready() -> void:
	make_layout("UI_PAUSED", 465, Color(0.028, 0.024, 0.026, 0.9))
	_resume_button = make_button("UI_RESUME", body, back)
	make_button("UI_SETTINGS", body, _open_settings)
	make_button("UI_CONTROLS", body, _open_controls)
	_seed_button = make_button("UI_SEED", body, _copy_seed)
	make_button("UI_RETURN_TITLE", body, _confirm_title)
	make_button("UI_QUIT_DESKTOP", body, _confirm_quit)
	_first_focus = _resume_button
	Settings.changed.connect(_on_setting_changed)
	_refresh_seed()
	restore_focus.call_deferred()


func back() -> void:
	if is_instance_valid(_child_page):
		_child_page.back()
		return
	Audio.play_one_shot(&"ui/back")
	resumed.emit()


func _confirm_title() -> void:
	ask(tr("UI_LOST_PROGRESS"), "UI_RETURN_TITLE", SceneRouter.return_to_title)


func _confirm_quit() -> void:
	ask(tr("UI_CONFIRM_QUIT"), "UI_QUIT_DESKTOP", Settings.quit_game)


func _open_settings() -> void:
	_open_page(SETTINGS_MENU.instantiate() as MenuScreen)
	_child_page.restore_focus.call_deferred()


func _open_controls() -> void:
	var page: MenuScreen = MenuScreen.new()
	_open_page(page)
	page.make_layout("UI_CONTROLS", 780, Color(0.04, 0.034, 0.035, 0.98))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size.y = clampf(get_viewport_rect().size.y - 205.0, 160.0, 550.0)
	scroll.focus_mode = FOCUS_ALL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.body.add_child(scroll)
	var table: BindingsTable = BindingsTable.new()
	table.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(table)
	var back_button: Button = page.make_button("UI_BACK", page.body, page.back, false)
	page.enable_scroll_navigation(scroll, scroll.get_v_scroll_bar())
	scroll.focus_neighbor_right = scroll.get_path_to(back_button)
	back_button.focus_neighbor_top = back_button.get_path_to(scroll)
	scroll.grab_focus()


func _open_page(page: MenuScreen) -> void:
	var previous: Control = get_viewport().gui_get_focus_owner()
	add_sibling(page)
	hide()
	_child_page = page
	page.backed_out.connect(_close_page.bind(previous))


func _close_page(previous: Control = null) -> void:
	_child_page.queue_free()
	_child_page = null
	show()
	if is_instance_valid(previous):
		previous.grab_focus.call_deferred()
	else:
		restore_focus.call_deferred()


func _copy_seed() -> void:
	DisplayServer.clipboard_set(RunState.seed_code)
	_seed_button.text = tr("UI_SEED_COPIED") % RunState.seed_code


func _refresh_seed() -> void:
	_seed_button.visible = not bool(Settings.preference("gameplay", "streamer_mode")) and not RunState.seed_code.is_empty()
	_seed_button.text = tr("UI_SEED_CODE") % RunState.seed_code
	_seed_button.tooltip_text = tr("UI_COPY_SEED")


func _on_setting_changed(section: String, key: String) -> void:
	if section == "gameplay" and key == "streamer_mode":
		_refresh_seed()
