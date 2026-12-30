class_name RacerAudio
extends Node

## Lightweight procedural ice-scrape, wind rush, boost, and race-cue audio engine.

@export var racer_path: NodePath = NodePath("..")

var _racer: RacerController
var _scrape_player: AudioStreamPlayer
var _cue_player: AudioStreamPlayer
var _phase: float = 0.0
var _lp_state: float = 0.0
var _cue_freq: float = 0.0
var _cue_timer: float = 0.0
var _cue_phase: float = 0.0


func _ready() -> void:
	_racer = get_node_or_null(racer_path) as RacerController
	if _racer != null:
		_racer.snap_boost_triggered.connect(_on_snap_boost)
		_racer.cryo_pad_hit.connect(_on_cryo_pad)
		_racer.overheat_started.connect(_on_overheat)

	_scrape_player = AudioStreamPlayer.new()
	var scrape_gen: AudioStreamGenerator = AudioStreamGenerator.new()
	scrape_gen.mix_rate = 22050.0
	scrape_gen.buffer_length = 0.08
	_scrape_player.stream = scrape_gen
	_scrape_player.volume_db = -10.0
	add_child(_scrape_player)
	_scrape_player.play()

	_cue_player = AudioStreamPlayer.new()
	var cue_gen: AudioStreamGenerator = AudioStreamGenerator.new()
	cue_gen.mix_rate = 22050.0
	cue_gen.buffer_length = 0.12
	_cue_player.stream = cue_gen
	_cue_player.volume_db = -8.0
	add_child(_cue_player)
	_cue_player.play()


func play_cue(freq: float, duration: float = 0.16) -> void:
	_cue_freq = freq
	_cue_timer = duration


func _process(_delta: float) -> void:
	_fill_scrape_buffer()
	_fill_cue_buffer()


func _fill_scrape_buffer() -> void:
	if _racer == null or _scrape_player == null:
		return
	var pb: AudioStreamGeneratorPlayback = _scrape_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return

	var frames: int = pb.get_frames_available()
	if frames <= 0:
		return

	var spd_ratio: float = clampf(_racer.speed_mps / 65.0, 0.0, 1.2)
	var slip_ratio: float = clampf(absf(_racer.slip_angle_deg) / 38.0, 0.0, 1.0)
	var grounded: bool = _racer.is_on_floor()
	var carve_mult: float = 1.65 if _racer.is_carving else 0.55
	var boost_hum: float = 0.22 if (_racer.is_boosting or _racer.snap_boost_timer > 0.0) else 0.0

	var surf_bright: float = 0.22
	if _racer.current_surface != null:
		match _racer.current_surface.surface_name:
			"Mirror Ice":
				surf_bright = 0.34
			"Black Ice":
				surf_bright = 0.42
			"Packed Snow":
				surf_bright = 0.09
			_:
				surf_bright = 0.24

	var base_gain: float = (0.04 + slip_ratio * 0.22 * carve_mult) * spd_ratio if grounded else 0.02 * spd_ratio
	var tone_freq: float = 120.0 + spd_ratio * 240.0 + (120.0 if _racer.is_boosting else 0.0)

	for _i in range(frames):
		var white: float = randf() * 2.0 - 1.0
		_lp_state += (white - _lp_state) * surf_bright
		var scrape: float = (_lp_state * 0.7 + (white - _lp_state) * (0.35 if _racer.is_carving else 0.1)) * base_gain
		_phase += TAU * tone_freq / 22050.0
		if _phase > TAU:
			_phase -= TAU
		var hum: float = sin(_phase) * (0.04 * spd_ratio + boost_hum)
		var sample: float = clampf(scrape + hum, -0.75, 0.75)
		pb.push_frame(Vector2(sample, sample))


func _fill_cue_buffer() -> void:
	if _cue_player == null:
		return
	var pb: AudioStreamGeneratorPlayback = _cue_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames: int = pb.get_frames_available()
	for _i in range(frames):
		if _cue_timer > 0.0:
			_cue_timer -= 1.0 / 22050.0
			_cue_phase += TAU * _cue_freq / 22050.0
			if _cue_phase > TAU:
				_cue_phase -= TAU
			var env: float = clampf(_cue_timer * 8.0, 0.0, 1.0)
			var s: float = (sin(_cue_phase) * 0.45 + sin(_cue_phase * 2.0) * 0.15) * env
			pb.push_frame(Vector2(s, s))
		else:
			pb.push_frame(Vector2.ZERO)


func _on_snap_boost(tier: int) -> void:
	play_cue(440.0 + float(tier) * 140.0, 0.22)


func _on_cryo_pad() -> void:
	play_cue(680.0, 0.18)


func _on_overheat() -> void:
	play_cue(180.0, 0.30)
