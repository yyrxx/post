extends Node2D

enum GameState {
	PLAYING,
	WON,
	LOST,
}

const LEVEL_TIME_SECONDS: float = 30.0

@onready var level: Node2D = $Level1
@onready var player: CharacterBody2D = $Player
@onready var ghost: AnimatableBody2D = $Ghost
@onready var ghost_recorder: Node = $GhostRecorder
@onready var hud: CanvasLayer = $HUD
@onready var touch_controls: CanvasLayer = $TouchControls

var _state: GameState = GameState.PLAYING
var _time_left: float = LEVEL_TIME_SECONDS


func _ready() -> void:
	level.letter_delivered.connect(_on_letter_delivered)
	touch_controls.rewind_pressed.connect(_on_rewind_pressed)
	touch_controls.restart_pressed.connect(_on_restart_pressed)
	hud.retry_pressed.connect(_on_restart_pressed)
	_start_fresh_run()


func _physics_process(delta: float) -> void:
	if _state != GameState.PLAYING:
		return

	ghost_recorder.record_frame(player.global_position, player.facing_direction)

	_time_left = maxf(_time_left - delta, 0.0)
	hud.update_timer(_time_left, LEVEL_TIME_SECONDS)
	if _time_left <= 0.0:
		_on_time_expired()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rewind") and _state == GameState.PLAYING:
		_on_rewind_pressed()
	elif event.is_action_pressed("restart"):
		_on_restart_pressed()


func _start_fresh_run() -> void:
	_state = GameState.PLAYING
	_time_left = LEVEL_TIME_SECONDS

	touch_controls.release_all()
	touch_controls.visible = true
	touch_controls.set_rewind_enabled(true)

	level.reset_level()
	ghost.set_physics_process(true)
	ghost.clear()
	ghost_recorder.start_recording()

	player.set_physics_process(true)
	player.reset_to(level.get_spawn_position())

	hud.hide_overlay()
	hud.update_timer(_time_left, LEVEL_TIME_SECONDS)
	hud.set_status("اصعد إلى الزر الذهبي ثم اضغط «إعادة الزمن»")


func _on_rewind_pressed() -> void:
	if _state != GameState.PLAYING or not ghost_recorder.has_frames():
		return

	touch_controls.release_all()
	var saved_run: Dictionary = ghost_recorder.commit_and_restart()
	var saved_positions: PackedVector2Array = saved_run["positions"]
	var saved_facings: PackedInt32Array = saved_run["facings"]

	level.reset_level()
	ghost.set_physics_process(true)
	ghost.start_playback(saved_positions, saved_facings)

	player.reset_to(level.get_spawn_position())
	_time_left = LEVEL_TIME_SECONDS
	hud.update_timer(_time_left, LEVEL_TIME_SECONDS)
	hud.set_status("الشبح يثبّت الزر — اعبر الباب والجسر إلى مكتب البريد!")


func _on_restart_pressed() -> void:
	_start_fresh_run()


func _on_letter_delivered() -> void:
	if _state != GameState.PLAYING:
		return
	_state = GameState.WON
	touch_controls.release_all()
	touch_controls.visible = false
	player.set_physics_process(false)
	ghost.set_physics_process(false)
	hud.show_win(_time_left)


func _on_time_expired() -> void:
	if _state != GameState.PLAYING:
		return
	_state = GameState.LOST
	touch_controls.release_all()
	touch_controls.visible = false
	player.set_physics_process(false)
	ghost.set_physics_process(false)
	hud.show_lose()