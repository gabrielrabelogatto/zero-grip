class_name SettingsOverlay
extends ColorRect

## Reusable Settings modal overlay for MainMenu and in-game menus.

signal settings_changed(settings: Dictionary)
signal closed()

var _settings: Dictionary = {}
var _updating_ui: bool = false


func _ready() -> void:
	%BtnCloseX.pressed.connect(_on_close_pressed)
	%BtnCloseSettings.pressed.connect(_on_close_pressed)
	%BtnResetDefaults.pressed.connect(_on_reset_defaults_pressed)
	%SliderVolume.value_changed.connect(_on_volume_changed)
	%BtnFullscreen.toggled.connect(_on_fullscreen_toggled)
	%BtnVSync.toggled.connect(_on_vsync_toggled)
	%SliderFov.value_changed.connect(_on_fov_changed)
	%BtnShowFps.toggled.connect(_on_show_fps_toggled)
	visible = false


func open_modal(current_settings: Dictionary) -> void:
	_settings = current_settings
	_sync_ui()
	visible = true
	var card: Control = %SettingsCard
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.9, 0.9)
	var tw: Tween = create_tween()
	tw.tween_property(card, "scale", Vector2(1.0, 1.0), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	%BtnCloseSettings.grab_focus()


func close_modal() -> void:
	if not visible:
		return
	GameSettings.save_settings(_settings)
	visible = false
	closed.emit()


func _sync_ui() -> void:
	_updating_ui = true
	var vol: float = clampf(float(_settings.get("master_volume", 85.0)), 0.0, 100.0)
	%SliderVolume.value = vol
	%LabelVolumeValue.text = "%d%%" % int(round(vol))

	var is_full: bool = bool(_settings.get("fullscreen", false))
	%BtnFullscreen.button_pressed = is_full
	%BtnFullscreen.text = "ON" if is_full else "OFF"

	var vsync_on: bool = bool(_settings.get("vsync", true))
	%BtnVSync.button_pressed = vsync_on
	%BtnVSync.text = "ON" if vsync_on else "OFF"

	var fov: float = clampf(float(_settings.get("camera_fov", 74.0)), 65.0, 95.0)
	%SliderFov.value = fov
	%LabelFovValue.text = "%d°" % int(round(fov))

	var show_fps: bool = bool(_settings.get("show_fps", false))
	%BtnShowFps.button_pressed = show_fps
	%BtnShowFps.text = "ON" if show_fps else "OFF"
	_updating_ui = false


func _apply_and_emit() -> void:
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)
	settings_changed.emit(_settings)


func _on_volume_changed(val: float) -> void:
	if _updating_ui:
		return
	_settings["master_volume"] = clampf(val, 0.0, 100.0)
	%LabelVolumeValue.text = "%d%%" % int(round(val))
	_apply_and_emit()


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	%BtnFullscreen.text = "ON" if toggled_on else "OFF"
	_settings["fullscreen"] = toggled_on
	_apply_and_emit()


func _on_vsync_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	%BtnVSync.text = "ON" if toggled_on else "OFF"
	_settings["vsync"] = toggled_on
	_apply_and_emit()


func _on_fov_changed(val: float) -> void:
	if _updating_ui:
		return
	_settings["camera_fov"] = clampf(val, 65.0, 95.0)
	%LabelFovValue.text = "%d°" % int(round(val))
	_apply_and_emit()


func _on_show_fps_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	%BtnShowFps.text = "ON" if toggled_on else "OFF"
	_settings["show_fps"] = toggled_on
	_apply_and_emit()


func _on_reset_defaults_pressed() -> void:
	_settings = GameSettings.reset_defaults()
	_sync_ui()
	settings_changed.emit(_settings)


func _on_close_pressed() -> void:
	close_modal()
