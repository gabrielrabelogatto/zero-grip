class_name TrackData
extends Resource

## Metadata and competitive medal target times for a Zero Grip track.

@export var track_id: String = "cryo_test_oval"
@export var track_name: String = "Cryo Test Oval"
@export var total_laps: int = 3
@export var bronze_time: float = 75.0
@export var silver_time: float = 64.0
@export var gold_time: float = 56.0
@export var author_time: float = 49.0


func evaluate_medal(total_time: float) -> String:
	if total_time <= author_time:
		return "AUTHOR"
	if total_time <= gold_time:
		return "GOLD"
	if total_time <= silver_time:
		return "SILVER"
	if total_time <= bronze_time:
		return "BRONZE"
	return "NONE"
