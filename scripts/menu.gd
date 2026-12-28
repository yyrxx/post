extends Control

const CATALOG := preload("res://scripts/level_catalog.gd")
var stack: VBoxContainer
var title: Label

func _ready() -> void:
	_build_shell()
	_show_home()

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new(); bg.color = Color("#0b1222"); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(bg)
	var glow := ColorRect.new(); glow.color = Color("#172c45"); glow.position = Vector2(0, 420); glow.size = Vector2(1280, 300); add_child(glow)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(center)
	var panel := VBoxContainer.new(); panel.custom_minimum_size = Vector2(540, 0); panel.add_theme_constant_override("separation", 14); center.add_child(panel)
	title = Label.new(); title.text = "ساعي البريد والوقت\nPostman & Time"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; title.add_theme_font_size_override("font_size", 42); title.add_theme_color_override("font_color", Color("#f5c451")); panel.add_child(title)
	var subtitle := Label.new(); subtitle.text = "كل رسالة تفتح باباً... وكل ثانية تصنع شبحاً"; subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; subtitle.add_theme_font_size_override("font_size", 18); subtitle.add_theme_color_override("font_color", Color("#b9f5ff")); panel.add_child(subtitle)
	stack = VBoxContainer.new(); stack.add_theme_constant_override("separation", 10); panel.add_child(stack)

func _button(text: String, action: Callable) -> void:
	var b := Button.new(); b.text = text; b.custom_minimum_size = Vector2(0, 56); b.add_theme_font_size_override("font_size", 22); b.pressed.connect(action); stack.add_child(b)

func _clear() -> void:
	for child in stack.get_children(): child.queue_free()

func _show_home() -> void:
	_clear(); _button("ابدأ اللعب", func(): GameManager.start_level(int(SaveManager.data["unlocked"])))
	_button("متابعة اللعب", func(): GameManager.start_level(int(SaveManager.data["unlocked"])))
	_button("اختيار المرحلة", _show_levels); _button("الإعدادات", _show_settings); _button("حول اللعبة", _show_about); _button("خروج", func(): get_tree().quit())

func _show_levels() -> void:
	_clear(); _button("← العودة", _show_home)
	for zone_index in range(5):
		var zone := Label.new(); zone.text = CATALOG.ZONES[zone_index]; zone.add_theme_font_size_override("font_size", 22); zone.add_theme_color_override("font_color", Color("#f5c451")); stack.add_child(zone)
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 6); stack.add_child(row)
		for i in range(4):
			var id := zone_index * 4 + i + 1; var b := Button.new(); b.text = "%02d\n%s" % [id, CATALOG.get_title(id)]; b.custom_minimum_size = Vector2(125, 62); b.disabled = id > int(SaveManager.data["unlocked"]); b.tooltip_text = CATALOG.get_challenge(id); b.pressed.connect(func(): GameManager.start_level(id)); row.add_child(b)

func _show_settings() -> void:
	_clear(); _button("← العودة", _show_home)
	var info := Label.new(); info.text = "إعدادات اللعبة"; info.add_theme_font_size_override("font_size", 26); stack.add_child(info)
	_add_slider("الموسيقى", "music"); _add_slider("المؤثرات", "sfx")
	var vibration := CheckButton.new(); vibration.text = "اهتزاز الهاتف"; vibration.button_pressed = bool(SaveManager.data["vibration"]); vibration.toggled.connect(func(v): SaveManager.data["vibration"] = v; SaveManager.save_data()); stack.add_child(vibration)
	_button("إعادة ضبط التقدم", func(): SaveManager.reset_progress(); _show_home())

func _add_slider(label_text: String, key: String) -> void:
	var row := HBoxContainer.new(); var label := Label.new(); label.text = label_text; label.custom_minimum_size = Vector2(140, 40); row.add_child(label); var slider := HSlider.new(); slider.min_value = 0; slider.max_value = 1; slider.step = 0.05; slider.value = float(SaveManager.data[key]); slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL; slider.value_changed.connect(func(v): SaveManager.data[key] = v; SaveManager.save_data()); row.add_child(slider); stack.add_child(row)

func _show_about() -> void:
	_clear(); _button("← العودة", _show_home)
	var text := Label.new(); text.text = "حول اللعبة\n\nساعي بريد يطارد رسالة غامضة قبل توقف ساعة المدينة.\nالشبح الزمني هو انعكاس لمحاولة سابقة: سجّل طريقك، ثم أعد الزمن ليعاونك.\n\nالتحكم: الأسهم أو A/D للحركة، Space للقفز، R لإعادة الزمن.\nفريق تطوير اللعبة • الإصدار 1.0"; text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; text.add_theme_font_size_override("font_size", 20); stack.add_child(text)
