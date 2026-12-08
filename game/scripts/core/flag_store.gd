class_name FlagStore
extends RefCounted
## In-memory storage for game and puzzle state flags.
## Owned exclusively by GameState (DD-004).

signal flag_value_changed(flag_name: StringName, new_value: Variant, old_value: Variant)

var _flags: Dictionary = {}


func set_flag(flag_name: StringName, value: Variant) -> bool:
	var old_val: Variant = _flags.get(flag_name, null)
	if old_val == value and _flags.has(flag_name):
		return false
	_flags[flag_name] = value
	flag_value_changed.emit(flag_name, value, old_val)
	return true


func get_flag(flag_name: StringName, default_value: Variant = null) -> Variant:
	return _flags.get(flag_name, default_value)


func has_flag(flag_name: StringName) -> bool:
	return _flags.has(flag_name)


func clear() -> void:
	_flags.clear()


func export_state() -> Dictionary:
	return _flags.duplicate(true)


func import_state(data: Dictionary) -> void:
	_flags = data.duplicate(true)
