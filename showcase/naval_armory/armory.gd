extends Node3D
## Standalone browse-and-pose scene, not part of a ship or a battle.
const CATALOG := "res://data/naval/armory_catalog.json"
const EXHIBITS := "res://data/naval/armory_exhibits.json"
const JP_REVIEW := "res://data/naval/jp_armory_coverage.json"
const FONT := preload("res://assets/fonts/NotoSansCJKsc-Regular.otf")
const GROUPS := {"main":"主炮","secondary":"副炮","dual":"两用炮","aa":"防空炮","deck_equipment":"甲板武装外观"}
var catalog: Array[Dictionary] = []
var exhibit_sets: Dictionary = {}
var jp_review: Dictionary = {}
var results: Array[int] = []
var current: Node3D
var current_index: int = -1
var camera: Camera3D
var model_frame: Node3D
var list: ItemList
var search: LineEdit
var reference_view: CheckButton
var jp_review_view: CheckButton
var count_label: Label
var status: Label
var yaw: HSlider
var pitch: HSlider

func _ready() -> void:
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	if source is Array:
		for row: Dictionary in source:
			catalog.append(row)
	var exhibits: Variant = JSON.parse_string(FileAccess.get_file_as_string(EXHIBITS))
	if exhibits is Array:
		for exhibit: Dictionary in exhibits:
			for alias: String in exhibit.aliases:
				exhibit_sets[alias.to_lower()] = exhibit.mounted
	var review: Variant = JSON.parse_string(FileAccess.get_file_as_string(JP_REVIEW))
	if review is Dictionary:
		for choice: Dictionary in review.get("game_display_choices", []):
			jp_review[choice.asset] = choice
	model_frame = Node3D.new()
	model_frame.name = "StandalonePreview"
	add_child(model_frame)
	var background := WorldEnvironment.new()
	background.environment = Environment.new()
	background.environment.background_mode = Environment.BG_COLOR
	background.environment.background_color = Color("1d3041")
	background.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	background.environment.ambient_light_color = Color("ebf3fc")
	background.environment.ambient_light_sky_contribution = 0.0
	background.environment.ambient_light_energy = .72
	add_child(background)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-41,28,0)
	light.light_energy = 1.33
	add_child(light)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.h_offset = -1.0
	add_child(camera)
	camera.current = true
	_build_ui()
	_filter("")
	var index: int = -1
	for arg: String in OS.get_cmdline_user_args():
		for i: int in range(catalog.size()):
			if catalog[i].id == arg:
				index = i
	var selected_row: int = results.find(index)
	if selected_row >= 0 and select_asset(index):
		list.select(selected_row)
		list.ensure_current_is_visible()

func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	panel.position = Vector2(16,16)
	panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	panel.offset_left = 16
	panel.offset_top = 16
	panel.offset_bottom = -16
	panel.offset_right = 373
	ui.add_child(panel)
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color("121f2c")
	for side: Side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		skin.set_content_margin(side,14)
	panel.add_theme_stylebox_override("panel",skin)
	var t := Theme.new()
	t.default_font = FONT
	t.default_font_size = 16
	panel.theme = t
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "海军武装 · 独立资产库"
	title.add_theme_font_size_override("font_size",25)
	column.add_child(title)
	reference_view = CheckButton.new()
	reference_view.text = "切到旧件参考档"
	reference_view.tooltip_text = "裁切件与研究候选只用于比对，不得换装"
	reference_view.toggled.connect(_set_reference_view)
	column.add_child(reference_view)
	jp_review_view = CheckButton.new()
	jp_review_view.text = "日军独立外观 · 收尾对照"
	jp_review_view.tooltip_text = "只看本批复用外观和装饰；不等于换装验收"
	jp_review_view.toggled.connect(_set_jp_review_view)
	column.add_child(jp_review_view)
	count_label = Label.new()
	column.add_child(count_label)
	search = LineEdit.new()
	search.placeholder_text = "搜索型号、类别，或已核对舰名"
	search.text_changed.connect(_filter)
	column.add_child(search)
	list = ItemList.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.custom_minimum_size.y = 190
	list.item_selected.connect(func(row: int) -> void: select_asset(results[row]))
	column.add_child(list)
	status = Label.new()
	status.custom_minimum_size.x = 290
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	yaw = _slider(column,"预览回转",-28,28)
	pitch = _slider(column,"预览俯仰",-3,20)

func _set_reference_view(enabled: bool) -> void:
	if enabled:
		jp_review_view.set_pressed_no_signal(false)
	_filter(search.text)


func _set_jp_review_view(enabled: bool) -> void:
	if enabled:
		reference_view.set_pressed_no_signal(false)
		search.clear()
	_filter(search.text)


func _slider(parent: VBoxContainer, name_: String, least: float, most: float) -> HSlider:
	var label := Label.new()
	label.text = name_
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = least
	slider.max_value = most
	slider.value_changed.connect(_pose)
	parent.add_child(slider)
	return slider

func is_rebuilt(row: Dictionary) -> bool:
	# Geometry copied from a ship is evidence, not a finished standalone asset,
	# even if its previous metadata called it ready.
	return row.get("mode") == "native" and row.get("status") == "ready"

func _filter(value: String) -> void:
	list.clear()
	results.clear()
	var query: String = value.strip_edges().to_lower()
	var mounted: Variant = exhibit_sets.get(query)
	for i: int in range(catalog.size()):
		var row: Dictionary = catalog[i]
		if is_rebuilt(row) == reference_view.button_pressed:
			continue
		var choice: Dictionary = jp_review.get(row.id, {})
		if jp_review_view.button_pressed and choice.is_empty():
			continue
		if mounted is Array and not jp_review_view.button_pressed:
			if row.id not in mounted:
				continue
		elif not query.is_empty() and not ("%s %s %s %s %s" % [row.id,row.label,GROUPS[row.category],choice.get("title",""),row.get("search_terms","")]).to_lower().contains(query):
			continue
		results.append(i)
		list.add_item(str(choice.title) if jp_review_view.button_pressed else str(row.label))
		if i == current_index:
			list.select(list.item_count-1)
	count_label.text = ("%s · %d 件" % [
		"收尾对照｜不改舰上配置" if jp_review_view.button_pressed else ("参考档｜禁止换装" if reference_view.button_pressed else "重建外观｜未做换装验收"),
		results.size()])
	if not results.has(current_index):
		if results.is_empty():
			if is_instance_valid(current):
				current.free()
			current = null
			current_index = -1
			yaw.editable = false
			pitch.editable = false
			status.text = "当前分类没有匹配的资产"
		else:
			select_asset(results[0])
			list.select(0)
	else:
		_update_status(catalog[current_index])

func select_asset(index: int) -> bool:
	if index < 0 or index >= catalog.size():
		return false
	var row: Dictionary = catalog[index]
	if is_rebuilt(row) == reference_view.button_pressed:
		return false
	var packed := load(row.scene) as PackedScene
	if packed == null:
		return false
	if current != null:
		current.free()
	current = packed.instantiate() as Node3D
	model_frame.add_child(current)
	current_index = index
	_update_status(row)
	var span := _bounds(current)
	var center: Vector3 = span.get_center()
	var largest: float = maxf(.20,span.size.length())
	camera.size = largest*1.40
	camera.h_offset = -largest*.27
	camera.position = center+Vector3(1.12,.71,-1.18)*largest
	camera.far = maxf(100.,largest*10)
	camera.look_at(center,Vector3.UP)
	yaw.set_value_no_signal(0)
	pitch.set_value_no_signal(0)
	var train: Node = current.get_node_or_null("Traverse")
	yaw.editable = train != null
	pitch.editable = train != null and int(row.tips)>0
	return true

func _update_status(row: Dictionary) -> void:
	var choice: Dictionary = jp_review.get(row.id, {})
	if jp_review_view.button_pressed and not choice.is_empty():
		status.text = "%s\n%s" % [choice.title, choice.note]
		return
	var note: String = "重建外观，未做换装验收" if is_rebuilt(row) else ("研究候选，不得换装" if row.status == "study" else "旧件，只作比对，不得换装")
	if row.get("display_only", false):
		note = "静态展件 · 仅游戏外观，未做史实定型或整舰换装"
	elif choice.get("use") == "scenery_only":
		note = "纯装饰，不可作为武装换装"
	status.text = "%s\n%s · %s" % [str(row.label), str(GROUPS[row.category]), note]


func _pose(_value: float) -> void:
	if current == null or current.get_node_or_null("Traverse") == null:
		return
	if current.has_method("preview_pose"):
		current.preview_pose(deg_to_rad(yaw.value),deg_to_rad(pitch.value))
	else:
		current.train_axis.rotation.y = deg_to_rad(yaw.value)
		current.elevation_axis.rotation.x = deg_to_rad(pitch.value)

func _bounds(model: Node3D) -> AABB:
	var combined := AABB()
	var started: bool = false
	for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if part.mesh == null:
			continue
		var b: AABB = part.global_transform * part.mesh.get_aabb()
		combined = combined.merge(b) if started else b
		started = true
	return combined

