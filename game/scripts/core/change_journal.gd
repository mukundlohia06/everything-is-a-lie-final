class_name ChangeJournal
extends RefCounted
## Append-only chronological journal of world mutations.
## Owned exclusively by GameState (DD-004).
## Guarantees fairness: every puzzle/narrative mutation cites an auditable change.

var _entries: Array[Dictionary] = []


func record_change(change_id: StringName, metadata: Dictionary = {}) -> void:
	var entry: Dictionary = {
		"change_id": change_id,
		"timestamp": Time.get_unix_time_from_system(),
		"metadata": metadata.duplicate(true),
	}
	_entries.append(entry)


func has_change(change_id: StringName) -> bool:
	for entry: Dictionary in _entries:
		if entry.get("change_id") == change_id:
			return true
	return false


func get_entries() -> Array[Dictionary]:
	return _entries.duplicate(true)


func get_entry_count() -> int:
	return _entries.size()


func clear() -> void:
	_entries.clear()


func export_state() -> Array[Dictionary]:
	return _entries.duplicate(true)


func import_state(data: Array) -> void:
	_entries.clear()
	for item: Variant in data:
		if item is Dictionary:
			_entries.append((item as Dictionary).duplicate(true))
