extends Node
## Centralized typed signal hub for cross-system events.
##
## All cross-system signals are declared here and only here (DD-011).
## Subsystems and scene nodes emit through EventBus and subscribe via EventBus.

# --- Lifecycle & Game Flow ---
signal game_started()
signal game_paused(is_paused: bool)

# --- World & State ---
signal world_changed(change_id: StringName)
signal flag_changed(flag_name: StringName, value: Variant)

# --- Level Lifecycle ---
signal level_entered(level_id: StringName)
signal level_exited(level_id: StringName)

# --- Interaction (M3 Foundation) ---
signal interacted(id: StringName, verb: StringName)
signal examined(id: StringName, layer: int)

# --- Settings & Configuration ---
signal settings_changed(key: StringName)


func _ready() -> void:
	Log.info("EventBus", "Initialized.")
