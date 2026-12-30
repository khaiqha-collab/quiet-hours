extends CanvasLayer
## Minimal HUD for Quiet Hours vertical slice.
## Displays: thin stamina bar, controls reminder, sensory badges, context prompt,
## optional F1 debug readout (AI state + surface), and status messages.

@onready var _stamina_bar: ProgressBar = $MarginContainer/BottomLeft/StaminaBar
@onready var _prompt_label: Label = $CenterPrompt/PromptLabel
@onready var _debug_label: Label = $TopRight/DebugLabel
@onready var _sensory_label: Label = $TopLeft/SensoryBadge
@onready var _status_panel: PanelContainer = $StatusOverlay
@onready var _status_title: Label = $StatusOverlay/VBox/TitleLabel
@onready var _status_sub: Label = $StatusOverlay/VBox/SubLabel

var _debug_visible: bool = true
var _ai_state_text: String = "PATROL"
var _surface_text: String = "carpet"
var _last_noise_radius: float = 0.0
var _door_unlocked: bool = false


func _ready() -> void:
	_prompt_label.text = ""
	_status_panel.visible = false
	_debug_label.visible = _debug_visible
	_sensory_label.text = ""
	_refresh_debug()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F1:
			_debug_visible = not _debug_visible
			_debug_label.visible = _debug_visible


func set_stamina(current: float, max_value: float) -> void:
	if _stamina_bar != null:
		_stamina_bar.max_value = max_value
		_stamina_bar.value = current


func set_prompt(prompt: String) -> void:
	if _prompt_label != null:
		_prompt_label.text = prompt


func set_sensory_state(tinnitus_active: bool, glasses_lost: bool) -> void:
	if _sensory_label == null:
		return
	var tags: Array[String] = []
	if tinnitus_active:
		tags.append("VETERAN: TINNITUS / HEARING AID OFF")
	if glasses_lost:
		tags.append("BOY: LOST GLASSES")
	_sensory_label.text = "  |  ".join(tags)


func set_ai_state(state_name: String) -> void:
	_ai_state_text = state_name
	_refresh_debug()


func set_surface(surface_type: String) -> void:
	_surface_text = surface_type
	_refresh_debug()


func set_last_noise(radius: float) -> void:
	_last_noise_radius = radius
	_refresh_debug()


func set_door_unlocked(unlocked: bool) -> void:
	_door_unlocked = unlocked
	_refresh_debug()


func show_status(title: String, subtitle: String) -> void:
	_status_title.text = title
	_status_sub.text = subtitle
	_status_panel.visible = true


func _refresh_debug() -> void:
	if _debug_label == null:
		return
	var door_text := "UNLOCKED" if _door_unlocked else "LOCKED"
	_debug_label.text = (
		"AI: %s\nSurface: %s\nLast Noise: %.1fm\nExit Door: %s\n[F1] Toggle Debug"
		% [_ai_state_text, _surface_text, _last_noise_radius, door_text]
	)
