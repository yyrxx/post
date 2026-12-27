extends CanvasLayer

signal rewind_pressed
signal restart_pressed

@export var rewind_enabled: bool = false

const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"jump"]
const IDLE_MODULATE: Color = Color(1.0, 1.0, 1.0, 0.78)
const PRESSED_MODULATE: Color = Color(1.0, 1.0, 1.0, 1.0)
const DISABLED_MODULATE: Color = Color(1.0, 1.0, 1.0, 0.32)

@onready var left_btn: Control = $Root/LeftCluster/LeftBtn
@onready var right_btn: Control = $Root/LeftCluster/RightBtn
@onready var jump_btn: Control = $Root/RightCluster/JumpBtn
@onready var rewind_btn: Control = $Root/RightCluster/RewindBtn
@onready var restart_btn: Control = $Root/TopRightCluster/RestartBtn

var _active_touches: Dictionary = {}
var _mouse_action: StringName = &""


func _ready() -> void:
	_update_visuals()


func _exit_tree() -> void:
	release_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		release_all()


func set_rewind_enabled(enabled: bool) -> void:
	rewind_enabled = enabled
	_update_visuals()


func release_all() -> void:
	_active_touches.clear()
	_mouse_action = &""
	for action in MOVE_ACTIONS:
		if Input.is_action_pressed(action):
			Input.action_release(action)
	_update_visuals()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event
		if touch_event.pressed:
			var hit_action: StringName = _get_action_at_position(touch_event.position)
			if hit_action == &"rewind":
				if rewind_enabled:
					rewind_pressed.emit()
			elif hit_action == &"restart":
				restart_pressed.emit()
			elif hit_action != &"":
				_active_touches[touch_event.index] = hit_action
				_sync_movement_actions()
		else:
			if _active_touches.erase(touch_event.index):
				_sync_movement_actions()
	elif event is InputEventScreenDrag:
		var drag_event: InputEventScreenDrag = event
		var hit_action: StringName = _get_action_at_position(drag_event.position)
		if hit_action == &"rewind" or hit_action == &"restart":
			hit_action = &""
		var had_touch: bool = _active_touches.has(drag_event.index)
		var prev_action: StringName = _active_touches.get(drag_event.index, &"")
		if prev_action != hit_action:
			if hit_action != &"":
				_active_touches[drag_event.index] = hit_action
				_sync_movement_actions()
			elif had_touch:
				_active_touches.erase(drag_event.index)
				_sync_movement_actions()
	elif event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_event.pressed:
			var hit_action: StringName = _get_action_at_position(mouse_event.position)
			if hit_action == &"rewind":
				if rewind_enabled:
					rewind_pressed.emit()
			elif hit_action == &"restart":
				restart_pressed.emit()
			elif hit_action != &"":
				_mouse_action = hit_action
				_sync_movement_actions()
		else:
			if _mouse_action != &"":
				_mouse_action = &""
				_sync_movement_actions()


func _get_action_at_position(pos: Vector2) -> StringName:
	if left_btn.get_global_rect().has_point(pos):
		return &"move_left"
	if right_btn.get_global_rect().has_point(pos):
		return &"move_right"
	if jump_btn.get_global_rect().has_point(pos):
		return &"jump"
	if rewind_btn.get_global_rect().has_point(pos):
		return &"rewind"
	if restart_btn.get_global_rect().has_point(pos):
		return &"restart"
	return &""


func _sync_movement_actions() -> void:
	for action in MOVE_ACTIONS:
		var active: bool = (_mouse_action == action)
		if not active:
			for finger_action in _active_touches.values():
				if finger_action == action:
					active = true
					break
		if active and not Input.is_action_pressed(action):
			Input.action_press(action)
		elif not active and Input.is_action_pressed(action):
			Input.action_release(action)
	_update_visuals()


func _update_visuals() -> void:
	if not is_node_ready():
		return
	left_btn.modulate = PRESSED_MODULATE if Input.is_action_pressed("move_left") else IDLE_MODULATE
	right_btn.modulate = PRESSED_MODULATE if Input.is_action_pressed("move_right") else IDLE_MODULATE
	jump_btn.modulate = PRESSED_MODULATE if Input.is_action_pressed("jump") else IDLE_MODULATE
	rewind_btn.modulate = IDLE_MODULATE if rewind_enabled else DISABLED_MODULATE
	restart_btn.modulate = IDLE_MODULATE