extends CharacterBody3D
## Named Resident AI: "The Wanderer" (Retired Mailman)
## Clear 3-state machine: PATROL -> INVESTIGATE -> CHASE
## Uses NavigationAgent3D, forward vision cone with wall/desk raycast check,
## and responds to the player's `noise_emitted` signal.

enum State { PATROL, INVESTIGATE, CHASE }

signal state_changed(state_name: String)
signal player_caught()

@export var player_path: NodePath
@export var ambient_audio_path: NodePath
@export var patrol_points: Array[NodePath] = []

@export var patrol_speed: float = 1.45
@export var investigate_speed: float = 2.05
@export var chase_speed: float = 3.05
@export var turn_speed: float = 4.2

@export var vision_range: float = 10.5
@export var vision_half_angle_deg: float = 42.0
@export var close_sense_radius: float = 2.6
@export var catch_radius: float = 1.15
@export var lose_sight_grace_time: float = 2.8
@export var investigate_pause_time: float = 2.4

var current_state: State = State.PATROL
var _waypoint_index: int = 0
var _waypoints: Array[Vector3] = []
var _player: Node3D
var _ambient_audio: Node
var _investigate_target: Vector3 = Vector3.ZERO
var _state_timer: float = 0.0
var _lost_sight_timer: float = 0.0
var _step_timer: float = 0.0
var _gravity: float = 12.0
var _active: bool = true
var _nav_ready: bool = false

@onready var _nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var _debug_indicator: MeshInstance3D = $DebugIndicator
var _indicator_material: StandardMaterial3D


func _ready() -> void:
	_player = get_node_or_null(player_path) as Node3D
	_ambient_audio = get_node_or_null(ambient_audio_path)

	for path in patrol_points:
		var node := get_node_or_null(path) as Node3D
		if node != null:
			_waypoints.append(node.global_position)

	if _debug_indicator != null:
		_indicator_material = StandardMaterial3D.new()
		_indicator_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_indicator_material.albedo_color = Color(0.25, 0.85, 0.45)
		_debug_indicator.material_override = _indicator_material

	_nav_agent.path_desired_distance = 0.55
	_nav_agent.target_desired_distance = 0.75

	_set_state(State.PATROL)


func set_navigation_ready(ready: bool) -> void:
	_nav_ready = ready
	if _nav_ready and _waypoints.size() > 0:
		_nav_agent.target_position = _waypoints[_waypoint_index]


func set_active(active: bool) -> void:
	_active = active


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F1 and _debug_indicator != null:
			_debug_indicator.visible = not _debug_indicator.visible


func on_noise_heard(origin: Vector3, radius: float) -> void:
	if not _active:
		return
	var dist := global_position.distance_to(origin)
	if dist <= radius:
		# Very close loud movement triggers immediate CHASE; distant noise triggers INVESTIGATE.
		if dist <= close_sense_radius + 1.8 and radius >= 7.0:
			_set_state(State.CHASE)
			_lost_sight_timer = 0.0
		elif current_state != State.CHASE:
			_investigate_target = origin
			_set_state(State.INVESTIGATE)
			_state_timer = 0.65  # Brief pause to turn & listen before moving
			_nav_agent.target_position = _investigate_target


func _physics_process(delta: float) -> void:
	if not _active or not _nav_ready:
		return

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	var sees_player := _can_see_player()

	# Check catch condition
	if _player != null:
		var flat_dist := Vector2(
			global_position.x - _player.global_position.x,
			global_position.z - _player.global_position.z
		).length()
		if flat_dist <= catch_radius:
			_active = false
			velocity = Vector3.ZERO
			player_caught.emit()
			return

	match current_state:
		State.PATROL:
			if sees_player:
				_set_state(State.CHASE)
				_lost_sight_timer = 0.0
			else:
				_do_patrol(delta)

		State.INVESTIGATE:
			if sees_player:
				_set_state(State.CHASE)
				_lost_sight_timer = 0.0
			else:
				_do_investigate(delta)

		State.CHASE:
			if _player != null:
				_nav_agent.target_position = _player.global_position
				_move_along_path(chase_speed, delta)
			if sees_player:
				_lost_sight_timer = 0.0
			else:
				_lost_sight_timer += delta
				if _lost_sight_timer >= lose_sight_grace_time:
					_investigate_target = _player.global_position if _player != null else global_position
					_set_state(State.INVESTIGATE)
					_state_timer = 0.0
					_nav_agent.target_position = _investigate_target

	move_and_slide()

	# Rhythmic footstep thuds (muffled when player enables Tinnitus)
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	if horiz_speed > 0.35:
		_step_timer -= delta * (horiz_speed / patrol_speed)
		if _step_timer <= 0.0:
			_step_timer = 0.68
			if _ambient_audio != null and _ambient_audio.has_method("trigger_footstep") and _player != null:
				var d := global_position.distance_to(_player.global_position)
				_ambient_audio.call("trigger_footstep", d)


func _do_patrol(delta: float) -> void:
	if _waypoints.is_empty():
		velocity.x = 0.0
		velocity.z = 0.0
		return

	var target := _waypoints[_waypoint_index]
	if _nav_agent.is_navigation_finished() or _flat_distance(global_position, target) < 0.85:
		_waypoint_index = (_waypoint_index + 1) % _waypoints.size()
		_nav_agent.target_position = _waypoints[_waypoint_index]

	_move_along_path(patrol_speed, delta)


func _do_investigate(delta: float) -> void:
	if _state_timer > 0.0:
		# Brief pause turning toward noise source.
		_state_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
		_face_direction(_investigate_target - global_position, delta)
		return

	if _nav_agent.is_navigation_finished() or _flat_distance(global_position, _investigate_target) < 0.9:
		velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
		_lost_sight_timer += delta
		if _lost_sight_timer >= investigate_pause_time:
			_lost_sight_timer = 0.0
			_set_state(State.PATROL)
			if not _waypoints.is_empty():
				_nav_agent.target_position = _waypoints[_waypoint_index]
	else:
		_lost_sight_timer = 0.0
		_move_along_path(investigate_speed, delta)


func _move_along_path(speed: float, delta: float) -> void:
	var next_pos := _nav_agent.get_next_path_position()
	var dir := next_pos - global_position
	dir.y = 0.0
	if dir.length_squared() < 0.001:
		velocity.x = move_toward(velocity.x, 0.0, 6.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 6.0 * delta)
		return

	dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	_face_direction(dir, delta)


func _face_direction(dir: Vector3, delta: float) -> void:
	dir.y = 0.0
	if dir.length_squared() < 0.001:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, turn_speed * delta)


func _can_see_player() -> bool:
	if _player == null:
		return false

	var eye_pos := global_position + Vector3(0.0, 1.55, 0.0)
	var player_pos := _player.global_position + Vector3(0.0, 1.0, 0.0)
	var to_player := player_pos - eye_pos
	var dist := to_player.length()
	if dist > vision_range:
		return false

	var forward := -global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var flat_dir := Vector3(to_player.x, 0.0, to_player.z).normalized()
	var dot := forward.dot(flat_dir)
	var angle_deg := rad_to_deg(acos(clampf(dot, -1.0, 1.0)))
	if angle_deg > vision_half_angle_deg:
		return false

	# Raycast line-of-sight check (walls & nurse's station block sight).
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye_pos, player_pos)
	query.exclude = [get_rid()]
	var result := space_state.intersect_ray(query)
	if result.is_empty():
		return false
	return result.collider == _player


func _set_state(new_state: State) -> void:
	current_state = new_state
	var state_name := "PATROL"
	var color := Color(0.25, 0.85, 0.45)  # Subtle green when patrolling

	match current_state:
		State.PATROL:
			state_name = "PATROL"
			color = Color(0.25, 0.85, 0.45)
		State.INVESTIGATE:
			state_name = "INVESTIGATE"
			color = Color(0.95, 0.72, 0.15)  # Amber
		State.CHASE:
			state_name = "CHASE"
			color = Color(0.95, 0.22, 0.18)  # Red

	if _indicator_material != null:
		_indicator_material.albedo_color = color
	state_changed.emit(state_name)


func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
