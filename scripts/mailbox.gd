extends Area2D

signal letter_delivered

@onready var envelope: Node2D = $Envelope

var _time: float = 0.0
var _delivered: bool = false
var _envelope_base_y: float = 0.0


func _ready() -> void:
	_envelope_base_y = envelope.position.y
	body_entered.connect(_on_body_entered)


func reset_state() -> void:
	_delivered = false
	_time = 0.0
	envelope.visible = true
	envelope.position.y = _envelope_base_y


func _process(delta: float) -> void:
	if _delivered:
		return
	_time += delta
	envelope.position.y = _envelope_base_y + sin(_time * 3.5) * 6.0


func _on_body_entered(_body: Node2D) -> void:
	if _delivered:
		return
	_delivered = true
	envelope.visible = false
	letter_delivered.emit()