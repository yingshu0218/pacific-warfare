extends Node3D
## Standalone visual review. This scene never instantiates a gameplay map.

const INDEX := "res://data/scenery/jp_scenery.json"
const UI_FONT := preload("res://assets/fonts/NotoSansCJKsc-Regular.otf")
const CATEGORIES := ["全部", "地面建筑", "码头构件", "民用车辆", "日军勤务车辆"]

var records: Array[Dictionary] = []
var old_references: Array[Dictionary] = []
var results: Array[int] = []
var current: Node3D
var current_id: String
var preview: Node3D
var camera: Camera3D
var item_list: ItemList
var groups: OptionButton
var archive_view: CheckButton
var summary: Label
var angle_buttons: HBoxContainer
var pedestal: MeshInstance3D
var surface: StandardMaterial3D
var bounds := AABB()
var angle_id: int = 0


func _ready() -> void:
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX))
	if index is Dictionary:
		records.assign(index.get("models", []))
		old_references.assign(index.get("archive", []))
	_build_stage()
	_build_ui()
	_refresh()


func _build_stage() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("202c35")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("e0e9ee")
	world.environment.ambient_light_energy = .76
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-53, 149, 0)
	sun.light_color = Color("fff2de")
	sun.light_energy = .94
	sun.shadow_enabled = true
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-50, -38, 0)
	fill.light_energy = .23
	add_child(fill)
	preview = Node3D.new()
	add_child(preview)
	surface = StandardMaterial3D.new()
	surface.roughness = .95
	pedestal = MeshInstance3D.new()
	pedestal.material_override = surface
	add_child(pedestal)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(camera)
	camera.current = true


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	panel.offset_left = 16
	panel.offset_top = 16
	panel.offset_bottom = -16
	panel.offset_right = 335
	var theme_resource := Theme.new()
	theme_resource.default_font = UI_FONT
	theme_resource.default_font_size = 16
	panel.theme = theme_resource
	var backdrop := StyleBoxFlat.new()
	backdrop.bg_color = Color("17212b")
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		backdrop.set_content_margin(side, 15.)
	panel.add_theme_stylebox_override("panel", backdrop)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)
	var title := Label.new()
	title.text = "青岬 · 地面资产"
	title.add_theme_font_size_override("font_size", 24)
	layout.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "独立外观库 / 地图未替换"
	subtitle.modulate = Color("a6b4bd")
	layout.add_child(subtitle)
	groups = OptionButton.new()
	for group: String in CATEGORIES:
		groups.add_item(group)
	groups.item_selected.connect(_group_changed)
	layout.add_child(groups)
	archive_view = CheckButton.new()
	archive_view.text = "查看旧件来源"
	archive_view.toggled.connect(_archive_changed)
	layout.add_child(archive_view)
	item_list = ItemList.new()
	item_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_list.custom_minimum_size.y = 140
	item_list.item_selected.connect(_row_selected)
	layout.add_child(item_list)
	summary = Label.new()
	summary.custom_minimum_size.x = 270
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(summary)
	angle_buttons = HBoxContainer.new()
	layout.add_child(angle_buttons)
	var labels: Array[String] = ["斜前", "斜后", "俯视"]
	for i: int in range(labels.size()):
		var button := Button.new()
		button.text = labels[i]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(set_review_angle.bind(i))
		angle_buttons.add_child(button)


func _group_changed(_index: int) -> void:
	_refresh()


func _archive_changed(_enabled: bool) -> void:
	_refresh()


func _refresh() -> void:
	item_list.clear()
	results.clear()
	var source: Array[Dictionary] = old_references if archive_view.button_pressed else records
	for i: int in range(source.size()):
		var item: Dictionary = source[i]
		if groups.selected != 0 and item.category != CATEGORIES[groups.selected]:
			continue
		results.append(i)
		item_list.add_item(str(item.label))
	if results.is_empty():
		_clear_preview()
		summary.text = "当前分类无记录"
		return
	item_list.select(0)
	_row_selected(0)


func _row_selected(row: int) -> void:
	if row < 0 or row >= results.size():
		return
	if archive_view.button_pressed:
		_clear_preview()
		var ref: Dictionary = old_references[results[row]]
		summary.text = "%s\n仅保留旧来源，原地图不变。\n%s" % [ref.label, ref.note]
	else:
		select_model(results[row])


func _clear_preview() -> void:
	if is_instance_valid(current):
		current.free()
	current = null
	current_id = ""
	pedestal.hide()
	angle_buttons.hide()


func select_model(index: int) -> bool:
	if index < 0 or index >= records.size() or archive_view.button_pressed:
		return false
	var row: Dictionary = records[index]
	var packed := load(str(row.scene)) as PackedScene
	if packed == null:
		return false
	_clear_preview()
	current = packed.instantiate() as Node3D
	if current == null:
		return false
	preview.add_child(current)
	current_id = row.id
	bounds = model_bounds(current)
	if bounds.size.length() <= .01:
		_clear_preview()
		return false
	var ground := BoxMesh.new()
	ground.size = Vector3(bounds.size.x * 1.38, maxf(.055, bounds.size.length() * .025),
		bounds.size.z * 1.38)
	pedestal.mesh = ground
	pedestal.position = Vector3(bounds.get_center().x,
		bounds.position.y - ground.size.y * .5 - .012, bounds.get_center().z)
	match row.category:
		"码头构件":
			surface.albedo_color = Color("405867")
		"民用车辆", "日军勤务车辆":
			surface.albedo_color = Color("595c59")
		_:
			surface.albedo_color = Color("7a796a")
	pedestal.show()
	angle_buttons.show()
	summary.text = "%s\n%s · 原创游戏外观\n%s" % [row.label, row.category, row.note]
	set_review_angle(0)
	return true


func set_review_angle(value: int) -> void:
	if not is_instance_valid(current):
		return
	angle_id = clampi(value, 0, 2)
	var directions: Array[Vector3] = [
		Vector3(-1.13, .84, -1.25), Vector3(1.13, .79, 1.25), Vector3(.015, 1.65, .10)]
	var center := bounds.get_center()
	var extent := maxf(bounds.size.length(), .20)
	camera.size = extent * .98
	camera.h_offset = -extent * .18
	camera.near = maxf(.01, extent * .005)
	camera.far = extent * 8.
	camera.position = center + directions[angle_id] * extent
	camera.look_at(center, Vector3.UP)


func model_bounds(model: Node3D) -> AABB:
	var merged := AABB()
	var found: bool = false
	for node: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if node.mesh == null:
			continue
		var rect: AABB = node.global_transform * node.mesh.get_aabb()
		merged = merged.merge(rect) if found else rect
		found = true
	return merged
