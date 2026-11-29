extends ConfirmationDialog

const MIX: Script = preload("res://scripts/presentation/effects/observer_audio_mix.gd")
var mix: MIX
var selector: OptionButton
var sliders: Dictionary = {}
var numbers: Dictionary = {}
var notice: Label

func _ready() -> void:
	title = "观战音效设置"
	exclusive = true
	get_ok_button().text = "关闭"
	get_cancel_button().hide()
	var rows: VBoxContainer = VBoxContainer.new()
	rows.custom_minimum_size.x = 420.
	rows.add_theme_constant_override("separation",12)
	add_child(rows)
	selector = OptionButton.new()
	selector.add_item("标准观战")
	selector.add_item("夜间")
	selector.add_item("自定义")
	rows.add_child(selector)
	selector.item_selected.connect(_select)
	for i: int in MIX.KEYS.size():
		var key: String = MIX.KEYS[i]
		var row: HBoxContainer = HBoxContainer.new()
		rows.add_child(row)
		var heading: Label = Label.new()
		heading.text = MIX.LABELS[i]
		heading.custom_minimum_size.x = 116.
		row.add_child(heading)
		var slider: HSlider = HSlider.new()
		slider.min_value = 0.
		slider.max_value = 100.
		slider.step = 1.
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(slider)
		sliders[key] = slider
		var number: Label = Label.new()
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		number.custom_minimum_size.x = 49.
		row.add_child(number)
		numbers[key] = number
		slider.value_changed.connect(func(value: float) -> void:
			mix.set_level(key,value/100.)
			selector.select(2)
			number.text = "%d%%"%roundi(value))
		slider.drag_ended.connect(func(changed: bool) -> void:
			if changed: _save())
	var reset: Button = Button.new()
	reset.text = "恢复默认"
	reset.pressed.connect(func() -> void: _select(0))
	rows.add_child(reset)
	notice = Label.new()
	notice.text = "修改立即生效。请用观战栏的「启用声音」开始试听。"
	notice.add_theme_font_size_override("font_size",13)
	rows.add_child(notice)
	about_to_popup.connect(_refresh)
	visibility_changed.connect(func() -> void:
		if not visible: _save())

func _select(index: int) -> void:
	if index in [0,1]:
		mix.set_preset("standard" if index==0 else "night")
		_refresh()
		_save()
	else:
		_refresh()

func _refresh() -> void:
	selector.select(["standard","night","custom"].find(mix.preset))
	for key: String in MIX.KEYS:
		var value: float = float(mix.values[key])*100.
		(sliders[key] as HSlider).set_value_no_signal(value)
		(numbers[key] as Label).text = "%d%%"%roundi(value)

func _save() -> void:
	if mix!=null and mix.save()!=OK and notice!=null:
		notice.text = "设置已应用，但本次无法保存到本地。"
