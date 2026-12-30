class_name SurfaceProfile
extends Resource

## Defines physical ice/snow properties for a track surface.

@export var surface_name: String = "Mirror Ice"
@export_range(0.05, 8.0, 0.05) var lateral_grip: float = 1.0
@export_range(0.0, 5.0, 0.05) var forward_drag: float = 0.15
@export_range(0.4, 1.3, 0.02) var top_speed_multiplier: float = 1.0
@export_range(0.2, 3.0, 0.1) var cooling_rate: float = 1.4
@export_range(0.2, 2.0, 0.05) var carve_charge_multiplier: float = 1.0
@export var is_boost_pad: bool = false
@export var pad_boost_impulse: float = 16.0
@export var pad_meter_gain: float = 15.0
@export var hud_color: Color = Color(0.55, 0.88, 1.0)
