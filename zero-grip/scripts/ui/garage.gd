extends Node3D
class_name GarageScreen

const MAIN_MENU_SCENE := "res://scenes/main/main_menu.tscn"
const TRACK_SELECT_SCENE := "res://scenes/main/track_select.tscn"
const LOCK_ICON: Texture2D = preload("res://assets/ui/icons/ic_lock.svg")

var _profile: Dictionary = {}
var _active_tab: String = "body"
var _time: float = 0.0
var _toast_timer: float = 0.0

var _dragging: bool = false
var _turntable_yaw: float = 0.55
var _target_cam_pos: Vector3 = Vector3(0.0, 1.35, 4.95)
var _target_rig_pos: Vector3 = Vector3(-0.85, 0.85, 0.0)

func _ready() -> void:
	_profile = GarageProfile.load_profile()
	_apply_preview()

	%BtnBack.pressed.connect(_on_back_pressed)
	%BtnPlayFromGarage.pressed.connect(_on_play_pressed)
	%BtnShopLocked.pressed.connect(_on_shop_locked_pressed)
	%BtnRandomize.pressed.connect(_on_randomize_pressed)
	%BtnResetBasic.pressed.connect(_on_reset_basic_pressed)

	%TabBody.pressed.connect(func() -> void: _select_tab("body"))
	%TabPaint.pressed.connect(func() -> void: _select_tab("paint"))
	%TabHats.pressed.connect(func() -> void: _select_tab("hats"))
	%TabAntenna.pressed.connect(func() -> void: _select_tab("antenna"))
	%TabBoost.pressed.connect(func() -> void: _select_tab("boost"))
	%TabBlades.pressed.connect(func() -> void: _select_tab("blades"))

	%ToastPill.visible = false
	_select_tab("body")

func _process(delta: float) -> void:
	_time += delta
	if not _dragging:
		_turntable_yaw += delta * 0.34

	var turntable: Node3D = %SledTurntable
	turntable.rotation.y = lerpf(turntable.rotation.y, _turntable_yaw, minf(1.0, delta * 10.0))
	turntable.position.y = 0.34 + sin(_time * 2.2) * 0.032

	# Spin Sculta propeller blades if Propeller Cap is equipped
	var prop: Node3D = turntable.find_child("prop_blades", true, false) as Node3D
	if prop != null:
		prop.rotation.y += delta * 10.0

	# Pulse Sculta boost exhaust plume when viewing BOOST tab
	var flame: Node3D = turntable.find_child("BoostPreviewFlame", true, false) as Node3D
	if flame != null:
		flame.visible = (_active_tab == "boost")
		if flame.visible:
			var pulse: float = 0.90 + sin(_time * 18.0) * 0.14
			flame.scale = Vector3(1.0, 1.0, pulse)

	# Smooth Rocket League category camera focus
	%GarageCamera.position = %GarageCamera.position.lerp(_target_cam_pos, minf(1.0, delta * 6.0))
	%CameraRig.position = %CameraRig.position.lerp(_target_rig_pos, minf(1.0, delta * 6.0))

	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			%ToastPill.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and mb.position.x > 372.0 and mb.position.y > 64.0:
				_dragging = true
			elif not mb.pressed:
				_dragging = false
	elif event is InputEventMouseMotion and _dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_turntable_yaw += mm.relative.x * 0.012

func _select_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_update_tab_styles()
	_update_camera_focus()
	_rebuild_items_grid()

func _update_tab_styles() -> void:
	var tab_map: Dictionary = {
		"body": %TabBody,
		"paint": %TabPaint,
		"hats": %TabHats,
		"antenna": %TabAntenna,
		"boost": %TabBoost,
		"blades": %TabBlades,
	}
	var active_style: StyleBoxFlat = StyleBoxFlat.new()
	active_style.bg_color = Color(0.16, 0.84, 1.0, 0.16)
	active_style.border_width_bottom = 3
	active_style.border_color = Color(0.18, 0.88, 1.0, 1.0)
	active_style.set_corner_radius_all(6)

	var idle_style: StyleBoxFlat = StyleBoxFlat.new()
	idle_style.bg_color = Color(1.0, 1.0, 1.0, 0.04)
	idle_style.border_width_bottom = 1
	idle_style.border_color = Color(1.0, 1.0, 1.0, 0.1)
	idle_style.set_corner_radius_all(6)

	var hover_style: StyleBoxFlat = StyleBoxFlat.new()
	hover_style.bg_color = Color(1.0, 1.0, 1.0, 0.11)
	hover_style.border_width_bottom = 2
	hover_style.border_color = Color(1.0, 0.85, 0.18, 0.85)
	hover_style.set_corner_radius_all(6)

	for key in tab_map.keys():
		var btn: Button = tab_map[key] as Button
		var is_sel: bool = (key == _active_tab)
		btn.add_theme_stylebox_override("normal", active_style if is_sel else idle_style)
		btn.add_theme_stylebox_override("hover", active_style if is_sel else hover_style)
		btn.add_theme_stylebox_override("pressed", active_style)
		btn.add_theme_color_override("font_color", Color(0.24, 0.92, 1.0, 1.0) if is_sel else Color(0.84, 0.88, 0.98, 0.9))

func _update_camera_focus() -> void:
	match _active_tab:
		"hats":
			_target_rig_pos = Vector3(-0.72, 1.05, 0.0)
			_target_cam_pos = Vector3(0.0, 0.95, 3.35)
		"antenna", "boost":
			_target_rig_pos = Vector3(-0.78, 0.85, 0.2)
			_target_cam_pos = Vector3(0.0, 1.15, 4.15)
			_turntable_yaw = 2.55
		"blades":
			_target_rig_pos = Vector3(-0.78, 0.56, 0.0)
			_target_cam_pos = Vector3(0.0, 0.8, 3.85)
		_:
			_target_rig_pos = Vector3(-0.85, 0.85, 0.0)
			_target_cam_pos = Vector3(0.0, 1.35, 4.95)

func _rebuild_items_grid() -> void:
	var grid: GridContainer = %ItemsGrid
	for child in grid.get_children():
		child.queue_free()

	var catalog: Dictionary = {}
	var order: Array[String] = []
	var profile_key: String = ""
	var title_prefix: String = ""

	match _active_tab:
		"body":
			catalog = GarageProfile.MODELS
			order = GarageProfile.MODEL_ORDER
			profile_key = "sled_model"
			title_prefix = "CHASSIS"
		"paint":
			catalog = GarageProfile.PAINTS
			order = GarageProfile.PAINT_ORDER
			profile_key = "paint_id"
			title_prefix = "PAINTS"
		"hats":
			catalog = GarageProfile.TOPPERS
			order = GarageProfile.TOPPER_ORDER
			profile_key = "topper_id"
			title_prefix = "HATS"
		"antenna":
			catalog = GarageProfile.ANTENNAS
			order = GarageProfile.ANTENNA_ORDER
			profile_key = "antenna_id"
			title_prefix = "ANTENNAS"
		"boost":
			catalog = GarageProfile.BOOSTS
			order = GarageProfile.BOOST_ORDER
			profile_key = "boost_id"
			title_prefix = "BOOST"
		"blades":
			catalog = GarageProfile.BLADES
			order = GarageProfile.BLADE_ORDER
			profile_key = "blades_id"
			title_prefix = "BLADES"

	var unlocked_count: int = 0
	for id in order:
		if bool(catalog[id].get("unlocked", false)):
			unlocked_count += 1
	%CategoryHeader.text = "%s  •  %d / %d" % [title_prefix, unlocked_count, order.size()]

	var current_id: String = str(_profile.get(profile_key, ""))

	for id in order:
		var item: Dictionary = catalog[id]
		var unlocked: bool = bool(item.get("unlocked", false))
		var equipped: bool = (id == current_id)
		var label_txt: String = str(item.get("label", id.to_upper()))
		var swatch_col: Color = _get_item_swatch(item)
		var card: Button = _create_item_card(label_txt, swatch_col, unlocked, equipped)
		card.pressed.connect(func() -> void:
			_on_item_clicked(profile_key, id, label_txt, unlocked)
		)
		grid.add_child(card)

func _get_item_swatch(item: Dictionary) -> Color:
	if item.has("hull"):
		return item["hull"] as Color
	if item.has("color"):
		return item["color"] as Color
	if item.has("swatch"):
		return item["swatch"] as Color
	return Color(0.24, 0.88, 1.0)

func _create_item_card(label_txt: String, swatch_col: Color, unlocked: bool, equipped: bool) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(0, 66)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal_sb: StyleBoxFlat = StyleBoxFlat.new()
	normal_sb.set_corner_radius_all(8)
	normal_sb.border_width_left = 3
	normal_sb.border_width_top = 1
	normal_sb.border_width_right = 1
	normal_sb.border_width_bottom = 1

	if equipped:
		normal_sb.bg_color = Color(0.16, 0.82, 1.0, 0.16)
		normal_sb.border_color = Color(1.0, 0.84, 0.18, 1.0)
	elif unlocked:
		normal_sb.bg_color = Color(1.0, 1.0, 1.0, 0.05)
		normal_sb.border_color = Color(0.18, 0.84, 1.0, 0.65)
	else:
		normal_sb.bg_color = Color(1.0, 1.0, 1.0, 0.025)
		normal_sb.border_color = Color(1.0, 0.78, 0.22, 0.35)

	var hover_sb: StyleBoxFlat = normal_sb.duplicate() as StyleBoxFlat
	hover_sb.bg_color = normal_sb.bg_color.lightened(0.12)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", normal_sb)

	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10.0
	row.offset_right = -8.0
	row.offset_top = 6.0
	row.offset_bottom = -6.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	btn.add_child(row)

	var swatch_panel: PanelContainer = PanelContainer.new()
	swatch_panel.custom_minimum_size = Vector2(22, 22)
	swatch_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	swatch_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sw_sb: StyleBoxFlat = StyleBoxFlat.new()
	sw_sb.bg_color = swatch_col if unlocked else swatch_col.darkened(0.6)
	sw_sb.set_corner_radius_all(5)
	swatch_panel.add_theme_stylebox_override("panel", sw_sb)
	row.add_child(swatch_panel)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_theme_constant_override("separation", 1)
	row.add_child(info)

	var name_lbl: Label = Label.new()
	name_lbl.text = label_txt
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1, 1) if unlocked else Color(0.62, 0.65, 0.78, 0.85))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(name_lbl)

	var tag_lbl: Label = Label.new()
	if equipped:
		tag_lbl.text = "EQUIPPED"
		tag_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.2, 1.0))
	elif unlocked:
		tag_lbl.text = "BASIC"
		tag_lbl.add_theme_color_override("font_color", Color(0.24, 0.88, 1.0, 0.85))
	else:
		tag_lbl.text = "SHOP"
		tag_lbl.add_theme_color_override("font_color", Color(1.0, 0.8, 0.3, 0.75))
	tag_lbl.add_theme_font_size_override("font_size", 10)
	tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(tag_lbl)

	if not unlocked:
		var lock_tex: TextureRect = TextureRect.new()
		lock_tex.texture = LOCK_ICON
		lock_tex.custom_minimum_size = Vector2(15, 15)
		lock_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_tex.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lock_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lock_tex)

	return btn

func _on_item_clicked(profile_key: String, item_id: String, label_txt: String, unlocked: bool) -> void:
	if not unlocked:
		_show_toast("%s IS LOCKED — ITEM SHOP COMING SOON" % label_txt)
		return
	_profile[profile_key] = item_id
	GarageProfile.save_profile(_profile)
	_apply_preview()
	_rebuild_items_grid()

func _apply_preview() -> void:
	var model_id: String = str(_profile.get("sled_model", "v1"))
	var paint_id: String = str(_profile.get("paint_id", "arctic_cyan"))
	var topper_id: String = str(_profile.get("topper_id", "none"))
	var antenna_id: String = str(_profile.get("antenna_id", "none"))
	var boost_id: String = str(_profile.get("boost_id", "cryo_cyan"))
	var blades_id: String = str(_profile.get("blades_id", "frost_steel"))

	GarageProfile.apply_cosmetics(%SledTurntable, model_id, paint_id, topper_id, antenna_id, boost_id, blades_id)

	var m_lbl: String = str(GarageProfile.MODELS.get(model_id, {}).get("label", "AERO-SLED V1"))
	var p_lbl: String = str(GarageProfile.PAINTS.get(paint_id, {}).get("label", "ARCTIC CYAN"))
	var t_lbl: String = str(GarageProfile.TOPPERS.get(topper_id, {}).get("label", "NO HAT"))
	%EquippedSummary.text = "%s  •  %s  •  %s  |  DRAG TO ORBIT 360°" % [m_lbl, p_lbl, t_lbl]

func _on_randomize_pressed() -> void:
	_profile["sled_model"] = _pick_unlocked(GarageProfile.MODELS, GarageProfile.MODEL_ORDER)
	_profile["paint_id"] = _pick_unlocked(GarageProfile.PAINTS, GarageProfile.PAINT_ORDER)
	_profile["topper_id"] = _pick_unlocked(GarageProfile.TOPPERS, GarageProfile.TOPPER_ORDER)
	_profile["antenna_id"] = _pick_unlocked(GarageProfile.ANTENNAS, GarageProfile.ANTENNA_ORDER)
	_profile["boost_id"] = _pick_unlocked(GarageProfile.BOOSTS, GarageProfile.BOOST_ORDER)
	_profile["blades_id"] = _pick_unlocked(GarageProfile.BLADES, GarageProfile.BLADE_ORDER)
	GarageProfile.save_profile(_profile)
	_apply_preview()
	_rebuild_items_grid()

func _pick_unlocked(catalog: Dictionary, order: Array[String]) -> String:
	var pool: Array[String] = []
	for id in order:
		if bool(catalog[id].get("unlocked", false)):
			pool.append(id)
	if pool.is_empty():
		return order[0]
	return pool[randi() % pool.size()]

func _on_reset_basic_pressed() -> void:
	_profile = GarageProfile.reset_basic_cosmetics(_profile)
	_apply_preview()
	_rebuild_items_grid()
	_show_toast("RESET TO BASIC SLED LOADOUT")

func _on_shop_locked_pressed() -> void:
	_show_toast("ITEM SHOP IS LOCKED — COMING SOON")

func _show_toast(msg: String) -> void:
	%ToastLabel.text = msg
	%ToastPill.visible = true
	_toast_timer = 2.6

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TRACK_SELECT_SCENE)
