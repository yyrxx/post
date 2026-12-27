extends Node2D
## القناة المائية تحت الجسر (المرحلة ٢): فراغ مظلم + ماء بلمعان يتحرّك ببطء + حافتان حجريتان.
## الرسم إجرائي بالكود، وتكلفته على الأجهزة الضعيفة ضئيلة (خطوط قليلة تُعاد رسمها فقط هنا).

@export var width: float = 480.0
## عمق سطح الماء مقيسًا من أعلى الأرض (أعلى موضع العقدة).
@export var water_surface_y: float = 62.0

const P := preload("res://scripts/palette.gd")
const POOL_DEPTH: float = 260.0
const BANK_WIDTH: float = 26.0

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var inner: float = width - BANK_WIDTH * 2.0

	# الفراغ المظلم أسفل الأرض
	draw_rect(Rect2(0.0, 0.0, width, POOL_DEPTH), P.WATER_DEEP.darkened(0.42))

	# جسم الماء
	draw_rect(Rect2(BANK_WIDTH, water_surface_y, inner, POOL_DEPTH - water_surface_y), P.WATER_DEEP)
	draw_rect(Rect2(BANK_WIDTH, water_surface_y, inner, 30.0), P.with_alpha(P.WATER_MID, 0.85))
	draw_rect(Rect2(BANK_WIDTH, water_surface_y, inner, 10.0), P.with_alpha(P.WATER_MID, 0.55))

	# لمعان يتدفّق ببطء على الماء
	for index in 9:
		var travel: float = fmod(float(index) * 73.0 + _time * 15.0, inner + 60.0) - 30.0
		var streak_x: float = BANK_WIDTH + travel
		var streak_len: float = 24.0 + float(index % 3) * 14.0
		var streak_y: float = water_surface_y + 6.0 + float(index % 4) * 8.0
		var alpha: float = 0.10 + 0.10 * absf(sin(_time * 0.9 + float(index) * 1.3))
		var left_x: float = clampf(streak_x, BANK_WIDTH, width - BANK_WIDTH)
		var right_x: float = clampf(streak_x + streak_len, BANK_WIDTH, width - BANK_WIDTH)
		if right_x - left_x > 4.0:
			draw_line(Vector2(left_x, streak_y), Vector2(right_x, streak_y), P.with_alpha(P.WATER_LIGHT, alpha), 2.0)

	# خط سطح الماء
	draw_rect(Rect2(BANK_WIDTH, water_surface_y, inner, 3.0), P.with_alpha(P.WATER_LIGHT, 0.45))

	# انعكاس ضوء دافئ (من أبراج الجسر)
	for index in 3:
		var glow_x: float = width * (0.28 + 0.22 * float(index))
		draw_rect(Rect2(glow_x - 30.0, water_surface_y + 8.0, 60.0, 56.0), P.with_alpha(P.AMBER, 0.05))

	# الحافتان الحجريتان
	_draw_bank(0.0)
	_draw_bank(width - BANK_WIDTH)


func _draw_bank(bank_x: float) -> void:
	draw_rect(Rect2(bank_x, 0.0, BANK_WIDTH, POOL_DEPTH), P.STONE_DARK)
	draw_rect(Rect2(bank_x, 0.0, BANK_WIDTH, 10.0), P.STONE_LIGHT)
	draw_rect(Rect2(bank_x, 0.0, BANK_WIDTH, 2.5), P.with_alpha(P.AMBER_LIGHT, 0.8))

	# مداميك الحجر على الحافة
	var y: float = 34.0
	while y < POOL_DEPTH:
		draw_line(Vector2(bank_x, y), Vector2(bank_x + BANK_WIDTH, y), P.with_alpha(P.INK, 0.38), 2.0)
		y += 28.0

	# ظل عند التقاء الحجر بالماء
	draw_rect(Rect2(bank_x, 10.0, BANK_WIDTH, 2.0), P.with_alpha(P.INK, 0.30))
