extends Node2D

signal letter_delivered

const WIRE_IDLE: Color = Color(0.94, 0.71, 0.16, 0.72)
const WIRE_ACTIVE: Color = Color(0.24, 0.86, 0.48, 0.95)

@onready var spawn_point: Marker2D = $SpawnPoint
@onready var floor_button: Area2D = $FloorButton
@onready var locked_door: StaticBody2D = $LockedDoor
@onready var signal_wire: Line2D = $SignalWire
@onready var mailbox: Area2D = $Mailbox


func _ready() -> void:
	floor_button.pressed_changed.connect(_on_button_pressed_changed)
	mailbox.letter_delivered.connect(_on_letter_delivered)
	signal_wire.default_color = WIRE_IDLE


func get_spawn_position() -> Vector2:
	return spawn_point.global_position


func reset_level() -> void:
	floor_button.reset_state()
	locked_door.reset_immediate()
	mailbox.reset_state()
	signal_wire.default_color = WIRE_IDLE


func _on_button_pressed_changed(is_pressed: bool) -> void:
	locked_door.set_open(is_pressed)
	signal_wire.default_color = WIRE_ACTIVE if is_pressed else WIRE_IDLE


func _on_letter_delivered() -> void:
	letter_delivered.emit()