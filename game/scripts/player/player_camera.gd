class_name PlayerCamera
extends Camera3D
## First-person camera controller handling independent horizontal yaw and clamped vertical pitch.

## Mouse look sensitivity in degrees per pixel of pointer movement.
@export_range(0.01, 2.0, 0.01) var mouse_sensitivity: float = 0.15
## Minimum vertical look angle in degrees (looking down).
@export_range(-89.0, 0.0, 1.0) var min_pitch_deg: float = -85.0
## Maximum vertical look angle in degrees (looking up).
@export_range(0.0, 89.0, 1.0) var max_pitch_deg: float = 85.0
## Inverts vertical mouse look when enabled.
@export var invert_y: bool = false

## Target node rotated horizontally (yaw), typically the PlayerRig CharacterBody3D.
@export var yaw_target: Node3D
## Target node rotated vertically (pitch), typically the CameraPivot Node3D.
@export var pitch_target: Node3D

var _pitch_rad: float = 0.0


func _ready() -> void:
	if yaw_target == null:
		Log.warn("PlayerCamera", "yaw_target is not assigned; horizontal look will be ignored.")
	if pitch_target == null:
		Log.warn("PlayerCamera", "pitch_target is not assigned; falling back to self for pitch.")
		pitch_target = self
	_pitch_rad = pitch_target.rotation.x


## Applies relative mouse movement to yaw and clamped pitch independently.
func apply_look_delta(relative: Vector2) -> void:
	if relative == Vector2.ZERO:
		return

	if yaw_target != null:
		var yaw_delta: float = -deg_to_rad(relative.x * mouse_sensitivity)
		yaw_target.rotate_y(yaw_delta)

	if pitch_target != null:
		var y_sign: float = 1.0 if invert_y else -1.0
		var pitch_delta: float = deg_to_rad(relative.y * mouse_sensitivity) * y_sign
		var min_rad: float = deg_to_rad(min_pitch_deg)
		var max_rad: float = deg_to_rad(max_pitch_deg)
		_pitch_rad = clampf(_pitch_rad + pitch_delta, min_rad, max_rad)
		pitch_target.rotation = Vector3(_pitch_rad, 0.0, 0.0)


## Updates mouse sensitivity at runtime within valid bounds.
func set_sensitivity(value: float) -> void:
	mouse_sensitivity = clampf(value, 0.01, 2.0)


## Returns the current vertical pitch in degrees.
func get_pitch_degrees() -> float:
	return rad_to_deg(_pitch_rad)


## Resets camera pitch to level horizon.
func reset_pitch() -> void:
	_pitch_rad = 0.0
	if pitch_target != null:
		pitch_target.rotation = Vector3.ZERO
