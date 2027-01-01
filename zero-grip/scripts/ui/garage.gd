extends Node3D
class_name GarageScreen

const MAIN_MENU_SCENE := "res://scenes/main/main_menu.tscn"
const TRACK_SELECT_SCENE := "res://scenes/main/track_select.tscn"
const SHOP_SCENE := "res://scenes/main/item_shop.tscn"
const ITEM_CARD_SCENE: PackedScene = preload("res://scenes/ui/cosmetic_item_card.tscn")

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

	# Drive live BoostVfx (plasma shader + sparks + trails) when viewing BOOST tab
	var bvfx: BoostVfx = turntable.find_child("BoostVfx", true, false) as BoostVfx
	if bvfx != null:
		bvfx.set_boost_state(_active_tab == "boost", 1.15, 0.0)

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
		var card: CosmeticItemCard = ITEM_CARD_SCENE.instantiate() as CosmeticItemCard
		grid.add_child(card)
		card.configure_garage(label_txt, swatch_col, thumb_path, unlocked, equipped)
		card.pressed.connect(func() -> void:
			_on_item_clicked(profile_key, id, label_txt, unlocked)
		)

func _get_item_swatch(item: Dictionary) -> Color:
	if item.has("hull"):
		return item["hull"] as Color
	if item.has("color"):
		return item["color"] as Color
	if item.has("swatch"):
		return item["swatch"] as Color
	return Color(0.24, 0.88, 1.0)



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
