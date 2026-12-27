extends CanvasLayer
## واجهة اللاعب: بطاقة المهمة، عدّاد الوقت الدائري/الشريطي، وشاشة النهاية.

signal retry_pressed

const P := preload("res://scripts/palette.gd")

const COLOR_BAR_NORMAL := Color(0.949, 0.706, 0.243, 1.0)
const COLOR_BAR_LOW := Color(0.902, 0.322, 0.267, 1.0)
const COLOR_WIN_BORDER := Color(0.263, 0.839, 0.502, 1.0)
const COLOR_LOSE_BORDER := Color(0.902, 0.361, 0.298, 1.0)
const LOW_TIME_THRESHOLD: float = 6.0

@onready var mission_card: PanelContainer = $Root/MissionCard
@onready var mission_text: Label = $Root/MissionCard/Margin/VBox/MissionText
@onready var timer_card: PanelContainer = $Root/TimerCard
@onready var time_value: Label = $Root/TimerCard/Margin/VBox/Row/TimeValue
@onready var time_unit: Label = $Root/TimerCard/Margin/VBox/Row/TimeUnit
@onready var timer_bar: ProgressBar = $Root/TimerCard/Margin/VBox/TimeBar
@onready var overlay: ColorRect = $Root/Overlay
@onready var overlay_card: PanelContainer = $Root/Overlay/Center/Card
@onready var overlay_title: Label = $Root/Overlay/Center/Card/Margin/VBox/Title
@onready var overlay_detail: Label = $Root/Overlay/Center/Card/Margin/VBox/Detail
@onready var overlay_hint: Label = $Root/Overlay/Center/Card/Margin/VBox/Hint
@onready var retry_button: Button = $Root/Overlay/Center/Card/Margin/VBox/RetryButton

var _bar_fill_style: StyleBoxFlat = null
var _card_style: StyleBoxFlat = null
var _pulse_time: float = 0.0
var _is_low_time: bool = false


func _ready() -> void:
	var fill_style: StyleBox = timer_bar.get_theme_stylebox("fill")
	if fill_style is StyleBoxFlat:
		_bar_fill_style = (fill_style as StyleBoxFlat).duplicate() as StyleBoxFlat
		timer_bar.add_theme_stylebox_override("fill", _bar_fill_style)

	var card_panel: StyleBox = overlay_card.get_theme_stylebox("panel")
	if card_panel is StyleBoxFlat:
		_card_style = (card_panel as StyleBoxFlat).duplicate() as StyleBoxFlat
		overlay_card.add_theme_stylebox_override("panel", _card_style)

	retry_button.pressed.connect(_on_retry_pressed)
	hide_overlay()


func _process(delta: float) -> void:
	if overlay.visible:
		_pulse_time += delta
		return
	if not _is_low_time:
		time_value.modulate = Color(1, 1, 1, 1)
		time_unit.modulate = Color(1, 1, 1, 1)
		return
	_pulse_time += delta
	var pulse: float = 0.62 + 0.38 * sin(_pulse_time * 11.0)
	time_value.modulate = Color(1.0, pulse, pulse, 1.0)
	time_unit.modulate = Color(1.0, pulse, pulse, 1.0)


func update_timer(time_left: float, total_time: float) -> void:
	var safe_total: float = maxf(total_time, 0.01)
	var clamped_time: float = maxf(time_left, 0.0)
	time_value.text = "%d" % int(ceil(clamped_time))
	var ratio: float = clampf(clamped_time / safe_total, 0.0, 1.0)
	timer_bar.value = ratio * 100.0
	_is_low_time = clamped_time <= LOW_TIME_THRESHOLD and clamped_time > 0.0
	if _bar_fill_style != null:
		_bar_fill_style.bg_color = COLOR_BAR_LOW if _is_low_time else COLOR_BAR_NORMAL


func set_status(text: String) -> void:
	mission_text.text = text


func show_win(time_left: float) -> void:
	_is_low_time = false
	time_value.modulate = Color(1, 1, 1, 1)
	time_unit.modulate = Color(1, 1, 1, 1)
	overlay_title.text = "تم تسليم الرسالة!"
	overlay_title.add_theme_color_override("font_color", COLOR_WIN_BORDER)
	overlay_detail.text = "الوقت المتبقي: %.1f ثانية" % maxf(time_left, 0.0)
	overlay_hint.text = "أتقنت اللعبة مع الشبح الزمني — جرّب توفير وقت أكبر في المحاولة القادمة"
	retry_button.text = "العب مجدداً"
	if _card_style != null:
		_card_style.border_color = COLOR_WIN_BORDER
	overlay.visible = true


func show_lose() -> void:
	_is_low_time = false
	time_value.modulate = Color(1, 1, 1, 1)
	time_unit.modulate = Color(1, 1, 1, 1)
	overlay_title.text = "انتهى الوقت!"
	overlay_title.add_theme_color_override("font_color", COLOR_LOSE_BORDER)
	overlay_detail.text = "لم تصل الرسالة في الوقت المحدد"
	overlay_hint.text = "اصعد إلى الزر واضغط «إعادة الزمن»: الشبح يبقى على الزر والباب ينتظرك"
	retry_button.text = "إعادة المحاولة"
	if _card_style != null:
		_card_style.border_color = COLOR_LOSE_BORDER
	overlay.visible = true


func hide_overlay() -> void:
	overlay.visible = false


func _on_retry_pressed() -> void:
	retry_pressed.emit()
