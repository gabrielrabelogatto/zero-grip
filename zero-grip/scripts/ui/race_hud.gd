class_name RaceHUD
extends Control

## Live competitive telemetry HUD for Zero Grip (Vertical Slice / Beta).

@export var racer_path: NodePath

var _racer: RacerController

@onready var _speed_label: Label = %SpeedLabel
@onready var _surface_label: Label = %SurfaceLabel
@onready var _slip_label: Label = %SlipLabel
@onready var _boost_bar: ProgressBar = %BoostBar
@onready var _heat_bar: ProgressBar = %HeatBar
@onready var _carve_label: Label = %CarveTierLabel
@onready var _status_label: Label = %StatusLabel


func _ready() -> void:
	if not racer_path.is_empty():
		_racer = get_node_or_null(racer_path) as RacerController


func set_racer(racer: RacerController) -> void:
	_racer = racer


func _process(_delta: float) -> void:
	if _racer == null:
		return

	_speed_label.text = "%03d KM/H" % int(round(_racer.speed_kmh))
	_slip_label.text = "SLIP: %02d DEG" % int(absf(_racer.slip_angle_deg))

	if _racer.current_surface != null:
		_surface_label.text = _racer.current_surface.surface_name.to_upper()
		_surface_label.modulate = _racer.current_surface.hud_color

	_boost_bar.value = _racer.boost_meter
	_heat_bar.value = _racer.thermal_heat

	if _racer.is_overheated:
		_status_label.text = "OVERHEAT!"
		_status_label.modulate = Color(1.0, 0.25, 0.20)
	elif _racer.snap_boost_timer > 0.0:
		_status_label.text = "SNAP BOOST!"
		_status_label.modulate = Color(0.76, 0.35, 1.0)
	elif _racer.is_boosting:
		_status_label.text = "CRYO-BOOST"
		_status_label.modulate = Color(0.15, 0.90, 1.0)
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
