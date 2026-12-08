extends Node
## Root controller for the main scene (res://scenes/main/main.tscn).
## Coordinates initial startup and serves as anchor for World, UIRoot, and TransitionLayer.

@onready var world: Node3D = $World
@onready var ui_root: CanvasLayer = $UIRoot
@onready var transition_layer: CanvasLayer = $TransitionLayer


func _ready() -> void:
	Log.info("Main", "Everything Is A Lie — Bootstrap initiated.")
	GameState.is_game_active = true
	EventBus.game_started.emit()
	Log.info("Main", "Bootstrap complete. Awaiting level load (M4).")
