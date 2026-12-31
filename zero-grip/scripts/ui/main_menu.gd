class_name MainMenu
extends Control

## Cheerful Fall-Guys-style Main Menu & Settings overlay for Zero Grip (100% procedural, zero PNGs).

const TRACK_SELECT_SCENE: String = "res://scenes/main/track_select.tscn"

var _settings: Dictionary = {}
var _toast_timer: float = 0.0
var _bob_time: float = 0.0

var _style_on: StyleBoxFlat
var _style_off: StyleBoxFlat

@onready var _logo_title: Label = %LogoTitle
@onready var _btn_play: Button = %BtnPlay
@onready var _btn_customize: Button = %BtnCustomize
@onready var _btn_settings: Button = %BtnSettings
@onready var _toast_panel: PanelContainer = %ToastPanel
@onready var _toast_label: Label = %ToastLabel

@onready var _settings_overlay: ColorRect = %SettingsOverlay
@onready var _settings_card: PanelContainer = %SettingsCard
@onready var _slider_volume: HSlider = %SliderVolume
@onready var _val_volume: Label = %ValVolume
@onready var _btn_fullscreen: Button = %BtnFullscreen
@onready var _btn_vsync: Button = %BtnVsync
@onready var _slider_fov: HSlider = %SliderFov
@onready var _val_fov: Label = %ValFov
@onready var _btn_show_fps: Button = %BtnShowFps
@onready var _btn_reset: Button = %BtnResetSettings
@onready var _btn_close: Button = %BtnCloseSettings

@onready var _fps_pill: PanelContainer = %FpsPill
@onready var _fps_label: Label = %FpsLabel


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_settings = GameSettings.load_settings()
	GameSettings.apply_settings(_settings)

	_style_on = _btn_vsync.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	_style_off = _btn_show_fps.get_theme_stylebox("normal").duplicate() as StyleBoxFlat

	# Wire main menu buttons + juicy hover bounce
	_btn_play.pressed.connect(_on_play_pressed)
	_btn_customize.pressed.connect(_on_customize_pressed)
	_btn_settings.pressed.connect(_on_open_settings)
	for btn in [_btn_play, _btn_customize, _btn_settings, _btn_reset, _btn_close]:
		_attach_bounce(btn)

	# Wire settings controls
	_slider_volume.value_changed.connect(_on_volume_changed)
	_btn_fullscreen.pressed.connect(_on_toggle_fullscreen)
	_btn_vsync.pressed.connect(_on_toggle_vsync)
	_slider_fov.value_changed.connect(_on_fov_changed)
	_btn_show_fps.pressed.connect(_on_toggle_fps)
	_btn_reset.pressed.connect(_on_reset_settings)
	_btn_close.pressed.connect(_on_close_settings)

	_refresh_settings_ui()


func _process(delta: float) -> void:
	_bob_time += delta
	if _logo_title != null:
		_logo_title.pivot_offset = _logo_title.size * 0.5
		var s: float = 1.0 + sin(_bob_time * 2.6) * 0.025
		_logo_title.scale = Vector2(s, s)

	if _toast_timer > 0.0:
		_toast_timer = maxf(0.0, _toast_timer - delta)
		if _toast_timer <= 0.0:
			_toast_panel.visible = false

	if _fps_pill.visible:
		_fps_label.text = "%d FPS" % Engine.get_frames_per_second()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _settings_overlay.visible:
		_on_close_settings()


func _attach_bounce(btn: Button) -> void:
	if btn == null:
		return
	btn.mouse_entered.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.045, 1.045), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TRACK_SELECT_SCENE)


func _on_customize_pressed() -> void:
	_toast_label.text = "CUSTOMIZE SLED — COMING SOON!"
	_toast_panel.visible = true
	_toast_timer = 2.4


func _on_open_settings() -> void:
	_refresh_settings_ui()
	_settings_overlay.visible = true
	_settings_card.pivot_offset = _settings_card.size * 0.5
	_settings_card.scale = Vector2(0.88, 0.88)
	var tw: Tween = create_tween()
	tw.tween_property(_settings_card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_close_settings() -> void:
	GameSettings.save_settings(_settings)
	_settings_overlay.visible = false


func _on_volume_changed(val: float) -> void:
	_settings["master_volume"] = val
	_val_volume.text = "%d%%" % int(round(val))
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)


func _on_toggle_fullscreen() -> void:
	_settings["fullscreen"] = not bool(_settings["fullscreen"])
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)
	_refresh_settings_ui()


func _on_toggle_vsync() -> void:
	_settings["vsync"] = not bool(_settings["vsync"])
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)
	_refresh_settings_ui()


func _on_fov_changed(val: float) -> void:
	_settings["camera_fov"] = val
	_val_fov.text = "%d DEG" % int(round(val))
	GameSettings.save_settings(_settings)


func _on_toggle_fps() -> void:
	_settings["show_fps"] = not bool(_settings["show_fps"])
	GameSettings.save_settings(_settings)
	_refresh_settings_ui()


func _on_reset_settings() -> void:
	_settings = GameSettings.default_settings()
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)
	_refresh_settings_ui()


func _refresh_settings_ui() -> void:
	var vol: float = float(_settings["master_volume"])
	_slider_volume.set_value_no_signal(vol)
	_val_volume.text = "%d%%" % int(round(vol))

	var is_full: bool = bool(_settings["fullscreen"])
	_style_toggle(_btn_fullscreen, is_full, "FULLSCREEN" if is_full else "WINDOWED")

	var vsync_on: bool = bool(_settings["vsync"])
	_style_toggle(_btn_vsync, vsync_on, "ON" if vsync_on else "OFF")

	var fov: float = float(_settings["camera_fov"])
	_slider_fov.set_value_no_signal(fov)
	_val_fov.text = "%d DEG" % int(round(fov))

	var show_fps: bool = bool(_settings["show_fps"])
	_style_toggle(_btn_show_fps, show_fps, "ON" if show_fps else "OFF")
	_fps_pill.visible = show_fps


func _style_toggle(btn: Button, active: bool, label_text: String) -> void:
	btn.text = label_text
	if active:
		btn.add_theme_stylebox_override("normal", _style_on)
		btn.add_theme_stylebox_override("hover", _style_on)
		btn.add_theme_color_override("font_color", Color(0.2, 0.05, 0.44))
		btn.add_theme_color_override("font_hover_color", Color(0.2, 0.05, 0.44))
	else:
		btn.add_theme_stylebox_override("normal", _style_off)
		btn.add_theme_stylebox_override("hover", _style_off)
		btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
