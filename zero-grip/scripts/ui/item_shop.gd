extends Node3D
class_name ItemShopScreen

const MAIN_MENU_SCENE := "res://scenes/main/main_menu.tscn"
const GARAGE_SCENE := "res://scenes/main/garage.tscn"
const ITEM_CARD_SCENE: PackedScene = preload("res://scenes/ui/cosmetic_item_card.tscn")

var _profile: Dictionary = {}
var _all_items: Array[Dictionary] = []
var _active_tab: String = "all"
var _selected_item: Dictionary = {}
var _time: float = 0.0
var _toast_timer: float = 0.0
var _dragging: bool = false
var _turntable_yaw: float = 0.42
var _target_cam_pos: Vector3 = Vector3(0.0, 1.35, 4.95)
var _target_rig_pos: Vector3 = Vector3(-0.95, 0.85, 0.0)


func _ready() -> void:
	var settings: Dictionary = GameSettings.load_settings()
	GameSettings.apply_settings(settings)

	_profile = GarageProfile.load_profile()
	_all_items = GarageProfile.get_shop_catalog()

	%BtnBack.pressed.connect(_on_back_pressed)
	%BtnOpenGarage.pressed.connect(_on_open_garage_pressed)
	%BtnPurchase.pressed.connect(_on_purchase_pressed)

	%TabAll.pressed.connect(func() -> void: _select_tab("all"))
	%TabHats.pressed.connect(func() -> void: _select_tab("hats"))
	%TabBody.pressed.connect(func() -> void: _select_tab("body"))
	%TabAntenna.pressed.connect(func() -> void: _select_tab("antenna"))
	%TabBoost.pressed.connect(func() -> void: _select_tab("boost"))
	%TabPaint.pressed.connect(func() -> void: _select_tab("paint"))
	%TabBlades.pressed.connect(func() -> void: _select_tab("blades"))

	%ToastPill.visible = false
	_update_coins_ui()
	_select_tab("all")


func _process(delta: float) -> void:
	_time += delta
	if not _dragging:
		_turntable_yaw += delta * 0.42

	var turntable: Node3D = %SledTurntable
	turntable.rotation.y = _turntable_yaw
	turntable.position.y = 0.34 + sin(_time * 2.2) * 0.032

	var prop: Node3D = turntable.find_child("prop_blades", true, false) as Node3D
	if prop != null:
		prop.rotation.y += delta * 10.0
	var prop_tips: Node3D = turntable.find_child("prop_tips", true, false) as Node3D
	if prop_tips != null:
		prop_tips.rotation.y += delta * 10.0

	var bvfx: BoostVfx = turntable.find_child("BoostVfx", true, false) as BoostVfx
	if bvfx != null:
		var previewing_boost: bool = str(_selected_item.get("profile_key", "")) == "boost_id"
		bvfx.set_boost_state(previewing_boost, 1.2, 0.0)

	%ShopCamera.position = %ShopCamera.position.lerp(_target_cam_pos, minf(1.0, delta * 6.0))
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
			if mb.pressed and mb.position.x > 408.0 and mb.position.y > 64.0:
				_dragging = true
			elif not mb.pressed:
				_dragging = false
	elif event is InputEventMouseMotion and _dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_turntable_yaw += mm.relative.x * 0.012


func _select_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_update_tab_styles()
	var filtered: Array[Dictionary] = _get_filtered_items()
	if not filtered.is_empty():
		var keep_sel: bool = false
		var cur_key: String = _item_uid(_selected_item)
		for it in filtered:
			if _item_uid(it) == cur_key:
				keep_sel = true
				break
		if not keep_sel:
			_selected_item = filtered[0]
	_rebuild_grid(filtered)
	_apply_live_preview()
	_update_inspector()


func _get_filtered_items() -> Array[Dictionary]:
	if _active_tab == "all":
		return _all_items
	var out: Array[Dictionary] = []
	for item in _all_items:
		if str(item.get("tab", "")) == _active_tab:
			out.append(item)
	return out


func _item_uid(item: Dictionary) -> String:
	if item.is_empty():
		return ""
	return GarageProfile.make_item_key(str(item.get("profile_key", "")), str(item.get("id", "")))


func _update_tab_styles() -> void:
	var tab_map: Dictionary = {
		"all": %TabAll,
		"hats": %TabHats,
		"body": %TabBody,
		"antenna": %TabAntenna,
		"boost": %TabBoost,
		"paint": %TabPaint,
		"blades": %TabBlades,
	}
	var active_style: StyleBoxFlat = StyleBoxFlat.new()
	active_style.bg_color = Color(1.0, 0.84, 0.18, 0.22)
	active_style.border_width_bottom = 3
	active_style.border_color = Color(1.0, 0.85, 0.18, 1.0)
	active_style.set_corner_radius_all(6)

	var idle_style: StyleBoxFlat = StyleBoxFlat.new()
	idle_style.bg_color = Color(1.0, 1.0, 1.0, 0.04)
	idle_style.border_width_bottom = 1
	idle_style.border_color = Color(1.0, 1.0, 1.0, 0.1)
	idle_style.set_corner_radius_all(6)

	var hover_style: StyleBoxFlat = StyleBoxFlat.new()
	hover_style.bg_color = Color(1.0, 1.0, 1.0, 0.12)
	hover_style.border_width_bottom = 2
	hover_style.border_color = Color(0.18, 0.88, 1.0, 0.85)
	hover_style.set_corner_radius_all(6)

	for key in tab_map.keys():
		var btn: Button = tab_map[key] as Button
		var is_sel: bool = (key == _active_tab)
		btn.add_theme_stylebox_override("normal", active_style if is_sel else idle_style)
		btn.add_theme_stylebox_override("hover", active_style if is_sel else hover_style)
		btn.add_theme_stylebox_override("pressed", active_style)
		btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.24, 1.0) if is_sel else Color(0.84, 0.88, 0.98, 0.9))


func _rebuild_grid(items: Array[Dictionary]) -> void:
	var grid: GridContainer = %ShopGrid
	for child in grid.get_children():
		child.queue_free()

	var owned_count: int = 0
	for it in items:
		if _is_owned(it):
			owned_count += 1
	var header_prefix: String = "FEATURED ITEMS" if _active_tab == "all" else _active_tab.to_upper()
	%ShopHeader.text = "%s  •  %d / %d OWNED" % [header_prefix, owned_count, items.size()]

	var sel_uid: String = _item_uid(_selected_item)
	for item in items:
		var is_sel: bool = (_item_uid(item) == sel_uid)
		var card: CosmeticItemCard = ITEM_CARD_SCENE.instantiate() as CosmeticItemCard
		grid.add_child(card)
		card.configure_shop(
			str(item.get("label", "")),
			str(item.get("cat_label", "")),
			item.get("swatch", Color(0.24, 0.88, 1.0)) as Color,
			str(item.get("thumb", "")),
			int(item.get("price", 350)),
			_is_owned(item),
			_is_equipped(item),
			is_sel
		)
		card.pressed.connect(func() -> void:
			_selected_item = item
			_rebuild_grid(_get_filtered_items())
			_apply_live_preview()
			_update_inspector()
		)


func _is_owned(item: Dictionary) -> bool:
	var pkey: String = str(item.get("profile_key", ""))
	var iid: String = str(item.get("id", ""))
	return GarageProfile.is_item_unlocked(_profile, pkey, iid, {})


func _is_equipped(item: Dictionary) -> bool:
	var pkey: String = str(item.get("profile_key", ""))
	var iid: String = str(item.get("id", ""))
	return str(_profile.get(pkey, "")) == iid





func _apply_live_preview() -> void:
	var model_id: String = str(_profile.get("sled_model", "v1"))
	var paint_id: String = str(_profile.get("paint_id", "arctic_cyan"))
	var topper_id: String = str(_profile.get("topper_id", "none"))
	var antenna_id: String = str(_profile.get("antenna_id", "none"))
	var boost_id: String = str(_profile.get("boost_id", "cryo_cyan"))
	var blades_id: String = str(_profile.get("blades_id", "frost_steel"))

	if not _selected_item.is_empty():
		var pkey: String = str(_selected_item.get("profile_key", ""))
		var iid: String = str(_selected_item.get("id", ""))
		match pkey:
			"sled_model":
				model_id = iid
			"paint_id":
				paint_id = iid
			"topper_id":
				topper_id = iid
			"antenna_id":
				antenna_id = iid
			"boost_id":
				boost_id = iid
			"blades_id":
				blades_id = iid

		match str(_selected_item.get("tab", "body")):
			"hats":
				_target_cam_pos = Vector3(0.0, 1.48, 3.65)
				_target_rig_pos = Vector3(-0.75, 1.05, 0.0)
			"antenna":
				_target_cam_pos = Vector3(0.2, 1.5, 3.95)
				_target_rig_pos = Vector3(-0.8, 1.0, 0.4)
			"boost":
				_target_cam_pos = Vector3(0.0, 1.25, 4.35)
				_target_rig_pos = Vector3(-0.85, 0.8, 0.5)
				_turntable_yaw = 2.65
			"blades":
				_target_cam_pos = Vector3(0.0, 0.85, 4.25)
				_target_rig_pos = Vector3(-0.85, 0.55, 0.0)
			_:
				_target_cam_pos = Vector3(0.0, 1.35, 4.95)
				_target_rig_pos = Vector3(-0.95, 0.85, 0.0)

	GarageProfile.apply_cosmetics(%SledTurntable, model_id, paint_id, topper_id, antenna_id, boost_id, blades_id)


func _update_inspector() -> void:
	if _selected_item.is_empty():
		return
	var owned: bool = _is_owned(_selected_item)
	var equipped: bool = _is_equipped(_selected_item)
	var price: int = int(_selected_item.get("price", 350))
	var coins: int = GarageProfile.get_coins(_profile)

	%InspectCategory.text = "PREMIUM %s" % str(_selected_item.get("cat_label", "ITEM"))
	%InspectName.text = str(_selected_item.get("label", ""))
	%InspectDesc.text = str(_selected_item.get("desc", ""))
	%InspectPrice.text = "OWNED" if owned else ("%d CRYO" % price)

	var btn: Button = %BtnPurchase
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.set_corner_radius_all(10)
	sb.border_width_bottom = 3
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0

	if equipped:
		btn.text = "EQUIPPED ON SLED"
		sb.bg_color = Color(0.14, 0.78, 0.54, 1.0)
		sb.border_color = Color(0.08, 0.52, 0.34, 1.0)
		btn.add_theme_color_override("font_color", Color(0.04, 0.12, 0.08, 1.0))
	elif owned:
		btn.text = "EQUIP NOW"
		sb.bg_color = Color(0.16, 0.86, 1.0, 1.0)
		sb.border_color = Color(0.08, 0.56, 0.74, 1.0)
		btn.add_theme_color_override("font_color", Color(0.05, 0.08, 0.16, 1.0))
	elif coins >= price:
		btn.text = "BUY  •  %d CRYO" % price
		sb.bg_color = Color(1.0, 0.83, 0.16, 1.0)
		sb.border_color = Color(0.76, 0.54, 0.04, 1.0)
		btn.add_theme_color_override("font_color", Color(0.08, 0.04, 0.2, 1.0))
	else:
		btn.text = "NEED %d CRYO (RACE TO EARN)" % price
		sb.bg_color = Color(0.22, 0.20, 0.34, 0.92)
		sb.border_color = Color(0.14, 0.12, 0.22, 1.0)
		btn.add_theme_color_override("font_color", Color(0.72, 0.76, 0.88, 0.85))

	var hover_sb: StyleBoxFlat = sb.duplicate() as StyleBoxFlat
	hover_sb.bg_color = sb.bg_color.lightened(0.1)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", sb)


func _on_purchase_pressed() -> void:
	if _selected_item.is_empty():
		return
	var pkey: String = str(_selected_item.get("profile_key", ""))
	var iid: String = str(_selected_item.get("id", ""))
	var label_txt: String = str(_selected_item.get("label", ""))
	var price: int = int(_selected_item.get("price", 350))

	if _is_equipped(_selected_item):
		_show_toast("%s IS ALREADY EQUIPPED!" % label_txt)
		return

	if _is_owned(_selected_item):
		_profile[pkey] = iid
		GarageProfile.save_profile(_profile)
		_rebuild_grid(_get_filtered_items())
		_update_inspector()
		_show_toast("EQUIPPED %s!" % label_txt)
		return

	if GarageProfile.buy_item(_profile, pkey, iid, price):
		_profile[pkey] = iid
		GarageProfile.save_profile(_profile)
		_update_coins_ui()
		_rebuild_grid(_get_filtered_items())
		_apply_live_preview()
		_update_inspector()
		_show_toast("UNLOCKED & EQUIPPED %s!" % label_txt)
	else:
		var missing: int = price - GarageProfile.get_coins(_profile)
		_show_toast("NEED %d MORE CRYO COINS — FINISH RACES TO EARN!" % missing)


func _update_coins_ui() -> void:
	%CoinsLabel.text = "%d CRYO" % GarageProfile.get_coins(_profile)


func _show_toast(msg: String) -> void:
	%ToastLabel.text = msg
	%ToastPill.visible = true
	_toast_timer = 2.6


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _on_open_garage_pressed() -> void:
	get_tree().change_scene_to_file(GARAGE_SCENE)
