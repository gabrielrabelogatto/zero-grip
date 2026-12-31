extends Control
class_name MainMenu

const TRACK_SELECT_SCENE := "res://scenes/main/track_select.tscn"

var _settings: Dictionary = {}
var _logo_time: float = 0.0
var _toast_timer: float = 0.0
var _updating_ui: bool = false

func _ready() -> void:
	_settings = GameSettings.load_settings()
	GameSettings.apply_settings(_settings)
	_sync_settings_ui()

	%BtnPlay.pressed.connect(_on_play_pressed)
	%BtnCustomize.pressed.connect(_on_customize_pressed)
	%BtnSettings.pressed.connect(_on_settings_pressed)

	%SliderVolume.value_changed.connect(_on_volume_changed)
	%BtnFullscreen.toggled.connect(_on_fullscreen_toggled)
	%BtnVSync.toggled.connect(_on_vsync_toggled)
	%SliderFov.value_changed.connect(_on_fov_changed)
	%BtnShowFps.toggled.connect(_on_show_fps_toggled)
	%BtnResetDefaults.pressed.connect(_on_reset_defaults_pressed)
	%BtnCloseSettings.pressed.connect(_on_close_settings_pressed)

	for btn: BaseButton in [
		%BtnPlay, %BtnCustomize, %BtnSettings,
		%BtnFullscreen, %BtnVSync, %BtnShowFps,
		%BtnResetDefaults, %BtnCloseSettings
	]:
		_attach_bounce_hover(btn)

	%SettingsOverlay.visible = false
	%ToastPill.visible = false
	%BtnPlay.grab_focus()

func _process(delta: float) -> void:
	_logo_time += delta
	var logo_pivot: Control = %LogoPivot
	logo_pivot.pivot_offset = logo_pivot.size * 0.5
	var pulse: float = 1.0 + sin(_logo_time * 2.4) * 0.025
	logo_pivot.scale = Vector2(pulse, pulse)
	logo_pivot.rotation = sin(_logo_time * 1.3) * 0.022

	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			%ToastPill.visible = false

	var show_fps: bool = bool(_settings.get("show_fps", false))
	%FpsPill.visible = show_fps
	if show_fps:
		%FpsLabel.text = "%d FPS" % Engine.get_frames_per_second()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and %SettingsOverlay.visible:
		_on_close_settings_pressed()
		get_viewport().set_input_as_handled()

func _attach_bounce_hover(btn: BaseButton) -> void:
	btn.mouse_entered.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween().set_parallel(true)
		tw.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "modulate", Color(1.08, 1.08, 1.08, 1.0), 0.12)
	)
	btn.mouse_exited.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween().set_parallel(true)
		tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.12)
	)
	btn.button_down.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(0.95, 0.95), 0.06)
	)
	btn.button_up.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TRACK_SELECT_SCENE)

func _on_customize_pressed() -> void:
	%ToastLabel.text = "CUSTOMIZE SLED — COMING SOON!"
	%ToastPill.visible = true
	_toast_timer = 2.6

func _on_settings_pressed() -> void:
	_sync_settings_ui()
	%SettingsOverlay.visible = true
	var card: Control = %SettingsCard
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.86, 0.86)
	var tw: Tween = create_tween()
	tw.tween_property(card, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	%BtnCloseSettings.grab_focus()

func _on_close_settings_pressed() -> void:
	GameSettings.save_settings(_settings)
	%SettingsOverlay.visible = false
	%BtnPlay.grab_focus()

func _sync_settings_ui() -> void:
	_updating_ui = true
	var vol: float = clampf(float(_settings.get("master_volume", 85.0)), 0.0, 100.0)
	%SliderVolume.value = vol
	%LabelVolumeValue.text = "%d%%" % int(round(vol))

	%BtnFullscreen.button_pressed = bool(_settings.get("fullscreen", false))
	%BtnVSync.button_pressed = bool(_settings.get("vsync", true))

	var fov: float = clampf(float(_settings.get("camera_fov", 74.0)), 65.0, 95.0)
	%SliderFov.value = fov
	%LabelFovValue.text = "%d°" % int(round(fov))

	%BtnShowFps.button_pressed = bool(_settings.get("show_fps", false))
	_updating_ui = false

func _on_volume_changed(val: float) -> void:
	if _updating_ui:
		return
	_settings["master_volume"] = clampf(val, 0.0, 100.0)
	%LabelVolumeValue.text = "%d%%" % int(round(val))
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	_settings["fullscreen"] = toggled_on
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_vsync_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	_settings["vsync"] = toggled_on
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_fov_changed(val: float) -> void:
	if _updating_ui:
		return
	_settings["camera_fov"] = clampf(val, 60.0, 95.0)
	%LabelFovValue.text = "%d°" % int(round(val))
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_show_fps_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	_settings["show_fps"] = toggled_on
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_reset_defaults_pressed() -> void:
	_settings = GameSettings.reset_defaults()
	_sync_settings_ui()
