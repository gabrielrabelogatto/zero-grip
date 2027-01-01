class_name MapRouletteOverlay
extends ColorRect

## Animated CS:GO / Mario Kart-style horizontal map roulette overlay for VS BOTS matches.

signal roulette_finished(scene_path: String)
signal roulette_cancelled()

const CARD_WIDTH: float = 220.0
const CARD_HEIGHT: float = 186.0
const CARD_GAP: float = 14.0
const STRIDE: float = CARD_WIDTH + CARD_GAP
const TOTAL_SLOTS: int = 36
const WINNER_INDEX: int = 28

var _tracks: Array[Dictionary] = []
var _chosen_track: Dictionary = {}
var _spinning: bool = false
var _spin_tween: Tween
var _last_tick_idx: int = -1
var _reel_cards: Array[PanelContainer] = []

@onready var _modal_card: PanelContainer = %RouletteCard
@onready var _diff_badge: Label = %DiffBadgeLabel
@onready var _status_label: Label = %RouletteStatusLabel
@onready var _viewport_clip: Control = %ReelViewport
@onready var _reel_hbox: HBoxContainer = %ReelHBox
@onready var _center_needle: ColorRect = %CenterNeedle
@onready var _btn_skip: Button = %BtnSkipRoulette
@onready var _btn_cancel: Button = %BtnCancelRoulette


func _ready() -> void:
	visible = false
	_btn_skip.pressed.connect(_on_skip_pressed)
	_btn_cancel.pressed.connect(_on_cancel_pressed)


func start_roulette(tracks: Array[Dictionary], difficulty_id: String) -> void:
	if tracks.is_empty():
		return
	_tracks = tracks
	_spinning = true
	_last_tick_idx = -1

	if _spin_tween != null and _spin_tween.is_valid():
		_spin_tween.kill()

	# Pick winning track uniformly at random
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	var win_idx: int = rng.randi_range(0, _tracks.size() - 1)
	_chosen_track = _tracks[win_idx]

	# Configure difficulty badge styling
	match difficulty_id:
		"rookie", "easy":
			_diff_badge.text = "VS EASY BOTS"
			_diff_badge.add_theme_color_override("font_color", Color(0.24, 0.96, 0.58, 1.0))
		"ace", "hard":
			_diff_badge.text = "VS HARD BOTS"
			_diff_badge.add_theme_color_override("font_color", Color(1.0, 0.34, 0.28, 1.0))
		_:
			_diff_badge.text = "VS MEDIUM BOTS"
			_diff_badge.add_theme_color_override("font_color", Color(0.24, 0.90, 1.0, 1.0))

	_status_label.text = "ROLLING RANDOM ARENA..."
	_status_label.add_theme_color_override("font_color", Color(0.86, 0.94, 1.0, 1.0))
	_btn_skip.disabled = false
	_btn_cancel.disabled = false

	_build_reel(rng)
	visible = true

	# Pop-in modal animation
	_modal_card.pivot_offset = _modal_card.size * 0.5
	_modal_card.scale = Vector2(0.92, 0.92)
	var pop_tw: Tween = create_tween()
	pop_tw.tween_property(_modal_card, "scale", Vector2(1.0, 1.0), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Compute start & target X so WINNER_INDEX lands dead-center in ReelViewport
	var vp_w: float = _viewport_clip.size.x if _viewport_clip.size.x > 100.0 else 820.0
	var center_x: float = vp_w * 0.5
	var start_x: float = center_x - (2.0 * STRIDE + CARD_WIDTH * 0.5)
	var target_x: float = center_x - (float(WINNER_INDEX) * STRIDE + CARD_WIDTH * 0.5)
	var jitter: float = rng.randf_range(-CARD_WIDTH * 0.24, CARD_WIDTH * 0.24)

	_reel_hbox.position.x = start_x

	_spin_tween = create_tween()
	_spin_tween.tween_property(_reel_hbox, "position:x", target_x + jitter, 3.45).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_spin_tween.tween_property(_reel_hbox, "position:x", target_x, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_spin_tween.tween_callback(_on_roulette_landed)


func _process(_delta: float) -> void:
	if not visible or not _spinning:
		return
	var vp_w: float = _viewport_clip.size.x if _viewport_clip.size.x > 100.0 else 820.0
	var center_x: float = vp_w * 0.5
	var cur_idx: int = int(floor((center_x - _reel_hbox.position.x) / STRIDE))
	if cur_idx != _last_tick_idx and cur_idx >= 0 and cur_idx < _reel_cards.size():
		_last_tick_idx = cur_idx
		# Subtle pulse on center needle as each track card passes
		_center_needle.modulate = Color(1.0, 0.96, 0.65, 1.0)
		var ntw: Tween = create_tween()
		ntw.tween_property(_center_needle, "modulate", Color(1.0, 0.82, 0.18, 0.92), 0.08)


func _build_reel(rng: RandomNumberGenerator) -> void:
	for c in _reel_hbox.get_children():
		c.queue_free()
	_reel_cards.clear()

	var last_id: String = ""
	for i in range(TOTAL_SLOTS):
		var entry: Dictionary
		if i == WINNER_INDEX:
			entry = _chosen_track
		else:
			entry = _tracks[rng.randi_range(0, _tracks.size() - 1)]
			if str(entry.get("id", "")) == last_id and _tracks.size() > 1:
				entry = _tracks[(rng.randi_range(0, _tracks.size() - 1) + 1) % _tracks.size()]
		last_id = str(entry.get("id", ""))
		var card: PanelContainer = _create_reel_card(entry)
		_reel_hbox.add_child(card)
		_reel_cards.append(card)


func _create_reel_card(entry: Dictionary) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.09, 0.18, 0.96)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 3
	sb.border_color = entry.get("accent", Color(0.22, 0.86, 1.0)) as Color
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(6.0)
	panel.add_theme_stylebox_override("panel", sb)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	var img_rect: TextureRect = TextureRect.new()
	img_rect.custom_minimum_size = Vector2(0, 118)
	img_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var img_path: String = str(entry.get("image", ""))
	if not img_path.is_empty() and ResourceLoader.exists(img_path):
		img_rect.texture = load(img_path) as Texture2D
	vbox.add_child(img_rect)

	var name_lbl: Label = Label.new()
	name_lbl.text = str(entry.get("name", "TRACK"))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0, 1.0))
	vbox.add_child(name_lbl)

	var tier_lbl: Label = Label.new()
	tier_lbl.text = str(entry.get("tier", "CIRCUIT"))
	tier_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tier_lbl.add_theme_font_size_override("font_size", 10)
	tier_lbl.add_theme_color_override("font_color", entry.get("accent", Color(0.45, 0.88, 1.0)) as Color)
	vbox.add_child(tier_lbl)

	return panel


func _on_roulette_landed() -> void:
	_spinning = false
	_btn_cancel.disabled = true
	var track_name: String = str(_chosen_track.get("name", "ARENA"))
	_status_label.text = "ARENA LOCKED: %s  •  LAUNCHING..." % track_name
	_status_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.22, 1.0))

	if WINNER_INDEX < _reel_cards.size():
		var win_card: PanelContainer = _reel_cards[WINNER_INDEX]
		var win_sb: StyleBoxFlat = StyleBoxFlat.new()
		win_sb.bg_color = Color(0.14, 0.22, 0.34, 1.0)
		win_sb.set_border_width_all(3)
		win_sb.border_color = Color(1.0, 0.86, 0.18, 1.0)
		win_sb.set_corner_radius_all(10)
		win_sb.set_content_margin_all(6.0)
		win_card.add_theme_stylebox_override("panel", win_sb)
		win_card.pivot_offset = win_card.size * 0.5
		var wtw: Tween = create_tween()
		wtw.tween_property(win_card, "scale", Vector2(1.07, 1.07), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_spin_tween = create_tween()
	_spin_tween.tween_interval(1.15)
	_spin_tween.tween_callback(_launch_chosen_track)


func _launch_chosen_track() -> void:
	var scene_path: String = str(_chosen_track.get("scene", ""))
	if not scene_path.is_empty():
		roulette_finished.emit(scene_path)


func _on_skip_pressed() -> void:
	if _spin_tween != null and _spin_tween.is_valid():
		_spin_tween.kill()
	_spinning = false
	_launch_chosen_track()


func _on_cancel_pressed() -> void:
	if _spin_tween != null and _spin_tween.is_valid():
		_spin_tween.kill()
	_spinning = false
	visible = false
	roulette_cancelled.emit()
