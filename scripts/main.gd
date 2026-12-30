extends Node3D
## Orchestrates the Quiet Hours vertical slice:
##   - Bakes NavigationRegion3D automatically at runtime (zero editor clicks needed)
##   - Connects player, Wanderer AI, HUD, sensory toggles, unlock switch, exit door
##   - Drives subtle fluorescent flicker as a visual cue during Tinnitus mode

@onready var _nav_region: NavigationRegion3D = $NavigationRegion3D
@onready var _player: CharacterBody3D = $PlayerWheelchair
@onready var _wanderer: CharacterBody3D = $WandererAI
@onready var _hud: CanvasLayer = $HUD
@onready var _sensory: Node = $SensoryController

@onready var _unlock_button: StaticBody3D = $NavigationRegion3D/Interactables/UnlockButton
@onready var _unlock_light: OmniLight3D = $NavigationRegion3D/Interactables/UnlockButton/StatusLight
@onready var _unlock_mesh: MeshInstance3D = $NavigationRegion3D/Interactables/UnlockButton/ButtonMesh

@onready var _exit_door: StaticBody3D = $NavigationRegion3D/Interactables/ExitDoor
@onready var _exit_door_light: OmniLight3D = $NavigationRegion3D/Interactables/ExitDoor/DoorStatusLight
@onready var _exit_trigger: Area3D = $ElevatorTrigger
@onready var _flicker_light: OmniLight3D = $Lights/CorridorLight2

var _door_unlocked: bool = false
var _door_opened: bool = false
var _round_over: bool = false
var _flicker_time: float = 0.0
var _base_flicker_energy: float = 1.65


func _ready() -> void:
	if _flicker_light != null:
		_base_flicker_energy = _flicker_light.light_energy

	# Tag floor surfaces so the player's downward raycast detects carpet / tile / wet.
	_tag_surface($NavigationRegion3D/RoomFloor, "carpet")
	_tag_surface($NavigationRegion3D/CorridorFloor, "tile")
	_tag_surface($NavigationRegion3D/WetSpill, "wet")

	# Connect player signals
	_player.connect("noise_emitted", Callable(self, "_on_player_noise"))
	_player.connect("stamina_changed", Callable(_hud, "set_stamina"))
	_player.connect("interact_prompt_changed", Callable(_hud, "set_prompt"))
	_player.connect("surface_changed", Callable(_hud, "set_surface"))

	# Connect AI signals
	_wanderer.connect("state_changed", Callable(_hud, "set_ai_state"))
	_wanderer.connect("player_caught", Callable(self, "_on_player_caught"))

	# Connect sensory toggle signals
	_sensory.connect("sensory_state_changed", Callable(_hud, "set_sensory_state"))

	# Connect interactables & elevator finish trigger
	_unlock_button.connect("interacted", Callable(self, "_on_unlock_button_interacted"))
	_exit_door.connect("interacted", Callable(self, "_on_exit_door_interacted"))
	_exit_trigger.body_entered.connect(_on_elevator_entered)

	# Configure initial prompts
	_unlock_button.set("prompt_text", "[E] Press Security Unlock")
	_exit_door.set("prompt_text", "[E] Locked — Unlock at Nurse's Station")
	_hud.call("set_door_unlocked", false)

	# Bake navigation mesh at runtime so Play works immediately without editor setup.
	_bake_navigation_runtime()


func _bake_navigation_runtime() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame

	var nav_mesh := NavigationMesh.new()
	nav_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav_mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nav_mesh.agent_radius = 0.45
	nav_mesh.agent_height = 1.8
	nav_mesh.agent_max_climb = 0.25
	nav_mesh.cell_size = 0.25
	nav_mesh.cell_height = 0.15

	_nav_region.navigation_mesh = nav_mesh
	_nav_region.bake_navigation_mesh(false)

	# Allow one frame for NavigationServer3D to register the new map region.
	await get_tree().physics_frame
	_wanderer.call("set_navigation_ready", true)


func _process(delta: float) -> void:
	if _flicker_light != null:
		_flicker_time += delta
		var wave := sin(_flicker_time * 13.7) * sin(_flicker_time * 5.3)
		if wave > 0.72:
			_flicker_light.light_energy = _base_flicker_energy * 0.35
		else:
			_flicker_light.light_energy = _base_flicker_energy


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if _round_over and event.physical_keycode == KEY_R:
			get_tree().reload_current_scene()


func _on_player_noise(origin: Vector3, radius: float) -> void:
	_hud.call("set_last_noise", radius)
	_wanderer.call("on_noise_heard", origin, radius)


func _on_unlock_button_interacted(_node: Node) -> void:
	if _door_unlocked:
		return
	_door_unlocked = true
	_hud.call("set_door_unlocked", true)
	_unlock_button.set("prompt_text", "Exit Door Unlocked")
	_unlock_button.set("is_enabled", false)
	_exit_door.set("prompt_text", "[E] Open Exit Door")

	if _unlock_light != null:
		_unlock_light.light_color = Color(0.2, 1.0, 0.35)
	if _exit_door_light != null:
		_exit_door_light.light_color = Color(0.2, 1.0, 0.35)
	if _unlock_mesh != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.2, 0.95, 0.35)
		mat.emission_enabled = true
		mat.emission = Color(0.2, 0.95, 0.35)
		mat.emission_energy_multiplier = 1.6
		_unlock_mesh.material_override = mat

	# Unlocking emits a noticeable click the Wanderer can hear if nearby.
	_on_player_noise(_unlock_button.global_position, 8.5)


func _on_exit_door_interacted(_node: Node) -> void:
	if not _door_unlocked or _door_opened:
		return
	_door_opened = true
	_exit_door.set("is_enabled", false)
	_exit_door.set("prompt_text", "")
	# Slide door cleanly open upward out of the way.
	var tween := create_tween()
	tween.tween_property(_exit_door, "position:y", _exit_door.position.y + 2.5, 0.9).set_trans(Tween.TRANS_SINE)
	_on_player_noise(_exit_door.global_position, 7.5)


func _on_elevator_entered(body: Node3D) -> void:
	if body == _player and not _round_over:
		_round_over = true
		_player.set("can_move", false)
		_wanderer.call("set_active", false)
		_hud.call("show_status", "Vertical Slice Complete", "Elevator Reached — Press [R] to Replay")


func _on_player_caught() -> void:
	if _round_over:
		return
	_round_over = true
	_player.set("can_move", false)
	_hud.call("show_status", "Caught", "The Wanderer reached you — Resetting...")
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()


func _tag_surface(node: Node, surface_type: String) -> void:
	if node != null:
		node.set_meta("surface_type", surface_type)
		node.add_to_group("surface_" + surface_type)
