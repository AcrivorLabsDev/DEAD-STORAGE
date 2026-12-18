extends TestCase
## Checks active keyboard and controller bindings against the imported Kenney files.


func test_rebound_keyboard_and_mouse_glyphs() -> void:
	assert_true(InputGlyphs.texture_path("key:%d" % KEY_E).ends_with("/keyboard_e.png"))
	assert_true(InputGlyphs.texture_path("key:%d" % KEY_K).ends_with("/keyboard_k.png"))
	assert_true(InputGlyphs.texture_path("mouse:%d" % MOUSE_BUTTON_RIGHT).ends_with("/mouse_right.png"))
	assert_eq(InputGlyphs.texture_path(ControlBindings.UNBOUND), "")


func test_controller_faces_and_axis_polarity() -> void:
	var button: String = "button:%d" % JOY_BUTTON_X
	assert_true(InputGlyphs.texture_path(button).ends_with("/xbox_button_x.png"))
	assert_true(InputGlyphs.texture_path(button, "Steam Deck").ends_with("/steamdeck_button_x.png"))
	assert_true(InputGlyphs.texture_path(button, "DualSense").ends_with("/playstation_button_square.png"))
	var axis: String = "axis:%d:-1" % JOY_AXIS_RIGHT_X
	assert_true(InputGlyphs.texture_path(axis).ends_with("/xbox_stick_r_left.png"))
	assert_true(InputGlyphs.texture_path("axis:%d:1" % JOY_AXIS_TRIGGER_RIGHT).ends_with("/xbox_rt.png"))
