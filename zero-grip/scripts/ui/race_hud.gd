class_name RaceHUD
extends Control

## Live competitive telemetry & Time Trial HUD for Zero Grip.

@export var racer_path: NodePath
@export var race_manager_path: NodePath

var _racer: RacerController
var _race_manager: RaceManager

@onready var _speed_label: Label = %SpeedLabel
@onready var _surface_label: Label = %SurfaceLabel
@onready var _slip_label: Label = %SlipLabel
@onready var _boost_bar: ProgressBar = %BoostBar
@onready var _heat_bar: ProgressBar = %HeatBar
@onready var _carve_label: Label = %CarveTierLabel
@onready var _status_label: Label = %StatusLabel

@onready var _mode_title_label: Label = %ModeTitleLabel
@onready var _position_label: Label = %PositionLabel
@onready var _lap_label: Label = %LapLabel
@onready var _timer_label: Label = %TimerLabel
@onready var _pb_label: Label = %PBLabel
@onready var _delta_label: Label = %DeltaLabel
@onready var _countdown_box: VBoxContainer = %CountdownBox
@onready var _countdown_label: Label = %CountdownLabel
@onready var _launch_bar: ProgressBar = %LaunchRPMBar
@onready var _finish_panel: PanelContainer = %FinishPanel
@onready var _finish_title_label: Label = %FinishTitle
@onready var _finish_time_label: Label = %FinishTimeLabel
@onready var _finish_best_lap_label: Label = %FinishBestLapLabel
@onready var _finish_medal_label: Label = %FinishMedalLabel
@onready var _restart_hint_label: Label = %RestartHint


func _ready() -> void:
	if not racer_path.is_empty():
		_racer = get_node_or_null(racer_path) as RacerController
	if not race_manager_path.is_empty():
		_race_manager = get_node_or_null(race_manager_path) as RaceManager

	if _race_manager != null and _racer != null:
		var audio: RacerAudio = _racer.get_node_or_null("RacerAudio") as RacerAudio
		if audio != null:
			_race_manager.countdown_tick.connect(func(_s: int) -> void: audio.play_cue(420.0, 0.14))
			_race_manager.race_started.connect(func(_r: String) -> void: audio.play_cue(740.0, 0.25))
			_race_manager.checkpoint_split.connect(func(_d: float, _i: int) -> void: audio.play_cue(620.0, 0.12))
			_race_manager.race_finished.connect(func(_t: float, _b: float, _m: String, _pb: bool) -> void: audio.play_cue(880.0, 0.35))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		CupState.cancel_cup()
		get_tree().change_scene_to_file("res://scenes/main/track_select.tscn")
	elif event.is_action_pressed("ui_accept") and _race_manager != null and _race_manager.state == RaceManager.State.FINISHED and CupState.is_cup_active:
		var next_scene: String = CupState.advance_to_next_round()
		get_tree().change_scene_to_file(next_scene)


func _process(_delta: float) -> void:
	if _racer != null:
		_update_racer_telemetry()
	if _race_manager != null:
		_update_race_ui()


func _update_racer_telemetry() -> void:
	_speed_label.text = "%03d KM/H" % int(round(_racer.speed_kmh))
	_slip_label.text = "SLIP: %02d DEG" % int(absf(_racer.slip_angle_deg))

	if _racer.current_surface != null:
		_surface_label.text = _racer.current_surface.surface_name.to_upper()
		_surface_label.modulate = _racer.current_surface.hud_color

	_boost_bar.value = _racer.boost_meter
	_heat_bar.value = _racer.thermal_heat

	if _race_manager != null and _race_manager.launch_flash_timer > 0.0:
		_status_label.text = _race_manager.last_launch_text
		if _race_manager.last_launch_text == "PERFECT START!":
			_status_label.modulate = Color(0.15, 1.0, 0.55)
		elif _race_manager.last_launch_text == "ICE SPIN!":
			_status_label.modulate = Color(1.0, 0.30, 0.20)
		else:
			_status_label.modulate = Color(0.25, 0.92, 1.0)
	elif _racer.is_overheated:
		_status_label.text = "OVERHEAT!"
		_status_label.modulate = Color(1.0, 0.25, 0.20)
	elif _racer.snap_boost_timer > 0.0:
		_status_label.text = "SNAP BOOST!"
		_status_label.modulate = Color(0.76, 0.35, 1.0)
	elif _racer.is_boosting:
		_status_label.text = "CRYO-BOOST"
		_status_label.modulate = Color(0.15, 0.90, 1.0)
	elif _racer.is_slipstreaming:
		_status_label.text = "SLIPSTREAM!"
		_status_label.modulate = Color(0.20, 1.0, 0.72)
	else:
		_status_label.text = ""

	match _racer.carve_tier:
		1:
			_carve_label.text = "CARVE: MINI-SNAP"
			_carve_label.modulate = Color(0.25, 0.88, 1.0)
		2:
			_carve_label.text = "CARVE: HYPER-SNAP"
			_carve_label.modulate = Color(1.0, 0.60, 0.15)
		3:
			_carve_label.text = "CARVE: ZERO-SNAP!"
			_carve_label.modulate = Color(0.78, 0.32, 1.0)
		_:
			_carve_label.text = "CARVE: READY" if _racer.is_carving else ""
			_carve_label.modulate = Color(0.75, 0.85, 0.95)


func _update_race_ui() -> void:
	var is_versus: bool = _race_manager.total_racers > 1
	if CupState.is_cup_active:
		_mode_title_label.text = "BETA CUP // ROUND %d / %d" % [CupState.current_round + 1, CupState.CUP_TRACKS.size()]
	else:
		_mode_title_label.text = "ZERO GRIP // VERSUS AI" if is_versus else "ZERO GRIP // TIME TRIAL"
	_position_label.visible = is_versus
	if is_versus:
		_position_label.text = "POS %s / %d" % [RaceManager.format_ordinal(_race_manager.player_position), _race_manager.total_racers]

	var total_laps: int = _race_manager.track_data.total_laps if _race_manager.track_data != null else 3
	_lap_label.text = "LAP %d / %d" % [_race_manager.current_lap, total_laps]
	_timer_label.text = RaceManager.format_time(_race_manager.race_time)

	var ghost_sys: GhostSystem = _race_manager.get_node_or_null(_race_manager.ghost_system_path) as GhostSystem
	if ghost_sys != null and not is_inf(ghost_sys.best_total_time):
		_pb_label.text = "PB: %s" % RaceManager.format_time(ghost_sys.best_total_time)
	else:
		_pb_label.text = "PB: --:--.---"

	# Checkpoint split delta flash
	if _race_manager.split_flash_timer > 0.0 and not is_nan(_race_manager.last_split_delta):
		var d: float = _race_manager.last_split_delta
		_delta_label.visible = true
		if d <= 0.0:
			_delta_label.text = "-%.3fs" % absf(d)
			_delta_label.modulate = Color(0.18, 1.0, 0.55)
		else:
			_delta_label.text = "+%.3fs" % d
			_delta_label.modulate = Color(1.0, 0.30, 0.25)
	else:
		_delta_label.visible = false

	# Countdown + Perfect Start Launch RPM bar
	var in_countdown: bool = _race_manager.state == RaceManager.State.COUNTDOWN
	_countdown_box.visible = in_countdown
	if in_countdown:
		var secs: int = maxi(1, int(ceil(_race_manager.countdown_remaining)))
		_countdown_label.text = str(secs)
		_launch_bar.value = _race_manager.launch_rpm
		if _race_manager.launch_rpm >= RaceManager.LAUNCH_GREEN_MIN and _race_manager.launch_rpm <= RaceManager.LAUNCH_GREEN_MAX:
			_launch_bar.modulate = Color(0.20, 1.0, 0.55)
		elif _race_manager.launch_rpm >= RaceManager.LAUNCH_OVERREV:
			_launch_bar.modulate = Color(1.0, 0.28, 0.20)
		else:
			_launch_bar.modulate = Color(0.35, 0.85, 1.0)

	# Post-race Finish Summary
	var finished: bool = _race_manager.state == RaceManager.State.FINISHED
	_finish_panel.visible = finished
	if finished:
		if is_versus:
			_finish_title_label.text = "%s PLACE!" % RaceManager.format_ordinal(_race_manager.player_position)
		else:
			_finish_title_label.text = "RACE FINISHED!"
		_finish_time_label.text = "TOTAL TIME: %s" % RaceManager.format_time(_race_manager.race_time)
		if CupState.is_cup_active:
			_finish_best_lap_label.text = "CUP: %s" % CupState.format_standings_line()
			_restart_hint_label.text = "PRESS [ENTER] FOR NEXT CUP RACE" if CupState.has_next_round() else "CUP COMPLETE! PRESS [ENTER] FOR MENU"
		else:
			_finish_best_lap_label.text = "BEST LAP: %s" % RaceManager.format_time(_race_manager.best_lap_time)
			_restart_hint_label.text = "PRESS [R] TO RACE AGAIN  |  [ESC] TRACKS"
		var pb_tag: String = "  |  NEW PERSONAL BEST!" if _race_manager.last_is_new_pb else ""
		_finish_medal_label.text = "MEDAL: %s%s" % [_race_manager.last_medal, pb_tag]
