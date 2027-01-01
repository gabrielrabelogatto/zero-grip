extends Node3D
class_name GarageScreen

const MAIN_MENU_SCENE := "res://scenes/main/main_menu.tscn"
const TRACK_SELECT_SCENE := "res://scenes/main/track_select.tscn"
const SHOP_SCENE := "res://scenes/main/item_shop.tscn"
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

	# Spin Sculta propeller blades + tips if Propeller Cap is equipped
	var prop: Node3D = turntable.find_child("prop_blades", true, false) as Node3D
	if prop != null:
		prop.rotation.y += delta * 10.0
	var prop_tips: Node3D = turntable.find_child("prop_tips", true, false) as Node3D
	if prop_tips != null:
		prop_tips.rotation.y += delta * 10.0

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
		if GarageProfile.is_item_unlocked(_profile, profile_key, id, catalog):
			unlocked_count += 1
	%CategoryHeader.text = "%s  •  %d / %d" % [title_prefix, unlocked_count, order.size()]

	var current_id: String = str(_profile.get(profile_key, ""))

	for id in order:
		var item: Dictionary = catalog[id]
		var unlocked: bool = GarageProfile.is_item_unlocked(_profile, profile_key, id, catalog)
		var equipped: bool = (id == current_id)
		var label_txt: String = str(item.get("label", id.to_upper()))
		var swatch_col: Color = _get_item_swatch(item)
		var thumb_path: String = str(item.get("thumb", ""))
		var card: Button = _create_item_card(label_txt, swatch_col, thumb_path, unlocked, equipped)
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

func _load_thumb(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null

func _create_item_card(label_txt: String, swatch_col: Color, thumb_path: String, unlocked: bool, equipped: bool) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(0, 136)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal_sb: StyleBoxFlat = StyleBoxFlat.new()
	normal_sb.set_corner_radius_all(10)
	normal_sb.border_width_left = 2
	normal_sb.border_width_top = 2
	normal_sb.border_width_right = 2
	normal_sb.border_width_bottom = 3

	if equipped:
		normal_sb.bg_color = Color(0.10, 0.24, 0.36, 0.82)
		normal_sb.border_color = Color(1.0, 0.84, 0.18, 1.0)
	elif unlocked:
		normal_sb.bg_color = Color(0.08, 0.10, 0.20, 0.82)
		normal_sb.border_color = Color(0.22, 0.78, 1.0, 0.45)
	else:
		normal_sb.bg_color = Color(0.06, 0.07, 0.14, 0.72)
		normal_sb.border_color = Color(1.0, 0.76, 0.20, 0.28)

	var hover_sb: StyleBoxFlat = normal_sb.duplicate() as StyleBoxFlat
	hover_sb.bg_color = normal_sb.bg_color.lightened(0.12)
	hover_sb.border_color = Color(1.0, 0.88, 0.28, 1.0) if equipped else Color(0.28, 0.92, 1.0, 0.92)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", normal_sb)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 8.0
	vbox.offset_right = -8.0
	vbox.offset_top = 7.0
	vbox.offset_bottom = -7.0
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 5)
	btn.add_child(vbox)

	# Studio preview frame holding the 3D render thumbnail + corner badge
	var preview_frame: PanelContainer = PanelContainer.new()
	preview_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pf_sb: StyleBoxFlat = StyleBoxFlat.new()
	pf_sb.bg_color = Color(0.04, 0.05, 0.12, 0.88)
	pf_sb.set_corner_radius_all(7)
	pf_sb.border_width_bottom = 2
	pf_sb.border_color = swatch_col if unlocked else swatch_col.darkened(0.55)
	preview_frame.add_theme_stylebox_override("panel", pf_sb)
	vbox.add_child(preview_frame)

	var preview_overlay: Control = Control.new()
	preview_overlay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_overlay.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_frame.add_child(preview_overlay)

	var thumb_tex: Texture2D = _load_thumb(thumb_path)
	if thumb_tex != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = thumb_tex
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 6.0
		tr.offset_right = -6.0
		tr.offset_top = 4.0
		tr.offset_bottom = -4.0
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.modulate = Color(1.0, 1.0, 1.0, 1.0) if unlocked else Color(0.55, 0.58, 0.72, 0.78)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview_overlay.add_child(tr)

	# Top-right status badge (EQUIPPED or LOCKED SHOP)
	if equipped or not unlocked:
		var badge: PanelContainer = PanelContainer.new()
		badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		badge.offset_left = -64.0
		badge.offset_right = -4.0
		badge.offset_top = 4.0
		badge.offset_bottom = 22.0
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var b_sb: StyleBoxFlat = StyleBoxFlat.new()
		b_sb.set_corner_radius_all(4)
		b_sb.bg_color = Color(1.0, 0.82, 0.14, 0.95) if equipped else Color(0.16, 0.14, 0.28, 0.92)
		b_sb.content_margin_left = 4.0
		b_sb.content_margin_right = 4.0
		badge.add_theme_stylebox_override("panel", b_sb)
		preview_overlay.add_child(badge)

		var b_row: HBoxContainer = HBoxContainer.new()
		b_row.alignment = BoxContainer.ALIGNMENT_CENTER
		b_row.add_theme_constant_override("separation", 3)
		b_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(b_row)

		if not unlocked:
			var lock_tex: TextureRect = TextureRect.new()
			lock_tex.texture = LOCK_ICON
			lock_tex.custom_minimum_size = Vector2(11, 11)
			lock_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			lock_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			lock_tex.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			lock_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b_row.add_child(lock_tex)

		var b_lbl: Label = Label.new()
		b_lbl.text = "EQUIPPED" if equipped else "SHOP"
		b_lbl.add_theme_font_size_override("font_size", 9)
		b_lbl.add_theme_color_override("font_color", Color(0.06, 0.07, 0.14, 1.0) if equipped else Color(1.0, 0.82, 0.24, 1.0))
		b_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b_row.add_child(b_lbl)

	# Bottom label row (Item Name)
	var name_lbl: Label = Label.new()
	name_lbl.text = label_txt
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 11)
	name_lbl.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0, 1.0) if unlocked else Color(0.64, 0.68, 0.80, 0.85))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_lbl)

	return btn

func _on_item_clicked(profile_key: String, item_id: String, label_txt: String, unlocked: bool) -> void:
	if not unlocked:
		_show_toast("%s IS IN THE ITEM SHOP — CLICK SHOP TO BUY!" % label_txt)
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
	_profile["sled_model"] = _pick_unlocked("sled_model", GarageProfile.MODELS, GarageProfile.MODEL_ORDER)
	_profile["paint_id"] = _pick_unlocked("paint_id", GarageProfile.PAINTS, GarageProfile.PAINT_ORDER)
	_profile["topper_id"] = _pick_unlocked("topper_id", GarageProfile.TOPPERS, GarageProfile.TOPPER_ORDER)
	_profile["antenna_id"] = _pick_unlocked("antenna_id", GarageProfile.ANTENNAS, GarageProfile.ANTENNA_ORDER)
	_profile["boost_id"] = _pick_unlocked("boost_id", GarageProfile.BOOSTS, GarageProfile.BOOST_ORDER)
	_profile["blades_id"] = _pick_unlocked("blades_id", GarageProfile.BLADES, GarageProfile.BLADE_ORDER)
	GarageProfile.save_profile(_profile)
	_apply_preview()
	_rebuild_items_grid()

func _pick_unlocked(profile_key: String, catalog: Dictionary, order: Array[String]) -> String:
	var pool: Array[String] = []
	for id in order:
		if GarageProfile.is_item_unlocked(_profile, profile_key, id, catalog):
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
	get_tree().change_scene_to_file(SHOP_SCENE)

func _show_toast(msg: String) -> void:
	%ToastLabel.text = msg
	%ToastPill.visible = true
	_toast_timer = 2.6

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TRACK_SELECT_SCENE)
