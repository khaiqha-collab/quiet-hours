extends Node
## Procedural ambient & gameplay SFX synthesizer routed to "Ambient_SFX".
## Gives the Tinnitus low-pass filter real audio to muffle:
##   - Fluorescent hallway ballast hum
##   - Surface-aware wheelchair rolling rumble (carpet vs. tile vs. wet)
##   - Wheel squeak bursts on hard pushes / pivots
##   - Distance-attenuated Wanderer footstep thuds

@export var mix_rate: float = 22050.0

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _hum_phase: float = 0.0
var _squeak_phase: float = 0.0
var _lp_state: float = 0.0
var _rng := RandomNumberGenerator.new()

# Dynamic parameters updated by player & Wanderer
var _roll_speed: float = 0.0
var _surface_type: String = "carpet"
var _squeak_env: float = 0.0
var _footstep_env: float = 0.0
var _footstep_volume: float = 0.0
var _footstep_phase: float = 0.0


func _ready() -> void:
	_rng.randomize()

	_player = AudioStreamPlayer.new()
	_player.name = "AmbientStreamPlayer"
	_player.bus = &"Ambient_SFX"

	var stream := AudioStreamGenerator.new()
	stream.mix_rate = mix_rate
	stream.buffer_length = 0.25
	_player.stream = stream
	add_child(_player)

	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func set_wheel_state(speed: float, surface_type: String) -> void:
	_roll_speed = clampf(speed, 0.0, 6.0)
	_surface_type = surface_type


func trigger_squeak(strength: float = 1.0) -> void:
	_squeak_env = maxf(_squeak_env, clampf(strength, 0.2, 1.0))


func trigger_footstep(distance_to_player: float) -> void:
	# Audible within ~18m, stronger up close.
	var atten := clampf(1.0 - (distance_to_player / 18.0), 0.0, 1.0)
	atten = atten * atten
	if atten > 0.01:
		_footstep_env = 1.0
		_footstep_volume = atten * 0.28
		_footstep_phase = 0.0


func _process(_delta: float) -> void:
	_fill_buffer()


func _fill_buffer() -> void:
	if _playback == null:
		return

	var frames_available := _playback.get_frames_available()
	if frames_available <= 0:
		return

	var hum_inc := 60.0 / mix_rate
	var squeak_inc := 1850.0 / mix_rate
	var step_inc := 92.0 / mix_rate

	# Surface filter coefficient & volume for wheel roll
	var roll_gain := 0.0
	var noise_alpha := 0.08
	if _roll_speed > 0.08:
		var norm_speed := clampf(_roll_speed / 3.8, 0.0, 1.0)
		match _surface_type:
			"carpet":
				roll_gain = norm_speed * 0.045
				noise_alpha = 0.045
			"wet":
				roll_gain = norm_speed * 0.085
				noise_alpha = 0.22
			_:  # "tile"
				roll_gain = norm_speed * 0.075
				noise_alpha = 0.14

	for _i in range(frames_available):
		# 1. Soft fluorescent ballast hum
		var hum := (sin(_hum_phase * TAU) * 0.65 + sin(_hum_phase * TAU * 2.0) * 0.35) * 0.022
		_hum_phase = fmod(_hum_phase + hum_inc, 1.0)

		# 2. Filtered noise wheel rolling sound
		var raw_noise := _rng.randf_range(-1.0, 1.0)
		_lp_state = lerpf(_lp_state, raw_noise, noise_alpha)
		var roll := _lp_state * roll_gain

		# 3. Wheel squeak (short high rubber chirp on tile/wet sprints or pivots)
		var squeak := 0.0
		if _squeak_env > 0.002:
			var wobble := 1.0 + 0.04 * sin(_squeak_phase * TAU * 0.08)
			squeak = sin(_squeak_phase * TAU * wobble) * _squeak_env * 0.045
			_squeak_phase = fmod(_squeak_phase + squeak_inc, 1.0)
			_squeak_env *= 0.9994
		else:
			_squeak_env = 0.0

		# 4. Wanderer footstep thud (heavy retired-mailman pacing)
		var step := 0.0
		if _footstep_env > 0.005:
			step = sin(_footstep_phase * TAU) * _footstep_env * _footstep_volume
			_footstep_phase = fmod(_footstep_phase + step_inc, 1.0)
			_footstep_env *= 0.9972
		else:
			_footstep_env = 0.0

		var out := clampf(hum + roll + squeak + step, -0.85, 0.85)
		_playback.push_frame(Vector2(out, out))
