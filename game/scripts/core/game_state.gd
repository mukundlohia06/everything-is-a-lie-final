extends Node
## Single source of truth for narrative flags, change journaling, progress, and deterministic RNG.
## Autoload facade delegating to FlagStore, ChangeJournal, and RngService (DD-004).

var flags: FlagStore
var journal: ChangeJournal
var rng: RngService

var current_act: int = 1
var current_level_id: StringName = &""
var is_game_active: bool = false


func _enter_tree() -> void:
	flags = FlagStore.new()
	journal = ChangeJournal.new()
	rng = RngService.new()
	flags.flag_value_changed.connect(_on_flag_value_changed)


func _ready() -> void:
	Log.info("GameState", "Initialized with clean state.")


func set_flag(flag_name: StringName, value: Variant) -> void:
	flags.set_flag(flag_name, value)


func get_flag(flag_name: StringName, default_value: Variant = null) -> Variant:
	return flags.get_flag(flag_name, default_value)


func has_flag(flag_name: StringName) -> bool:
	return flags.has_flag(flag_name)


## Authoritative mutator for world and puzzle state changes.
## Updates the change journal, notifies EventBus, and logs the change.
func apply_change(change_id: StringName, metadata: Dictionary = {}) -> void:
	if change_id == &"":
		Log.warn("GameState", "apply_change called with empty change_id.")
		return

	journal.record_change(change_id, metadata)
	Log.info("GameState", "Change applied: %s" % [change_id], metadata)
	EventBus.world_changed.emit(change_id)


func reset_state() -> void:
	flags.clear()
	journal.clear()
	rng.set_master_seed(1337)
	current_act = 1
	current_level_id = &""
	is_game_active = false
	Log.info("GameState", "State reset to defaults.")


func export_state() -> Dictionary:
	return {
		"current_act": current_act,
		"current_level_id": current_level_id,
		"is_game_active": is_game_active,
		"flags": flags.export_state(),
		"journal": journal.export_state(),
		"rng": rng.export_state(),
	}


func import_state(data: Dictionary) -> void:
	current_act = data.get("current_act", 1)
	current_level_id = StringName(data.get("current_level_id", ""))
	is_game_active = data.get("is_game_active", false)
	flags.import_state(data.get("flags", {}))
	journal.import_state(data.get("journal", []))
	rng.import_state(data.get("rng", {}))
	Log.info("GameState", "State imported successfully.")


func _on_flag_value_changed(flag_name: StringName, new_value: Variant, _old_value: Variant) -> void:
	EventBus.flag_changed.emit(flag_name, new_value)
