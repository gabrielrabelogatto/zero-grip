class_name CupState
extends RefCounted

## Static state tracker for the 4-Track Zero Grip Beta Championship Cup.

const CUP_TRACKS: Array[Dictionary] = [
	{"id": "glacier_circuit", "name": "Glacier Circuit", "scene": "res://scenes/tracks/glacier_circuit.tscn"},
	{"id": "frostbite_canyon", "name": "Frostbite Canyon", "scene": "res://scenes/tracks/frostbite_canyon.tscn"},
	{"id": "aurora_peak", "name": "Aurora Peak", "scene": "res://scenes/tracks/aurora_peak.tscn"},
	{"id": "subzero_citadel", "name": "Subzero Citadel", "scene": "res://scenes/tracks/subzero_citadel.tscn"},
]

const POINTS_TABLE: Array[int] = [10, 6, 4, 2]

static var is_cup_active: bool = false
static var current_round: int = 0
static var standings: Dictionary = {}
static var last_round_recorded: int = -1


static func start_cup() -> String:
	is_cup_active = true
	current_round = 0
	last_round_recorded = -1
	standings = {
		"PLAYER": 0,
		"KAI": 0,
		"NOVA": 0,
		"VEX": 0,
	}
	return str(CUP_TRACKS[0]["scene"])


static func cancel_cup() -> void:
	is_cup_active = false
	current_round = 0
	last_round_recorded = -1


static func record_round_results(ordered_names: Array[String]) -> void:
	if not is_cup_active:
		return
	if last_round_recorded == current_round:
		return
	last_round_recorded = current_round
	for i in range(ordered_names.size()):
		var rname: String = ordered_names[i]
		var pts: int = POINTS_TABLE[i] if i < POINTS_TABLE.size() else 1
		standings[rname] = int(standings.get(rname, 0)) + pts


static func has_next_round() -> bool:
	return is_cup_active and (current_round + 1) < CUP_TRACKS.size()


static func advance_to_next_round() -> String:
	if not has_next_round():
		cancel_cup()
		return "res://scenes/main/track_select.tscn"
	current_round += 1
	return str(CUP_TRACKS[current_round]["scene"])


static func format_standings_line() -> String:
	var entries: Array[Dictionary] = []
	for k in standings.keys():
		entries.append({"name": str(k), "pts": int(standings[k])})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["pts"]) != int(b["pts"]):
			return int(a["pts"]) > int(b["pts"])
		return str(a["name"]) == "PLAYER"
	)
	var parts: Array[String] = []
	for i in range(entries.size()):
		parts.append("%d. %s (%d pts)" % [i + 1, str(entries[i]["name"]), int(entries[i]["pts"])])
	return "  |  ".join(parts)
