class_name SledConfig
extends Resource

## Tunable physics and competitive handling parameters for an Aero-Sled.

@export_group("Speed & Acceleration")
@export var base_top_speed: float = 52.0        # ~187 km/h
@export var acceleration: float = 28.0
@export var brake_force: float = 26.0
@export var reverse_top_speed: float = 14.0
@export var gravity: float = 34.0

@export_group("Steering & Ice Drift")
@export var turn_rate: float = 2.05             # rad/s normal steering
@export var carve_turn_bonus: float = 1.38      # multiplier while holding Edge Carve
@export var base_lateral_grip: float = 1.15     # low traction = true ice sliding
@export var carve_lateral_grip: float = 3.10    # blades digging into ice
@export var air_turn_factor: float = 0.45

@export_group("Edge Carve & Snap-Boost")
@export var min_carve_speed: float = 12.0
@export var tier1_charge_time: float = 0.65
@export var tier2_charge_time: float = 1.50
@export var tier3_charge_time: float = 2.45
@export var tier1_boost_speed: float = 10.0
@export var tier2_boost_speed: float = 18.0
@export var tier3_boost_speed: float = 26.0
@export var tier1_boost_duration: float = 0.65
@export var tier2_boost_duration: float = 1.10
@export var tier3_boost_duration: float = 1.65
@export var carve_meter_gain_per_sec: float = 14.0
@export var snap_realign_ratio: float = 0.78

@export_group("Cryo-Boost & Thermal Heat")
@export var max_boost_meter: float = 100.0
@export var starting_boost_meter: float = 40.0
@export var cryo_boost_speed_bonus: float = 22.0
@export var cryo_boost_accel_bonus: float = 38.0
@export var cryo_boost_drain_per_sec: float = 28.0
@export var heat_gain_per_sec: float = 34.0
@export var base_cooling_per_sec: float = 22.0
@export var overheat_duration: float = 1.5
@export var overheat_speed_factor: float = 0.78

@export_group("Ice-Hop")
@export var hop_impulse: float = 10.5
@export var hop_cooldown: float = 0.40
@export var coyote_time: float = 0.12
@export var landing_snap_bonus: float = 4.5
