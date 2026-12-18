class_name SettingsDefaults
extends RefCounted
## Defines the supported settings, their defaults, and their control ranges.

const VALUES: Dictionary = {
	"audio": {"master": 80, "music": 70, "sfx": 80, "ambience": 80, "voice": 90, "ui": 70},
	"controls": {
		"mouse_sensitivity": 1.0, "controller_sensitivity": 1.0, "invert_mouse": false,
		"invert_controller": false, "sprint_mode": "hold", "crouch_mode": "toggle",
		"confirm_destructive": true,
	},
	"video": {
		"window_mode": "windowed", "resolution": Vector2i(1280, 800), "vsync": true,
		"fps_limit": 0, "internal_resolution": Vector2i(640, 360), "brightness": 50,
		"fov": 75, "head_bob": true, "camera_shake": 100,
	},
	"accessibility": {
		"subtitles": true, "subtitle_directions": true, "subtitle_size": "medium", "subtitle_opacity": 60, "psx_intensity": 100,
		"reduce_flashing": false, "high_contrast_prompts": false, "interaction_mode": "press",
	},
	"gameplay": {"hints": true, "hud_layout": "classic", "streamer_mode": false, "pause_on_focus_loss": true},
}
const CHOICES: Dictionary = {
	"sprint_mode": ["hold", "toggle"], "crouch_mode": ["hold", "toggle"],
	"window_mode": ["fullscreen", "borderless", "windowed"],
	"resolution": [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1600, 900), Vector2i(1920, 1080),
		Vector2i(2560, 1440), Vector2i(3840, 2160)],
	"fps_limit": [30, 60, 90, 120, 0],
	"internal_resolution": [Vector2i(480, 270), Vector2i(640, 360), Vector2i(960, 540), Vector2i.ZERO],
	"subtitle_size": ["small", "medium", "large"], "interaction_mode": ["press", "hold"],
	"hud_layout": ["compact", "classic"],
}
const RANGES: Dictionary = {
	"mouse_sensitivity": Vector3(0.1, 3.0, 0.05), "controller_sensitivity": Vector3(0.1, 3.0, 0.05),
	"fov": Vector3(60.0, 100.0, 1.0),
}


static func normalize(section: String, key: String, value: Variant) -> Variant:
	var fallback: Variant = VALUES[section][key]
	if typeof(value) != typeof(fallback):
		return fallback
	if CHOICES.has(key):
		return value if value in CHOICES[key] else fallback
	if value is int or value is float:
		var bounds: Vector3 = slider_range(key)
		if not is_finite(float(value)) or value < bounds.x or value > bounds.y:
			return fallback
	return value


static func slider_range(key: String) -> Vector3:
	return RANGES.get(key, Vector3(0.0, 100.0, 1.0))
