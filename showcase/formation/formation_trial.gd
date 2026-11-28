extends Node3D
## Native observatory for the non-combat sea/air navigation substrate.
const GROUP := preload("res://scripts/formation/formation_group.gd")
const SHIP := preload("res://scenes/ships/cleveland_cl55/cl55_visual.tscn")
const OTHER_SHIP := preload("res://scenes/ships/fletcher_dd445/fletcher_dd445.tscn")
const ROLES := preload("res://scripts/formation/role_navigation.gd")
const BOMBER := preload("res://aircraft/b24d/b24d_visual.tscn")
const DECK_AIRCRAFT := preload("res://scenes/units/aircraft/sb2c4_flight.tscn")
const PLANE := preload("res://scenes/units/aircraft/f6f5_flight.tscn")
const STEPS := 1.0/60.0
const LABELS := {"assembly":"集合 / 归位","cruise":"编队巡航","return":"返航交接","released":"结束"}
const FORMS := {"column":"纵列","line":"横列","wedge":"楔形"}

var sea: RefCounted
var air: RefCounted
var sea_nodes: Array[Node3D] = []
var air_nodes: Array[Node3D] = []
var view_air: bool = false
var paused: bool = false
var camera: Camera3D
var state_label: Label
var details_label: Label
var clock_label: Label
var unit_labels: Array[Label] = []
var water: MeshInstance3D
var camera_focus: Vector3
var time_s: float = 0.0

func _ready() -> void:
	_world()
	_hud()
	_reset()
	_refresh(1.0)

func _reset() -> void:
	for item: Node3D in sea_nodes+air_nodes:
		item.queue_free()
	sea_nodes.clear()
	air_nodes.clear()
	sea = GROUP.new(false,Vector3.ZERO)
	air = GROUP.new(true,Vector3(0,12,0),true)
	air.auto_height_shift = true
	time_s = 0.0
	for i: int in range(4):
		sea_nodes.append(_unit(SHIP if i==0 else OTHER_SHIP,0.22))
		air_nodes.append(_unit([BOMBER,DECK_AIRCRAFT,PLANE,PLANE][i],.82 if i==0 else 1.23))
	camera_focus = _focus().anchor

func _unit(source: PackedScene, ratio: float) -> Node3D:
	var wrapper := Node3D.new()
	add_child(wrapper)
	var model := source.instantiate() as Node3D
	model.process_mode = Node.PROCESS_MODE_DISABLED
	model.scale = Vector3.ONE*ratio
	wrapper.add_child(model)
	return wrapper

func _world() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("8cb5be")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("d8e9ed")
	env.environment.ambient_light_energy = .85
	add_child(env)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48,-29,0)
	light.light_energy = 1.21
	add_child(light)
	water = MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(18000,18000)
	water.mesh = mesh
	var shader := Shader.new()
	shader.code = """
		shader_type spatial;
		render_mode unshaded;
		varying vec2 world;
		void vertex(){ world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xz; }
		void fragment(){
			float rip=.55*sin(world.x*.020+sin(world.y*.025)*1.9)+.35*sin(world.y*.16+world.x*.018);
			vec2 f=abs(mod(world+50.,100.)-50.);
			float stroke=1.-smoothstep(.13,.95,min(f.x,f.y));
			ALBEDO=mix(mix(vec3(.067,.208,.27),vec3(.13,.31,.38),.5+.5*rip),
			vec3(.34,.52,.56),stroke*.12);
		}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	water.material_override = material
	water.position.y = -.45
	add_child(water)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.far = 5000.0
	add_child(camera)
	camera.current = true

func _hud() -> void:
	var overlay := CanvasLayer.new()
	add_child(overlay)
	var panel := PanelContainer.new()
	panel.position = Vector2(23,21)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(.036,.086,.111,.94)
	bg.border_color = Color(.32,.53,.59,.7)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(8)
	bg.content_margin_left=18
	bg.content_margin_right=18
	bg.content_margin_top=13
	bg.content_margin_bottom=13
	panel.add_theme_stylebox_override("panel",bg)
	overlay.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",7)
	panel.add_child(stack)
	_label(stack,"太平洋 · 海空编队试航",26,Color("f0deac"))
	_label(stack,"航行与飞行验证 / 无交战",15,Color("91b8c6"))
	var row := HBoxContainer.new()
	stack.add_child(row)
	_button(row,"海上 1",func() -> void: _switch(false))
	_button(row,"空中 2",func() -> void: _switch(true))
	_button(row,"暂停 / 播放",func() -> void: paused=not paused)
	var orders := HBoxContainer.new()
	stack.add_child(orders)
	_button(orders,"纵列",func() -> void: _focus().set_layout("column"))
	_button(orders,"横列",func() -> void: _focus().set_layout("line"))
	_button(orders,"楔形",func() -> void: _focus().set_layout("wedge"))
	_button(orders,"返航",func() -> void: _focus().send_home())
	_button(orders,"换队首",func() -> void: _focus().remove_lead())
	_button(orders,"模拟掉队",func() -> void: _focus().delay_tail())
	_button(orders,"重置",_reset)
	var special := HBoxContainer.new()
	stack.add_child(special)
	_button(special,"海上自动展开",func() -> void:
		_switch(false)
		sea.set_auto_open_water())
	_button(special,"战斗机高度转换",func() -> void:
		_switch(true)
		air.demonstrate_height_change())
	state_label = _label(stack,"",20,Color("e8eff2"))
	details_label = _label(stack,"",16,Color("9dc5d1"))
	clock_label = _label(stack,"",14,Color("91b8c6"))
	for i: int in range(4):
		var tag := Label.new()
		tag.add_theme_font_size_override("font_size",15)
		tag.add_theme_color_override("font_outline_color",Color("132730"))
		tag.add_theme_constant_override("outline_size",5)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(tag)
		unit_labels.append(tag)

func _label(parent: Control, value: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",tint)
	parent.add_child(label)
	return label

func _button(row: HBoxContainer, title: String, fn: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(fn)
	row.add_child(b)

func _physics_process(delta: float) -> void:
	if not paused:
		sea.step(STEPS)
		air.step(STEPS)
		time_s += STEPS
	_refresh(delta)

func _switch(to_air: bool) -> void:
	view_air = to_air
	camera_focus = _focus().anchor

func _focus() -> RefCounted:
	return air if view_air else sea

func advance_for_test(n: int) -> void:
	for i: int in range(n):
		sea.step(STEPS)
		air.step(STEPS)
		time_s += STEPS
	_refresh(1.0)

func _refresh(delta: float) -> void:
	_move_models(sea,sea_nodes,not view_air)
	_move_models(air,air_nodes,view_air)
	var focus := _focus()
	var target: Vector3 = focus.anchor
	var followers := 0
	var total := Vector3.ZERO
	for unit: Dictionary in focus.bodies:
		if unit.active:
			total += unit.position as Vector3
			followers += 1
	if followers>0:
		target = target.lerp(total/float(followers),.77)
	camera_focus = camera_focus.lerp(target,1.0-exp(-delta*3.0))
	camera.size = 205.0 if view_air else 240.0
	camera.position = camera_focus+Vector3(120,268,208)
	camera.look_at(camera_focus,Vector3.UP)
	for i: int in range(unit_labels.size()):
		var unit: Dictionary = focus.bodies[i]
		var tag: Label = unit_labels[i]
		tag.visible = unit.active
		if tag.visible:
			var above: Vector3 = (unit.position as Vector3)+Vector3.UP*(7.0 if view_air else 5.5)
			var pos: Vector2 = camera.unproject_position(above)
			tag.position = pos+Vector2(12,-20)
			var lead: bool = unit.slot==focus.leader_slot
			tag.modulate = Color("fae2a7") if lead else Color("b9d7df")
			var suffix: String = "队首" if lead else ("归队" if unit.state in ["joining","climb"] else "")
			if view_air:
				suffix = "%s · H%03d" % [ROLES.NAMES[unit.role],roundi((unit.position as Vector3).y)]
				var maneuver: String = ROLES.state_label(unit)
				if not maneuver.is_empty(): suffix += " · "+maneuver
				suffix += " / V%02d" % roundi(float(unit.speed))
			tag.text = "%02d  %s" % [i+1,suffix]
	state_label.text = ("%s  /  %s  ·  %s" % ["飞行小队" if view_air else "水面舰队",LABELS[focus.phase],FORMS[focus.layout]])
	var leader: String = "—" if focus.leader_slot<0 else "%02d" % (focus.leader_slot+1)
	details_label.text = "队首 %s    在队 %d    待出场 %d    已交接 %d" % [leader,focus.active_count(),focus.queued_count(),focus.arrived_count]
	clock_label.text = "试航 %05.1f 秒    %s" % [time_s,"暂停" if paused else "运行"]

func _move_models(group: RefCounted, models: Array[Node3D], showing: bool) -> void:
	for i: int in range(models.size()):
		var b: Dictionary = group.bodies[i]
		var model := models[i]
		model.visible = showing and b.active
		if not model.visible: continue
		model.position = b.position
		var dir: Vector3 = b.heading
		var y := atan2(-dir.x,-dir.z)
		model.rotation = Vector3(float(b.pitch),y,float(b.bank))

func _unhandled_key_input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_1: _switch(false)
		KEY_2: _switch(true)
		KEY_SPACE: paused=not paused
		KEY_R: _reset()
