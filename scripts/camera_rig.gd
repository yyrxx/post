extends Camera2D
## كاميرا اللعبة.
## - تتابع اللاعب بنعومة مع نظرة استباقية باتجاه حركته.
## - تحترم حدود المرحلة (limit_left/top/right/bottom) فلا يظهر خارج العالم.
## - جاهزة للاهتزاز: add_trauma() أو shake() من أي سكربت لاحقًا
##   (سقوط، اصطدام، لحظة تسليم الرسالة...).

@export var target_path: NodePath
@export var follow_smoothing: float = 7.0
@export var look_ahead: float = 46.0
@export var vertical_bias: float = -28.0
@export var shake_strength: float = 10.0
@export var shake_decay: float = 2.4

var _target: Node2D = null
var _home_position: Vector2 = Vector2.ZERO
var _trauma: float = 0.0
var _shake_phase: float = 0.0


func _ready() -> void:
	_home_position = position
	_target = _resolve_target()
	make_current()
	if _target != null:
		position = _desired_position()
	else:
		position = _home_position


func _process(delta: float) -> void:
	if _target != null:
		var desired: Vector2 = _desired_position()
		var weight: float = 1.0 - exp(-follow_smoothing * delta)
		position = position.lerp(desired, weight)
	else:
		position = _home_position

	if _trauma > 0.0:
		_trauma = maxf(_trauma - shake_decay * delta, 0.0)
		_shake_phase += delta * 36.0
		var amount: float = shake_strength * _trauma * _trauma
		offset = Vector2(
			sin(_shake_phase * 1.7) * amount,
			cos(_shake_phase * 2.3) * amount * 0.72
		)
	else:
		offset = Vector2.ZERO


## يضيف مقدارًا من الاهتزاز (0..1). القيمة تُستهلك تدريجيًا مع الزمن.
func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


## اختصار سريع: اهتزاز خفيف افتراضيًا.
func shake(amount: float = 0.55) -> void:
	add_trauma(amount)


## يثبّت الكاميرا على موضعها الأصلي (يُستخدم عند إعادة ضبط المرحلة).
func reset_home() -> void:
	position = _home_position
	offset = Vector2.ZERO
	_trauma = 0.0


func _resolve_target() -> Node2D:
	if target_path != NodePath():
		var explicit: Node = get_node_or_null(target_path)
		if explicit is Node2D:
			return explicit as Node2D

	var parent_node: Node = get_parent()
	if parent_node == null:
		return null
	var by_name: Node = parent_node.get_node_or_null("Player")
	if by_name is Node2D:
		return by_name as Node2D
	return null


func _desired_position() -> Vector2:
	if _target == null:
		return _home_position

	var facing: float = 1.0
	var facing_value: Variant = _target.get("facing_direction")
	if facing_value is float or facing_value is int:
		facing = float(facing_value)
		if facing >= 0.0:
			facing = 1.0
		else:
			facing = -1.0

	return Vector2(
		_target.global_position.x + look_ahead * facing,
		_target.global_position.y + vertical_bias
	)
