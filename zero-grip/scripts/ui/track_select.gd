class_name TrackSelectMenu
extends Control

## Clean AAA Play Menu: 3 visual VS BOTS mode cards (Easy / Medium / Hard) + Animated Map Roulette.

const TRACKS: Array[Dictionary] = [
	{
		"id": "glacier_circuit",
		"name": "GLACIER CIRCUIT",
		"tier": "BEGINNER",
		"accent": Color(0.28, 0.88, 1.0),
		"image": "res://assets/ui/maps/glacier_circuit.png",
		"scene": "res://scenes/tracks/glacier_circuit.tscn",
		"data": "res://resources/tracks/glacier_circuit.tres",
	},
	{
		"id": "frostbite_canyon",
		"name": "FROSTBITE CANYON",
		"tier": "INTERMEDIATE",
		"accent": Color(1.0, 0.60, 0.28),
		"image": "res://assets/ui/maps/frostbite_canyon.png",
		"scene": "res://scenes/tracks/frostbite_canyon.tscn",
		"data": "res://resources/tracks/frostbite_canyon.tres",
	},
	{
		"id": "aurora_peak",
		"name": "AURORA PEAK",
		"tier": "ADVANCED",
		"accent": Color(0.28, 1.0, 0.70),
		"image": "res://assets/ui/maps/aurora_peak.png",
		"scene": "res://scenes/tracks/aurora_peak.tscn",
		"data": "res://resources/tracks/aurora_peak.tres",
	},
	{
		"id": "subzero_citadel",
		"name": "SUBZERO CITADEL",
		"tier": "EXPERT",
		"accent": Color(0.82, 0.36, 1.0),
		"image": "res://assets/ui/maps/subzero_citadel.png",
		"scene": "res://scenes/tracks/subzero_citadel.tscn",
		"data": "res://resources/tracks/subzero_citadel.tres",
	},
	{
		"id": "cryo_test_oval",
		"name": "CRYO TEST OVAL",
		"tier": "TRAINING",
		"accent": Color(0.24, 0.90, 1.0),
		"image": "res://assets/ui/maps/cryo_test_oval.png",
		"scene": "res://scenes/tracks/cryo_test_oval.tscn",
		"data": "res://resources/tracks/cryo_test_oval.tres",
	},
]

var _profile: Dictionary = {}

@onready var _card_easy: PanelContainer = %CardEasy
@onready var _card_medium: PanelContainer = %CardMedium
@onready var _card_hard: PanelContainer = %CardHard
@onready var _btn_bots_easy: Button = %BtnBotsEasy
@onready var _btn_bots_medium: Button = %BtnBotsMedium
@onready var _btn_bots_hard: Button = %BtnBotsHard
@onready var _btn_cup: Button = %BtnStartCup
@onready var _btn_quit: Button = %BtnQuit
@onready var _roulette: MapRouletteOverlay = %MapRouletteOverlay


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	CupState.cancel_cup()
	_profile = GarageProfile.load_profile()

	_bind_mode_card(_card_easy, _btn_bots_easy, "rookie")
	_bind_mode_card(_card_medium, _btn_bots_medium, "pro")
	_bind_mode_card(_card_hard, _btn_bots_hard, "ace")

	if _roulette != null:
		_roulette.roulette_finished.connect(_on_roulette_finished)
	if _btn_cup != null:
		_btn_cup.pressed.connect(_on_start_cup)
	if _btn_quit != null:
		_btn_quit.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn"))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _roulette != null and _roulette.visible:
			_roulette.visible = false
			get_viewport().set_input_as_handled()
			return
		get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")


func _bind_mode_card(card: PanelContainer, btn: Button, difficulty_id: String) -> void:
	if btn == null:
		return
	btn.pressed.connect(func() -> void: _start_bot_roulette(difficulty_id))
	if card == null:
		return
	btn.mouse_entered.connect(func() -> void: _animate_card_scale(card, 1.035))
	btn.mouse_exited.connect(func() -> void: _animate_card_scale(card, 1.0))
	btn.focus_entered.connect(func() -> void: _animate_card_scale(card, 1.035))
	btn.focus_exited.connect(func() -> void: _animate_card_scale(card, 1.0))


func _animate_card_scale(card: PanelContainer, target: float) -> void:
	card.pivot_offset = card.size * 0.5
	var tw: Tween = create_tween()
	tw.tween_property(card, "scale", Vector2(target, target), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _start_bot_roulette(difficulty_id: String) -> void:
	CupState.cancel_cup()
	_profile["race_mode"] = "versus_ai"
	_profile["ai_difficulty"] = difficulty_id
	GarageProfile.save_profile(_profile)
	if _roulette != null:
		_roulette.start_roulette(TRACKS, difficulty_id)


func _on_roulette_finished(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)


func _on_start_cup() -> void:
	GarageProfile.save_profile(_profile)
	var first_scene: String = CupState.start_cup()
	get_tree().change_scene_to_file(first_scene)
