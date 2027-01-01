class_name RaceFinishPanel
extends PanelContainer

## Modular post-race finish summary overlay for RaceHUD.

@onready var _finish_title_label: Label = %FinishTitle
@onready var _finish_time_label: Label = %FinishTimeLabel
@onready var _finish_best_lap_label: Label = %FinishBestLapLabel
@onready var _finish_medal_label: Label = %FinishMedalLabel
@onready var _restart_hint_label: Label = %RestartHint


func update_finish(finished: bool, race_manager: RaceManager, is_versus: bool) -> void:
	visible = finished
	if not finished or race_manager == null:
		return
	if is_versus:
		_finish_title_label.text = "%s PLACE!" % RaceManager.format_ordinal(race_manager.player_position)
	else:
		_finish_title_label.text = "RACE FINISHED!"
	_finish_time_label.text = "TOTAL TIME: %s" % RaceManager.format_time(race_manager.race_time)
	if CupState.is_cup_active:
		_finish_best_lap_label.text = "CUP: %s" % CupState.format_standings_line()
		_restart_hint_label.text = "PRESS [ENTER] FOR NEXT CUP RACE" if CupState.has_next_round() else "CUP COMPLETE! PRESS [ENTER] FOR MENU"
	else:
		_finish_best_lap_label.text = "BEST LAP: %s" % RaceManager.format_time(race_manager.best_lap_time)
		_restart_hint_label.text = "PRESS [R] TO RACE AGAIN  |  [ESC] TRACKS"
	var pb_tag: String = "  |  NEW PERSONAL BEST!" if race_manager.last_is_new_pb else ""
	_finish_medal_label.text = "MEDAL: %s%s" % [race_manager.last_medal, pb_tag]
