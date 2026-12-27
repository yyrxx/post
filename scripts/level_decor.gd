extends Node2D
## زخارف بيئة المرحلة (المرحلة ٢) — رسم إجرائي بالكود، بلا أي صور خارجية.
##
## ثلاثة أنماط رسم (pass_mode):
##   0 = خلف عالم اللعب: واجهات المباني، أعمدة الأسلاك، برجا الجسر وكابلاته، واجهة مكتب البريد.
##   1 = أمام الخلفية وخلف اللاعب: مصابيح الشارع، الصناديق والبراميل، المقعد، اللافتات الخشبية.
##   2 = فوق الأرض مباشرةً (شريط رقيق): البِرَك والمناهل ومصارف المطر.
##
## كل الرسم يُنفَّذ مرّة واحدة عند التحميل (تعليمات ثابتة)، فلا تكلفة على الإطارات.

## 0 = خلفي، 1 = أوسط، 2 = تفاصيل سطح الأرض
@export var pass_mode: int = 0

const P := preload("res://scripts/palette.gd")

const GROUND_Y: float = 560.0
const CANAL_LEFT: float = 1420.0
const CANAL_RIGHT: float = 1900.0
const BRIDGE_TOP: float = 350.0
const POST_OFFICE_LEFT: float = 2150.0
const POST_OFFICE_RIGHT: float = 2620.0
const POST_OFFICE_TOP: float = 140.0
const ARCH_CENTER_X: float = 2440.0

var _font: SystemFont
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["Noto Sans Arabic", "Droid Sans Arabic", "sans-serif"])
	_font.subpixel_positioning = 0
	queue_redraw()


func _draw() -> void:
	match pass_mode:
		0:
			_rng.seed = 20261227
			_draw_facades()
			_draw_post_office()
			_draw_utility_poles()
			_draw_bridge_structure()
		1:
			_draw_street_lamps()
			_draw_street_props()
			_draw_signposts()
		_:
			_draw_ground_details()


# ─────────────────────────────── النمط ٠: الخلف ───────────────────────────────


func _draw_facades() -> void:
	var x: float = -80.0
	var limit: float = POST_OFFICE_LEFT - 26.0
	while x < limit:
		var width: float = _rng.randf_range(150.0, 246.0)
		if x + width > limit:
			width = limit - x
		var height: float = _rng.randf_range(136.0, 258.0)
		_draw_building(x, width, height)
		x += width + _rng.randf_range(8.0, 30.0)


func _draw_building(building_x: float, width: float, height: float) -> void:
	var top: float = GROUND_Y - height
	var body: Color = P.CITY_NEAR.lightened(_rng.randf_range(0.0, 0.055))

	draw_rect(Rect2(building_x, top, width, height), body)

	# إفريز السطح
	draw_rect(Rect2(building_x - 6.0, top - 9.0, width + 12.0, 9.0), body.lightened(0.13))
	draw_rect(Rect2(building_x - 6.0, top - 9.0, width + 12.0, 2.0), P.with_alpha(P.SKY_HORIZON, 0.35))

	# الحافتان الجانبيتان
	draw_rect(Rect2(building_x, top, 3.0, height), P.with_alpha(P.SKY_HORIZON, 0.10))
	draw_rect(Rect2(building_x + width - 3.0, top, 3.0, height), P.with_alpha(P.INK, 0.35))

	# شبكة النوافذ
	var cols: int = maxi(1, int((width - 20.0) / 46.0))
	var rows: int = maxi(1, int((height - 34.0) / 54.0))
	var grid_width: float = float(cols) * 46.0 - 26.0
	var start_x: float = building_x + (width - grid_width) * 0.5
	for column in cols:
		for row in rows:
			_draw_facade_window(start_x + float(column) * 46.0, top + 30.0 + float(row) * 54.0)

	# مدخل أرضي
	var doorway_width: float = _rng.randf_range(34.0, 46.0)
	var doorway_x: float = building_x + _rng.randf_range(16.0, maxf(18.0, width - doorway_width - 16.0))
	draw_rect(Rect2(doorway_x, GROUND_Y - 66.0, doorway_width, 66.0), P.with_alpha(P.INK, 0.78))
	draw_rect(Rect2(doorway_x - 3.0, GROUND_Y - 70.0, doorway_width + 6.0, 5.0), P.with_alpha(P.STONE_LIGHT, 0.32))

	# تفاصيل السطح: خزّان ماء / مدخنة / هوائي
	var roll: float = _rng.randf()
	var roof_x: float = building_x + _rng.randf_range(18.0, maxf(20.0, width - 48.0))
	if roll > 0.66:
		draw_rect(Rect2(roof_x, top - 44.0, 32.0, 35.0), body.darkened(0.20))
		draw_rect(Rect2(roof_x + 2.0, top - 49.0, 28.0, 6.0), body.darkened(0.04))
		draw_line(Vector2(roof_x + 26.0, top - 42.0), Vector2(roof_x + 26.0, top - 10.0), P.with_alpha(P.INK, 0.5), 2.0)
	elif roll > 0.33:
		draw_rect(Rect2(roof_x, top - 30.0, 14.0, 31.0), body.darkened(0.22))
		draw_rect(Rect2(roof_x - 2.0, top - 33.0, 18.0, 4.0), body.darkened(0.10))
	else:
		draw_line(Vector2(roof_x + 8.0, top - 8.0), Vector2(roof_x + 8.0, top - 54.0), P.with_alpha(P.INK, 0.65), 2.0)
		draw_line(Vector2(roof_x - 2.0, top - 44.0), Vector2(roof_x + 18.0, top - 44.0), P.with_alpha(P.INK, 0.65), 2.0)
		draw_line(Vector2(roof_x + 1.0, top - 36.0), Vector2(roof_x + 15.0, top - 36.0), P.with_alpha(P.INK, 0.65), 2.0)


func _draw_facade_window(window_x: float, window_y: float) -> void:
	var roll: float = _rng.randf()
	var frame: Color = P.with_alpha(P.INK, 0.55)

	draw_rect(Rect2(window_x - 2.0, window_y - 2.0, 24.0, 34.0), frame)
	if roll > 0.52:
		var warm: bool = roll > 0.72
		var lit: Color = P.WINDOW_WARM if warm else P.WINDOW_COOL
		draw_rect(Rect2(window_x, window_y, 20.0, 30.0), P.with_alpha(lit, 0.52 if warm else 0.30))
		draw_rect(Rect2(window_x, window_y, 20.0, 4.0), P.with_alpha(P.INK, 0.18))
	else:
		draw_rect(Rect2(window_x, window_y, 20.0, 30.0), P.with_alpha(P.SKY_MID, 0.35))

	draw_line(Vector2(window_x + 10.0, window_y), Vector2(window_x + 10.0, window_y + 30.0), frame, 1.6)
	draw_line(Vector2(window_x, window_y + 15.0), Vector2(window_x + 20.0, window_y + 15.0), frame, 1.6)


func _draw_post_office() -> void:
	var left: float = POST_OFFICE_LEFT
	var right: float = POST_OFFICE_RIGHT
	var top: float = POST_OFFICE_TOP
	var body: Color = P.NAVY_DEEP.lightened(0.05)

	draw_rect(Rect2(left, top, right - left, GROUND_Y - top), body)

	# إفريز السطح
	draw_rect(Rect2(left - 12.0, top - 16.0, right - left + 24.0, 16.0), body.lightened(0.16))
	draw_rect(Rect2(left - 12.0, top - 16.0, right - left + 24.0, 3.0), P.with_alpha(P.AMBER, 0.55))

	# أعمدة مسطّحة على الواجهة
	for index in 11:
		var pillar_x: float = left + 34.0 + float(index) * 46.0
		if pillar_x > right - 30.0:
			break
		draw_rect(Rect2(pillar_x, top, 10.0, GROUND_Y - top), P.with_alpha(P.INK, 0.22))
		draw_rect(Rect2(pillar_x, top, 2.0, GROUND_Y - top), P.with_alpha(P.SKY_HORIZON, 0.08))

	# نوافذ طويلة مضيئة على جانبَي القوس
	for window_x in [left + 24.0, left + 70.0, left + 116.0, right - 92.0, right - 46.0]:
		_draw_tall_window(window_x, 280.0, 150.0)

	# الشريط الحجري السفلي
	draw_rect(Rect2(left, GROUND_Y - 44.0, right - left, 44.0), P.with_alpha(P.STONE_DARK, 0.85))
	draw_rect(Rect2(left, GROUND_Y - 44.0, right - left, 3.0), P.with_alpha(P.AMBER, 0.28))

	_draw_post_office_arch()
	_draw_post_office_clock()
	_draw_post_office_sign()


func _draw_tall_window(window_x: float, window_y: float, window_height: float) -> void:
	draw_rect(Rect2(window_x - 4.0, window_y - 4.0, 34.0, window_height + 8.0), P.with_alpha(P.STONE, 0.85))
	draw_rect(Rect2(window_x, window_y, 26.0, window_height), P.with_alpha(P.WINDOW_WARM, 0.42))
	draw_rect(Rect2(window_x, window_y, 26.0, 8.0), P.with_alpha(P.AMBER, 0.30))
	draw_line(Vector2(window_x + 13.0, window_y), Vector2(window_x + 13.0, window_y + window_height), P.with_alpha(P.INK, 0.55), 2.0)
	draw_line(Vector2(window_x, window_y + window_height * 0.5), Vector2(window_x + 26.0, window_y + window_height * 0.5), P.with_alpha(P.INK, 0.55), 2.0)
	draw_rect(Rect2(window_x - 6.0, window_y + window_height, 38.0, 6.0), P.with_alpha(P.STONE_LIGHT, 0.8))


func _draw_post_office_arch() -> void:
	var center: float = ARCH_CENTER_X
	var half_width: float = 75.0
	var arch_top: float = 360.0

	# الإطار الحجري
	draw_rect(Rect2(center - half_width - 16.0, arch_top, (half_width + 16.0) * 2.0, GROUND_Y - arch_top), P.STONE)
	draw_circle(Vector2(center, arch_top), half_width + 16.0, P.STONE)
	# حجر مفتاح القوس
	draw_rect(Rect2(center - 12.0, arch_top - half_width - 28.0, 24.0, 32.0), P.STONE_LIGHT)

	# الفتحة الداكنة
	draw_rect(Rect2(center - half_width, arch_top, half_width * 2.0, GROUND_Y - arch_top), P.with_alpha(P.INK, 0.94))
	draw_circle(Vector2(center, arch_top), half_width, P.with_alpha(P.INK, 0.94))

	# ضوء دافئ داخل المدخل
	draw_circle(Vector2(center, arch_top + 100.0), 78.0, P.with_alpha(P.AMBER, 0.07))
	draw_rect(Rect2(center - 46.0, arch_top + 78.0, 92.0, GROUND_Y - arch_top - 78.0), P.with_alpha(P.AMBER, 0.07))

	# مصباحان صغيران على جانبي القوس
	for lamp_x in [center - 130.0, center + 130.0]:
		draw_circle(Vector2(lamp_x, 392.0), 34.0, P.with_alpha(P.WARM_GLOW, 0.07))
		draw_rect(Rect2(lamp_x - 9.0, 384.0, 18.0, 24.0), P.with_alpha(P.AMBER_LIGHT, 0.9))
		draw_rect(Rect2(lamp_x - 13.0, 378.0, 26.0, 6.0), P.STONE_DARK)
		draw_rect(Rect2(lamp_x - 13.0, 408.0, 26.0, 5.0), P.STONE_DARK)


func _draw_post_office_clock() -> void:
	var center := Vector2(ARCH_CENTER_X, 178.0)
	var radius: float = 30.0

	draw_circle(center, radius + 9.0, P.with_alpha(P.AMBER, 0.10))
	draw_circle(center, radius + 4.0, P.STONE_LIGHT)
	draw_circle(center, radius, P.with_alpha(P.INK, 0.80))
	draw_circle(center, radius - 5.0, P.with_alpha(P.AMBER_LIGHT, 0.22))

	for index in 12:
		var angle: float = TAU * float(index) / 12.0
		var inner: Vector2 = center + Vector2(sin(angle), -cos(angle)) * (radius - 9.0)
		var outer: Vector2 = center + Vector2(sin(angle), -cos(angle)) * (radius - 4.0)
		draw_line(inner, outer, P.with_alpha(P.AMBER_LIGHT, 0.75), 2.0)

	draw_line(center, center + Vector2(0.0, -15.0), P.AMBER_LIGHT, 3.0)
	draw_line(center, center + Vector2(10.0, 6.0), P.AMBER_LIGHT, 2.4)
	draw_circle(center, 3.0, P.AMBER_LIGHT)


func _draw_post_office_sign() -> void:
	var plate_width: float = 286.0
	var plate_x: float = ARCH_CENTER_X - plate_width * 0.5
	var plate_y: float = 216.0
	var plate_height: float = 46.0

	draw_rect(Rect2(plate_x, plate_y, plate_width, plate_height), P.with_alpha(P.AMBER, 0.85))
	draw_rect(Rect2(plate_x + 3.5, plate_y + 3.5, plate_width - 7.0, plate_height - 7.0), P.NAVY_DEEP)
	draw_label("مكتب البريد", ARCH_CENTER_X, plate_y + 32.0, 25, P.AMBER_LIGHT, plate_width - 24.0)


func _draw_utility_poles() -> void:
	var poles: Array[float] = [340.0, 790.0, 1185.0]

	for pole_x in poles:
		draw_rect(Rect2(pole_x - 5.0, 246.0, 10.0, GROUND_Y - 246.0), P.STONE_DARK)
		draw_rect(Rect2(pole_x - 5.0, 246.0, 3.0, GROUND_Y - 246.0), P.with_alpha(P.STONE_LIGHT, 0.45))
		draw_rect(Rect2(pole_x - 34.0, 262.0, 68.0, 6.0), P.STONE_DARK)
		draw_rect(Rect2(pole_x - 24.0, 292.0, 48.0, 6.0), P.STONE_DARK)
		draw_rect(Rect2(pole_x - 34.0, 262.0, 68.0, 1.5), P.with_alpha(P.STONE_LIGHT, 0.35))

	for index in poles.size() - 1:
		_draw_wire(Vector2(poles[index] - 30.0, 266.0), Vector2(poles[index + 1] - 30.0, 266.0), 22.0)
		_draw_wire(Vector2(poles[index] + 30.0, 266.0), Vector2(poles[index + 1] + 30.0, 266.0), 26.0)
		_draw_wire(Vector2(poles[index] - 20.0, 296.0), Vector2(poles[index + 1] - 20.0, 296.0), 30.0)

	# امتداد الأسلاك نحو برجي الجسر ثم إلى سطح مكتب البريد
	_draw_wire(Vector2(1185.0 + 30.0, 266.0), Vector2(CANAL_LEFT, 156.0), 38.0)
	_draw_wire(Vector2(CANAL_RIGHT, 156.0), Vector2(POST_OFFICE_LEFT + 10.0, POST_OFFICE_TOP - 6.0), 34.0)


func _draw_wire(from_point: Vector2, to_point: Vector2, sag: float) -> void:
	var points := PackedVector2Array()
	var segments: int = 12
	for index in segments + 1:
		var t: float = float(index) / float(segments)
		var point: Vector2 = from_point.lerp(to_point, t)
		point.y += sag * 4.0 * t * (1.0 - t)
		points.append(point)
	draw_polyline(points, P.with_alpha(P.INK, 0.55), 1.6)


func _draw_bridge_structure() -> void:
	_draw_bridge_tower(CANAL_LEFT)
	_draw_bridge_tower(CANAL_RIGHT)

	# كابلات مائلة من قمّة كل برج إلى أرضية الجسر
	for anchor_x in [1452.0, 1498.0, 1544.0, 1590.0, 1636.0, 1694.0]:
		_draw_stay(Vector2(CANAL_LEFT, 158.0), Vector2(anchor_x, BRIDGE_TOP))
	for anchor_x in [1766.0, 1820.0, 1870.0, 1898.0]:
		_draw_stay(Vector2(CANAL_RIGHT, 158.0), Vector2(anchor_x, BRIDGE_TOP))


func _draw_bridge_tower(tower_x: float) -> void:
	var top_y: float = 140.0
	var bottom_y: float = 700.0

	# الساقان
	draw_rect(Rect2(tower_x - 22.0, top_y, 10.0, bottom_y - top_y), P.STONE_DARK)
	draw_rect(Rect2(tower_x + 12.0, top_y, 10.0, bottom_y - top_y), P.STONE_DARK)
	draw_rect(Rect2(tower_x - 22.0, top_y, 3.0, bottom_y - top_y), P.with_alpha(P.STONE_LIGHT, 0.35))
	draw_rect(Rect2(tower_x + 12.0, top_y, 3.0, bottom_y - top_y), P.with_alpha(P.STONE_LIGHT, 0.22))

	# عوارض وأقواس متقاطعة
	var beam_y: float = top_y + 90.0
	while beam_y < bottom_y:
		draw_rect(Rect2(tower_x - 22.0, beam_y, 44.0, 7.0), P.with_alpha(P.STONE, 0.78))
		draw_line(Vector2(tower_x - 20.0, beam_y + 8.0), Vector2(tower_x + 20.0, beam_y + 62.0), P.with_alpha(P.STONE_DARK, 0.85), 5.0)
		beam_y += 78.0

	# قمّة البرج والمنارة
	draw_rect(Rect2(tower_x - 30.0, top_y - 16.0, 60.0, 18.0), P.STONE)
	draw_rect(Rect2(tower_x - 30.0, top_y - 16.0, 60.0, 3.0), P.with_alpha(P.AMBER, 0.6))
	draw_rect(Rect2(tower_x - 8.0, top_y + 22.0, 16.0, 24.0), P.with_alpha(P.WINDOW_WARM, 0.55))
	draw_circle(Vector2(tower_x, top_y - 28.0), 10.0, P.with_alpha(P.BEACON, 0.18))
	draw_circle(Vector2(tower_x, top_y - 28.0), 4.5, P.BEACON)


func _draw_stay(from_point: Vector2, to_point: Vector2) -> void:
	draw_line(from_point, to_point, P.with_alpha(P.STEEL, 0.42), 2.0)
	# وصلة صغيرة عند الطرف السفلي
	draw_rect(Rect2(to_point.x - 4.0, to_point.y - 6.0, 8.0, 6.0), P.with_alpha(P.STONE_LIGHT, 0.65))


# ─────────────────────────────── النمط ١: الأوسط ───────────────────────────────


func _draw_street_lamps() -> void:
	for lamp_x in [855.0, 1060.0, 2020.0, 2320.0]:
		_draw_lamp(lamp_x)


func _draw_lamp(lamp_x: float) -> void:
	var top_y: float = GROUND_Y - 170.0

	# مخروط الضوء
	draw_colored_polygon(PackedVector2Array([
		Vector2(lamp_x - 12.0, top_y + 16.0), Vector2(lamp_x - 88.0, GROUND_Y),
		Vector2(lamp_x + 88.0, GROUND_Y), Vector2(lamp_x + 12.0, top_y + 16.0)
	]), P.with_alpha(P.WARM_GLOW, 0.06))
	draw_colored_polygon(PackedVector2Array([
		Vector2(lamp_x - 9.0, top_y + 16.0), Vector2(lamp_x - 48.0, GROUND_Y),
		Vector2(lamp_x + 48.0, GROUND_Y), Vector2(lamp_x + 9.0, top_y + 16.0)
	]), P.with_alpha(P.WARM_GLOW, 0.07))

	# هالة حول المصباح
	draw_circle(Vector2(lamp_x, top_y + 16.0), 42.0, P.with_alpha(P.WARM_GLOW, 0.05))
	draw_circle(Vector2(lamp_x, top_y + 16.0), 23.0, P.with_alpha(P.WARM_GLOW, 0.10))

	# القاعدة والعمود
	draw_rect(Rect2(lamp_x - 12.0, GROUND_Y - 10.0, 24.0, 10.0), P.STONE_DARK)
	draw_rect(Rect2(lamp_x - 4.0, top_y, 8.0, 170.0), P.STONE_DARK)
	draw_rect(Rect2(lamp_x - 4.0, top_y, 2.5, 170.0), P.with_alpha(P.STONE_LIGHT, 0.5))
	draw_rect(Rect2(lamp_x - 7.0, top_y + 96.0, 14.0, 6.0), P.with_alpha(P.STONE, 0.9))

	# الغطاء والقبّة
	draw_rect(Rect2(lamp_x - 13.0, top_y - 8.0, 26.0, 8.0), P.STONE_DARK)
	draw_colored_polygon(PackedVector2Array([
		Vector2(lamp_x - 16.0, top_y - 8.0), Vector2(lamp_x, top_y - 25.0), Vector2(lamp_x + 16.0, top_y - 8.0)
	]), P.STONE_DARK)

	# زجاج المصباح
	draw_rect(Rect2(lamp_x - 10.0, top_y + 4.0, 20.0, 24.0), P.with_alpha(P.AMBER_LIGHT, 0.92))
	draw_rect(Rect2(lamp_x - 10.0, top_y + 4.0, 20.0, 5.0), P.with_alpha(P.CREAM, 0.95))


func _draw_street_props() -> void:
	_draw_broken_planks()

	# صناديق عند البداية (خلف اللاعب)
	_draw_crate(150.0, GROUND_Y, 44.0)
	_draw_crate(198.0, GROUND_Y, 32.0)
	_draw_crate(146.0, GROUND_Y - 44.0, 30.0)
	_draw_barrel(292.0, GROUND_Y)

	# مقعد أمام الساحة
	_draw_bench(2178.0, GROUND_Y)
	# صناديق وبراميل قرب مكتب البريد
	_draw_crate(2062.0, GROUND_Y, 42.0)
	_draw_barrel(2106.0, GROUND_Y)
	_draw_crate(2268.0, GROUND_Y, 36.0)
	_draw_crate(2306.0, GROUND_Y, 28.0)


func _draw_crate(crate_x: float, base_y: float, size: float) -> void:
	var left: float = crate_x - size * 0.5
	var top: float = base_y - size

	draw_rect(Rect2(left, top, size, size), P.LEATHER.darkened(0.18))
	draw_rect(Rect2(left, top, size, 5.0), P.LEATHER.lightened(0.16))
	draw_rect(Rect2(left + 4.0, top + 8.0, size - 8.0, size - 12.0), P.with_alpha(P.INK, 0.20))
	draw_line(Vector2(left + 6.0, top + 10.0), Vector2(left + size - 6.0, base_y - 6.0), P.with_alpha(P.DECK.lightened(0.28), 0.55), 3.0)
	draw_line(Vector2(left + size - 6.0, top + 10.0), Vector2(left + 6.0, base_y - 6.0), P.with_alpha(P.DECK.lightened(0.28), 0.55), 3.0)
	draw_rect(Rect2(left, top, 3.0, size), P.with_alpha(P.AMBER_LIGHT, 0.22))


func _draw_barrel(barrel_x: float, base_y: float) -> void:
	draw_rect(Rect2(barrel_x - 16.0, base_y - 46.0, 32.0, 46.0), P.LEATHER_DARK)
	draw_rect(Rect2(barrel_x - 16.0, base_y - 46.0, 9.0, 46.0), P.with_alpha(P.LEATHER, 0.75))
	draw_rect(Rect2(barrel_x - 17.0, base_y - 40.0, 34.0, 5.0), P.STEEL_DARK)
	draw_rect(Rect2(barrel_x - 17.0, base_y - 17.0, 34.0, 5.0), P.STEEL_DARK)
	draw_rect(Rect2(barrel_x - 14.0, base_y - 48.0, 28.0, 4.0), P.with_alpha(P.LEATHER, 0.85))


func _draw_bench(bench_x: float, base_y: float) -> void:
	draw_rect(Rect2(bench_x - 46.0, base_y - 34.0, 92.0, 7.0), P.DECK)
	draw_rect(Rect2(bench_x - 46.0, base_y - 34.0, 92.0, 2.0), P.with_alpha(P.AMBER_LIGHT, 0.35))
	draw_rect(Rect2(bench_x - 46.0, base_y - 66.0, 92.0, 6.0), P.DECK)
	draw_rect(Rect2(bench_x - 42.0, base_y - 60.0, 4.0, 26.0), P.with_alpha(P.INK, 0.75))
	draw_rect(Rect2(bench_x + 38.0, base_y - 60.0, 4.0, 26.0), P.with_alpha(P.INK, 0.75))
	draw_rect(Rect2(bench_x - 42.0, base_y - 27.0, 7.0, 27.0), P.INK)
	draw_rect(Rect2(bench_x + 35.0, base_y - 27.0, 7.0, 27.0), P.INK)


func _draw_signposts() -> void:
	_draw_signpost(992.0, "مكتب البريد")
	_draw_signpost(1969.0, "ساحة البريد")


func _draw_signpost(post_x: float, text: String) -> void:
	var board_width: float = 190.0
	var board_height: float = 44.0
	var board_y: float = GROUND_Y - 160.0

	# العمود
	draw_rect(Rect2(post_x - 4.0, board_y + board_height - 2.0, 8.0, 160.0 - board_height), P.STONE_DARK)
	draw_rect(Rect2(post_x - 4.0, board_y + board_height - 2.0, 2.5, 160.0 - board_height), P.with_alpha(P.STONE_LIGHT, 0.45))

	# اللوحة
	draw_rect(Rect2(post_x - board_width * 0.5, board_y, board_width, board_height), P.with_alpha(P.AMBER, 0.70))
	draw_rect(Rect2(post_x - board_width * 0.5 + 3.0, board_y + 3.0, board_width - 6.0, board_height - 6.0), P.NAVY_DEEP)
	draw_label(text, post_x - 12.0, board_y + 30.0, 19, P.AMBER_LIGHT, board_width - 52.0)

	# سهم يشير إلى اليمين (اتجاه المسار)
	var arrow_x: float = post_x + board_width * 0.5 - 34.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(arrow_x, board_y + 22.0), Vector2(arrow_x + 12.0, board_y + 14.0), Vector2(arrow_x + 12.0, board_y + 30.0)
	]), P.AMBER_LIGHT)
	draw_rect(Rect2(arrow_x - 8.0, board_y + 19.5, 10.0, 5.0), P.AMBER_LIGHT)


func _draw_broken_planks() -> void:
	# لوحان مكسوران يتدلّيان عند حافّتَي فجوة الجسر (1700 ← 1760)
	_draw_dangling_plank(Vector2(1700.0, BRIDGE_TOP + 4.0), 1.0, 30.0)
	_draw_dangling_plank(Vector2(1760.0, BRIDGE_TOP + 4.0), -1.0, 21.0)


func _draw_dangling_plank(anchor: Vector2, direction: float, plank_length: float) -> void:
	var end: Vector2 = anchor + Vector2(plank_length * direction, plank_length * 1.12)
	draw_line(anchor, end, P.DECK, 5.0)
	draw_line(anchor, end, P.with_alpha(P.LEATHER, 0.75), 2.0)
	draw_rect(Rect2(end.x - 3.0, end.y - 1.0, 6.0, 4.0), P.with_alpha(P.AMBER_LIGHT, 0.5))


# ─────────────────────────────── النمط ٢: سطح الأرض ───────────────────────────────


func _draw_ground_details() -> void:
	_draw_puddle(148.0, 48.0)
	_draw_puddle(432.0, 34.0)
	_draw_puddle(706.0, 42.0)
	_draw_puddle(1014.0, 36.0)
	_draw_puddle(2072.0, 46.0)
	_draw_puddle(2294.0, 38.0)
	_draw_manhole(350.0)
	_draw_drain_grate(2120.0)


func _draw_puddle(center_x: float, half_width: float) -> void:
	draw_set_transform(Vector2(center_x, 566.0), 0.0, Vector2(1.0, 0.16))
	draw_circle(Vector2.ZERO, half_width, P.with_alpha(P.WATER_MID, 0.55))
	draw_circle(Vector2(-half_width * 0.28, 0.0), half_width * 0.42, P.with_alpha(P.WATER_LIGHT, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_manhole(center_x: float) -> void:
	draw_rect(Rect2(center_x - 27.0, 561.0, 54.0, 11.0), P.with_alpha(P.INK, 0.55))
	draw_rect(Rect2(center_x - 23.0, 562.0, 46.0, 8.0), P.with_alpha(P.STEEL_DARK, 0.85))
	for index in 4:
		var line_x: float = center_x - 16.0 + float(index) * 11.0
		draw_line(Vector2(line_x, 563.0), Vector2(line_x, 569.0), P.with_alpha(P.INK, 0.45), 1.6)


func _draw_drain_grate(center_x: float) -> void:
	draw_rect(Rect2(center_x - 22.0, 561.0, 44.0, 10.0), P.with_alpha(P.INK, 0.6))
	for index in 6:
		var bar_x: float = center_x - 17.0 + float(index) * 7.0
		draw_line(Vector2(bar_x, 561.5), Vector2(bar_x, 570.0), P.with_alpha(P.STEEL_DARK, 0.9), 2.0)


# ─────────────────────────────── أدوات مساعدة ───────────────────────────────


func draw_label(text: String, center_x: float, baseline_y: float, font_size: int, color: Color, box_width: float) -> void:
	if _font == null:
		return
	draw_string(_font, Vector2(center_x - box_width * 0.5, baseline_y), text, HORIZONTAL_ALIGNMENT_CENTER, box_width, font_size, color)
