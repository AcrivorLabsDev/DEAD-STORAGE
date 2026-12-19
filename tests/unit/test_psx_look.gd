extends TestCase
## Verifies the accessibility control and guards shader input ranges.


func test_default_intensity_and_linear_mapping() -> void:
	var original: int = PsxLook.intensity
	assert_eq(original, 100)
	var defaults: Dictionary = Data.table("psx_look")
	for intensity: int in [0, 50, 100]:
		PsxLook.intensity = intensity
		for key: StringName in PsxLook.STRENGTHS:
			assert_almost_eq(PsxLook.get_strength(key), float(defaults[key]) * intensity / 100.0)
	PsxLook.intensity = original


func test_intensity_is_clamped_and_replaces_debug_overrides() -> void:
	var original: int = PsxLook.intensity
	PsxLook.set_strength(&"snap_strength", 0.8)
	PsxLook.intensity = -1
	assert_eq(PsxLook.intensity, 0)
	assert_almost_eq(PsxLook.get_strength(&"snap_strength"), 0.0)
	PsxLook.set_strength(&"affine_strength", 0.75)
	PsxLook.intensity = 101
	assert_eq(PsxLook.intensity, 100)
	assert_almost_eq(PsxLook.get_strength(&"affine_strength"), 0.0)
	PsxLook.intensity = original


func test_fog_end_stays_beyond_start_and_snap_grid_stays_positive() -> void:
	var original_grid: Vector2i = PsxLook.snap_resolution
	PsxLook.snap_resolution = Vector2i(0, 540)
	assert_eq(PsxLook.snap_resolution, Vector2i(1, 540))
	PsxLook.fog_start = 100.0
	PsxLook.fog_end = 0.0
	assert_true(PsxLook.fog_end > PsxLook.fog_start)
	PsxLook.reset_tuning()
	PsxLook.snap_resolution = original_grid


func test_accessibility_setting_updates_live_shader_strengths() -> void:
	var original: int = Settings.preference("accessibility", "psx_intensity")
	Settings.set_preference("accessibility", "psx_intensity", 0)
	assert_eq(PsxLook.intensity, 0)
	assert_eq(PsxLook.get_strength(&"color_strength"), 0.0)
	Settings.set_preference("accessibility", "psx_intensity", 50)
	assert_almost_eq(PsxLook.get_strength(&"dither_strength"), float(Data.table("psx_look")["dither_strength"]) * 0.5)
	Settings.set_preference("accessibility", "psx_intensity", original)
