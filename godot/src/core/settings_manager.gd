class_name SettingsManager
extends RefCounted
## Settings: deadzone, camera sensitivity, vibration, quality, FPS mode.
## Persisted to user://settings.cfg. All menus are gamepad-operable.

const PATH := "user://settings.cfg"

var camera_sensitivity: float = 1.0
var stick_deadzone: float = 0.2
var vibration_enabled: bool = true
var camera_shake_enabled: bool = true
var quality: String = "medium" # low / medium / high
var fps_mode: int = 60 # 60 or 30
var language: String = "zh-Hant"

func load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	camera_sensitivity = float(cfg.get_value("controls", "camera_sensitivity", 1.0))
	stick_deadzone = float(cfg.get_value("controls", "stick_deadzone", 0.2))
	vibration_enabled = bool(cfg.get_value("controls", "vibration", true))
	camera_shake_enabled = bool(cfg.get_value("controls", "camera_shake", true))
	quality = String(cfg.get_value("video", "quality", "medium"))
	fps_mode = int(cfg.get_value("video", "fps_mode", 60))

func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "camera_sensitivity", camera_sensitivity)
	cfg.set_value("controls", "stick_deadzone", stick_deadzone)
	cfg.set_value("controls", "vibration", vibration_enabled)
	cfg.set_value("controls", "camera_shake", camera_shake_enabled)
	cfg.set_value("video", "quality", quality)
	cfg.set_value("video", "fps_mode", fps_mode)
	cfg.save(PATH)

func apply_to_project() -> void:
	# Deadzone is applied per-action in InputManager; FPS cap here.
	Engine.max_fps = fps_mode
