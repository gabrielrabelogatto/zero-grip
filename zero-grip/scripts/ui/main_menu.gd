extends Node3D
class_name MainMenu

const TRACK_SELECT_SCENE := "res://scenes/main/track_select.tscn"
const GARAGE_SCENE := "res://scenes/main/garage.tscn"

var _settings: Dictionary = {}
var _time: float = 0.0
var _toast_timer: float = 0.0
var _updating_ui: bool = false
var _base_cam_rot: Vector3 = Vector3.ZERO

func _ready() -> void:
	_settings = GameSettings.load_settings()
	GameSettings.apply_settings(_settings)
	_sync_settings_ui()
	_load_player_sled_showcase()

	_base_cam_rot = %CameraPivot.rotation

	%BtnPlay.pressed.connect(_on_play_pressed)
	%BtnCustomize.pressed.connect(_on_customize_pressed)
	%BtnShop.pressed.connect(_on_shop_pressed)
	%BtnSettings.pressed.connect(_on_settings_pressed)
	%BtnCloseX.pressed.connect(_on_close_settings_pressed)

	%SliderVolume.value_changed.connect(_on_volume_changed)
	%BtnFullscreen.toggled.connect(_on_fullscreen_toggled)
	%BtnVSync.toggled.connect(_on_vsync_toggled)
	%SliderFov.value_changed.connect(_on_fov_changed)
	%BtnShowFps.toggled.connect(_on_show_fps_toggled)
	%BtnResetDefaults.pressed.connect(_on_reset_defaults_pressed)
	%BtnCloseSettings.pressed.connect(_on_close_settings_pressed)

	for btn: BaseButton in [
		%BtnPlay, %BtnCustomize, %BtnShop, %BtnSettings,
		%BtnResetDefaults, %BtnCloseSettings, %BtnCloseX
	]:
		_attach_bounce_hover(btn)

	%SettingsOverlay.visible = false
	%ToastPill.visible = false
	%BtnPlay.grab_focus()

func _load_player_sled_showcase() -> void:
	var profile: Dictionary = GarageProfile.load_profile()
	var model_id: String = str(profile.get("sled_model", "v1"))
	var paint_id: String = str(profile.get("paint_id", "arctic_cyan"))
	var topper_id: String = str(profile.get("topper_id", "none"))
	var antenna_id: String = str(profile.get("antenna_id", "none"))
	var boost_id: String = str(profile.get("boost_id", "cryo_cyan"))
	var blades_id: String = str(profile.get("blades_id", "frost_steel"))
	GarageProfile.apply_cosmetics(%SledTurntable, model_id, paint_id, topper_id, antenna_id, boost_id, blades_id)

	var model_label: String = str(GarageProfile.MODELS.get(model_id, {}).get("label", "AERO-SLED V1"))
	var paint_label: String = str(GarageProfile.PAINTS.get(paint_id, {}).get("label", "ARCTIC CYAN"))
	var topper_label: String = str(GarageProfile.TOPPERS.get(topper_id, {}).get("label", "NO HAT"))
	%LabelSledName.text = model_label
	%LabelSledPaint.text = "%s  •  %s" % [paint_label, topper_label]

func _process(delta: float) -> void:
	_time += delta
	# Smooth 3D turntable showcase for the player's Aero-Sled
	var turntable: Node3D = %SledTurntable
	turntable.rotation.y += delta * 0.48
	turntable.position.y = 0.54 + sin(_time * 2.2) * 0.055

	var prop: Node3D = turntable.find_child("SpinPropeller", true, false) as Node3D
	if prop != null:
		prop.rotation.y += delta * 11.0

	# Subtle mouse parallax on the lobby camera
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	if vp_size.x > 1.0 and vp_size.y > 1.0:
		var mpos: Vector2 = get_viewport().get_mouse_position()
		var nx: float = clampf((mpos.x / vp_size.x) - 0.5, -0.5, 0.5)
		var ny: float = clampf((mpos.y / vp_size.y) - 0.5, -0.5, 0.5)
		var target_y: float = _base_cam_rot.y - nx * 0.14
		var target_x: float = _base_cam_rot.x - ny * 0.06
		%CameraPivot.rotation.y = lerpf(%CameraPivot.rotation.y, target_y, minf(1.0, delta * 4.5))
		%CameraPivot.rotation.x = lerpf(%CameraPivot.rotation.x, target_x, minf(1.0, delta * 4.5))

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
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.05, 1.05), 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	btn.button_down.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(0.95, 0.95), 0.05)
	)
	btn.button_up.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TRACK_SELECT_SCENE)

func _on_customize_pressed() -> void:
	get_tree().change_scene_to_file(GARAGE_SCENE)

func _on_shop_pressed() -> void:
	%ToastLabel.text = "ITEM SHOP IS LOCKED — COMING SOON!"
	%ToastPill.visible = true
	_toast_timer = 2.6

func _on_settings_pressed() -> void:
	_sync_settings_ui()
	%SettingsOverlay.visible = true
	var card: Control = %SettingsCard
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.9, 0.9)
	var tw: Tween = create_tween()
	tw.tween_property(card, "scale", Vector2(1.0, 1.0), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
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
	%BtnFullscreen.text = "ON" if toggled_on else "OFF"
	_settings["fullscreen"] = toggled_on
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_vsync_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	%BtnVSync.text = "ON" if toggled_on else "OFF"
	_settings["vsync"] = toggled_on
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_fov_changed(val: float) -> void:
	if _updating_ui:
		return
	_settings["camera_fov"] = clampf(val, 65.0, 95.0)
	%LabelFovValue.text = "%d°" % int(round(val))
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_show_fps_toggled(toggled_on: bool) -> void:
	if _updating_ui:
		return
	%BtnShowFps.text = "ON" if toggled_on else "OFF"
	_settings["show_fps"] = toggled_on
	GameSettings.apply_settings(_settings)
	GameSettings.save_settings(_settings)

func _on_reset_defaults_pressed() -> void:
	_settings = GameSettings.reset_defaults()
	_sync_settings_ui()
