class_name RngService
extends RefCounted
## Deterministic, domain-isolated pseudo-random number generator service.
## Owned exclusively by GameState (TECHNICAL_ARCHITECTURE §7).
## Never relies on global randf() to ensure reproducible replays.

var _generators: Dictionary = {}
var _master_seed: int = 1337


func _init(initial_seed: int = 1337) -> void:
	set_master_seed(initial_seed)


func set_master_seed(seed_val: int) -> void:
	_master_seed = seed_val
	_generators.clear()


func get_rng(domain: StringName) -> RandomNumberGenerator:
	if not _generators.has(domain):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		# Derive domain seed deterministically from master seed + domain hash
		rng.seed = _master_seed ^ int(domain.hash())
		_generators[domain] = rng
	return _generators[domain]


func randf_domain(domain: StringName) -> float:
	return get_rng(domain).randf()


func randi_range_domain(domain: StringName, from: int, to: int) -> int:
	return get_rng(domain).randi_range(from, to)


func export_state() -> Dictionary:
	var state_dict: Dictionary = {
		"master_seed": _master_seed,
		"domains": {}
	}
	for domain: StringName in _generators:
		var rng: RandomNumberGenerator = _generators[domain]
		state_dict["domains"][domain] = {
			"seed": rng.seed,
			"state": rng.state,
		}
	return state_dict


func import_state(data: Dictionary) -> void:
	if data.has("master_seed"):
		_master_seed = int(data["master_seed"])
	_generators.clear()
	var domains: Dictionary = data.get("domains", {})
	for domain_key: Variant in domains:
		var domain_name: StringName = StringName(domain_key)
		var domain_data: Dictionary = domains[domain_key]
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		if domain_data.has("seed"):
			rng.seed = int(domain_data["seed"])
		if domain_data.has("state"):
			rng.state = int(domain_data["state"])
		_generators[domain_name] = rng
