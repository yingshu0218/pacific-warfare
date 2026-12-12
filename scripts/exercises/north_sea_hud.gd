extends CanvasLayer

const DRILL: Script = preload("res://scripts/exercises/north_sea_exercise.gd")
const CHART: Script = preload("res://scripts/exercises/formation_chart.gd")
const TEXT: Color = Color("edf7fa")
const MUTED: Color = Color("aac2d0")
const MINT: Color = Color("77dfd3")
const GOLD: Color = Color("ffcb83")
const RATES: Array[float] = [1.0, 2.0, 4.0, 8.0]
signal restarted
signal selected(id: String)
signal toggle_view
signal recalled

var sim: DRILL
var screen: Control = Control.new()
var chart: CHART = CHART.new()
var names: Dictionary = {}
var rows: Dictionary = {}
var ship_menu: OptionButton
var air_menu: OptionButton
var mode_menu: OptionButton
var restart_button: Button
var view_button: Button
var recall_button: Button
var pause_button: Button
var rate_button: Button
var clock: Label
var heading: Label
var detail: Label
var progress: Label
var mode: Label
var actions: Label
var messages: RichTextLabel
var history: PanelContainer
var log_entries: PackedStringArray = []
var last_progress: Dictionary = {}
var pending_id: String = ""
var rate_index: int = 0

func _box(fill: Color, outline: Color, margin: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(margin)
	return style

func _card(x: int, y: int, right: int, bottom: int, ax: float = 0.0, ay: float = 0.0, stretch: bool = false) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	screen.add_child(panel)
	panel.anchor_left = ax
	panel.anchor_right = 1.0 if stretch else ax
	panel.anchor_top = ay
	panel.anchor_bottom = ay
	panel.offset_left = x
	panel.offset_top = y
	panel.offset_right = right
	panel.offset_bottom = bottom
	panel.add_theme_stylebox_override("panel", _box(Color("091e2df2"), Color("6b96a858"), 13))
	return panel

func _row(parent: Control, column: bool = false, spacing: int = 10) -> BoxContainer:
	var box: BoxContainer = VBoxContainer.new() if column else HBoxContainer.new()
	box.add_theme_constant_override("separation", spacing)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(box)
	return box

func _label(parent: Control, text: String, size: int = 15, color: Color = TEXT) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, call: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0, 36)
	button.pressed.connect(call)
	parent.add_child(button)
	return button

func _menu(parent: Control, width: int) -> OptionButton:
	var menu: OptionButton = OptionButton.new()
	menu.fit_to_longest_item = false
	menu.clip_text = true
	menu.focus_mode = Control.FOCUS_NONE
	menu.custom_minimum_size = Vector2(width, 38)
	menu.item_selected.connect(func(_index: int) -> void: restart_button.text = "应用编组")
	parent.add_child(menu)
	return menu

func setup(session: DRILL) -> void:
	sim = session
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme: Theme = Theme.new()
	theme.default_font = load("res://assets/fonts/NotoSansCJKsc-Regular.otf")
	theme.default_font_size = 15
	for kind: String in ["Button", "OptionButton"]:
		theme.set_stylebox("normal", kind, _box(Color("173549"), Color("35536a"), 8))
		theme.set_stylebox("hover", kind, _box(Color("28536a"), MINT, 8))
		theme.set_stylebox("pressed", kind, _box(Color("256063"), MINT, 8))
		theme.set_stylebox("disabled", kind, _box(Color("102638"), Color("233c4d"), 8))
		theme.set_color("font_color", kind, TEXT)
	screen.theme = theme
	var top: BoxContainer = _row(_card(18, 16, -18, 82, 0, 0, true), false, 12)
	_label(top, "北海编队演练", 22).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(top, "旗舰", 14, MINT)
	ship_menu = _menu(top, 184)
	for key: String in sim.ships:
		ship_menu.add_item(sim.entries[sim.identifiers[key]].label)
	_label(top, "机型", 14, GOLD)
	air_menu = _menu(top, 191)
	for key: String in sim.planes:
		air_menu.add_item(sim.entries[sim.identifiers[key]].label)
	mode_menu = _menu(top, 126)
	for label: String in DRILL.MODES:
		mode_menu.add_item(label)
	restart_button = _button(top, "重新开始", func() -> void: restarted.emit())
	restart_button.custom_minimum_size.x = 100
	clock = _label(top, "00:00", 19, MINT)
	clock.custom_minimum_size.x = 65
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var roster: BoxContainer = _row(_card(18, 98, 256, 411), true, 6)
	mode = _label(roster, "", 16, MINT)
	for id: String in DRILL.SHIPS + DRILL.AIR:
		var b: Button = _button(roster, "", _focus.bind(id))
		b.clip_text = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.custom_minimum_size.x = 208
		b.add_theme_font_size_override("font_size", 14)
		rows[id] = b
		if id == "ship_4":
			roster.add_child(HSeparator.new())
	var map_box: BoxContainer = _row(_card(-248, 98, -18, 368, 1.0), true, 7)
	var legend: BoxContainer = _row(map_box)
	_label(legend, "航迹", 15).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(legend, "◆ 舰队", 13, MINT)
	_label(legend, "◆ 飞机", 13, GOLD)
	chart.custom_minimum_size = Vector2(204, 196)
	chart.clip_contents = true
	chart.selected.connect(_focus)
	map_box.add_child(chart)
	view_button = _button(map_box, "编队全景   V", func() -> void: toggle_view.emit())

	var bottom: BoxContainer = _row(_card(18, -124, -18, -16, 0, 1, true), false, 9)
	var readout: BoxContainer = _row(bottom, true, 2)
	readout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading = _label(readout, "", 20)
	detail = _label(readout, "", 15, MINT)
	progress = _label(readout, "", 14, MUTED)
	for line: Label in [heading, detail, progress]:
		line.clip_text = true
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var playback: BoxContainer = _row(bottom, true, 7)
	var controls: BoxContainer = _row(playback, false, 7)
	_button(controls, "指令记录", _toggle_history)
	recall_button = _button(controls, "本舰撤离", func() -> void: recalled.emit())
	recall_button.add_theme_color_override("font_color", GOLD)
	pause_button = _button(controls, "暂停", pause)
	pause_button.custom_minimum_size.x = 62
	rate_button = _button(controls, "1×", _rate)
	rate_button.custom_minimum_size.x = 56
	actions = _label(playback, "拖动旋转   滚轮缩放   ← → 切换   H 隐藏界面", 13, MUTED)
	actions.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_history_panel()

func _history_panel() -> void:
	history = _card(-330, -210, 330, 210, 0.5, 0.5)
	var column: BoxContainer = _row(history, true)
	var head: BoxContainer = _row(column)
	_label(head, "演练指令记录", 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(head, "关闭", _toggle_history)
	messages = RichTextLabel.new()
	messages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	messages.add_theme_font_size_override("normal_font_size", 15)
	column.add_child(messages)
	history.hide()

func _toggle_history() -> void:
	history.visible = not history.visible
	messages.text = "\n\n".join(log_entries)
	messages.scroll_to_line(0)

func reset(labels: Dictionary) -> void:
	names = labels
	chart.clear()
	log_entries.clear()
	last_progress.clear()
	history.hide()
	pending_id = ""
	rate_index = 0
	rate_button.text = "1×"
	pause_button.text = "暂停"
	restart_button.text = "重新开始"
	mode.text = "德国   /   " + DRILL.MODES[mode_menu.selected]
	actions.text = "拖动旋转   滚轮缩放   ← → 切换   H 隐藏界面"

func pause() -> void:
	sim.world.set_paused(not sim.world.paused)
	pause_button.text = "继续" if sim.world.paused else "暂停"

func _rate() -> void:
	rate_index = (rate_index + 1) % RATES.size()
	sim.world.set_time_scale(RATES[rate_index])
	rate_button.text = "%d×" % int(RATES[rate_index])

func _focus(id: String) -> void:
	selected.emit(id)

func receipt(result: Dictionary) -> void:
	if result.accepted:
		pending_id = result.command_id
		recall_button.disabled = true
		actions.text = "指令已排队，继续后执行" if sim.world.paused else "指令已提交，等待执行"
	else:
		actions.text = ObserverText.reason(result.reason)

func record(events: Array[BattleEvent]) -> void:
	var changed: bool = false
	for event: BattleEvent in events:
		if event.kind not in ["order_issued", "order_status_changed", "order_execution_changed", "order_assignments_changed", "command_rejected"]:
			continue
		if event.kind == "order_execution_changed":
			var member: Dictionary = event.data.get("execution", {}).get(event.entity_id, {})
			# Suppress periodic progress updates with an unchanged outcome.
			var progress_key: Array = [event.data.order_id, member.get("status", ""), member.get("reason", "")]
			if last_progress.get(event.entity_id, []) == progress_key:
				continue
			last_progress[event.entity_id] = progress_key
			if member.get("status", "") == "executing" and member.get("reason", "") not in ["low_fuel", "withdrawal_escort", "return_to_ward", "waiting_wingman"]:
				continue
		var line: String = ObserverText.timeline({"kind": event.kind, "time_s": event.time_s, "record": event.data, "entity_id": event.entity_id}, names)
		var command_id: String = event.data.get("command_id", "") if event.kind == "command_rejected" else "issue:" + str(event.data.order_id)
		if not pending_id.is_empty() and pending_id == command_id:
			pending_id = ""
			actions.text = line.get_slice("\n", 1)
		if not log_entries.is_empty() and line == log_entries[0]:
			continue
		log_entries.insert(0, line)
		if log_entries.size() > 60:
			log_entries.resize(60)
		changed = true
	if changed and history.visible:
		messages.text = "\n\n".join(log_entries)

func refresh(focus_id: String, wide: bool) -> void:
	var world: SimulationWorld = sim.world
	clock.text = ObserverText.time(world.time_s())
	chart.refresh(world, focus_id)
	view_button.text = "跟随单位   V" if wide else "编队全景   V"
	var active: int = 0
	for id: String in rows:
		var row: Button = rows[id]
		var member: UnitState = world.get_unit(id)
		var is_ship: bool = DRILL.SHIPS.has(id)
		var ordinal: String = ("舰 %02d" % (DRILL.SHIPS.find(id) + 1)) if is_ship else "飞机"
		row.text = (ordinal if member.active else "离场") + "   " + str(names[id])
		row.tooltip_text = row.text
		row.set_pressed_no_signal(id == focus_id and member.active)
		row.disabled = not member.active
		if member.active:
			active += 1
	var unit: UnitState = world.get_unit(focus_id)
	var entry: Dictionary = sim.entries[unit.definition_id]
	var task: Dictionary = unit.task.get(entry.kind, {})
	var current: Dictionary = world.order_snapshot(unit.active_order_id, "de") if not unit.active_order_id.is_empty() else {}
	heading.text = str(names[focus_id]) + "    ·    " + str(entry.date).get_slice(" · ", 0)
	detail.text = ObserverText.phase(task.get("phase", "")) + "   /   " + ObserverText.reason(task.get("reason", ""))
	var info: String = ObserverText.formation(unit.snapshot(), names)
	if not info.is_empty():
		detail.text += "   ·   " + info
	var speed: float = unit.velocity_mps.length()
	progress.text = ("航速 %.1f 节" % (speed / FleetConfig.KNOT_MPS)) if entry.kind == "ship" else ("航速 %.0f 公里/时   ·   高度 %.0f 米" % [speed * 3.6, unit.position_m.y])
	if not current.is_empty():
		progress.text += "    ·    " + ObserverText.issuer_name(current) + "    ·    " + ObserverText.STATUSES.get(current.status, "")
	recall_button.disabled = not unit.active or current.get("order_type", "") == "retreat" or not pending_id.is_empty()
	recall_button.text = "本机返航" if entry.kind == "aircraft" else "本舰撤离"
	if active == 0:
		heading.text = "演练结束"
		detail.text = "全部舰机已离场"
		progress.text = "选择编组后可重新开始"
