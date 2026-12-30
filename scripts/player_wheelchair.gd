extends CharacterBody3D
## Player controller for The Veteran in a manual wheelchair.
## Tuned for deliberate, strong upper-body pushes, grounded ~1.2m eye height,
## surface physics (carpet / tile / wet drift), silent braking, and noise emission.

signal noise_emitted(origin: Vector3, radius: float)
signal stamina_changed(current: float, max_value: float)
signal interact_prompt_changed(prompt: String)
signal surface_changed(surface_type: String)

@export var ambient_audio_path: NodePath

# Movement tuning (m/s and m/s^2)
@export var max_speed_tile: float = 3.2
@export var max_speed_carpet: float = 2.25
@export var max_speed_wet: float = 3.55
@export var push_acceleration: float = 5.4
@export var sprint_multiplier: float = 1.55
@export var rolling_friction_tile: float = 2.2
@export var rolling_friction_carpet: float = 3.6
@export var rolling_friction_wet: float = 0.75
@export var brake_deceleration: float = 12.0

# Turning tuning (rad/s)
@export var turn_speed: float = 1.85
@export var turn_acceleration: float = 6.5
@export var turn_friction_wet: float = 2.0
@export var turn_friction_dry: float = 8.5

# Stamina tuning
@export var max_stamina: float = 100.0
@export var sprint_drain_per_sec: float = 36.0
@export var stamina_regen_per_sec: float = 20.0

# Noise tuning (meters)
@export var base_roll_noise_tile: float = 4.5
@export var sprint_squeak_noise_tile: float = 11.5
@export var hard_pivot_noise_tile: float = 7.5
@export var noise_emit_interval: float = 0.25

var stamina: float = 100.0
var current_surface: String = "carpet"
var can_move: bool = true

var _angular_vel: float = 0.0
var _gravity: float = 12.0
var _noise_timer: float = 0.0
var _squeak_cooldown: float = 0.0
var _push_bob_phase: float = 0.0
var _base_cam_y: float = 1.2
var _current_interactable: Node = null
var _last_prompt: String = ""
var _ambient_audio: Node
var _exhausted: bool = false

@onready var _camera: Camera3D = $Camera3D
@onready var _surface_ray: RayCast3D = $SurfaceRay
@onready var _interact_ray: RayCast3D = $Camera3D/InteractRay


func _ready() -> void:
	stamina = max_stamina
	if _camera != null:
		_base_cam_y = _camera.position.y
	_ambient_audio = get_node_or_null(ambient_audio_path)
	stamina_changed.emit(stamina, max_stamina)
	surface_changed.emit(current_surface)


func _physics_process(delta: float) -> void:
	if not can_move:
		velocity.x = 0.0
		velocity.z = 0.0
		if _ambient_audio != null and _ambient_audio.has_method("set_wheel_state"):
			_ambient_audio.call("set_wheel_state", 0.0, current_surface)
		return

	_update_surface()

	# Read raw physical keys directly so project works cleanly with zero InputMap issues.
	var push_input := 0.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		push_input += 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		push_input -= 0.72  # Reverse push is slightly slower

	var turn_input := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		turn_input += 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		turn_input -= 1.0

	var braking := Input.is_physical_key_pressed(KEY_SPACE)
	var wants_sprint := Input.is_physical_key_pressed(KEY_SHIFT) and push_input > 0.0 and not braking

	# Stamina handling
	var sprinting := false
	if wants_sprint and not _exhausted and stamina > 1.0:
		sprinting = true
		stamina = maxf(0.0, stamina - sprint_drain_per_sec * delta)
		if stamina <= 0.1:
			_exhausted = true
	else:
		stamina = minf(max_stamina, stamina + stamina_regen_per_sec * delta)
		if _exhausted and stamina >= 25.0:
			_exhausted = false
	stamina_changed.emit(stamina, max_stamina)

	# Turning / pivoting with subtle wet-floor drift
	var target_ang_vel := turn_input * turn_speed
	if braking:
		_angular_vel = move_toward(_angular_vel, 0.0, turn_friction_dry * 2.0 * delta)
	elif absf(turn_input) > 0.01:
		var accel := turn_acceleration * (0.65 if current_surface == "wet" else 1.0)
		_angular_vel = move_toward(_angular_vel, target_ang_vel, accel * delta)
	else:
		var turn_fric := turn_friction_wet if current_surface == "wet" else turn_friction_dry
		_angular_vel = move_toward(_angular_vel, 0.0, turn_fric * delta)
	rotate_y(_angular_vel * delta)

	# Forward vector (-Z in Godot local space)
	var forward := -global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	var max_speed := max_speed_tile
	var friction := rolling_friction_tile
	match current_surface:
		"carpet":
			max_speed = max_speed_carpet
			friction = rolling_friction_carpet
		"wet":
			max_speed = max_speed_wet
			friction = rolling_friction_wet

	if sprinting:
		max_speed *= sprint_multiplier

	if braking:
		# Silent brake locks wheels quickly without emitting a squeak.
		horiz_vel = horiz_vel.move_toward(Vector3.ZERO, brake_deceleration * delta)
	elif absf(push_input) > 0.01:
		var accel := push_acceleration * (sprint_multiplier if sprinting else 1.0)
		if current_surface == "carpet":
			accel *= 0.82
		elif current_surface == "wet":
			accel *= 0.72  # Slight wheel spin when accelerating on wet tile

		var desired_vel := forward * (push_input * max_speed)
		if current_surface == "wet":
			# Preserve lateral momentum so the chair subtly drifts on wet spills.
			horiz_vel = horiz_vel.move_toward(desired_vel, accel * 0.65 * delta)
		else:
			# On dry floors, align velocity smoothly toward chair facing.
			horiz_vel = horiz_vel.move_toward(desired_vel, accel * delta)
	else:
		horiz_vel = horiz_vel.move_toward(Vector3.ZERO, friction * delta)

	# Apply gravity
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	velocity.x = horiz_vel.x
	velocity.z = horiz_vel.z
	move_and_slide()

	var speed := Vector2(velocity.x, velocity.z).length()

	# Subtle deliberate push-cycle camera cadence (composed, not nauseating)
	if _camera != null:
		if speed > 0.25 and not braking:
			_push_bob_phase += delta * (4.8 if sprinting else 3.2)
			_camera.position.y = _base_cam_y + sin(_push_bob_phase) * (0.022 if sprinting else 0.012)
		else:
			_camera.position.y = lerpf(_camera.position.y, _base_cam_y, 6.0 * delta)

	# Feed continuous rolling sound into procedural ambient audio
	if _ambient_audio != null and _ambient_audio.has_method("set_wheel_state"):
		_ambient_audio.call("set_wheel_state", speed, current_surface)

	# Noise emission & wheel squeak feedback
	_squeak_cooldown = maxf(0.0, _squeak_cooldown - delta)
	_noise_timer -= delta
	var hard_pivot := absf(_angular_vel) > 1.35 and current_surface != "carpet" and not braking

	if _noise_timer <= 0.0:
		var emitted_radius := 0.0
		if sprinting and speed > 0.9:
			emitted_radius = sprint_squeak_noise_tile
			if current_surface == "carpet":
				emitted_radius *= 0.5
			elif _squeak_cooldown <= 0.0 and _ambient_audio != null and _ambient_audio.has_method("trigger_squeak"):
				_ambient_audio.call("trigger_squeak", 0.95)
				_squeak_cooldown = 0.75
		elif hard_pivot:
			emitted_radius = hard_pivot_noise_tile
			if _squeak_cooldown <= 0.0 and _ambient_audio != null and _ambient_audio.has_method("trigger_squeak"):
				_ambient_audio.call("trigger_squeak", 0.6)
				_squeak_cooldown = 0.9
		elif speed > 0.6 and not braking:
			emitted_radius = base_roll_noise_tile * (speed / max_speed_tile)
			if current_surface == "carpet":
				emitted_radius *= 0.5
			elif current_surface == "wet":
				emitted_radius *= 1.15

		if emitted_radius > 0.5:
			noise_emitted.emit(global_position, emitted_radius)
		_noise_timer = noise_emit_interval

	_update_interactable()


func _unhandled_input(event: InputEvent) -> void:
	if not can_move:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E and _current_interactable != null:
			if _current_interactable.has_method("interact"):
				_current_interactable.call("interact")


func _update_surface() -> void:
	if _surface_ray == null:
		return
	_surface_ray.force_raycast_update()
	if _surface_ray.is_colliding():
		var collider := _surface_ray.get_collider()
		if collider != null:
			var new_surface := current_surface
			if collider.has_meta("surface_type"):
				new_surface = str(collider.get_meta("surface_type"))
			elif collider.is_in_group("surface_wet"):
				new_surface = "wet"
			elif collider.is_in_group("surface_carpet"):
				new_surface = "carpet"
			elif collider.is_in_group("surface_tile"):
				new_surface = "tile"

			if new_surface != current_surface:
				current_surface = new_surface
				surface_changed.emit(current_surface)


func _update_interactable() -> void:
	var found: Node = null
	var prompt := ""
	if _interact_ray != null:
		_interact_ray.force_raycast_update()
		if _interact_ray.is_colliding():
			var collider := _interact_ray.get_collider()
			if collider != null and collider.has_method("get_prompt"):
				prompt = str(collider.call("get_prompt"))
				if prompt != "":
					found = collider

	_current_interactable = found
	if prompt != _last_prompt:
		_last_prompt = prompt
		interact_prompt_changed.emit(prompt)
