class_name LocalInputProvider
extends Node

## Reads local keyboard/gamepad actions and populates a RacerInput packet.

var _hop_queued: bool = false
var _reset_queued: bool = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("hop"):
		_hop_queued = true
	if event.is_action_pressed("respawn"):
		_reset_queued = true


func poll_input(out_input: RacerInput) -> void:
	out_input.throttle = Input.get_action_strength("accelerate")
	out_input.brake = Input.get_action_strength("brake")
	out_input.steer = Input.get_axis("steer_left", "steer_right")
	out_input.carve = Input.is_action_pressed("carve")
	out_input.boost = Input.is_action_pressed("boost")
	out_input.hop_pressed = _hop_queued
	out_input.reset_pressed = _reset_queued
	_hop_queued = false
	_reset_queued = false
