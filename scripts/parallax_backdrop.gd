extends ParallaxBackground
## خلفية المدينة: سماء متدرّجة ثابتة + ثلاث طبقات Parallax (نجوم/سحب، مدينة بعيدة
## فيها برج الساعة، مدينة وسطى بنوافذ مضيئة، وأسطح قريبة).
## كل شيء مرسوم إجرائيًا بالكود — لا صور خارجية، وعدد العُقد صغير جدًا
## (عقدة رسم واحدة لكل طبقة) حتى تعمل بسلاسة على أجهزة أندرويد الضعيفة.

const P := preload("res://scripts/palette.gd")

@export var design_width: float = 1280.0
@export var design_height: float = 720.0
@export var horizon_y: float = 560.0
@export var cloud_drift_speed: float = 0.05
@export var cloud_drift_range: float = 240.0

var _time: float = 0.0
var _cloud_layer: ParallaxLayer = null


func _ready() -> void:
	layer = -10
	_build_static_sky()
	_build_sky_layers()


func _process(delta: float) -> void:
	if _cloud_layer == null:
		return
	_time += delta
	_cloud_layer.motion_offset.x = sin(_time * cloud_drift_speed) * cloud_drift_range


func _build_static_sky() -> void:
	var gradient_rect := TextureRect.new()
	gradient_rect.name = "SkyGradient"
	gradient_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gradient_rect.stretch_mode = TextureRect.STRETCH_SCALE
	gradient_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gradient_rect.texture = _make_sky_gradient()
	add_child(gradient_rect)

	var sky_painter := _make_painter(SkylinePainter.Kind.SKY, 7, horizon_y)
	sky_painter.span_left = -520.0
	sky_painter.span_right = 1800.0
	sky_painter.design_width = design_width
	add_child(sky_painter)


func _build_sky_layers() -> void:
	# ترتيب الرسم = ترتيب الإضافة: نجوم ← سحب ← مدينة بعيدة ← وسطى ← قريبة
	add_child(_make_layer("StarLayer", 0.04, 0.02, SkylinePainter.Kind.STARS, 3301))

	_cloud_layer = _make_layer("CloudLayer", 0.20, 0.05, SkylinePainter.Kind.CLOUDS, 8821)
	add_child(_cloud_layer)

	add_child(_make_layer("FarLayer", 0.12, 0.06, SkylinePainter.Kind.FAR_CITY, 1103))
	add_child(_make_layer("MidLayer", 0.30, 0.14, SkylinePainter.Kind.MID_CITY, 4409))
	add_child(_make_layer("NearLayer", 0.56, 0.24, SkylinePainter.Kind.NEAR_CITY, 7717))


func _make_layer(layer_name: String, scale_x: float, scale_y: float, kind: int, seed_value: int) -> ParallaxLayer:
	var parallax_layer := ParallaxLayer.new()
	parallax_layer.name = layer_name
	parallax_layer.motion_scale = Vector2(scale_x, scale_y)
	var painter := _make_painter(kind, seed_value, horizon_y)
	parallax_layer.add_child(painter)
	return parallax_layer


func _make_painter(kind: int, seed_value: int, base_y: float) -> SkylinePainter:
	var painter := SkylinePainter.new()
	painter.kind = kind
	painter.seed_value = seed_value
	painter.base_y = base_y
	painter.span_left = -520.0
	painter.span_right = 1800.0
	painter.design_width = design_width
	painter.design_height = design_height
	return painter


func _make_sky_gradient() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.34, 0.60, 0.78, 0.90, 1.0])
	gradient.colors = PackedColorArray([
		P.SKY_TOP,
		P.SKY_UPPER,
		P.SKY_MID,
		P.SKY_DUSK,
		P.with_alpha(P.SKY_HORIZON, 1.0),
		P.with_alpha(P.SKY_HORIZON.lightened(0.18), 1.0),
	])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 8
	texture.height = 256
	texture.fill_from = Vector2(0.0, 0.0)
	texture.fill_to = Vector2(0.0, 1.0)
	return texture


## رسّام طبقة واحدة. يرسم كل شيء داخل _draw() بحساب ثابت (بذرة عشوائية واحدة)
## فلا يتغيّر المشهد بين تشغيل وآخر.
class SkylinePainter extends Node2D:
	enum Kind {
		SKY,
		STARS,
		CLOUDS,
		FAR_CITY,
		MID_CITY,
		NEAR_CITY,
	}

	const P := preload("res://scripts/palette.gd")

	var kind: Kind = Kind.FAR_CITY
	var seed_value: int = 1
	var base_y: float = 560.0
	var span_left: float = -520.0
	var span_right: float = 1800.0
	var design_width: float = 1280.0
	var design_height: float = 720.0

	var _rng := RandomNumberGenerator.new()


	func _ready() -> void:
		_rng.seed = seed_value
		queue_redraw()


	func _draw() -> void:
		_rng.seed = seed_value
		match kind:
			Kind.SKY:
				_draw_sky()
			Kind.STARS:
				_draw_stars()
			Kind.CLOUDS:
				_draw_clouds()
			Kind.FAR_CITY:
				_draw_far_city()
			Kind.MID_CITY:
				_draw_mid_city()
			Kind.NEAR_CITY:
				_draw_near_city()


	func _draw_sky() -> void:
		var band_count: int = 14
		var band_height: float = 22.0
		var band_top: float = base_y - 240.0
		for index in band_count:
			var t: float = float(index) / float(maxi(band_count - 1, 1))
			var alpha: float = 0.04 + t * 0.10
			draw_rect(
				Rect2(span_left, band_top + float(index) * band_height, span_right - span_left, band_height + 1.0),
				P.with_alpha(P.SKY_HORIZON, alpha)
			)

		var sun_position := Vector2(design_width * 0.79, base_y - 96.0)
		draw_circle(sun_position, 190.0, P.with_alpha(P.SUN_EDGE, 0.05))
		draw_circle(sun_position, 132.0, P.with_alpha(P.SUN_EDGE, 0.07))
		draw_circle(sun_position, 90.0, P.with_alpha(P.SUN_EDGE, 0.10))
		draw_circle(sun_position, 62.0, P.with_alpha(P.SUN_EDGE, 0.38))
		draw_circle(sun_position, 54.0, P.with_alpha(P.SUN_CORE, 0.92))
		draw_circle(sun_position, 38.0, P.with_alpha(P.SUN_CORE, 1.0))


	func _draw_stars() -> void:
		for index in 52:
			var x: float = _rng.randf_range(span_left, span_right)
			var y: float = _rng.randf_range(8.0, 310.0)
			var size: float = _rng.randf_range(1.4, 2.8)
			var alpha: float = _rng.randf_range(0.18, 0.86) * clampf(1.0 - y / 420.0, 0.35, 1.0)
			var color: Color = P.CREAM if _rng.randf() > 0.28 else P.GHOST_SOFT
			draw_rect(Rect2(x, y, size, size), P.with_alpha(color, alpha))
			if _rng.randf() > 0.85:
				draw_rect(Rect2(x - 2.2, y + size * 0.5 - 0.5, size + 4.4, 1.0), P.with_alpha(color, alpha * 0.4))
				draw_rect(Rect2(x + size * 0.5 - 0.5, y - 2.2, 1.0, size + 4.4), P.with_alpha(color, alpha * 0.4))


	func _draw_clouds() -> void:
		for index in 8:
			var center_x: float = _rng.randf_range(span_left, span_right)
			var center_y: float = _rng.randf_range(110.0, 330.0)
			var size_scale: float = _rng.randf_range(0.7, 1.5)
			var tint: Color = P.with_alpha(P.SKY_DUSK.lightened(0.22), _rng.randf_range(0.10, 0.20))
			for blob in 5:
				var offset_x: float = _rng.randf_range(-74.0, 74.0) * size_scale
				var offset_y: float = _rng.randf_range(-12.0, 12.0) * size_scale
				draw_circle(
					Vector2(center_x + offset_x, center_y + offset_y),
					_rng.randf_range(26.0, 46.0) * size_scale,
					tint
				)


	func _draw_far_city() -> void:
		var body: Color = P.CITY_FAR
		var rim: Color = P.with_alpha(P.SKY_HORIZON, 0.16)
		var bottom: float = base_y + 260.0
		var x: float = span_left
		while x < span_right:
			var width: float = _rng.randf_range(46.0, 118.0)
			var height: float = _rng.randf_range(58.0, 170.0)
			var top: float = base_y - height
			draw_rect(Rect2(x, top, width, bottom - top), body)
			draw_rect(Rect2(x, top, width, 2.0), rim)
			if width > 58.0 and height > 88.0 and _rng.randf() > 0.55:
				var columns: int = int(width / 26.0)
				var rows: int = int(height / 34.0)
				for column in columns:
					for row in rows:
						if _rng.randf() > 0.28:
							continue
						var window_rect := Rect2(x + 12.0 + float(column) * 24.0, top + 18.0 + float(row) * 30.0, 6.0, 9.0)
						draw_rect(window_rect, P.with_alpha(P.WINDOW_WARM, 0.30))
			x += width
			if _rng.randf() > 0.82:
				x += _rng.randf_range(14.0, 44.0)

		_draw_clock_tower()

		for index in 7:
			var t: float = float(index) / 6.0
			var y: float = base_y - 140.0 + float(index) * 22.0
			draw_rect(
				Rect2(span_left, y, span_right - span_left, 23.0),
				P.with_alpha(P.SKY_HORIZON, 0.035 + t * 0.055)
			)


	func _draw_clock_tower() -> void:
		var center_x: float = 296.0
		var body_width: float = 74.0
		var body_top: float = base_y - 236.0
		var body_color: Color = P.CITY_FAR.darkened(0.12)
		var bottom: float = base_y + 262.0

		draw_rect(Rect2(center_x - body_width * 0.5 - 9.0, base_y - 96.0, body_width + 18.0, bottom - (base_y - 96.0)), body_color)
		draw_rect(Rect2(center_x - body_width * 0.5, body_top, body_width, bottom - body_top), body_color)

		draw_colored_polygon(PackedVector2Array([
			Vector2(center_x - body_width * 0.66, body_top),
			Vector2(center_x, body_top - 74.0),
			Vector2(center_x + body_width * 0.66, body_top),
		]), body_color)

		var face_center := Vector2(center_x, body_top + 48.0)
		draw_circle(face_center, 42.0, P.with_alpha(P.AMBER, 0.10))
		draw_circle(face_center, 27.0, P.with_alpha(P.AMBER_LIGHT, 0.88))
		draw_circle(face_center, 21.0, P.with_alpha(P.INK, 0.78))
		draw_line(face_center, face_center + Vector2(0.0, -14.0), P.with_alpha(P.AMBER_LIGHT, 0.95), 3.0)
		draw_line(face_center, face_center + Vector2(10.0, 5.0), P.with_alpha(P.AMBER_LIGHT, 0.95), 2.4)
		draw_circle(face_center, 2.6, P.with_alpha(P.AMBER_LIGHT, 1.0))

		# نوافذ صغيرة مضيئة على جسم البرج
		for index in 4:
			var wy: float = base_y - 78.0 - float(index) * 32.0
			draw_rect(Rect2(center_x - 9.0, wy, 8.0, 14.0), P.with_alpha(P.WINDOW_WARM, 0.34))
			draw_rect(Rect2(center_x + 2.0, wy, 8.0, 14.0), P.with_alpha(P.WINDOW_WARM, 0.22))


	func _draw_mid_city() -> void:
		var body: Color = P.CITY_MID
		var bottom: float = base_y + 280.0
		var x: float = span_left
		while x < span_right:
			var width: float = _rng.randf_range(64.0, 148.0)
			var height: float = _rng.randf_range(44.0, 134.0)
			var top: float = base_y - height
			draw_rect(Rect2(x, top, width, bottom - top), body)
			draw_rect(Rect2(x, top, width, 3.0), P.with_alpha(P.SKY_HORIZON, 0.22))

			var columns: int = int(maxf(1.0, floor(width / 30.0)))
			var rows: int = int(maxf(1.0, floor(height / 34.0)))
			for column in columns:
				for row in rows:
					var roll: float = _rng.randf()
					if roll > 0.58:
						continue
					var window_color: Color = P.WINDOW_WARM if roll > 0.14 else P.WINDOW_COOL
					draw_rect(
						Rect2(x + 10.0 + float(column) * 28.0, top + 16.0 + float(row) * 30.0, 7.0, 10.0),
						P.with_alpha(window_color, 0.78)
					)

			if _rng.randf() > 0.55:
				var tank_x: float = x + _rng.randf_range(12.0, maxf(14.0, width - 22.0))
				draw_rect(Rect2(tank_x, top - 14.0, 16.0, 14.0), body.darkened(0.14))
				draw_rect(Rect2(tank_x + 6.0, top - 21.0, 3.0, 8.0), body.darkened(0.14))

			x += width
			if _rng.randf() > 0.78:
				x += _rng.randf_range(10.0, 30.0)


	func _draw_near_city() -> void:
		var body: Color = P.CITY_NEAR
		var bottom: float = base_y + 300.0
		var x: float = span_left
		while x < span_right:
			var width: float = _rng.randf_range(96.0, 212.0)
			var height: float = _rng.randf_range(26.0, 84.0)
			var top: float = base_y - height
			draw_rect(Rect2(x, top, width, bottom - top), body)
			draw_rect(Rect2(x - 4.0, top - 6.0, width + 8.0, 7.0), body.lightened(0.10))

			if _rng.randf() > 0.35:
				var columns: int = int(maxf(1.0, floor(width / 46.0)))
				for column in columns:
					if _rng.randf() > 0.45:
						continue
					draw_rect(
						Rect2(x + 16.0 + float(column) * 44.0, top + 20.0, 12.0, 14.0),
						P.with_alpha(P.WINDOW_WARM, 0.46)
					)

			x += width
			if _rng.randf() > 0.7:
				x += _rng.randf_range(20.0, 56.0)

		var wire_y: float = base_y - 96.0
		var wire_x: float = span_left
		while wire_x < span_right:
			var segment: float = _rng.randf_range(220.0, 380.0)
			draw_polyline(PackedVector2Array([
				Vector2(wire_x, wire_y),
				Vector2(wire_x + segment * 0.5, wire_y + 15.0),
				Vector2(wire_x + segment, wire_y - 5.0),
			]), P.with_alpha(P.INK, 0.5), 1.6)
			wire_x += segment
