class_name SimRng
extends RefCounted
## Aliran acak ber-seed per sistem, supaya satu sistem tidak menggeser hasil sistem lain.

var world_seed: int

var _streams: Dictionary[StringName, RandomNumberGenerator] = {}


func _init(p_world_seed: int) -> void:
	world_seed = p_world_seed


func stream(stream_name: StringName) -> RandomNumberGenerator:
	if not _streams.has(stream_name):
		var rng := RandomNumberGenerator.new()
		rng.seed = ("%d/%s" % [world_seed, stream_name]).sha256_text().left(15).hex_to_int()
		_streams[stream_name] = rng
	return _streams[stream_name]
