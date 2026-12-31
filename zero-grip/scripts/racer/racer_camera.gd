class_name RacerCamera
extends Node3D

## Dynamic 3rd-person follow camera with drift offset, speed FOV, and boost shake.

@export var target_path: NodePath = NodePath("..")
@export var follow_distance: float = 6.2
@export var follow_height: float = 2.45
@export var look_ahead_distance: float = 6.0
@export var position_smoothness: float = 11.0
@export var rotation_smoothness: float = 8.5
@export var base_fov: float = 72.0
@export var max_fov: float = 92.0
@export var drift_lateral_shift: float = 1.15

var _target: RacerController
var _camera: Camera3D
var _shake_intensity: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	set_as_top_level(true)
	_rng.randomize()
	var cfg: Dictionary = GameSettings.load_settings()
	base_fov = float(cfg["camera_fov"])
	max_fov = base_fov + 20.0
	_camera = get_node_or_null("Camera3D") as Camera3D
	_target = get_node_or_null(target_path) as RacerController
	if _target != null:
		global_position = _target.global_position + _target.global_transform.basis.z * follow_distance + Vector3.UP * follow_height
		_target.snap_boost_triggered.connect(_on_snap_boost)
		_target.cryo_pad_hit.connect(_on_cryo_pad)


func _physics_process(delta: float) -> void:
	if _target == null or _camera == null:
		return

	var forward_dir: Vector3 = -_target.global_transform.basis.z
	var right_dir: Vector3 = _target.global_transform.basis.x

	# Blend camera back direction slightly toward velocity vector during high-speed slides
	var horiz_vel: Vector3 = Vector3(_target.velocity.x, 0.0, _target.velocity.z)
	var follow_dir: Vector3 = forward_dir
	if horiz_vel.length() > 10.0:
		follow_dir = forward_dir.lerp(horiz_vel.normalized(), 0.35).normalized()

	var lateral_offset: float = clampf(-_target.slip_angle_deg / 35.0, -1.0, 1.0) * drift_lateral_shift
	var desired_pos: Vector3 = (
		_target.global_position
		- follow_dir * follow_distance
		+ Vector3.UP * follow_height
		+ right_dir * lateral_offset
	)

	global_position = global_position.lerp(desired_pos, clampf(position_smoothness * delta, 0.0, 1.0))

	var look_target: Vector3 = _target.global_position + forward_dir * look_ahead_distance + Vector3.UP * 0.85
	var target_xform: Transform3D = global_transform.looking_at(look_target, Vector3.UP)
	global_transform = global_transform.interpolate_with(target_xform, clampf(rotation_smoothness * delta, 0.0, 1.0))

	# Dynamic FOV tied to speed and boost
	var speed_ratio: float = clampf(_target.speed_mps / 75.0, 0.0, 1.0)
	var boost_extra: float = 5.0 if (_target.is_boosting or _target.snap_boost_timer > 0.0) else 0.0
	var target_fov: float = clampf(lerpf(base_fov, max_fov, speed_ratio) + boost_extra, base_fov, max_fov + 4.0)
	_camera.fov = lerpf(_camera.fov, target_fov, clampf(6.0 * delta, 0.0, 1.0))

	# Subtle camera shake
	if _target.is_boosting:
		_shake_intensity = maxf(_shake_intensity, 0.035)
	if _shake_intensity > 0.001:
		_camera.h_offset = _rng.randf_range(-_shake_intensity, _shake_intensity)
		_camera.v_offset = _rng.randf_range(-_shake_intensity, _shake_intensity)
		_shake_intensity = lerpf(_shake_intensity, 0.0, clampf(8.0 * delta, 0.0, 1.0))
	else:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0


func _on_snap_boost(tier: int) -> void:
	_shake_intensity = maxf(_shake_intensity, 0.05 * float(tier))


func _on_cryo_pad() -> void:
	_shake_intensity = maxf(_shake_intensity, 0.09)
