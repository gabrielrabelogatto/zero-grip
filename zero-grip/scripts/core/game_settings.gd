class_name GameSettings
extends RefCounted

## Persistent game settings (Audio, Display, V-Sync, Camera FOV) applied in real time.

const SAVE_PATH: String = "user://settings.json"


static func default_settings() -> Dictionary:
	return {
		"master_volume": 85.0,
		"fullscreen": false,
		"vsync": true,
		"camera_fov": 74.0,
		"show_fps": false,
	}


static func reset_defaults() -> Dictionary:
	var data: Dictionary = default_settings()
	apply_settings(data)
	save_settings(data)
	return data


static func load_settings() -> Dictionary:
	var data: Dictionary = default_settings()
	if not FileAccess.file_exists(SAVE_PATH):
		return data
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return data
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		var dict: Dictionary = parsed as Dictionary
		if dict.has("master_volume"):
			data["master_volume"] = clampf(float(dict["master_volume"]), 0.0, 100.0)
		if dict.has("fullscreen"):
			data["fullscreen"] = bool(dict["fullscreen"])
		if dict.has("vsync"):
			data["vsync"] = bool(dict["vsync"])
		if dict.has("camera_fov"):
			data["camera_fov"] = clampf(float(dict["camera_fov"]), 65.0, 95.0)
		if dict.has("show_fps"):
			data["show_fps"] = bool(dict["show_fps"])
	return data


static func save_settings(settings: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(settings, "\t"))
	file.close()


static func apply_settings(settings: Dictionary) -> void:
	# 1. Master audio bus volume
	var vol_pct: float = clampf(float(settings.get("master_volume", 85.0)), 0.0, 100.0)
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		if vol_pct <= 0.5:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol_pct / 100.0))

	# 2. Display mode (Fullscreen / Windowed)
	var is_full: bool = bool(settings.get("fullscreen", false))
	var target_mode: DisplayServer.WindowMode = (
		DisplayServer.WINDOW_MODE_FULLSCREEN if is_full else DisplayServer.WINDOW_MODE_WINDOWED
	)
	if DisplayServer.window_get_mode() != target_mode:
		DisplayServer.window_set_mode(target_mode)

	# 3. V-Sync
	var vsync_on: bool = bool(settings.get("vsync", true))
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_on else DisplayServer.VSYNC_DISABLED
	)
