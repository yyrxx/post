extends Area2D

signal pressed_changed(is_pressed: bool)

const COLOR_IDLE: Color = Color(0.94, 0.71, 0.16, 1.0)
const COLOR_PRESSED: Color = Color(0.24, 0.84, 0.46, 1.0)
const CAP_Y_IDLE: float = -18.0
const CAP_Y_PRESSED: float = -10.0

@onready var cap: ColorRect = $Cap
@onready var glow: ColorRect = $Glow

var _bodies_on_button: Array[Node2D] = []
var _is_pressed: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_apply_visual()


func is_pressed() -> bool:
	return _is_pressed


func reset_state() -> void:
	_bodies_on_button.clear()
	_set_pressed(false)


func _on_body_entered(body: Node2D) -> void:
	if not _bodies_on_button.has(body):
		_bodies_on_button.append(body)
	_set_pressed(true)


func _on_body_exited(body: Node2D) -> void:
	_bodies_on_button.erase(body)
	_set_pressed(not _bodies_on_button.is_empty())


func _set_pressed(pressed: bool) -> void:
	if _is_pressed == pressed:
		return
	_is_pressed = pressed
	_apply_visual()
	pressed_changed.emit(_is_pressed)


func _apply_visual() -> void:
	if not is_node_ready():
		return
	if _is_pressed:
		cap.offset_top = CAP_Y_PRESSED
		cap.color = COLOR_PRESSED
		glow.color = Color(0.24, 0.84, 0.46, 0.35)
	else:
		cap.offset_top = CAP_Y_IDLE
		cap.color = COLOR_IDLE
		glow.color = Color(0.94, 0.71, 0.16, 0.22)