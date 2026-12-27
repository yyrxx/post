extends StaticBody2D

const OPEN_OFFSET_Y: float = -118.0
const OPEN_SPEED: float = 520.0
const CLOSE_SPEED: float = 1100.0
const COLOR_CLOSED: Color = Color(0.94, 0.71, 0.16, 1.0)
const COLOR_OPEN: Color = Color(0.24, 0.84, 0.46, 1.0)

@onready var status_light: ColorRect = $Visual/StatusLight

var _closed_y: float = 0.0
var _target_y: float = 0.0
var _is_open: bool = false


func _ready() -> void:
	_closed_y = position.y
	_target_y = _closed_y
	_apply_light()


func set_open(open: bool) -> void:
	_is_open = open
	_target_y = (_closed_y + OPEN_OFFSET_Y) if _is_open else _closed_y
	_apply_light()


func reset_immediate() -> void:
	_is_open = false
	_target_y = _closed_y
	position.y = _closed_y
	_apply_light()


func _physics_process(delta: float) -> void:
	if is_equal_approx(position.y, _target_y):
		return
	var speed: float = OPEN_SPEED if _is_open else CLOSE_SPEED
	position.y = move_toward(position.y, _target_y, speed * delta)


func _apply_light() -> void:
	if not is_node_ready():
		return
	status_light.color = COLOR_OPEN if _is_open else COLOR_CLOSED