class_name GhostSystem
extends Node

## Records player runs at 25 Hz, persists Personal Best ghosts to user://ghosts/,
## and drives a translucent Ghost Sled for Time Trial racing.

@export var ghost_sled_path: NodePath
@export var sample_interval: float = 0.04  # 25 Hz

var best_total_time: float = INF
var best_splits: Array[float] = []
var best_frames: Array = []

var _recording: bool = false
var _playing: bool = false
var _sample_accum: float = 0.0
var _current_frames: Array = []
var _playback_index: int = 0
var _track_id: String = "cryo_test_oval"
var _ghost_sled: Node3D


func _ready() -> void:
	if not ghost_sled_path.is_empty():
		_ghost_sled = get_node_or_null(ghost_sled_path) as Node3D
	if _ghost_sled != null:
		_ghost_sled.visible = false


func load_pb(track_id: String) -> void:
	_track_id = track_id
	best_total_time = INF
	best_splits.clear()
	best_frames.clear()

	var path: String = _get_save_path(track_id)
	if not FileAccess.file_exists(path):
		return

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed as Dictionary
	if data.has("total_time"):
		best_total_time = float(data["total_time"])
	if data.has("splits") and data["splits"] is Array:
		for s in data["splits"]:
			best_splits.append(float(s))
	if data.has("frames") and data["frames"] is Array:
		best_frames = data["frames"]


func start_run(racer: RacerController) -> void:
	_current_frames.clear()
	_sample_accum = 0.0
	_playback_index = 0
	_recording = true
	_playing = best_frames.size() >= 2 and _ghost_sled != null
	if _ghost_sled != null:
		_ghost_sled.visible = _playing
		if _playing:
			_apply_frame(best_frames[0])
	_record_sample(0.0, racer)


func stop_run() -> void:
	_recording = false
	_playing = false
	if _ghost_sled != null:
		_ghost_sled.visible = false


func step_run(race_time: float, delta: float, racer: RacerController) -> void:
	if _recording and racer != null:
		_sample_accum += delta
		if _sample_accum >= sample_interval:
			_sample_accum -= sample_interval
			_record_sample(race_time, racer)

	if _playing and _ghost_sled != null:
		_update_playback(race_time)


func finish_run(total_time: float, splits: Array[float], racer: RacerController) -> bool:
	if _recording and racer != null:
		_record_sample(total_time, racer)
	_recording = false
	_playing = false

	if total_time < best_total_time:
		best_total_time = total_time
		best_splits = splits.duplicate()
		best_frames = _current_frames.duplicate(true)
		_save_pb(_track_id)
		return true
	return false


func get_split_delta(split_index: int, current_time: float) -> float:
	if split_index >= 0 and split_index < best_splits.size():
		return current_time - best_splits[split_index]
	return NAN


func _record_sample(t: float, racer: RacerController) -> void:
	var p: Vector3 = racer.global_position
	var yaw: float = racer.rotation.y
	_current_frames.append([
		snappedf(t, 0.001),
		snappedf(p.x, 0.01),
		snappedf(p.y, 0.01),
		snappedf(p.z, 0.01),
		snappedf(yaw, 0.002),
	])


func _update_playback(race_time: float) -> void:
	var count: int = best_frames.size()
	if count < 2:
		return

	while _playback_index < count - 2 and float(best_frames[_playback_index + 1][0]) < race_time:
		_playback_index += 1

	var a: Array = best_frames[_playback_index]
	var b: Array = best_frames[_playback_index + 1]
	var t0: float = float(a[0])
	var t1: float = float(b[0])
	var alpha: float = 0.0
	if t1 > t0:
		alpha = clampf((race_time - t0) / (t1 - t0), 0.0, 1.0)

	var pos_a: Vector3 = Vector3(float(a[1]), float(a[2]), float(a[3]))
	var pos_b: Vector3 = Vector3(float(b[1]), float(b[2]), float(b[3]))
	_ghost_sled.global_position = pos_a.lerp(pos_b, alpha)
	_ghost_sled.rotation.y = lerp_angle(float(a[4]), float(b[4]), alpha)


func _apply_frame(frame: Array) -> void:
	_ghost_sled.global_position = Vector3(float(frame[1]), float(frame[2]), float(frame[3]))
	_ghost_sled.rotation.y = float(frame[4])


func _save_pb(track_id: String) -> void:
	DirAccess.make_dir_recursive_absolute("user://ghosts")
	var file: FileAccess = FileAccess.open(_get_save_path(track_id), FileAccess.WRITE)
	if file == null:
		return
	var payload: Dictionary = {
		"track_id": track_id,
		"total_time": best_total_time,
		"splits": best_splits,
		"frames": best_frames,
	}
	file.store_string(JSON.stringify(payload))
	file.close()


func _get_save_path(track_id: String) -> String:
	return "user://ghosts/%s.json" % track_id
