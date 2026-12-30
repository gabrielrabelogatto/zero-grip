class_name CheckpointZone
extends Area3D

## Sequential sector checkpoint or finish line trigger for lap validation.

signal racer_entered(racer: RacerController, checkpoint_index: int)

@export var checkpoint_index: int = 0
@export var is_finish_line: bool = false


func _ready() -> void:
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is RacerController:
		racer_entered.emit(body as RacerController, checkpoint_index)
