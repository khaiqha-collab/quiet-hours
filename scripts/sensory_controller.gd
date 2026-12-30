extends Node
## Manages the two toggleable sensory perspective modes:
##   - T: Veteran — Tinnitus / Missing Hearing Aid (ringing + Ambient_SFX low-pass + vignette)
##   - G: Boy — Lost Glasses (fullscreen Gaussian / DoF blur shader)

signal sensory_state_changed(tinnitus_active: bool, glasses_lost: bool)

@export var tinnitus_audio_path: NodePath
@export var glasses_rect_path: NodePath
@export var vignette_rect_path: NodePath

var tinnitus_active: bool = false
var glasses_lost: bool = false

var _tinnitus_audio: Node
var _glasses_material: ShaderMaterial
var _vignette_material: ShaderMaterial
var _ambient_bus_index: int = -1
var _lpf_effect_index: int = 0

var _glasses_blend: float = 0.0
var _vignette_blend: float = 0.0


func _ready() -> void:
	_tinnitus_audio = get_node_or_null(tinnitus_audio_path)

	var glasses_rect := get_node_or_null(glasses_rect_path) as ColorRect
	if glasses_rect != null and glasses_rect.material is ShaderMaterial:
		_glasses_material = glasses_rect.material as ShaderMaterial

	var vignette_rect := get_node_or_null(vignette_rect_path) as ColorRect
	if vignette_rect != null and vignette_rect.material is ShaderMaterial:
		_vignette_material = vignette_rect.material as ShaderMaterial

	_ambient_bus_index = AudioServer.get_bus_index("Ambient_SFX")
	if _ambient_bus_index != -1:
		AudioServer.set_bus_effect_enabled(_ambient_bus_index, _lpf_effect_index, false)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_T:
			toggle_tinnitus()
		elif event.physical_keycode == KEY_G:
			toggle_glasses()


func toggle_tinnitus() -> void:
	tinnitus_active = not tinnitus_active
	if _tinnitus_audio != null and _tinnitus_audio.has_method("set_active"):
		_tinnitus_audio.call("set_active", tinnitus_active)

	if _ambient_bus_index != -1:
		AudioServer.set_bus_effect_enabled(_ambient_bus_index, _lpf_effect_index, tinnitus_active)

	sensory_state_changed.emit(tinnitus_active, glasses_lost)


func toggle_glasses() -> void:
	glasses_lost = not glasses_lost
	sensory_state_changed.emit(tinnitus_active, glasses_lost)


func _process(delta: float) -> void:
	var target_glasses := 1.0 if glasses_lost else 0.0
	_glasses_blend = move_toward(_glasses_blend, target_glasses, 3.2 * delta)
	if _glasses_material != null:
		_glasses_material.set_shader_parameter("blur_strength", _glasses_blend)

	var target_vignette := 1.0 if tinnitus_active else 0.0
	_vignette_blend = move_toward(_vignette_blend, target_vignette, 2.4 * delta)
	if _vignette_material != null:
		_vignette_material.set_shader_parameter("intensity", _vignette_blend)
