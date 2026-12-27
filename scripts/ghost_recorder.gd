extends Node

const MAX_FRAMES: int = 10800

var _positions: PackedVector2Array = PackedVector2Array()
var _facings: PackedInt32Array = PackedInt32Array()


func start_recording() -> void:
	_positions.clear()
	_facings.clear()


func record_frame(pos: Vector2, facing: int) -> void:
	if _positions.size() >= MAX_FRAMES:
		return
	_positions.append(pos)
	_facings.append(1 if facing >= 0 else -1)


func commit_and_restart() -> Dictionary:
	var saved: Dictionary = {
		"positions": _positions.duplicate(),
		"facings": _facings.duplicate(),
	}
	start_recording()
	return saved


func has_frames() -> bool:
	return not _positions.is_empty()


func get_frame_count() -> int:
	return _positions.size()