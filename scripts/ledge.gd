extends StaticBody2D
## منصّة/كتلة هندسية قابلة لإعادة الاستخدام في المرحلة (المرحلة ٢).
## نقطة الأصل = أعلى منتصف السطح، فالموضع في المشهد هو إحداثي السطح العلوي مباشرةً.
## التصادم والرسم يُبنيان بالكود من الخصائص أدناه، فلا مصادر فرعية في المشهد.

## العرض الكامل للمنصّة/الكتلة.
@export var width: float = 140.0
## السماكة: للمنصّة الخشبية 20 مثلًا، وللكتلة الحجرية ارتفاعها حتى الأرض.
@export var height: float = 20.0
## 0 = منصّة خشبية معلّقة، 1 = كتلة حجرية/رصيف، 2 = أرضية جسر
@export var style: int = 0

const P := preload("res://scripts/palette.gd")


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, height)
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.position = Vector2(0.0, height * 0.5)
	add_child(collider)

	queue_redraw()


func _draw() -> void:
	match style:
		1:
			_draw_block()
		2:
			_draw_bridge_deck()
		_:
			_draw_platform()


func _draw_platform() -> void:
	var half: float = width * 0.5

	# ظل ناعم أسفل المنصّة
	draw_rect(Rect2(-half + 6.0, height, width - 2.0, 6.0), P.with_alpha(P.INK, 0.26))
	# قوائم حاملة عند الطرفين
	draw_colored_polygon(PackedVector2Array([
		Vector2(-half + 8.0, height), Vector2(-half + 22.0, height), Vector2(-half + 8.0, height + 14.0)
	]), P.STONE_DARK)
	draw_colored_polygon(PackedVector2Array([
		Vector2(half - 8.0, height), Vector2(half - 22.0, height), Vector2(half - 8.0, height + 14.0)
	]), P.STONE_DARK)

	# الجسم الخشبي وفواصل الألواح
	draw_rect(Rect2(-half, 0.0, width, height), P.DECK)
	var plank_step: float = 34.0
	var x: float = -half + plank_step
	while x < half - 6.0:
		draw_line(Vector2(x, 5.0), Vector2(x, height), P.with_alpha(P.INK, 0.20), 1.5)
		x += plank_step

	# العارضة العلوية الذهبية
	draw_rect(Rect2(-half, 0.0, width, 5.0), P.LEATHER)
	draw_rect(Rect2(-half, 0.0, width, 1.5), P.AMBER_LIGHT)
	draw_rect(Rect2(-half, 5.0, width, 2.0), P.with_alpha(P.INK, 0.26))

	# مسامير الطرفين
	draw_rect(Rect2(-half + 6.0, height - 6.0, 6.0, 4.0), P.with_alpha(P.AMBER, 0.85))
	draw_rect(Rect2(half - 12.0, height - 6.0, 6.0, 4.0), P.with_alpha(P.AMBER, 0.85))


func _draw_block() -> void:
	var half: float = width * 0.5

	draw_rect(Rect2(-half, 0.0, width, height), P.STONE)
	# ظل جانبي (الوجه الأيمن)
	draw_rect(Rect2(half - width * 0.22, 0.0, width * 0.22, height), P.with_alpha(P.INK, 0.24))

	# مداميك حجرية متعاقبة
	var row_height: float = 26.0
	var y: float = 22.0
	var row: int = 0
	while y < height:
		draw_line(Vector2(-half, y), Vector2(half, y), P.with_alpha(P.INK, 0.24), 1.6)
		var joint_x: float = -half + (22.0 if row % 2 == 0 else 46.0)
		while joint_x < half - 4.0:
			draw_line(Vector2(joint_x, maxf(y - row_height, 8.0)), Vector2(joint_x, y), P.with_alpha(P.INK, 0.15), 1.4)
			joint_x += 44.0
		y += row_height
		row += 1

	# الحافة العليا
	draw_rect(Rect2(-half, 0.0, width, 8.0), P.STONE_LIGHT)
	draw_rect(Rect2(-half, 0.0, width, 2.0), P.with_alpha(P.AMBER_LIGHT, 0.85))
	draw_rect(Rect2(-half, 8.0, width, 3.0), P.with_alpha(P.INK, 0.26))


func _draw_bridge_deck() -> void:
	var half: float = width * 0.5

	# الجائز الخشبي المتقاطع أسفل الجسر
	draw_rect(Rect2(-half, height, width, 14.0), P.with_alpha(P.INK, 0.45))
	var brace: float = 40.0
	var x: float = -half
	while x + brace <= half + 0.5:
		draw_line(Vector2(x, height + 13.0), Vector2(x + brace, height + 1.0), P.with_alpha(P.LEATHER, 0.55), 2.0)
		draw_line(Vector2(x, height + 1.0), Vector2(x + brace, height + 13.0), P.with_alpha(P.LEATHER, 0.55), 2.0)
		x += brace

	# ألواح سطح الجسر
	draw_rect(Rect2(-half, 0.0, width, height), P.DECK)
	var plank: float = 30.0
	var plank_x: float = -half + plank
	while plank_x < half - 4.0:
		draw_line(Vector2(plank_x, 4.0), Vector2(plank_x, height), P.with_alpha(P.INK, 0.30), 2.0)
		plank_x += plank

	# العارضة العلوية
	draw_rect(Rect2(-half, 0.0, width, 5.0), P.LEATHER)
	draw_rect(Rect2(-half, 0.0, width, 1.5), P.AMBER_LIGHT)

	# مرابط الحبال عند الطرفين
	draw_rect(Rect2(-half, -4.0, 11.0, 9.0), P.ROPE)
	draw_rect(Rect2(-half, -4.0, 11.0, 2.0), P.with_alpha(P.AMBER_LIGHT, 0.55))
	draw_rect(Rect2(half - 11.0, -4.0, 11.0, 9.0), P.ROPE)
	draw_rect(Rect2(half - 11.0, -4.0, 11.0, 2.0), P.with_alpha(P.AMBER_LIGHT, 0.55))
