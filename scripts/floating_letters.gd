extends Node2D
## رسائل ورقية تطفو ببطء في هواء المدينة — تفصيل بيئي خفيف جدًا (٥ عناصر فقط).
## ترسم إجرائيًّا وتتحرّك بحركة جيبية بسيطة؛ لا صور ولا جسيمات.

const P := preload("res://scripts/palette.gd")
const SEED_VALUE: int = 90210

var _time: float = 0.0
var _items: Array[Dictionary] = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED_VALUE
	var lanes: Array[Vector2] = [
		Vector2(820.0, 308.0),
		Vector2(1250.0, 232.0),
		Vector2(1600.0, 190.0),
		Vector2(2040.0, 296.0),
		Vector2(2300.0, 262.0),
	]
	for lane in lanes:
		_items.append({
			"origin": lane,
			"drift": rng.randf_range(22.0, 38.0),
			"bob": rng.randf_range(9.0, 16.0),
			"speed": rng.randf_range(0.35, 0.60),
			"phase": rng.randf_range(0.0, TAU),
			"scale": rng.randf_range(0.8, 1.1),
			"tilt": rng.randf_range(-0.22, 0.22),
			"warm": rng.randf() > 0.5,
		})


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for item in _items:
		var origin: Vector2 = item["origin"]
		var speed: float = float(item["speed"])
		var phase: float = float(item["phase"])
		var pos := Vector2(
			origin.x + sin(_time * speed + phase) * float(item["drift"]),
			origin.y + sin(_time * speed * 1.6 + phase * 1.3) * float(item["bob"])
		)
		draw_set_transform(
			pos,
			float(item["tilt"]) + sin(_time * speed * 1.1 + phase) * 0.16,
			Vector2.ONE * float(item["scale"])
		)
		_draw_envelope(bool(item["warm"]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_envelope(warm: bool) -> void:
	var paper: Color = P.PAPER if warm else P.CREAM
	draw_rect(Rect2(-11.0, -7.0, 22.0, 14.0), P.with_alpha(paper, 0.52))
	draw_line(Vector2(-11.0, -7.0), Vector2(0.0, 1.0), P.with_alpha(P.INK, 0.26), 1.2)
	draw_line(Vector2(11.0, -7.0), Vector2(0.0, 1.0), P.with_alpha(P.INK, 0.26), 1.2)
	draw_circle(Vector2(0.0, 0.5), 2.0, P.with_alpha(P.RED, 0.72))
