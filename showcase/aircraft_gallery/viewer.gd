extends Node3D
## Standalone orbit inspection of the same scenes used in the full archive.
const NUMBERS := preload("res://scripts/presentation/models/aircraft_numbering.gd")
const CATALOG := "res://data/visual_catalogs/all_exteriors.json"
const COUNTRIES := {"US":"美国","JP":"日本","DE":"德国"}
const FONT_PATH := "res://assets/fonts/NotoSansCJKsc-Regular.otf"
const FLEET_ANGLES := {
	"前斜":Vector3(-.93,.55,-.72), "侧面":Vector3(-1.,.017,0.), "舰艏":Vector3.FORWARD,
	"俯视":Vector3(-.0001,1.,0.), "舰艉":Vector3.BACK, "后斜":Vector3(.93,.55,.72),
}
const ANGLES := {
	"前斜":Vector3(-.84,.49,-.69), "侧面":Vector3.LEFT, "正面":Vector3.FORWARD,
	"俯视":Vector3(0.,1.,.0001), "机腹":Vector3(.51,-.89,-.493), "后斜":Vector3(.725,.27,.823),
}

@export var include_fleet: bool = false
var entries: Array[Dictionary]=[]
var available: Array[Dictionary]=[]
var numbers := NUMBERS.new()
var countries := OptionButton.new()
var categories: OptionButton
var ships := false
var picker := OptionButton.new()
var view_buttons: Array[Button]=[]
var info := Label.new()
var camera := Camera3D.new()
var fill := DirectionalLight3D.new()
var exhibit: Node3D
var selected := 0
var preset := 0
var center := Vector3.ZERO
var pan := Vector3.ZERO
var vertices := PackedVector3Array()
var frame_size := Vector2.ONE
var azimuth := 0.
var elevation := 0.
var zoom := 1.

func _ready() -> void:
	var env := Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("dce4e6")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e0e9fa")
	env.ambient_light_energy=.55
	camera.environment=env
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect=Camera3D.KEEP_HEIGHT
	camera.far=1600.
	add_child(camera)
	camera.current=true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-52,-138,0)
	sun.light_energy=.695
	sun.light_color=Color("fff2df")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=110.
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)
	fill.light_color=Color("cedff0")
	add_child(fill)
	for item: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(CATALOG)):
		if item.kind=="aircraft":
			numbers.allocate(item.id)
		elif not include_fleet or item.kind!="ship": continue
		if not item.has("superseded_by") and COUNTRIES.has(_key(item).left(2)):
			available.append(item)
	for code: String in COUNTRIES:
		if available.any(func(e: Dictionary) -> bool: return _key(e).begins_with(code)):
			countries.add_item(COUNTRIES[code])
			countries.set_item_metadata(countries.item_count-1,code)
	if countries.item_count==0:
		push_error("No aircraft for this gallery")
		return
	_controls()
	get_viewport().size_changed.connect(_frame)
	select_category(0)

func _key(item: Dictionary) -> String:
	return str(item.get("air_key",item.get("fleet_key",""))).to_upper()

func select_category(index: int) -> void:
	ships=include_fleet and index==0
	if categories: categories.select(index)
	var labels: Array=FLEET_ANGLES.keys() if ships else ANGLES.keys()
	for i: int in view_buttons.size():
		view_buttons[i].text=labels[i]
	preset=0
	select_country(maxi(0,countries.selected))

func select_country(index: int) -> void:
	countries.select(index)
	var prefix: String=countries.get_item_metadata(index)
	entries.clear()
	picker.clear()
	for item: Dictionary in available:
		var key := _key(item)
		if key.begins_with(prefix) and (item.kind=="ship")==ships:
			entries.append(item)
			picker.add_item(key+"   "+item.label)
	if entries.is_empty():
		push_error("Missing selection for "+prefix)
		return
	select_model(0)

func _button(row: HBoxContainer,text: String,callback: Callable) -> Button:
	var button := Button.new()
	button.text=text
	button.focus_mode=Control.FOCUS_NONE
	button.custom_minimum_size=Vector2(70,40)
	button.flat=true
	button.add_theme_font_size_override("font_size",18)
	button.pressed.connect(callback)
	row.add_child(button)
	return button

func _controls() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var bar := ColorRect.new()
	bar.color=Color("102e3d")
	if ResourceLoader.exists(FONT_PATH):
		bar.theme=Theme.new()
		bar.theme.default_font=load(FONT_PATH)
		info.theme=bar.theme
	ui.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom=76.
	var row := HBoxContainer.new()
	bar.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,16)
	row.add_theme_constant_override("separation",10)
	var title := Label.new()
	title.text=" 海空展厅 " if include_fleet else "  航空展厅  "
	title.add_theme_color_override("font_color",Color("e9be78"))
	title.add_theme_font_size_override("font_size",21)
	row.add_child(title)
	countries.custom_minimum_size.x=101
	countries.focus_mode=Control.FOCUS_NONE
	countries.add_theme_font_size_override("font_size",18)
	countries.item_selected.connect(select_country)
	row.add_child(countries)
	if include_fleet:
		categories=OptionButton.new()
		categories.custom_minimum_size.x=96
		categories.focus_mode=Control.FOCUS_NONE
		categories.add_theme_font_size_override("font_size",18)
		categories.add_item("军舰")
		categories.add_item("飞机")
		categories.item_selected.connect(select_category)
		row.add_child(categories)
	_button(row,"←",_step.bind(-1))
	picker.custom_minimum_size.x=331
	picker.fit_to_longest_item=false
	picker.clip_text=true
	picker.get_popup().max_size=Vector2i(0,600)
	picker.focus_mode=Control.FOCUS_NONE
	picker.add_theme_font_size_override("font_size",18)
	picker.item_selected.connect(select_model)
	row.add_child(picker)
	_button(row,"→",_step.bind(1))
	var gap := Control.new()
	gap.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	for i: int in ANGLES.size():
		view_buttons.append(_button(row,ANGLES.keys()[i],set_view.bind(i)))
	_button(row,"复位",_reset)
	ui.add_child(info)
	info.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	info.offset_top=-55.
	info.mouse_filter=Control.MOUSE_FILTER_IGNORE
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_color_override("font_color",Color("344f5a"))
	info.add_theme_font_size_override("font_size",17)

func select_model(index: int) -> void:
	selected=index
	picker.select(index)
	var item: Dictionary=entries[index]
	if is_instance_valid(exhibit): exhibit.free()
	exhibit=(load(item.scene) as PackedScene).instantiate()
	exhibit.process_mode=Node.PROCESS_MODE_DISABLED
	add_child(exhibit)
	if not ships and not NUMBERS.apply(exhibit,item.id,numbers.allocate(item.id)):
		push_error("Missing gallery number on "+item.id)
	vertices.clear()
	for part: MeshInstance3D in exhibit.find_children("*","MeshInstance3D",true,false):
		if part.mesh!=null and part.is_visible_in_tree():
			vertices.append_array(part.global_transform*part.mesh.get_faces())
	if vertices.is_empty():
		push_error("Empty exhibit "+str(item.id))
		return
	var period: String=item.date.split(" subtype")[0].split(" Model")[0]
	info.text="%s     /     左键旋转     右键平移     滚轮缩放     ← → 切换展品     R 复位" % period
	_reset()

func _step(delta: int) -> void:
	select_model(posmod(selected+delta,entries.size()))

func _reset() -> void:
	set_view(preset)

func set_view(index: int) -> void:
	preset=index
	for i: int in view_buttons.size():
		view_buttons[i].add_theme_color_override("font_color",Color("e9be78") if i==index else Color("f4f7f8"))
	var direction: Vector3=FLEET_ANGLES.values()[preset] if ships else ANGLES.values()[preset]
	# Frame the actual projected geometry. Legacy scenes use a mix of
	# local origins and differently named meshes, including hidden variants.
	var basis_view := Basis.looking_at(-direction.normalized(),Vector3.UP)
	var projected := Transform3D(basis_view.inverse(),Vector3.ZERO)*vertices
	var box := AABB(projected[0],Vector3.ZERO)
	for point: Vector3 in projected: box=box.expand(point)
	center=basis_view*box.get_center()
	frame_size=Vector2(box.size.x,box.size.y)
	azimuth=atan2(direction.x,direction.z)
	elevation=atan2(direction.y,Vector2(direction.x,direction.z).length())
	pan=Vector3.ZERO
	zoom=1.
	_frame()

func _frame() -> void:
	if not is_inside_tree() or not is_instance_valid(exhibit): return
	var window := get_viewport().get_visible_rect().size
	var focus := center+pan
	var direction := Vector3(sin(azimuth)*cos(elevation),sin(elevation),cos(azimuth)*cos(elevation))
	camera.position=focus+direction*(480. if ships else 60.)
	camera.look_at(focus,Vector3.UP)
	camera.size=maxf(frame_size.y*1.35,1.12*frame_size.x*window.y/maxf(1.,window.x))/zoom
	fill.rotation_degrees=Vector3(44,40,0) if elevation<-.1 else Vector3(-25,40,0)
	fill.light_energy=.67 if elevation<-.1 else .354

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT,KEY_PAGEUP: _step(-1)
			KEY_RIGHT,KEY_PAGEDOWN: _step(1)
			KEY_R: _reset()
			KEY_V: set_view((preset+1)%ANGLES.size())
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom=clampf(zoom*(1.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.15),.53,10.)
			_frame()
	elif event is InputEventMouseMotion:
		if event.button_mask&MOUSE_BUTTON_MASK_LEFT:
			azimuth-=event.relative.x*.008
			elevation=clampf(elevation+event.relative.y*.008,-1.5706,1.5706)
			_frame()
		elif event.button_mask&MOUSE_BUTTON_MASK_RIGHT:
			var delta := Vector3(-event.relative.x,event.relative.y,0.)
			pan+=camera.basis*delta*camera.size/get_viewport().get_visible_rect().size.y
			_frame()
