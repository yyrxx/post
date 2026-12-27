extends CharacterBody2D

const MOVE_SPEED: float = 280.0
const JUMP_VELOCITY: float = -560.0
const GRAVITY: float = 1400.0
const COYOTE_TIME: float = 0.10
const JUMP_BUFFER_TIME: float = 0.12
const FALL_LIMIT_Y: float = 900.0

@onready var visual: Node2D = $Visual

var facing_direction: int = 1
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _spawn_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	_spawn_position = global_position


func reset_to(spawn_pos: Vector2) -> void:
	_spawn_position = spawn_pos
	global_position = spawn_pos
	velocity = Vector2.ZERO
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	facing_direction = 1
	if visual != null:
		visual.scale.x = 1.0


func _physics_process(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.55

	var direction: float = Input.get_axis("move_left", "move_right")
	if not is_zero_approx(direction):
		velocity.x = direction * MOVE_SPEED
		var new_facing: int = 1 if direction > 0.0 else -1
		if new_facing != facing_direction:
			facing_direction = new_facing
			visual.scale.x = float(facing_direction)
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 12.0 * delta)

	move_and_slide()

	if global_position.y > FALL_LIMIT_Y:
		reset_to(_spawn_position)