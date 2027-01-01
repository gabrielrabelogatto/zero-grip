class_name RacerController
extends CharacterBody3D

## Core 60 Hz ice-sliding physics controller for Zero Grip Aero-Sleds.
## Input-agnostic: driven by LocalInputProvider, AI, Ghost, or future Network peer.

signal snap_boost_triggered(tier: int)
signal cryo_pad_hit()
signal overheat_started()
signal reset_requested()

@export var config: SledConfig
@export var controls_locked: bool = false
@export var default_surface: SurfaceProfile
@export var racer_name: String = "PLAYER"
@export var is_player: bool = true
@export var input_provider_path: NodePath = NodePath("LocalInputProvider")
@export var visual_pivot_path: NodePath = NodePath("SledVisuals")
@export var boost_pad_ray_path: NodePath = NodePath("BoostPadRay")
@export var overlay_ray_path: NodePath = NodePath("SurfaceOverlayRay")
@export var surface_ray_path: NodePath = NodePath("SurfaceRay")
@export var sparks_left_path: NodePath = NodePath("SledVisuals/CarveSparksLeft")
@export var sparks_right_path: NodePath = NodePath("SledVisuals/CarveSparksRight")
@export var thruster_light_path: NodePath = NodePath("SledVisuals/ThrusterLight")

const TIER_COLORS: Array[Color] = [
	Color(0.20, 0.85, 1.0),   # Tier 0 / Idle cyan
	Color(0.20, 0.85, 1.0),   # Tier 1 Mini-Snap (Glacial Blue)
	Color(1.00, 0.58, 0.14),  # Tier 2 Hyper-Snap (Solar Orange)
	Color(0.76, 0.30, 1.00),  # Tier 3 Zero-Snap (Zero Violet)
]

var current_input: RacerInput = RacerInput.new()
var current_surface: SurfaceProfile
var spawn_transform: Transform3D

# Telemetry read by HUD & Camera
var speed_mps: float = 0.0
var speed_kmh: float = 0.0
var slip_angle_deg: float = 0.0
var boost_meter: float = 40.0
var thermal_heat: float = 0.0
var is_overheated: bool = false
var is_boosting: bool = false
var is_carving: bool = false
var is_slipstreaming: bool = false
var slipstream_charge: float = 0.0
var carve_charge: float = 0.0
var carve_tier: int = 0
var snap_boost_timer: float = 0.0
var snap_boost_bonus: float = 0.0

var _overheat_timer: float = 0.0
var _hop_cooldown_timer: float = 0.0
var _coyote_timer: float = 0.0
var _pad_cooldown_timer: float = 0.0
var _spinout_timer: float = 0.0
var _was_grounded: bool = true
var _visual_roll: float = 0.0
var _visual_pitch: float = 0.0
var _visual_slip_yaw: float = 0.0
var _boost_vfx: BoostVfx
var _equipped_boost_color: Color = Color(0.15, 0.88, 1.0)
var _last_snap_tier: int = 1

@onready var _input_provider: Node = get_node_or_null(input_provider_path)
@onready var _visual_pivot: Node3D = get_node_or_null(visual_pivot_path)
@onready var _boost_pad_ray: RayCast3D = get_node_or_null(boost_pad_ray_path)
@onready var _overlay_ray: RayCast3D = get_node_or_null(overlay_ray_path)
@onready var _surface_ray: RayCast3D = get_node_or_null(surface_ray_path)
@onready var _sparks_left: GPUParticles3D = get_node_or_null(sparks_left_path)
@onready var _sparks_right: GPUParticles3D = get_node_or_null(sparks_right_path)
@onready var _thruster_light: OmniLight3D = get_node_or_null(thruster_light_path)


func _ready() -> void:
	if config == null:
		config = SledConfig.new()
	if default_surface == null:
		default_surface = SurfaceProfile.new()
	current_surface = default_surface
	boost_meter = config.starting_boost_meter
	add_to_group("racers")
	spawn_transform = global_transform
	collision_layer = 1
	collision_mask = 1
	floor_max_angle = deg_to_rad(45.0)
	floor_snap_length = 0.35
	wall_min_slide_angle = 0.0
	if is_player:
		var prof: Dictionary = GarageProfile.load_profile()
		var b_id: String = str(prof.get("boost_id", "cryo_cyan"))
		if GarageProfile.BOOSTS.has(b_id):
			_equipped_boost_color = GarageProfile.BOOSTS[b_id]["color"] as Color
		GarageProfile.apply_cosmetics(self, str(prof["sled_model"]), str(prof["paint_id"]))
		if _visual_pivot != null:
			_boost_vfx = _visual_pivot.find_child("BoostVfx", true, false) as BoostVfx
			if _boost_vfx != null:
				_boost_vfx.enable_player_screen_fx()
	else:
		if _visual_pivot != null:
			_boost_vfx = _visual_pivot.find_child("BoostVfx", true, false) as BoostVfx
			if _boost_vfx == null:
				var vfx_scene: PackedScene = load("res://scenes/vfx/boost_vfx.tscn") as PackedScene
				if vfx_scene != null:
					_boost_vfx = vfx_scene.instantiate() as BoostVfx
					_visual_pivot.add_child(_boost_vfx)
			_equipped_boost_color = Color(1.0, 0.48, 0.16)
			if _boost_vfx != null:
				_boost_vfx.set_boost_color(_equipped_boost_color)


func _physics_process(delta: float) -> void:
	if _input_provider != null and _input_provider.has_method("poll_input"):
		_input_provider.poll_input(current_input)

	if current_input.reset_pressed:
		if reset_requested.get_connections().size() > 0:
			reset_requested.emit()
		else:
			respawn()
		return

	if controls_locked:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= config.gravity * delta
		move_and_slide()
		speed_mps = 0.0
		speed_kmh = 0.0
		slip_angle_deg = 0.0
		return

	_update_timers(delta)
	_detect_surface()

	var grounded: bool = is_on_floor()
	if grounded:
		_coyote_timer = config.coyote_time
	elif _coyote_timer > 0.0:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	# Landing Snap bonus when touching down aligned with velocity
	if grounded and not _was_grounded:
		if absf(slip_angle_deg) < 16.0 and speed_mps > 18.0:
			var forward_dir: Vector3 = -global_transform.basis.z
			velocity += forward_dir * config.landing_snap_bonus
	_was_grounded = grounded

	# 1. Steering & Edge Carve state
	var prev_carving: bool = is_carving
	is_carving = current_input.carve and grounded and speed_mps >= config.min_carve_speed

	var steer_factor: float = config.turn_rate
	if is_carving:
		steer_factor *= config.carve_turn_bonus
	if not grounded:
		steer_factor *= config.air_turn_factor

	# Scale steering gently at very low speed so stationary rotation feels natural
	var low_speed_scale: float = clampf(speed_mps / 6.0, 0.35, 1.0)
	rotate_y(-current_input.steer * steer_factor * low_speed_scale * delta)

	var forward_dir: Vector3 = -global_transform.basis.z
	var right_dir: Vector3 = global_transform.basis.x
	var horiz_vel: Vector3 = Vector3(velocity.x, 0.0, velocity.z)

	# 2. Edge Carve charge & Snap-Boost release
	if is_carving:
		var slip_factor: float = clampf(absf(slip_angle_deg) / 28.0, 0.35, 1.5)
		if absf(current_input.steer) > 0.1 or absf(slip_angle_deg) > 10.0:
			carve_charge += delta * slip_factor * current_surface.carve_charge_multiplier
			boost_meter = minf(config.max_boost_meter, boost_meter + config.carve_meter_gain_per_sec * delta)
		carve_tier = _compute_carve_tier(carve_charge)
	elif prev_carving:
		if carve_tier > 0:
			horiz_vel = _trigger_snap_boost(horiz_vel, forward_dir, carve_tier)
		carve_charge = 0.0
		carve_tier = 0
	else:
		carve_charge = maxf(0.0, carve_charge - delta * 2.0)
		carve_tier = _compute_carve_tier(carve_charge)

	# 3. Cryo-Boost & Thermal Heat management
	is_boosting = current_input.boost and boost_meter > 1.0 and not is_overheated
	if is_boosting:
		boost_meter = maxf(0.0, boost_meter - config.cryo_boost_drain_per_sec * delta)
		thermal_heat = minf(100.0, thermal_heat + config.heat_gain_per_sec * delta)
		if thermal_heat >= 100.0:
			is_overheated = true
			is_boosting = false
			_overheat_timer = config.overheat_duration
			overheat_started.emit()
	else:
		var cool_rate: float = config.base_cooling_per_sec * current_surface.cooling_rate
		thermal_heat = maxf(0.0, thermal_heat - cool_rate * delta)

	# 4. Forward & Lateral ice velocity decomposition
	var fwd_speed: float = horiz_vel.dot(forward_dir)
	var lat_speed: float = horiz_vel.dot(right_dir)

	var max_speed: float = config.base_top_speed * current_surface.top_speed_multiplier
	if _spinout_timer > 0.0:
		max_speed *= 0.35
	if is_overheated:
		max_speed *= config.overheat_speed_factor
	_update_slipstream(delta, forward_dir)
	if is_slipstreaming:
		max_speed += 7.5 * slipstream_charge
		boost_meter = minf(config.max_boost_meter, boost_meter + 10.0 * delta)
	if is_boosting:
		max_speed += config.cryo_boost_speed_bonus
	if snap_boost_timer > 0.0:
		max_speed += snap_boost_bonus

	# Acceleration / Braking
	var accel: float = config.acceleration + (config.cryo_boost_accel_bonus if is_boosting else 0.0)
	if grounded:
		if current_input.throttle > 0.0:
			if fwd_speed < max_speed:
				fwd_speed = minf(max_speed, fwd_speed + current_input.throttle * accel * delta)
		if current_input.brake > 0.0:
			if fwd_speed > 0.5:
				fwd_speed = maxf(0.0, fwd_speed - current_input.brake * config.brake_force * delta)
			else:
				fwd_speed = maxf(-config.reverse_top_speed, fwd_speed - current_input.brake * config.brake_force * 0.65 * delta)

		# Gentle surface forward drag (and soft decay when above max speed)
		var drag: float = current_surface.forward_drag
		if current_input.throttle <= 0.01 and not is_boosting:
			fwd_speed = move_toward(fwd_speed, 0.0, (2.4 + drag * 8.0) * delta)
		elif fwd_speed > max_speed:
			fwd_speed = move_toward(fwd_speed, max_speed, (8.0 + drag * 12.0) * delta)

		# Lateral ice slide (ZERO GRIP core feel!)
		var grip: float = config.carve_lateral_grip if is_carving else config.base_lateral_grip
		grip *= current_surface.lateral_grip
		lat_speed = lerpf(lat_speed, 0.0, clampf(grip * delta, 0.0, 1.0))

	horiz_vel = forward_dir * fwd_speed + right_dir * lat_speed

	# 5. Cryo-Pad Boost Strip trigger
	if grounded and current_surface.is_boost_pad and _pad_cooldown_timer <= 0.0:
		horiz_vel += forward_dir * current_surface.pad_boost_impulse
		boost_meter = minf(config.max_boost_meter, boost_meter + current_surface.pad_meter_gain)
		snap_boost_timer = maxf(snap_boost_timer, 0.75)
		snap_boost_bonus = maxf(snap_boost_bonus, 16.0)
		_pad_cooldown_timer = 0.60
		_last_snap_tier = 1
		if _boost_vfx != null:
			_boost_vfx.trigger_burst(_equipped_boost_color)
		cryo_pad_hit.emit()

	# 6. Vertical physics & Ice-Hop
	velocity.x = horiz_vel.x
	velocity.z = horiz_vel.z

	if current_input.hop_pressed and _coyote_timer > 0.0 and _hop_cooldown_timer <= 0.0:
		velocity.y = config.hop_impulse
		_coyote_timer = 0.0
		_hop_cooldown_timer = config.hop_cooldown
	elif not grounded:
		velocity.y -= config.gravity * delta

	move_and_slide()

	# 7. Update telemetry & visual feedback
	var final_horiz: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	speed_mps = final_horiz.length()
	speed_kmh = speed_mps * 3.6
	if speed_mps > 1.0:
		var vel_dir: Vector3 = final_horiz.normalized()
		var signed_angle: float = forward_dir.signed_angle_to(vel_dir, Vector3.UP)
		slip_angle_deg = rad_to_deg(signed_angle)
	else:
		slip_angle_deg = 0.0

	_update_visuals(delta, grounded)


func respawn() -> void:
	global_transform = spawn_transform
	velocity = Vector3.ZERO
	carve_charge = 0.0
	carve_tier = 0
	snap_boost_timer = 0.0
	snap_boost_bonus = 0.0
	thermal_heat = 0.0
	is_overheated = false
	_overheat_timer = 0.0
	_spinout_timer = 0.0
	boost_meter = config.starting_boost_meter


func apply_launch_boost(is_perfect: bool) -> void:
	var forward_dir: Vector3 = -global_transform.basis.z
	if is_perfect:
		velocity += forward_dir * (config.tier1_boost_speed + 12.0)
		snap_boost_bonus = maxf(snap_boost_bonus, config.tier1_boost_speed)
		snap_boost_timer = maxf(snap_boost_timer, 0.90)
		snap_boost_triggered.emit(1)
	else:
		_spinout_timer = 0.65
		overheat_started.emit()


func _update_timers(delta: float) -> void:
	if _spinout_timer > 0.0:
		_spinout_timer = maxf(0.0, _spinout_timer - delta)
	if snap_boost_timer > 0.0:
		snap_boost_timer = maxf(0.0, snap_boost_timer - delta)
		if snap_boost_timer <= 0.0:
			snap_boost_bonus = 0.0
	if _overheat_timer > 0.0:
		_overheat_timer = maxf(0.0, _overheat_timer - delta)
		if _overheat_timer <= 0.0:
			is_overheated = false
	if _hop_cooldown_timer > 0.0:
		_hop_cooldown_timer = maxf(0.0, _hop_cooldown_timer - delta)
	if _pad_cooldown_timer > 0.0:
		_pad_cooldown_timer = maxf(0.0, _pad_cooldown_timer - delta)


func _update_slipstream(delta: float, forward_dir: Vector3) -> void:
	var drafting: bool = false
	if speed_mps > 20.0 and is_inside_tree():
		for node in get_tree().get_nodes_in_group("racers"):
			if node == self or not (node is RacerController):
				continue
			var other: RacerController = node as RacerController
			var diff: Vector3 = other.global_position - global_position
			diff.y = 0.0
			var dist: float = diff.length()
			if dist >= 4.0 and dist <= 26.0:
				var dir_to_other: Vector3 = diff / dist
				if forward_dir.dot(dir_to_other) > 0.93:
					drafting = true
					break
	if drafting:
		slipstream_charge = minf(1.0, slipstream_charge + delta * 1.4)
	else:
		slipstream_charge = maxf(0.0, slipstream_charge - delta * 2.2)
	is_slipstreaming = slipstream_charge > 0.25


func _detect_surface() -> void:
	for ray in [_boost_pad_ray, _overlay_ray, _surface_ray]:
		if ray == null:
			continue
		ray.force_raycast_update()
		if ray.is_colliding():
			var collider: Object = ray.get_collider()
			if collider != null and collider.has_meta("surface_profile"):
				var prof: Variant = collider.get_meta("surface_profile")
				if prof is SurfaceProfile:
					current_surface = prof
					return
	current_surface = default_surface


func _compute_carve_tier(charge: float) -> int:
	if charge >= config.tier3_charge_time:
		return 3
	if charge >= config.tier2_charge_time:
		return 2
	if charge >= config.tier1_charge_time:
		return 1
	return 0


func _trigger_snap_boost(horiz_vel: Vector3, forward_dir: Vector3, tier: int) -> Vector3:
	var boost_spd: float = config.tier1_boost_speed
	var boost_dur: float = config.tier1_boost_duration
	if tier == 2:
		boost_spd = config.tier2_boost_speed
		boost_dur = config.tier2_boost_duration
	elif tier >= 3:
		boost_spd = config.tier3_boost_speed
		boost_dur = config.tier3_boost_duration

	_last_snap_tier = clampi(tier, 1, TIER_COLORS.size() - 1)
	snap_boost_bonus = maxf(snap_boost_bonus, boost_spd)
	snap_boost_timer = maxf(snap_boost_timer, boost_dur)
	if _boost_vfx != null:
		_boost_vfx.trigger_burst(_equipped_boost_color)
	snap_boost_triggered.emit(tier)

	# Redirect momentum cleanly into nose direction + inject Snap speed
	var current_speed: float = horiz_vel.length()
	var aligned_vel: Vector3 = forward_dir * (current_speed + boost_spd * 0.65)
	return horiz_vel.lerp(aligned_vel, config.snap_realign_ratio)


func _update_visuals(delta: float, grounded: bool) -> void:
	if _visual_pivot != null:
		var target_roll: float = -current_input.steer * (0.28 if is_carving else 0.14)
		var target_pitch: float = 0.0
		if not grounded:
			target_pitch = clampf(velocity.y * 0.025, -0.25, 0.25)
		elif is_boosting or snap_boost_timer > 0.0:
			target_pitch = 0.06
		var target_slip_yaw: float = clampf(deg_to_rad(-slip_angle_deg) * 0.22, -0.24, 0.24)

		_visual_roll = lerpf(_visual_roll, target_roll, clampf(10.0 * delta, 0.0, 1.0))
		_visual_pitch = lerpf(_visual_pitch, target_pitch, clampf(8.0 * delta, 0.0, 1.0))
		_visual_slip_yaw = lerpf(_visual_slip_yaw, target_slip_yaw, clampf(9.0 * delta, 0.0, 1.0))

		_visual_pivot.rotation = Vector3(_visual_pitch, _visual_slip_yaw, _visual_roll)

	var emit_sparks: bool = is_carving and grounded and speed_mps > config.min_carve_speed
	var tier_color: Color = TIER_COLORS[clampi(carve_tier, 0, TIER_COLORS.size() - 1)]
	for spark_node in [_sparks_left, _sparks_right]:
		if spark_node != null:
			spark_node.emitting = emit_sparks
			if spark_node.process_material is ParticleProcessMaterial:
				(spark_node.process_material as ParticleProcessMaterial).color = tier_color

	var boost_active: bool = (is_boosting or snap_boost_timer > 0.0) and not is_overheated
	var active_boost_col: Color = _equipped_boost_color
	if _boost_vfx != null:
		var power: float = 0.0
		if boost_active:
			power = 1.0
			if snap_boost_timer > 0.0:
				power += 0.42
			if is_boosting:
				power += 0.18
		var speed_ratio: float = clampf(speed_mps / 75.0, 0.0, 1.0)
		_boost_vfx.set_boost_state(boost_active, power, speed_ratio, active_boost_col)

	if _thruster_light != null:
		if is_overheated:
			_thruster_light.light_color = Color(1.0, 0.22, 0.15)
			_thruster_light.light_energy = 1.2
		elif boost_active:
			_thruster_light.light_color = active_boost_col
			_thruster_light.light_energy = 6.2 if snap_boost_timer > 0.0 else 4.8
		else:
			_thruster_light.light_color = _equipped_boost_color
			_thruster_light.light_energy = 1.6
