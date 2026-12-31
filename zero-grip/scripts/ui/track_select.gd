class_name TrackSelectMenu
extends Control

## Main Beta Track Selector + Championship Cup + Quick Garage for Zero Grip.

const TRACKS: Array[Dictionary] = [
	{
		"id": "glacier_circuit",
		"name": "GLACIER CIRCUIT",
		"scene": "res://scenes/tracks/glacier_circuit.tscn",
		"data": "res://resources/tracks/glacier_circuit.tres",
		"button": "%BtnGlacier",
		"pb_label": "%PBGlacier",
	},
	{
		"id": "frostbite_canyon",
		"name": "FROSTBITE CANYON",
		"scene": "res://scenes/tracks/frostbite_canyon.tscn",
		"data": "res://resources/tracks/frostbite_canyon.tres",
		"button": "%BtnCanyon",
		"pb_label": "%PBCanyon",
	},
	{
		"id": "aurora_peak",
		"name": "AURORA PEAK",
		"scene": "res://scenes/tracks/aurora_peak.tscn",
		"data": "res://resources/tracks/aurora_peak.tres",
		"button": "%BtnAurora",
		"pb_label": "%PBAurora",
	},
	{
		"id": "subzero_citadel",
		"name": "SUBZERO CITADEL",
		"scene": "res://scenes/tracks/subzero_citadel.tscn",
		"data": "res://resources/tracks/subzero_citadel.tres",
		"button": "%BtnCitadel",
		"pb_label": "%PBCitadel",
	},
	{
		"id": "cryo_test_oval",
		"name": "CRYO TEST OVAL",
		"scene": "res://scenes/tracks/cryo_test_oval.tscn",
		"data": "res://resources/tracks/cryo_test_oval.tres",
		"button": "%BtnOval",
		"pb_label": "%PBOval",
	},
]

var _profile: Dictionary = {}

@onready var _btn_mode: Button = %BtnMode
@onready var _btn_diff: Button = %BtnDifficulty
@onready var _btn_chassis: Button = %BtnChassis
@onready var _btn_paint: Button = %BtnPaint
@onready var _btn_cup: Button = %BtnStartCup


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	CupState.cancel_cup()
	_profile = GarageProfile.load_profile()

	if _btn_mode != null:
		_btn_mode.pressed.connect(_on_toggle_mode)
	if _btn_diff != null:
		_btn_diff.pressed.connect(_on_cycle_difficulty)
	if _btn_chassis != null:
		_btn_chassis.pressed.connect(_on_cycle_chassis)
	if _btn_paint != null:
		_btn_paint.pressed.connect(_on_cycle_paint)
	if _btn_cup != null:
		_btn_cup.pressed.connect(_on_start_cup)
	_refresh_garage_buttons()

	for entry in TRACKS:
		var btn: Button = get_node_or_null(entry["button"]) as Button
		var pb_lbl: Label = get_node_or_null(entry["pb_label"]) as Label
		var scene_path: String = entry["scene"]
		if btn != null:
			btn.pressed.connect(func() -> void:
				CupState.cancel_cup()
				GarageProfile.save_profile(_profile)
				get_tree().change_scene_to_file(scene_path)
			)
		if pb_lbl != null:
			pb_lbl.text = _build_pb_summary(entry["id"], entry["data"])

	var quit_btn: Button = get_node_or_null("%BtnQuit") as Button
	if quit_btn != null:
		quit_btn.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn"))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")


func _on_start_cup() -> void:
	GarageProfile.save_profile(_profile)
	var first_scene: String = CupState.start_cup()
	get_tree().change_scene_to_file(first_scene)


func _on_toggle_mode() -> void:
	_profile["race_mode"] = "time_trial" if str(_profile["race_mode"]) == "versus_ai" else "versus_ai"
	GarageProfile.save_profile(_profile)
	_refresh_garage_buttons()


func _on_cycle_difficulty() -> void:
	var cur: String = str(_profile["ai_difficulty"])
	var idx: int = GarageProfile.DIFFICULTIES.find(cur)
	_profile["ai_difficulty"] = GarageProfile.DIFFICULTIES[(idx + 1) % GarageProfile.DIFFICULTIES.size()]
	GarageProfile.save_profile(_profile)
	_refresh_garage_buttons()


func _on_cycle_chassis() -> void:
	var cur: String = str(_profile["sled_model"])
	var idx: int = GarageProfile.MODEL_ORDER.find(cur)
	_profile["sled_model"] = GarageProfile.MODEL_ORDER[(idx + 1) % GarageProfile.MODEL_ORDER.size()]
	GarageProfile.save_profile(_profile)
	_refresh_garage_buttons()


func _on_cycle_paint() -> void:
	var cur: String = str(_profile["paint_id"])
	var idx: int = GarageProfile.PAINT_ORDER.find(cur)
	_profile["paint_id"] = GarageProfile.PAINT_ORDER[(idx + 1) % GarageProfile.PAINT_ORDER.size()]
	GarageProfile.save_profile(_profile)
	_refresh_garage_buttons()


func _refresh_garage_buttons() -> void:
	var is_vs: bool = str(_profile["race_mode"]) == "versus_ai"
	if _btn_mode != null:
		_btn_mode.text = "MODE: VERSUS AI (4)" if is_vs else "MODE: TIME TRIAL"
	if _btn_diff != null:
		_btn_diff.disabled = not is_vs
		_btn_diff.text = "AI: %s" % str(_profile["ai_difficulty"]).to_upper()
	if _btn_chassis != null:
		var m_key: String = str(_profile["sled_model"])
		var m_lbl: String = GarageProfile.MODELS[m_key]["label"] if GarageProfile.MODELS.has(m_key) else "AERO-SLED V1"
		_btn_chassis.text = "SLED: %s" % m_lbl
	if _btn_paint != null:
		var p_key: String = str(_profile["paint_id"])
		var p_info: Dictionary = GarageProfile.PAINTS[p_key] if GarageProfile.PAINTS.has(p_key) else GarageProfile.PAINTS["arctic_cyan"]
		_btn_paint.text = "PAINT: %s" % str(p_info["label"])
		_btn_paint.modulate = p_info["neon"]


func _build_pb_summary(track_id: String, data_path: String) -> String:
	var td: TrackData = load(data_path) as TrackData
	var gold_str: String = RaceManager.format_time(td.gold_time) if td != null else "--:--.---"
	var author_str: String = RaceManager.format_time(td.author_time) if td != null else "--:--.---"
	var pb_time: float = _read_saved_pb(track_id)
	if is_inf(pb_time):
		return "PB: --:--.---   |   GOLD: %s   |   AUTHOR: %s" % [gold_str, author_str]
	var medal: String = td.evaluate_medal(pb_time) if td != null else "NONE"
	return "PB: %s (%s)   |   GOLD: %s   |   AUTHOR: %s" % [RaceManager.format_time(pb_time), medal, gold_str, author_str]


func _read_saved_pb(track_id: String) -> float:
	var path: String = "user://ghosts/%s.json" % track_id
	if not FileAccess.file_exists(path):
		return INF
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return INF
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY and (parsed as Dictionary).has("total_time"):
		return float((parsed as Dictionary)["total_time"])
	return INF
