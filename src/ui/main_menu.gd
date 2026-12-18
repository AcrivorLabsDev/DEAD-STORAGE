extends MenuScreen
## Presents the title flow and starts a seeded run through the scene router.

const SETTINGS_MENU: PackedScene = preload("res://src/ui/settings/settings_menu.tscn")
const CREDITS: PackedScene = preload("res://src/ui/credits.tscn")

var _seed: LineEdit
var _new_run: Button
var _settings_button: Button


func _ready() -> void:
	make_layout("TITLE_NAME", 375, Color(0.025, 0.018, 0.025, 0.42), true)
	_disabled("UI_CONTINUE", "UI_NO_SAVED_RUN")
	_new_run = make_button("UI_NEW_RUN", body, _enter_seed)
	if not SceneRouter.can_start_run():
		_new_run.disabled = true
		_new_run.focus_mode = FOCUS_NONE
		_new_run.mouse_default_cursor_shape = Control.CURSOR_HELP
		_new_run.tooltip_text = tr("UI_RUN_UNAVAILABLE")
	_disabled("UI_DAILY_RUN", "UI_DAILY_UNAVAILABLE")
	_disabled("UI_LEDGER", "UI_LEDGER_UNAVAILABLE")
	_disabled("UI_COLLECTION", "UI_COLLECTION_UNAVAILABLE")
	_settings_button = make_button("UI_SETTINGS", body, _open_page.bind(SETTINGS_MENU))
	make_button("UI_CREDITS", body, _open_page.bind(CREDITS))
	make_button("UI_QUIT", body, Settings.quit_game)
	_first_focus = _new_run if not _new_run.disabled else _settings_button
	restore_focus.call_deferred()
	Audio.play_loop(&"ambience/lot_traffic", self)


func back() -> void:
	# The title is already the top level.
	pass


func _disabled(key: String, reason: String) -> void:
	var button: Button = make_button(key, body, Callable())
	button.disabled = true
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_HELP
	button.tooltip_text = tr(reason)
	button.accessibility_description = button.tooltip_text


func _open_page(scene: PackedScene) -> void:
	var page: MenuScreen = scene.instantiate() as MenuScreen
	var previous: Control = get_viewport().gui_get_focus_owner()
	add_sibling(page)
	hide()
	page.backed_out.connect(_close_page.bind(page, previous))
	page.restore_focus.call_deferred()


func _enter_seed() -> void:
	var page: MenuScreen = MenuScreen.new()
	var previous: Control = _new_run
	add_sibling(page)
	page.make_layout("UI_NEW_RUN", 560, Color(0.035, 0.027, 0.032, 0.94))
	page.make_label("UI_OPTIONAL_SEED", page.body)
	_seed = LineEdit.new()
	_seed.placeholder_text = tr("UI_RANDOM_SEED")
	_seed.max_length = 48
	_seed.text_submitted.connect(_start_run)
	page.body.add_child(_seed)
	page.make_button("UI_ON_SCREEN_KEYBOARD", page.body, _show_seed_keyboard.bind(page), false)
	var start: Button = page.make_button("UI_START_RUN", page.body, _start_current_seed)
	page.make_button("UI_BACK", page.body, page.back)
	hide()
	page.backed_out.connect(_close_page.bind(page, previous))
	start.grab_focus()


func _show_seed_keyboard(seed_page: MenuScreen) -> void:
	var page: MenuScreen = MenuScreen.new()
	seed_page.add_sibling(page)
	seed_page.hide()
	page.make_layout("UI_OPTIONAL_SEED", 560, Color(0.035, 0.027, 0.032, 0.98))
	var preview: Label = page.make_label("", page.body)
	_update_seed_preview(preview)
	var keyboard: GridContainer = GridContainer.new()
	keyboard.columns = 9
	page.body.add_child(keyboard)
	var first: Button = null
	for character: String in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-":
		var key: Button = page.make_button(character, keyboard, _append_seed_character.bind(character, preview), false)
		key.custom_minimum_size.x = 56.0
		if first == null:
			first = key
	page.make_button("UI_ERASE", page.body, _append_seed_character.bind("", preview), false)
	var done: Button = page.make_button("UI_DONE", page.body, page.back, false)
	page.backed_out.connect(_hide_seed_keyboard.bind(page, seed_page))
	done.focus_neighbor_bottom = done.get_path_to(first)
	first.grab_focus()


func _hide_seed_keyboard(page: MenuScreen, seed_page: MenuScreen) -> void:
	page.queue_free()
	seed_page.show()
	for child: Node in seed_page.body.get_children():
		if child is Button:
			child.grab_focus()
			break


func _append_seed_character(character: String, preview: Label) -> void:
	if character.is_empty():
		_seed.text = _seed.text.left(-1)
	elif _seed.text.length() < _seed.max_length:
		_seed.text += character
	_update_seed_preview(preview)


func _update_seed_preview(preview: Label) -> void:
	preview.text = _seed.text if not _seed.text.is_empty() else _seed.placeholder_text


func _start_current_seed() -> void:
	_start_run(_seed.text)


func _start_run(seed_text: String) -> void:
	var result: Error = SceneRouter.start_run(seed_text)
	if result != OK:
		push_warning("Unable to start run: %s" % error_string(result))


func _close_page(page: MenuScreen, previous: Control) -> void:
	page.queue_free()
	show()
	if is_instance_valid(previous):
		previous.grab_focus.call_deferred()
