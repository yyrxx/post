extends AnimatableBody2D

const STAND_BAR_PLAYING: Color = Color(0.51, 0.86, 1.0, 0.88)
const STAND_BAR_FROZEN: Color = Color(0.84, 0.97, 1.0, 1.0)

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Node2D = $Visual
@onready var stand_bar: ColorRect = $Visual/StandBar

var _positions: PackedVector2Array = PackedVector2Array()
var _facings: PackedInt32Array = PackedInt32Array()
var _frame_index: int = 0
var _is_playing: bool = false
var _is_frozen_at_end: bool = false
var _pulse_time: float = 0.0


func _ready() -> void:
	clear()


func start_playback(positions: PackedVector2Array, facings: PackedInt32Array) -> void:
	if positions.is_empty():
		clear()
		return

	_positions = positions.duplicate()
	_facings = facings.duplicate()
	_frame_index = 0
	_is_playing = true
	_is_frozen_at_end = false
	_pulse_time = 0.0

	global_position = _positions[0]
	var initial_face: int = _facings[0] if not _facings.is_empty() else 1
	visual.scale.x = 1.0 if initial_face >= 0 else -1.0
	visual.modulate.a = 1.0
	stand_bar.color = STAND_BAR_PLAYING

	visible = true
	collision_shape.set_deferred("disabled", false)


func clear() -> void:
	_positions.clear()
	_facings.clear()
	_frame_index = 0
	_is_playing = false
	_is_frozen_at_end = false
	_pulse_time = 0.0
	visible = false
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)


func is_frozen_at_end() -> bool:
	return _is_frozen_at_end


func _physics_process(delta: float) -> void:
	if not _is_playing or _positions.is_empty():
		return

	if _frame_index < _positions.size():
		global_position = _positions[_frame_index]
		if _frame_index < _facings.size():
			var face: int = _facings[_frame_index]
			visual.scale.x = 1.0 if face >= 0 else -1.0
		_frame_index += 1

		_pulse_time += delta
		visual.modulate.a = 0.86 + 0.14 * sin(_pulse_time * 6.0)

		if _frame_index >= _positions.size():
			_is_frozen_at_end = true
			visual.modulate.a = 1.0
			stand_bar.color = STAND_BAR_FROZEN