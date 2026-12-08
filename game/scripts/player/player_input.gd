class_name PlayerInput
extends Node
## Reads mapped input actions for the first-person player rig.
## Separates device input polling and mouse capture management from movement and camera logic.

signal look_requested(relative: Vector2)
signal mouse_capture_changed(is_captured: bool)
signal pause_requested()
signal resume_requested()

const ACTION_MOVE_LEFT: StringName = &"move_left"
const ACTION_MOVE_RIGHT: StringName = &"move_right"
const ACTION_MOVE_FORWARD: StringName = &"move_forward"
const ACTION_MOVE_BACK: StringName = &"move_back"
const ACTION_WALK_MODIFIER: StringName = &"walk_modifier"
const ACTION_JUMP: StringName = &"jump"
const ACTION_PAUSE: StringName = &"pause"

## Whether mouse capture is acquired automatically when entering the scene tree.
@export var capture_mouse_on_ready: bool = true

var _is_input_enabled: bool = true
var _is_paused: bool = false


func _ready() -> void:
	if capture_mouse_on_ready:
		set_mouse_captured(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not _is_paused:
			pause_requested.emit()
		if is_mouse_captured():
			set_mouse_captured(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION_PAUSE):
		if not _is_paused:
			pause_requested.emit()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_LEFT and mouse_button.pressed:
			if _is_paused:
				resume_requested.emit()
				get_viewport().set_input_as_handled()
			elif _is_input_enabled and not is_mouse_captured():
				set_mouse_captured(true)
				get_viewport().set_input_as_handled()
		return

	if not _is_input_enabled or _is_paused:
		return

	if event is InputEventMouseMotion and is_mouse_captured():
		var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
		if mouse_motion.relative != Vector2.ZERO:
			look_requested.emit(mouse_motion.relative)


## Returns normalized movement input in local XZ coordinates (x = strafe, y = forward/back).
func get_move_input() -> Vector2:
	if not _is_input_enabled or _is_paused:
		return Vector2.ZERO
	return Input.get_vector(
		ACTION_MOVE_LEFT,
		ACTION_MOVE_RIGHT,
		ACTION_MOVE_FORWARD,
		ACTION_MOVE_BACK
	)


## Returns true while the brisk-walk modifier action (walk_modifier) is held.
func is_running() -> bool:
	if not _is_input_enabled or _is_paused:
		return false
	return Input.is_action_pressed(ACTION_WALK_MODIFIER)


## Returns true on the frame the jump action is pressed.
func is_jump_just_pressed() -> bool:
	if not _is_input_enabled or _is_paused:
		return false
	return Input.is_action_just_pressed(ACTION_JUMP)


## Updates paused state, toggling gameplay input and mouse capture consistently.
func set_paused(paused: bool) -> void:
	if _is_paused == paused:
		return
	_is_paused = paused
	set_input_enabled(not _is_paused)
	if not _is_paused:
		set_mouse_captured(true)


## Returns true when input is currently in the paused state.
func is_paused() -> bool:
	return _is_paused


## Enables or disables gameplay input processing.
func set_input_enabled(enabled: bool) -> void:
	_is_input_enabled = enabled
	if not _is_input_enabled and is_mouse_captured():
		set_mouse_captured(false)


## Returns true when gameplay input is currently enabled.
func is_input_enabled() -> bool:
	return _is_input_enabled


## Captures or releases the mouse cursor.
func set_mouse_captured(captured: bool) -> void:
	var target_mode: Input.MouseMode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode == target_mode:
		return
	Input.mouse_mode = target_mode
	mouse_capture_changed.emit(captured)
	Log.debug("PlayerInput", "Mouse capture changed.", {"captured": captured})


## Returns true when the mouse cursor is captured.
func is_mouse_captured() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
