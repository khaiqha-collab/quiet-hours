extends Node
## Procedural high-pitched sine wave tinnitus generator (no external audio files required).
## Routed to "Master" so it stays sharp while Ambient_SFX is muffled by its low-pass filter.

@export var primary_freq_hz: float = 3400.0
@export var harmonic_freq_hz: float = 6800.0
@export var max_amplitude: float = 0.08  # Kept gentle for ears during testing
@export var mix_rate: float = 44100.0
@export var fade_speed: float = 2.4

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _phase_primary: float = 0.0
var _phase_harmonic: float = 0.0
var _target_gain: float = 0.0
var _current_gain: float = 0.0


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "TinnitusStreamPlayer"
	_player.bus = &"Master"

	var stream := AudioStreamGenerator.new()
	stream.mix_rate = mix_rate
	stream.buffer_length = 0.25
	_player.stream = stream
	add_child(_player)

	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func set_active(active: bool) -> void:
	_target_gain = 1.0 if active else 0.0


func get_intensity() -> float:
	return _current_gain


func _process(delta: float) -> void:
	_current_gain = move_toward(_current_gain, _target_gain, fade_speed * delta)
	_fill_buffer()


func _fill_buffer() -> void:
	if _playback == null:
		return

	var frames_available := _playback.get_frames_available()
	if frames_available <= 0:
		return

	var inc_primary := primary_freq_hz / mix_rate
	var inc_harmonic := harmonic_freq_hz / mix_rate
	var amp := _current_gain * max_amplitude

	for _i in range(frames_available):
		var sample := 0.0
		if amp > 0.0001:
			sample = (
				sin(_phase_primary * TAU) * 0.85
				+ sin(_phase_harmonic * TAU) * 0.15
			) * amp
		_playback.push_frame(Vector2(sample, sample))
		_phase_primary = fmod(_phase_primary + inc_primary, 1.0)
		_phase_harmonic = fmod(_phase_harmonic + inc_harmonic, 1.0)
