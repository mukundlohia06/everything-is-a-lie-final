class_name Log
extends RefCounted
## Static structured logging utility for Everything Is A Lie.
##
## Provides uniform console formatting with timestamps, levels, and subsystem tags.
## In release builds, debug logs are automatically suppressed.

enum Level {
	DEBUG,
	INFO,
	WARN,
	ERROR,
}

const LEVEL_NAMES: Dictionary = {
	Level.DEBUG: "DEBUG",
	Level.INFO: "INFO",
	Level.WARN: "WARN",
	Level.ERROR: "ERROR",
}


static func debug(subsystem: String, message: String, context: Dictionary = {}) -> void:
	if not OS.is_debug_build():
		return
	_log(Level.DEBUG, subsystem, message, context)


static func info(subsystem: String, message: String, context: Dictionary = {}) -> void:
	_log(Level.INFO, subsystem, message, context)


static func warn(subsystem: String, message: String, context: Dictionary = {}) -> void:
	_log(Level.WARN, subsystem, message, context)
	push_warning("[%s] %s" % [subsystem, message])


static func error(subsystem: String, message: String, context: Dictionary = {}) -> void:
	_log(Level.ERROR, subsystem, message, context)
	push_error("[%s] %s" % [subsystem, message])


static func _log(level: Level, subsystem: String, message: String, context: Dictionary) -> void:
	var time_str: String = Time.get_time_string_from_system()
	var level_str: String = LEVEL_NAMES.get(level, "UNKNOWN")
	var formatted: String = "[%s] [%s] [%s] %s" % [time_str, level_str, subsystem, message]
	if not context.is_empty():
		formatted += " " + JSON.stringify(context)
	print(formatted)
