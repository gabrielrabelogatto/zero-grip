class_name RacerInput
extends RefCounted

## Decoupled per-tick input state shared by Local Player, AI, Ghost, and future Network Peers.

var throttle: float = 0.0   # 0.0 .. 1.0
var brake: float = 0.0      # 0.0 .. 1.0
var steer: float = 0.0      # -1.0 (left) .. +1.0 (right)
var carve: bool = false
var boost: bool = false
var hop_pressed: bool = false
var reset_pressed: bool = false


func clear_one_shots() -> void:
	hop_pressed = false
	reset_pressed = false
