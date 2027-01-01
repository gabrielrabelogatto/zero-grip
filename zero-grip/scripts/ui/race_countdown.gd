class_name RaceCountdown
extends VBoxContainer

## Modular 3-2-1-GO countdown + Perfect Start Launch RPM widget for RaceHUD.

@onready var _countdown_label: Label = %CountdownLabel
@onready var _launch_bar: ProgressBar = %LaunchRPMBar


func update_state(in_countdown: bool, countdown_remaining: float, launch_rpm: float) -> void:
	visible = in_countdown
	if not in_countdown:
		return
	var secs: int = maxi(1, int(ceil(countdown_remaining)))
	_countdown_label.text = str(secs)
	_launch_bar.value = launch_rpm
	if launch_rpm >= RaceManager.LAUNCH_GREEN_MIN and launch_rpm <= RaceManager.LAUNCH_GREEN_MAX:
		_launch_bar.modulate = Color(0.20, 1.0, 0.55)
	elif launch_rpm >= RaceManager.LAUNCH_OVERREV:
		_launch_bar.modulate = Color(1.0, 0.28, 0.20)
	else:
		_launch_bar.modulate = Color(0.35, 0.85, 1.0)
