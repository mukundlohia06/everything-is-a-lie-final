class_name PlayerController
extends CharacterBody3D
## First-person CharacterBody3D controller coordinating movement, jumping, and gravity.
## Delegates input polling to PlayerInput and look rotation to PlayerCamera.

signal jumped()
signal landed()

@export_group("Movement")
## Standard walking speed in meters per second.
@export_range(0.5, 20.0, 0.1) var walk_speed: float = 3.5
## Multiplier applied to walk_speed when walk_modifier is held (brisk walk = 1.4x).
@export_range(1.0, 3.0, 0.05) var brisk_speed_multiplier: float = 1.4
## Horizontal acceleration on the floor in m/s^2.
@export_range(1.0, 100.0, 0.5) var ground_acceleration: float = 28.0
## Horizontal deceleration on the floor in m/s^2 when no movement input is pressed.
@export_range(1.0, 100.0, 0.5) var ground_deceleration: float = 32.0
## Horizontal acceleration while airborne in m/s^2.
@export_range(0.0, 50.0, 0.5) var air_acceleration: float = 8.0

@export_group("Jump & Gravity")
## Enables or disables jumping (disabled by default per GAME_DESIGN.md).
@export var can_jump: bool = false
## Vertical impulse applied on jump in meters per second (used only when can_jump is enabled).
@export_range(0.0, 20.0, 0.1) var jump_velocity: float = 4.5
## Downward gravitational acceleration in m/s^2.
@export_range(0.0, 40.0, 0.1) var gravity: float = 9.8

@export_group("Components")
@export var player_input: PlayerInput
@export var player_camera: PlayerCamera

var _was_on_floor: bool = false
var _is_paused: bool = false


func _ready() -> void:
	if player_input != null:
		player_input.look_requested.connect(_on_look_requested)
		player_input.pause_requested.connect(_on_pause_requested)
		player_input.resume_requested.connect(_on_resume_requested)
	else:
		Log.warn("PlayerController", "player_input is not assigned.")

	if player_camera == null:
		Log.warn("PlayerController", "player_camera is not assigned.")

	var event_bus: Node = get_node_or_null("/root/EventBus")
	if event_bus != null and not event_bus.game_paused.is_connected(_on_game_paused):
		event_bus.game_paused.connect(_on_game_paused)

	_was_on_floor = is_on_floor()
	Log.info("PlayerController", "PlayerRig initialized.")


func _physics_process(delta: float) -> void:
	if _is_paused:
		velocity = Vector3.ZERO
		return

	var on_floor: bool = is_on_floor()
	if on_floor and not _was_on_floor:
		landed.emit()
	_was_on_floor = on_floor

	_apply_gravity_and_jump(delta, on_floor)
	_apply_horizontal_movement(delta, on_floor)
	move_and_slide()


## Returns the brisk movement speed in meters per second.
func get_brisk_speed() -> float:
	return walk_speed * brisk_speed_multiplier


## Returns true while the player controller is paused.
func is_paused() -> bool:
	return _is_paused


func _apply_gravity_and_jump(delta: float, on_floor: bool) -> void:
	if not on_floor:
		velocity.y -= gravity * delta
		return

	if velocity.y < 0.0:
		velocity.y = 0.0

	if can_jump and player_input != null and player_input.is_jump_just_pressed():
		velocity.y = jump_velocity
		jumped.emit()


func _apply_horizontal_movement(delta: float, on_floor: bool) -> void:
	var input_dir: Vector2 = Vector2.ZERO
	var is_brisk: bool = false
	if player_input != null:
		input_dir = player_input.get_move_input()
		is_brisk = player_input.is_running()

	var wish_dir: Vector3 = transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	wish_dir.y = 0.0
	var input_magnitude: float = minf(input_dir.length(), 1.0)
	if wish_dir.length_squared() > 0.0001:
		wish_dir = wish_dir.normalized() * input_magnitude
	else:
		wish_dir = Vector3.ZERO

	var target_speed: float = get_brisk_speed() if is_brisk else walk_speed
	var target_velocity: Vector3 = wish_dir * target_speed

	var rate: float
	if on_floor:
		rate = ground_acceleration if wish_dir != Vector3.ZERO else ground_deceleration
	else:
		rate = air_acceleration if wish_dir != Vector3.ZERO else 0.0

	if rate > 0.0:
		velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)


func _on_look_requested(relative: Vector2) -> void:
	if _is_paused:
		return
	if player_camera != null:
		player_camera.apply_look_delta(relative)


func _on_pause_requested() -> void:
	if _is_paused:
		return
	var event_bus: Node = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.game_paused.emit(true)
	else:
		_on_game_paused(true)


func _on_resume_requested() -> void:
	if not _is_paused:
		return
	var event_bus: Node = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.game_paused.emit(false)
	else:
		_on_game_paused(false)


func _on_game_paused(paused: bool) -> void:
	if _is_paused == paused:
		return
	_is_paused = paused
	if _is_paused:
		velocity = Vector3.ZERO
	if player_input != null:
		player_input.set_paused(_is_paused)
