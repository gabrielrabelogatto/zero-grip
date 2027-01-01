class_name AIInputProvider
extends Node

## Autonomous competitive AI driver for Zero Grip Aero-Sleds.
## Drives RacerController through the exact same RacerInput interface as human players.

@export var skill_scale: float = 0.95
@export var lane_offset: float = 0.0
@export var waypoint_reach_radius: float = 22.0

var waypoints: Array[Vector3] = []
var current_waypoint_idx: int = 0

var _stuck_timer: float = 0.0
var _reverse_timer: float = 0.0
var _reverse_steer: float = 1.0


func reset_navigation() -> void:
	current_waypoint_idx = 0
	_stuck_timer = 0.0
	_reverse_timer = 0.0


func poll_input(out_input: RacerInput) -> void:
	out_input.clear()
	var racer: RacerController = get_parent() as RacerController
	if racer == null or waypoints.is_empty():
		return

	if racer.controls_locked:
		out_input.throttle = 0.8
		return

	var delta: float = get_physics_process_delta_time()

	# Anti-stuck reverse recovery
	if _reverse_timer > 0.0:
		_reverse_timer = maxf(0.0, _reverse_timer - delta)
		out_input.brake = 1.0
		out_input.steer = _reverse_steer
		return

	if racer.speed_mps < 2.2:
		_stuck_timer += delta
		if _stuck_timer > 1.45:
			_stuck_timer = 0.0
			_reverse_timer = 0.85
			_reverse_steer = -1.0 if lane_offset >= 0.0 else 1.0
			return
	else:
		_stuck_timer = maxf(0.0, _stuck_timer - delta * 2.0)

	# Advance waypoint when within reach radius
	var pos: Vector3 = racer.global_position
	var raw_target: Vector3 = waypoints[current_waypoint_idx]
	var prev_wp: Vector3 = waypoints[(current_waypoint_idx - 1 + waypoints.size()) % waypoints.size()]
	var seg_dir: Vector3 = Vector3(raw_target.x - prev_wp.x, 0.0, raw_target.z - prev_wp.z)
	if seg_dir.length_squared() < 0.01:
		seg_dir = Vector3.FORWARD
	else:
		seg_dir = seg_dir.normalized()

	var seg_right: Vector3 = Vector3(-seg_dir.z, 0.0, seg_dir.x)
	var target: Vector3 = raw_target + seg_right * lane_offset

	var to_target: Vector3 = Vector3(target.x - pos.x, 0.0, target.z - pos.z)
	var dist: float = to_target.length()
	if dist < waypoint_reach_radius:
		current_waypoint_idx = (current_waypoint_idx + 1) % waypoints.size()
		raw_target = waypoints[current_waypoint_idx]
		target = raw_target + seg_right * lane_offset
		to_target = Vector3(target.x - pos.x, 0.0, target.z - pos.z)
		dist = to_target.length()

	if dist < 0.01:
		out_input.throttle = 1.0
		return

	var desired_dir: Vector3 = to_target / dist
	var forward_dir: Vector3 = -racer.global_transform.basis.z
	forward_dir.y = 0.0
	if forward_dir.length_squared() > 0.0001:
		forward_dir = forward_dir.normalized()

	# Positive signed angle around UP means target is to the LEFT; steer right is +1, left is -1
	var angle: float = forward_dir.signed_angle_to(desired_dir, Vector3.UP)
	out_input.steer = clampf(-angle / 0.52, -1.0, 1.0)

	var abs_angle: float = absf(angle)
	# Edge Carve on medium/sharp turns (harder bots carve tighter & charge higher Snap-Boosts)
	var carve_angle_thresh: float = 0.24 if skill_scale >= 1.0 else (0.30 if skill_scale >= 0.90 else 0.42)
	if abs_angle > carve_angle_thresh and racer.speed_mps > 16.0:
		out_input.carve = true

	# Throttle scaling based on skill and turn sharpness
	var corner_throttle: float = 0.78 if abs_angle > 0.85 else 1.0
	out_input.throttle = clampf(corner_throttle * skill_scale, 0.62, 1.0)

	# Smart Cryo-Boost on straightaways scaled by bot difficulty
	var boost_min_meter: float = 28.0 if skill_scale >= 1.0 else (42.0 if skill_scale >= 0.90 else 65.0)
	var boost_max_heat: float = 76.0 if skill_scale >= 1.0 else (66.0 if skill_scale >= 0.90 else 52.0)
	if abs_angle < 0.16 and not racer.is_overheated and racer.boost_meter > boost_min_meter and racer.thermal_heat < boost_max_heat:
		out_input.boost = true
