class_name RaceManager
extends Node

## Manages competitive race flow: 3-2-1 countdown + Perfect Start launch window,
## sequential checkpoints, lap counting, split deltas, medals, Ghost Time Trial,
## and 4-racer Versus AI races with live position tracking.

enum State { COUNTDOWN, RACING, FINISHED }

signal countdown_tick(seconds_left: int)
signal race_started(launch_result: String)
signal checkpoint_split(delta_sec: float, checkpoint_index: int)
signal lap_completed(lap_number: int, lap_time: float)
signal race_finished(total_time: float, best_lap: float, medal: String, is_new_pb: bool)

@export var track_data: TrackData
@export var racer_path: NodePath
@export var ghost_system_path: NodePath
@export var checkpoints_root_path: NodePath
@export var countdown_duration: float = 3.0

const LAUNCH_GREEN_MIN: float = 68.0
const LAUNCH_GREEN_MAX: float = 88.0
const LAUNCH_OVERREV: float = 92.0
const AI_SLED_SCENE: PackedScene = preload("res://scenes/racers/ai_sled.tscn")

const AI_ROSTER: Array[Dictionary] = [
	{"name": "KAI", "paint": "solar_flare", "lane": -4.5, "skill_delta": 0.03, "grid": Vector3(-4.2, 0.0, -5.5)},
	{"name": "NOVA", "paint": "zero_violet", "lane": 0.0, "skill_delta": 0.00, "grid": Vector3(4.2, 0.0, -5.5)},
	{"name": "VEX", "paint": "crimson_ice", "lane": 4.5, "skill_delta": -0.04, "grid": Vector3(-4.2, 0.0, -1.2)},
]

var state: State = State.COUNTDOWN
var race_mode: String = "versus_ai"
var ai_difficulty: String = "pro"
var countdown_remaining: float = 3.0
var launch_rpm: float = 0.0
var race_time: float = 0.0
var current_lap: int = 1
var current_lap_start: float = 0.0
var best_lap_time: float = INF
var last_medal: String = "NONE"
var last_is_new_pb: bool = false
var last_launch_text: String = ""
var last_split_delta: float = NAN
var split_flash_timer: float = 0.0
var launch_flash_timer: float = 0.0
var player_position: int = 1
var total_racers: int = 1

var _racer: RacerController
var _ghost: GhostSystem
var _ai_racers: Array[RacerController] = []
var _checkpoints_by_idx: Dictionary = {}
var _checkpoint_count: int = 0
var _racer_progress: Dictionary = {}
var _current_splits: Array[float] = []
var _last_whole_second: int = 4


func _ready() -> void:
	if track_data == null:
		track_data = TrackData.new()
	if not racer_path.is_empty():
		_racer = get_node_or_null(racer_path) as RacerController
	if not ghost_system_path.is_empty():
		_ghost = get_node_or_null(ghost_system_path) as GhostSystem

	var prof: Dictionary = GarageProfile.load_profile()
	race_mode = "versus_ai" if CupState.is_cup_active else str(prof["race_mode"])
	ai_difficulty = str(prof["ai_difficulty"])

	if _racer != null:
		_racer.reset_requested.connect(restart_race)

	_wire_checkpoints()

	if _ghost != null:
		_ghost.load_pb(track_data.track_id)

	call_deferred("_initialize_race")


func _initialize_race() -> void:
	if race_mode == "versus_ai":
		_spawn_ai_rivals()
	restart_race()


func _wire_checkpoints() -> void:
	var cp_root: Node = get_node_or_null(checkpoints_root_path)
	if cp_root == null:
		return
	var zones: Array[CheckpointZone] = []
	for child in cp_root.get_children():
		if child is CheckpointZone:
			var cz: CheckpointZone = child as CheckpointZone
			zones.append(cz)
			_checkpoints_by_idx[cz.checkpoint_index] = cz
	_checkpoint_count = zones.size()
	for z in zones:
		z.racer_entered.connect(_on_checkpoint_entered)


func _spawn_ai_rivals() -> void:
	if _racer == null or AI_SLED_SCENE == null:
		return
	var parent_node: Node = get_parent()
	if parent_node == null:
		return

	var base_skill: float = GarageProfile.get_difficulty_scale(ai_difficulty)
	var base_waypoints: Array[Vector3] = _build_track_waypoints(false)
	var shortcut_waypoints: Array[Vector3] = _build_track_waypoints(true)

	for i in range(AI_ROSTER.size()):
		var info: Dictionary = AI_ROSTER[i]
		var ai_racer: RacerController = AI_SLED_SCENE.instantiate() as RacerController
		if ai_racer == null:
			continue
		ai_racer.name = "AISled_%s" % str(info["name"])
		ai_racer.racer_name = str(info["name"])
		ai_racer.is_player = false
		var offset: Vector3 = info["grid"]
		var xform: Transform3D = _racer.global_transform
		xform.origin += xform.basis * offset
		parent_node.add_child(ai_racer)
		if not ai_racer.is_inside_tree():
			continue
		ai_racer.global_transform = xform
		ai_racer.spawn_transform = xform

		GarageProfile.apply_cosmetics(ai_racer, "rival", str(info["paint"]))
		var tag: Label3D = ai_racer.get_node_or_null("NameTag") as Label3D
		if tag != null:
			tag.text = str(info["name"])

		var provider: AIInputProvider = ai_racer.get_node_or_null("AIInputProvider") as AIInputProvider
		if provider != null:
			provider.skill_scale = clampf(base_skill + float(info["skill_delta"]), 0.78, 1.08)
			provider.lane_offset = float(info["lane"])
			provider.waypoints = shortcut_waypoints if i == 1 else base_waypoints

		_ai_racers.append(ai_racer)

	total_racers = 1 + _ai_racers.size()


func _build_track_waypoints(use_shortcut: bool) -> Array[Vector3]:
	var tid: String = track_data.track_id if track_data != null else ""
	if tid == "glacier_circuit":
		if use_shortcut:
			return [
				Vector3(108, 0, -46),
				Vector3(108, 0, -82),
				Vector3(0, 0, -82),
				Vector3(-108, 0, -82),
				Vector3(-108, 0, 42),
				Vector3(-108, 0, 118),
				Vector3(0, 0, 118),
				Vector3(108, 0, 118),
				Vector3(108, 0, 0),
			]
		return [
			Vector3(108, 0, -46),
			Vector3(108, 0, -134),
			Vector3(0, 0, -134),
			Vector3(-108, 0, -134),
			Vector3(-108, 0, 42),
			Vector3(-108, 0, 118),
			Vector3(0, 0, 118),
			Vector3(108, 0, 118),
			Vector3(108, 0, 0),
		]
	if tid == "frostbite_canyon":
		return [
			Vector3(95, 0, -20),
			Vector3(82, 0, -52),
			Vector3(95, 0, -104),
			Vector3(0, 0, -104),
			Vector3(-102, 0, -104),
			Vector3(-102, 0, -34),
			Vector3(-102, 0, 34),
			Vector3(-102, 0, 104),
			Vector3(0, 0, 104),
			Vector3(95, 0, 104),
			Vector3(95, 0, 10),
		]
	if tid == "aurora_peak":
		return [
			Vector3(118, 0, -32),
			Vector3(118, 0, -56),
			Vector3(118, 0, -118),
			Vector3(0, 0, -118),
			Vector3(-118, 0, -118),
			Vector3(-118, 0, -16),
			Vector3(-118, 0, 46),
			Vector3(-118, 0, 118),
			Vector3(0, 0, 118),
			Vector3(118, 0, 118),
			Vector3(118, 0, 10),
		]
	if tid == "subzero_citadel":
		return [
			Vector3(116, 0, -26),
			Vector3(106, 0, -56),
			Vector3(116, 0, -124),
			Vector3(0, 0, -124),
			Vector3(-122, 0, -124),
			Vector3(-122, 0, -16),
			Vector3(-122, 0, 64),
			Vector3(-122, 0, 132),
			Vector3(0, 0, 132),
			Vector3(116, 0, 132),
			Vector3(116, 0, 12),
		]
	if tid == "cryo_test_oval":
		return [
			Vector3(78, 0, -32),
			Vector3(78, 0, -92),
			Vector3(0, 0, -92),
			Vector3(-78, 0, -92),
			Vector3(-78, 0, -18),
			Vector3(-78, 0, 92),
			Vector3(0, 0, 92),
			Vector3(78, 0, 92),
			Vector3(78, 0, 0),
		]

	# Generic fallback derived from ordered checkpoints
	var pts: Array[Vector3] = []
	for idx in range(1, _checkpoint_count):
		if _checkpoints_by_idx.has(idx):
			pts.append((_checkpoints_by_idx[idx] as Node3D).global_position)
	if _checkpoints_by_idx.has(0):
		pts.append((_checkpoints_by_idx[0] as Node3D).global_position)
	return pts


func restart_race() -> void:
	state = State.COUNTDOWN
	countdown_remaining = countdown_duration
	_last_whole_second = int(ceil(countdown_duration)) + 1
	launch_rpm = 0.0
	race_time = 0.0
	current_lap = 1
	current_lap_start = 0.0
	best_lap_time = INF
	_current_splits.clear()
	last_split_delta = NAN
	split_flash_timer = 0.0
	last_launch_text = ""
	launch_flash_timer = 0.0
	total_racers = 1 + _ai_racers.size()
	player_position = total_racers

	_racer_progress.clear()
	var start_next_cp: int = 1 if _checkpoint_count > 1 else 0

	if _racer != null:
		_racer.respawn()
		_racer.controls_locked = true
		_racer_progress[_racer] = {"lap": 1, "next_cp": start_next_cp, "cp_passed": 0, "finished": false, "finish_time": INF}

	for ai in _ai_racers:
		ai.respawn()
		ai.controls_locked = true
		var prov: AIInputProvider = ai.get_node_or_null("AIInputProvider") as AIInputProvider
		if prov != null:
			prov.reset_navigation()
		_racer_progress[ai] = {"lap": 1, "next_cp": start_next_cp, "cp_passed": 0, "finished": false, "finish_time": INF}

	if _ghost != null:
		_ghost.stop_run()


func _physics_process(delta: float) -> void:
	if split_flash_timer > 0.0:
		split_flash_timer = maxf(0.0, split_flash_timer - delta)
	if launch_flash_timer > 0.0:
		launch_flash_timer = maxf(0.0, launch_flash_timer - delta)

	match state:
		State.COUNTDOWN:
			_process_countdown(delta)
		State.RACING:
			race_time += delta
			if _ghost != null and _racer != null:
				_ghost.step_run(race_time, delta, _racer)
			if total_racers > 1:
				_update_live_positions()
		State.FINISHED:
			pass


func _process_countdown(delta: float) -> void:
	countdown_remaining -= delta
	var whole: int = int(ceil(maxf(0.0, countdown_remaining)))
	if whole < _last_whole_second and whole > 0:
		_last_whole_second = whole
		countdown_tick.emit(whole)

	# Launch RPM minigame for Perfect Start
	if _racer != null:
		var throttle: float = _racer.current_input.throttle
		if throttle > 0.1:
			launch_rpm = minf(100.0, launch_rpm + throttle * 62.0 * delta)
		else:
			launch_rpm = maxf(0.0, launch_rpm - 48.0 * delta)

	if countdown_remaining <= 0.0:
		_begin_race()


func _begin_race() -> void:
	state = State.RACING
	race_time = 0.0
	current_lap_start = 0.0

	var launch_result: String = "GO!"
	if _racer != null:
		_racer.controls_locked = false
		if launch_rpm >= LAUNCH_GREEN_MIN and launch_rpm <= LAUNCH_GREEN_MAX:
			_racer.apply_launch_boost(true)
			launch_result = "PERFECT START!"
		elif launch_rpm >= LAUNCH_OVERREV:
			_racer.apply_launch_boost(false)
			launch_result = "ICE SPIN!"

	for i in range(_ai_racers.size()):
		var ai: RacerController = _ai_racers[i]
		ai.controls_locked = false
		if i == 0 and ai_difficulty == "ace":
			ai.apply_launch_boost(true)

	last_launch_text = launch_result
	launch_flash_timer = 1.35
	race_started.emit(launch_result)

	if _ghost != null and _racer != null:
		_ghost.start_run(_racer)


func _on_checkpoint_entered(racer: RacerController, cp_index: int) -> void:
	if state != State.RACING:
		return
	if not _racer_progress.has(racer):
		return

	var prog: Dictionary = _racer_progress[racer]
	if bool(prog["finished"]):
		return
	if cp_index != int(prog["next_cp"]):
		return

	prog["cp_passed"] = int(prog["cp_passed"]) + 1
	var total_laps: int = track_data.total_laps if track_data != null else 3

	if racer == _racer:
		var split_idx: int = _current_splits.size()
		_current_splits.append(race_time)
		if _ghost != null:
			last_split_delta = _ghost.get_split_delta(split_idx, race_time)
		else:
			last_split_delta = NAN
		split_flash_timer = 2.0
		checkpoint_split.emit(last_split_delta, cp_index)

	if cp_index == 0:
		var lap_num: int = int(prog["lap"])
		if racer == _racer:
			var lap_time: float = race_time - current_lap_start
			best_lap_time = minf(best_lap_time, lap_time)
			lap_completed.emit(current_lap, lap_time)

		if lap_num >= total_laps:
			prog["finished"] = true
			prog["finish_time"] = race_time
			if racer == _racer:
				_update_live_positions()
				_finish_race()
			return

		prog["lap"] = lap_num + 1
		prog["next_cp"] = 1 if _checkpoint_count > 1 else 0
		if racer == _racer:
			current_lap = lap_num + 1
			current_lap_start = race_time
	else:
		prog["next_cp"] = (cp_index + 1) % _checkpoint_count


func _update_live_positions() -> void:
	if _racer == null or not _racer_progress.has(_racer):
		return
	var player_score: float = _compute_racer_score(_racer)
	var pos: int = 1
	for ai in _ai_racers:
		if _racer_progress.has(ai):
			if _compute_racer_score(ai) > player_score:
				pos += 1
	player_position = pos


func _compute_racer_score(racer: RacerController) -> float:
	if racer == null or not is_instance_valid(racer):
		return 0.0
	var prog: Dictionary = _racer_progress[racer]
	if bool(prog["finished"]):
		return 1_000_000.0 - float(prog["finish_time"])
	var cp_score: float = float(int(prog["cp_passed"])) * 1000.0
	if not racer.is_inside_tree():
		return cp_score
	var next_cp: int = int(prog["next_cp"])
	if _checkpoints_by_idx.has(next_cp):
		var cp_node: Node3D = _checkpoints_by_idx[next_cp] as Node3D
		if cp_node != null and cp_node.is_inside_tree():
			var dist: float = racer.global_position.distance_to(cp_node.global_position)
			return cp_score + maxf(0.0, 500.0 - dist)
	return cp_score


func _finish_race() -> void:
	state = State.FINISHED
	last_medal = track_data.evaluate_medal(race_time)
	if _ghost != null and _racer != null:
		last_is_new_pb = _ghost.finish_run(race_time, _current_splits, _racer)
	else:
		last_is_new_pb = false
	var coin_reward: int = 80
	if total_racers > 1:
		match player_position:
			1:
				coin_reward = 250
			2:
				coin_reward = 160
			3:
				coin_reward = 110
			_:
				coin_reward = 80
	GarageProfile.add_coins(coin_reward)
	if CupState.is_cup_active:
		CupState.record_round_results(_get_ordered_racer_names())
	race_finished.emit(race_time, best_lap_time, last_medal, last_is_new_pb)


func _get_ordered_racer_names() -> Array[String]:
	var list: Array[Dictionary] = []
	if _racer != null:
		list.append({"name": "PLAYER", "score": _compute_racer_score(_racer)})
	for ai in _ai_racers:
		list.append({"name": ai.racer_name, "score": _compute_racer_score(ai)})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))
	var names: Array[String] = []
	for item in list:
		names.append(str(item["name"]))
	return names


static func format_time(seconds: float) -> String:
	if is_inf(seconds) or is_nan(seconds) or seconds < 0.0:
		return "--:--.---"
	var mins: int = int(seconds / 60.0)
	var secs: int = int(fmod(seconds, 60.0))
	var ms: int = int(fmod(seconds * 1000.0, 1000.0))
	return "%02d:%02d.%03d" % [mins, secs, ms]


static func format_ordinal(pos: int) -> String:
	match pos:
		1:
			return "1ST"
		2:
			return "2ND"
		3:
			return "3RD"
		_:
			return "%dTH" % pos
