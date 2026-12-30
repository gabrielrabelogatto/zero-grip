class_name TrackSelectMenu
extends Control

## Main Beta Track Selector for Zero Grip. Displays saved PBs and medal targets.

const TRACKS: Array[Dictionary] = [
	{
		"id": "glacier_circuit",
		"name": "GLACIER CIRCUIT",
		"tag": "BEGINNER  |  HIGH-SPEED ALPINE LAKE",
		"scene": "res://scenes/tracks/glacier_circuit.tscn",
		"data": "res://resources/tracks/glacier_circuit.tres",
		"button": "%BtnGlacier",
		"pb_label": "%PBGlacier",
	},
	{
		"id": "frostbite_canyon",
		"name": "FROSTBITE CANYON",
		"tag": "INTERMEDIATE  |  TECHNICAL GORGE & HAIRPINS",
		"scene": "res://scenes/tracks/frostbite_canyon.tscn",
		"data": "res://resources/tracks/frostbite_canyon.tres",
		"button": "%BtnCanyon",
		"pb_label": "%PBCanyon",
	},
	{
		"id": "cryo_test_oval",
		"name": "CRYO TEST OVAL",
		"tag": "TRAINING  |  ALL 5 SURFACES & JUMP RAMP",
		"scene": "res://scenes/tracks/cryo_test_oval.tscn",
		"data": "res://resources/tracks/cryo_test_oval.tres",
		"button": "%BtnOval",
		"pb_label": "%PBOval",
	},
]


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for entry in TRACKS:
		var btn: Button = get_node_or_null(entry["button"]) as Button
		var pb_lbl: Label = get_node_or_null(entry["pb_label"]) as Label
		var scene_path: String = entry["scene"]
		if btn != null:
			btn.pressed.connect(func() -> void: get_tree().change_scene_to_file(scene_path))
		if pb_lbl != null:
			pb_lbl.text = _build_pb_summary(entry["id"], entry["data"])

	var quit_btn: Button = get_node_or_null("%BtnQuit") as Button
	if quit_btn != null:
		quit_btn.pressed.connect(func() -> void: get_tree().quit())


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
