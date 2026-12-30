class_name RaceManager
extends Node

## Manages competitive race flow: 3-2-1 countdown + Perfect Start launch window,
## sequential checkpoints, lap counting, split deltas, medals, and Ghost Time Trial.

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

var state: State = State.COUNTDOWN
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

var _racer: RacerController
var _ghost: GhostSystem
var _checkpoint_count: int = 0
var _next_checkpoint: int = 1
var _current_splits: Array[float] = []
var _last_whole_second: int = 4


func _ready() -> void:
	if track_data == null:
		track_data = TrackData.new()
	if not racer_path.is_empty():
		_racer = get_node_or_null(racer_path) as RacerController
	if not ghost_system_path.is_empty():
		_ghost = get_node_or_null(ghost_system_path) as GhostSystem

	if _racer != null:
		_racer.reset_requested.connect(restart_race)

	_wire_checkpoints()

	if _ghost != null:
		_ghost.load_pb(track_data.track_id)

	call_deferred("restart_race")


func _wire_checkpoints() -> void:
	var cp_root: Node = get_node_or_null(checkpoints_root_path)
	if cp_root == null:
		return
	var zones: Array[CheckpointZone] = []
	for child in cp_root.get_children():
		if child is CheckpointZone:
			zones.append(child as CheckpointZone)
	_checkpoint_count = zones.size()
	for z in zones:
		z.racer_entered.connect(_on_checkpoint_entered)


func restart_race() -> void:
	state = State.COUNTDOWN
	countdown_remaining = countdown_duration
	_last_whole_second = int(ceil(countdown_duration)) + 1
	launch_rpm = 0.0
	race_time = 0.0
	current_lap = 1
	current_lap_start = 0.0
	best_lap_time = INF
	_next_checkpoint = 1 if _checkpoint_count > 1 else 0
	_current_splits.clear()
	last_split_delta = NAN
	split_flash_timer = 0.0
	last_launch_text = ""
	launch_flash_timer = 0.0

	if _racer != null:
		_racer.respawn()
		_racer.controls_locked = true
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

	last_launch_text = launch_result
	launch_flash_timer = 1.35
	race_started.emit(launch_result)

	if _ghost != null and _racer != null:
		_ghost.start_run(_racer)


func _on_checkpoint_entered(racer: RacerController, cp_index: int) -> void:
	if state != State.RACING or racer != _racer:
		return
	if cp_index != _next_checkpoint:
		return

	var split_idx: int = _current_splits.size()
	_current_splits.append(race_time)
	if _ghost != null:
		last_split_delta = _ghost.get_split_delta(split_idx, race_time)
	else:
		last_split_delta = NAN
	split_flash_timer = 2.0
	checkpoint_split.emit(last_split_delta, cp_index)

	if cp_index == 0:
		# Completed a valid lap!
		var lap_time: float = race_time - current_lap_start
		best_lap_time = minf(best_lap_time, lap_time)
		lap_completed.emit(current_lap, lap_time)

		if current_lap >= track_data.total_laps:
			_finish_race()
			return

		current_lap += 1
		current_lap_start = race_time
		_next_checkpoint = 1 if _checkpoint_count > 1 else 0
	else:
		_next_checkpoint = (cp_index + 1) % _checkpoint_count


func _finish_race() -> void:
	state = State.FINISHED
	last_medal = track_data.evaluate_medal(race_time)
	if _ghost != null and _racer != null:
		last_is_new_pb = _ghost.finish_run(race_time, _current_splits, _racer)
	else:
		last_is_new_pb = false
	race_finished.emit(race_time, best_lap_time, last_medal, last_is_new_pb)


static func format_time(seconds: float) -> String:
	if is_inf(seconds) or is_nan(seconds) or seconds < 0.0:
		return "--:--.---"
	var mins: int = int(seconds / 60.0)
	var secs: int = int(fmod(seconds, 60.0))
	var ms: int = int(fmod(seconds * 1000.0, 1000.0))
	return "%02d:%02d.%03d" % [mins, secs, ms]
