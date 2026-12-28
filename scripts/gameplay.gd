extends Node2D

const CATALOG := preload("res://scripts/level_catalog.gd")
var level_id := 1
var level: Node2D
var player: CharacterBody2D
var ghost: AnimatableBody2D
var recorder: Node
var hud: CanvasLayer
var time_left := 40.0
var running := true

func _ready() -> void:
	level_id = GameManager.current_level
	time_left = CATALOG.get_time(level_id)
	level = $GeneratedLevel; level.setup(level_id); level.letter_delivered.connect(_on_win); level.secret_collected.connect(_on_secret)
	player = $Player; ghost = $Ghost; recorder = $GhostRecorder; hud = $HUD
	player.reset_to(level.get_spawn_position()); recorder.start_recording(); ghost.clear(); hud.set_status("%s — %s" % [CATALOG.get_zone(level_id), CATALOG.get_challenge(level_id)]); hud.update_timer(time_left, time_left)
	$TouchControls.rewind_pressed.connect(_on_rewind); $TouchControls.restart_pressed.connect(_restart); hud.retry_pressed.connect(_restart)

func _physics_process(delta: float) -> void:
	if not running: return
	recorder.record_frame(player.global_position, player.facing_direction); time_left = maxf(time_left - delta, 0); hud.update_timer(time_left, CATALOG.get_time(level_id))
	if time_left <= 0: _lose()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rewind"): _on_rewind()
	if event.is_action_pressed("restart"): _restart()

func _on_rewind() -> void:
	if not running or not recorder.has_frames(): return
	var saved := recorder.commit_and_restart(); ghost.start_playback(saved["positions"], saved["facings"]); player.reset_to(level.get_spawn_position()); time_left = CATALOG.get_time(level_id); hud.set_status("الشبح يعيد مسارك — اعبر الطريق الآن")

func _restart() -> void:
	get_tree().reload_current_scene()

func _on_secret() -> void:
	hud.set_status("وجدت الرسالة السرية! أكمل التسليم.")

func _on_win() -> void:
	if not running: return
	running = false; SaveManager.complete_level(level_id, time_left, level.secret_found); hud.show_win(time_left)

func _lose() -> void:
	running = false; hud.show_lose()
