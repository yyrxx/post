extends RefCounted
## لوحة الألوان المركزية للعبة «ساعي البريد والوقت».
## كل مشهد جديد يأخذ ألوانه من هنا حتى يبقى الإخراج الفني موحّدًا:
## سماء ليلية دافئة، مدينة على وشك الغروب، ولمسات ذهبية للوقت.

# --- السماء ---
const SKY_TOP := Color(0.043, 0.055, 0.086, 1.0)
const SKY_UPPER := Color(0.078, 0.106, 0.169, 1.0)
const SKY_MID := Color(0.145, 0.169, 0.251, 1.0)
const SKY_DUSK := Color(0.310, 0.251, 0.333, 1.0)
const SKY_HORIZON := Color(0.702, 0.427, 0.318, 1.0)
const SUN_CORE := Color(1.0, 0.902, 0.694, 1.0)
const SUN_EDGE := Color(1.0, 0.741, 0.412, 1.0)

# --- المدينة (من البعيد إلى القريب) ---
const CITY_FAR := Color(0.200, 0.239, 0.329, 1.0)
const CITY_MID := Color(0.125, 0.157, 0.227, 1.0)
const CITY_NEAR := Color(0.071, 0.090, 0.137, 1.0)
const WINDOW_WARM := Color(1.0, 0.784, 0.408, 1.0)
const WINDOW_COOL := Color(0.478, 0.847, 1.0, 1.0)

# --- الهوية ---
const AMBER := Color(0.949, 0.706, 0.243, 1.0)
const AMBER_LIGHT := Color(1.0, 0.863, 0.545, 1.0)
const AMBER_DEEP := Color(0.741, 0.478, 0.114, 1.0)
const CREAM := Color(0.961, 0.933, 0.867, 1.0)
const PAPER := Color(0.988, 0.969, 0.925, 1.0)
const INK := Color(0.051, 0.067, 0.102, 1.0)

# --- ساعي البريد ---
const RED := Color(0.831, 0.290, 0.235, 1.0)
const RED_DEEP := Color(0.612, 0.196, 0.169, 1.0)
const NAVY := Color(0.129, 0.208, 0.337, 1.0)
const NAVY_DEEP := Color(0.075, 0.125, 0.212, 1.0)
const SKIN := Color(0.961, 0.820, 0.678, 1.0)
const SKIN_SHADE := Color(0.859, 0.698, 0.561, 1.0)
const BOOT := Color(0.263, 0.169, 0.122, 1.0)
const LEATHER := Color(0.482, 0.294, 0.169, 1.0)
const LEATHER_DARK := Color(0.337, 0.204, 0.118, 1.0)
const STEEL := Color(0.345, 0.400, 0.475, 1.0)
const STEEL_DARK := Color(0.204, 0.239, 0.298, 1.0)

# --- صندوق البريد ---
const TEAL := Color(0.176, 0.616, 0.486, 1.0)
const TEAL_DEEP := Color(0.082, 0.353, 0.286, 1.0)
const TEAL_LIGHT := Color(0.302, 0.792, 0.643, 1.0)

# --- الشبح الزمني ---
const GHOST := Color(0.443, 0.859, 0.980, 1.0)
const GHOST_SOFT := Color(0.741, 0.949, 1.0, 1.0)
const GHOST_DEEP := Color(0.169, 0.612, 0.757, 1.0)

# --- القناة والماء (المرحلة ٢) ---
const WATER_DEEP := Color(0.055, 0.106, 0.176, 1.0)
const WATER_MID := Color(0.106, 0.212, 0.298, 1.0)
const WATER_LIGHT := Color(0.361, 0.639, 0.776, 1.0)

# --- الحجر والجسر والخشب (المرحلة ٢) ---
const STONE := Color(0.239, 0.227, 0.235, 1.0)
const STONE_LIGHT := Color(0.353, 0.329, 0.322, 1.0)
const STONE_DARK := Color(0.149, 0.145, 0.165, 1.0)
const DECK := Color(0.275, 0.212, 0.165, 1.0)
const ROPE := Color(0.373, 0.302, 0.235, 1.0)
const WARM_GLOW := Color(1.0, 0.792, 0.443, 1.0)
const BEACON := Color(0.953, 0.353, 0.278, 1.0)


static func with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, alpha)


static func circle_points(radius: float, sides: int = 20, center: Vector2 = Vector2.ZERO) -> PackedVector2Array:
	var points := PackedVector2Array()
	var count: int = maxi(sides, 3)
	for index in count:
		var angle: float = TAU * float(index) / float(count)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
