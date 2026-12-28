extends Node2D
## Procedural-authored platform layouts: every ID has a distinct route, hazard and secret.

signal letter_delivered
signal secret_collected
var level_id := 1
var secret_found := false
var _goal: Area2D
var _secret: Area2D
var _button: Area2D

func setup(id: int) -> void:
	level_id = id
	_build_layout()

func get_spawn_position() -> Vector2:
	return Vector2(100, 500)

func reset_level() -> void:
	secret_found = false
	if _goal:
		_goal.monitoring = true
	if _secret:
		_secret.visible = true
		_secret.monitoring = true
	if _button:
		_button.set_meta("pressed", false)

func _ready() -> void:
	if get_child_count() == 0: _build_layout()

func _build_layout() -> void:
	for child in get_children(): child.queue_free()
	var width := 2350.0 + float(level_id % 3) * 180.0
	_add_platform(Vector2(width * 0.5, 590), Vector2(width, 80))
	# Distinct route rhythm per level, with elevated platforms and gaps.
	var stride := 170.0 + float((level_id * 17) % 45)
	for i in range(1, 12):
		var x := 120.0 + float(i) * stride
		var y := 470.0 - float((i * (level_id + 2)) % 4) * 65.0
		_add_platform(Vector2(x, y), Vector2(130.0 + float((i + level_id) % 3) * 35.0, 22.0))
		if i % 3 == level_id % 3: _add_hazard(Vector2(x + 55, y - 18))
	# A second visual route makes the layouts meaningful rather than a menu stub.
	for i in range(3):
		_add_platform(Vector2(430.0 + i * 270.0, 300.0 + ((i + level_id) % 2) * 55.0), Vector2(150, 18))
	_goal = _add_pickup(Vector2(width - 120, 515), Color("#f5c451"), "goal")
	_goal.body_entered.connect(_on_goal_body)
	_secret = _add_pickup(Vector2(520.0 + float((level_id * 91) % 900), 235), Color("#b9f5ff"), "secret")
	_secret.body_entered.connect(_on_secret_body)
	_button = _add_pickup(Vector2(700 + float((level_id % 4) * 100), 535), Color("#4de391"), "button")
	# Exit marker and zone label are drawn locally, no external assets required.
	var label := Label.new(); label.text = "%s  •  %s" % [LevelCatalog.get_zone(level_id), LevelCatalog.get_title(level_id)]
	label.position = Vector2(70, 70); label.add_theme_font_size_override("font_size", 24); add_child(label)

func _add_platform(pos: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new(); body.position = pos; body.collision_layer = 1; add_child(body)
	var shape := CollisionShape2D.new(); var rect := RectangleShape2D.new(); rect.size = size; shape.shape = rect; body.add_child(shape)
	var visual := Polygon2D.new(); visual.polygon = PackedVector2Array([Vector2(-size.x/2,-size.y/2), Vector2(size.x/2,-size.y/2), Vector2(size.x/2,size.y/2), Vector2(-size.x/2,size.y/2)]); visual.color = Color("#423f52"); body.add_child(visual)
	return body

func _add_hazard(pos: Vector2) -> void:
	var area := _add_pickup(pos, Color("#ef6461"), "hazard")
	area.body_entered.connect(_on_hazard_body)

func _on_hazard_body(body: Node2D) -> void:
	if body is CharacterBody2D and body.has_method("reset_to"):
		body.reset_to(get_spawn_position())

func _add_pickup(pos: Vector2, color: Color, kind: String) -> Area2D:
	var area := Area2D.new(); area.position = pos; area.set_meta("kind", kind); area.collision_layer = 8; area.collision_mask = 2; add_child(area)
	var shape := CollisionShape2D.new(); var circle := CircleShape2D.new(); circle.radius = 24; shape.shape = circle; area.add_child(shape)
	var poly := Polygon2D.new(); poly.polygon = PackedVector2Array([Vector2(0,-22),Vector2(18,0),Vector2(0,22),Vector2(-18,0)]); poly.color = color; area.add_child(poly)
	return area

func _on_goal_body(body: Node2D) -> void:
	if body.name == "Player": letter_delivered.emit()

func _on_secret_body(body: Node2D) -> void:
	if body.name == "Player" and not secret_found:
		secret_found = true; _secret.visible = false; _secret.monitoring = false; secret_collected.emit()
