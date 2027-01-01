extends Node3D
class_name GarageScreen

const MAIN_MENU_SCENE := "res://scenes/main/main_menu.tscn"
const TRACK_SELECT_SCENE := "res://scenes/main/track_select.tscn"

var _profile: Dictionary = {}
var _active_tab: String = "body"
var _time: float = 0.0
var _toast_timer: float = 0.0

var _dragging: bool = false
var _turntable_yaw: float = 0.55
var _target_cam_pos: Vector3 = Vector3(0.0, 1.45, 5.2)
var _target_rig_pos: Vector3 = Vector3(-1.05, 0.95, 0.0)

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
		_turntable_yaw += delta * 0.35

	var turntable: Node3D = %SledTurntable
	turntable.rotation.y = lerpf(turntable.rotation.y, _turntable_yaw, minf(1.0, delta * 10.0))
	turntable.position.y = 0.52 + sin(_time * 2.2) * 0.04

	# Spin propeller cap if equipped
	var prop: Node3D = turntable.find_child("SpinPropeller", true, false) as Node3D
	if prop != null:
		prop.rotation.y += delta * 11.0

	# Pulse boost preview flame when viewing BOOST tab
	var flame: MeshInstance3D = turntable.find_child("BoostPreviewFlame", true, false) as MeshInstance3D
	if flame != null:
		flame.visible = (_active_tab == "boost")
		if flame.visible:
			var pulse: float = 0.88 + sin(_time * 18.0) * 0.16
			flame.scale = Vector3(1.0, pulse, 1.0)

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
			if mb.pressed and mb.position.x > 480.0:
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
	active_style.bg_color = Color(1.0, 0.84, 0.16, 1.0)
	active_style.border_width_left = 2
	active_style.border_width_top = 2
	active_style.border_width_right = 2
	active_style.border_width_bottom = 4
	active_style.border_color = Color(0.16, 0.82, 1.0, 1.0)
	active_style.set_corner_radius_all(12)

	var idle_style: StyleBoxFlat = StyleBoxFlat.new()
	idle_style.bg_color = Color(0.22, 0.1, 0.5, 0.95)
	idle_style.border_width_left = 2
	idle_style.border_width_top = 2
	idle_style.border_width_right = 2
	idle_style.border_width_bottom = 4
	idle_style.border_color = Color(0.42, 0.24, 0.8, 1.0)
	idle_style.set_corner_radius_all(12)

	for key in tab_map.keys():
		var btn: Button = tab_map[key] as Button
		var is_sel: bool = (key == _active_tab)
		btn.add_theme_stylebox_override("normal", active_style if is_sel else idle_style)
		btn.add_theme_stylebox_override("hover", active_style)
		btn.add_theme_color_override("font_color", Color(0.18, 0.04, 0.42, 1.0) if is_sel else Color(0.95, 0.96, 1.0, 1.0))

func _update_camera_focus() -> void:
	match _active_tab:
		"hats":
			_target_rig_pos = Vector3(-0.9, 1.18, 0.0)
			_target_cam_pos = Vector3(0.0, 1.05, 3.6)
		"antenna", "boost":
			_target_rig_pos = Vector3(-0.95, 0.95, 0.25)
			_target_cam_pos = Vector3(0.0, 1.25, 4.4)
			_turntable_yaw = 2.55
		"blades":
			_target_rig_pos = Vector3(-0.95, 0.65, 0.0)
			_target_cam_pos = Vector3(0.0, 0.9, 4.1)
		_:
			_target_rig_pos = Vector3(-1.05, 0.95, 0.0)
			_target_cam_pos = Vector3(0.0, 1.45, 5.2)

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
			title_prefix = "CHASSIS BODIES"
		"paint":
			catalog = GarageProfile.PAINTS
			order = GarageProfile.PAINT_ORDER
			profile_key = "paint_id"
			title_prefix = "PAINT COLORS"
		"hats":
			catalog = GarageProfile.TOPPERS
			order = GarageProfile.TOPPER_ORDER
			profile_key = "topper_id"
			title_prefix = "HATS & TOPPERS"
		"antenna":
			catalog = GarageProfile.ANTENNAS
			order = GarageProfile.ANTENNA_ORDER
			profile_key = "antenna_id"
			title_prefix = "ANTENNAS"
		"boost":
			catalog = GarageProfile.BOOSTS
			order = GarageProfile.BOOST_ORDER
			profile_key = "boost_id"
			title_prefix = "BOOST TRAILS"
		"blades":
			catalog = GarageProfile.BLADES
			order = GarageProfile.BLADE_ORDER
			profile_key = "blades_id"
			title_prefix = "CRYO BLADES"

	var unlocked_count: int = 0
	for id in order:
		if bool(catalog[id].get("unlocked", false)):
			unlocked_count += 1
	%CategoryHeader.text = "%s  (%d / %d UNLOCKED)" % [title_prefix, unlocked_count, order.size()]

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
	btn.custom_minimum_size = Vector2(0, 78)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal_sb: StyleBoxFlat = StyleBoxFlat.new()
	normal_sb.set_corner_radius_all(14)
	normal_sb.border_width_left = 2
	normal_sb.border_width_top = 2
	normal_sb.border_width_right = 2
	normal_sb.border_width_bottom = 5
	normal_sb.content_margin_left = 10.0
	normal_sb.content_margin_right = 10.0
	normal_sb.content_margin_top = 8.0
	normal_sb.content_margin_bottom = 8.0

	if equipped:
		normal_sb.bg_color = Color(0.28, 0.14, 0.64, 1.0)
		normal_sb.border_color = Color(1.0, 0.86, 0.18, 1.0)
	elif unlocked:
		normal_sb.bg_color = Color(0.18, 0.08, 0.44, 0.96)
		normal_sb.border_color = Color(0.22, 0.82, 1.0, 0.75)
	else:
		normal_sb.bg_color = Color(0.12, 0.06, 0.28, 0.85)
		normal_sb.border_color = Color(0.55, 0.42, 0.22, 0.65)

	var hover_sb: StyleBoxFlat = normal_sb.duplicate() as StyleBoxFlat
	hover_sb.bg_color = normal_sb.bg_color.lightened(0.14)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", normal_sb)

	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10.0
	row.offset_right = -10.0
	row.offset_top = 8.0
	row.offset_bottom = -8.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	btn.add_child(row)

	var swatch: ColorRect = ColorRect.new()
	swatch.custom_minimum_size = Vector2(26, 26)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	swatch.color = swatch_col if unlocked else swatch_col.darkened(0.55)
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(swatch)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_theme_constant_override("separation", 2)
	row.add_child(info)

	var name_lbl: Label = Label.new()
	name_lbl.text = label_txt
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 1) if unlocked else Color(0.68, 0.64, 0.78, 1))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(name_lbl)

	var tag_lbl: Label = Label.new()
	if equipped:
		tag_lbl.text = "EQUIPPED"
		tag_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.22, 1.0))
	elif unlocked:
		tag_lbl.text = "BASIC"
		tag_lbl.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0, 1.0))
	else:
		tag_lbl.text = "LOCKED • SHOP"
		tag_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.28, 0.9))
	tag_lbl.add_theme_font_size_override("font_size", 11)
	tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(tag_lbl)

	return btn

func _on_item_clicked(profile_key: String, item_id: String, label_txt: String, unlocked: bool) -> void:
	if not unlocked:
		_show_toast("%s IS LOCKED — ITEM SHOP COMING SOON!" % label_txt)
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
	%EquippedSummary.text = "%s  •  %s  •  %s  |  DRAG TO ROTATE 360°" % [m_lbl, p_lbl, t_lbl]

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
	_show_toast("RESET TO BASIC SLED LOADOUT!")

func _on_shop_locked_pressed() -> void:
	_show_toast("ITEM SHOP IS LOCKED — COMING SOON!")

func _show_toast(msg: String) -> void:
	%ToastLabel.text = msg
	%ToastPill.visible = true
	_toast_timer = 2.6

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TRACK_SELECT_SCENE)
