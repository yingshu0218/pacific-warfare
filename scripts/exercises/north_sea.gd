extends Node3D

const DRILL: Script = preload("res://scripts/exercises/north_sea_exercise.gd")
const DISPLAY: Script = preload("res://scripts/exercises/north_sea_hud.gd")
const NUMBERS: Script = preload("res://scripts/presentation/models/aircraft_numbering.gd")
var exercise: DRILL = DRILL.new()
var hud: DISPLAY = DISPLAY.new()
var sea: CloudSeaEnvironment
var camera: Camera3D
var models: Dictionary = {}
var wakes: Dictionary = {}
var props: Dictionary = {}
var focused: String = "ship_1"
var overview: bool = false
var azimuth: float = 0.0
var elevation: float = 0.0
var zoom: float = 1.0
var refresh_s: float = 0.0

func _ready() -> void:
	var issues: PackedStringArray = exercise.load_roster()
	if not issues.is_empty():
		_failed(issues)
		return
	sea = CloudSeaEnvironment.new()
	add_child(sea)
	camera = Camera3D.new()
	camera.fov = 38.0
	camera.far = 60000.0
	add_child(camera)
	camera.current = true
	add_child(hud)
	hud.setup(exercise)
	hud.restarted.connect(restart)
	hud.selected.connect(select)
	hud.toggle_view.connect(toggle_view)
	hud.recalled.connect(recall)
	restart()

func _failed(issues: PackedStringArray) -> void:
	set_process(false)
	push_error(str(issues))
	var label: Label = Label.new()
	label.text = "北海编队演练加载失败\n" + "\n".join(issues)
	add_child(label)

func restart() -> void:
	var errors: PackedStringArray = exercise.start(exercise.ships[hud.ship_menu.selected], exercise.planes[hud.air_menu.selected], hud.mode_menu.selected)
	if not errors.is_empty():
		_failed(errors)
		return
	for node: Node3D in models.values():
		node.free()
	models.clear()
	props.clear()
	wakes.clear()
	var names: Dictionary = {"flight": "岸基双机"}
	for id: String in DRILL.SHIPS + DRILL.AIR:
		var unit: UnitState = exercise.world.get_unit(id)
		var entry: Dictionary = exercise.entries[unit.definition_id]
		var packed: PackedScene = load(entry.scene) as PackedScene
		if packed == null:
			_failed(["model_unavailable:" + unit.definition_id])
			return
		var root: Node3D = Node3D.new()
		root.name = id
		add_child(root)
		var mesh: Node3D = packed.instantiate() as Node3D
		root.add_child(mesh)
		models[id] = root
		names[id] = entry.label
		if entry.kind == "ship":
			wakes[id] = _wake(root, exercise.catalog.unit(unit.definition_id).dimensions_m.z)
		else:
			var number: String = "%02d" % (DRILL.AIR.find(id) + 1)
			names[id] = str(entry.label) + "  " + number
			if not NUMBERS.apply(mesh, unit.definition_id, number):
				_failed(["number_unavailable:" + unit.definition_id])
				return
			props[id] = []
			for part: MeshInstance3D in mesh.find_children("*", "MeshInstance3D", true, false):
				if part.has_meta("propeller_center_m"):
					props[id].append(part)
	hud.reset(names)
	var initial: String = "ship_1"
	for id: String in DRILL.SHIPS + DRILL.AIR:
		var unit: UnitState = exercise.world.get_unit(id)
		if unit.task.get("ship", {}).get("phase") == "withdraw" or unit.task.get("aircraft", {}).get("phase") == "withdraw":
			initial = id
			break
	select(initial)
	_present(0.0)

func _wake(parent: Node3D, length_m: float) -> MeshInstance3D:
	var wake: MeshInstance3D = MeshInstance3D.new()
	var shape: PlaneMesh = PlaneMesh.new()
	shape.size = Vector2(length_m * 0.13, length_m * 0.6)
	shape.center_offset = Vector3(0, 0.09, length_m * 0.75)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://scripts/presentation/wake.gdshader")
	material.render_priority = -8
	wake.mesh = shape
	wake.material_override = material
	wake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(wake)
	return wake

func _process(delta: float) -> void:
	if exercise.world == null:
		return
	exercise.world.advance(delta, 16)
	_present(delta)

func _present(delta: float) -> void:
	var world: SimulationWorld = exercise.world
	for id: String in models:
		var unit: UnitState = world.get_unit(id)
		var root: Node3D = models[id]
		root.visible = unit.active
		if not unit.active:
			continue
		root.transform = unit.world_transform()
		if wakes.has(id):
			wakes[id].visible = unit.velocity_mps.length() > 0.5
		else:
			var spin: Basis = Basis(Vector3.BACK, unit.module_data.aircraft_motion.propeller_phase_rad)
			for prop: MeshInstance3D in props[id]:
				var hub: Vector3 = prop.get_meta("propeller_center_m")
				prop.transform = Transform3D(spin, hub - spin * hub)
	if not world.get_unit(focused).active:
		_follow_successor()
	sea.advance(world.time_s())
	_camera()
	hud.record(world.drain_events())
	refresh_s -= delta
	if refresh_s <= 0.0:
		hud.refresh(focused, overview)
		refresh_s = 0.16

func _follow_successor() -> void:
	var world: SimulationWorld = exercise.world
	var candidates: Array[String] = []
	if DRILL.AIR.has(focused):
		candidates.append_array(DRILL.AIR)
	else:
		# The escort can already have a new task by the next rendered frame.
		for order: Dictionary in world.orders_snapshot():
			if order.intent == "withdrawal_escort" and order.target_id == focused:
				candidates.append_array(order.recipient_ids)
		for id: String in DRILL.SHIPS:
			if world.get_unit(id).task.get("ship", {}).get("leader_id") == id:
				candidates.append(id)
	for id: String in candidates + DRILL.SHIPS + DRILL.AIR:
		if world.get_unit(id).active:
			if overview:
				focused = id
				refresh_s = 0.0
			else:
				select(id)
			return

func _camera() -> void:
	var unit: UnitState = exercise.world.get_unit(focused)
	var size: Vector3 = exercise.catalog.unit(unit.definition_id).dimensions_m
	var ship: bool = DRILL.SHIPS.has(focused)
	var target: Vector3 = unit.position_m + Vector3.UP * (size.y * 0.25 if ship else 0.0)
	# Leave room for the banked wings and centre the subject above the readout.
	var distance: float = maxf(size.z, size.x) * (1.48 if ship else 2.24)
	var yaw: float = 0.0 if overview else unit.rotation_rad.y
	var offset: Vector3 = Vector3(sin(azimuth + yaw) * cos(elevation), sin(elevation), cos(azimuth + yaw) * cos(elevation))
	if overview:
		var active: Array[UnitState] = []
		var bounds: AABB
		for id: String in models:
			var member: UnitState = exercise.world.get_unit(id)
			if member.active:
				bounds = AABB(member.position_m, Vector3.ZERO) if active.is_empty() else bounds.expand(member.position_m)
				active.append(member)
		if not active.is_empty():
			target = bounds.get_center()
		# Fit each projected extent between the roster, chart and lower panel.
		var right: Vector3 = Vector3.UP.cross(offset).normalized()
		var up: Vector3 = offset.cross(right)
		var viewport: Vector2 = get_viewport().get_visible_rect().size
		var half_height: float = tan(deg_to_rad(camera.fov) * 0.5)
		var half_width: float = half_height * viewport.aspect()
		distance = 1600.0
		for member: UnitState in active:
			var radius: float = exercise.catalog.unit(member.definition_id).dimensions_m.length() * 0.54
			var rel: Vector3 = member.position_m - target
			var fit_x: float = (absf(rel.dot(right)) + radius) / (half_width * 0.57)
			var fit_y: float = (absf(rel.dot(up)) + radius) / (half_height * 0.63)
			distance = maxf(distance, rel.dot(offset) + radius + maxf(fit_x, fit_y))
	camera.near = 0.35 if not ship and not overview else 2.0
	camera.v_offset = -0.02 * distance * zoom if hud.visible else 0.0
	camera.position = target + offset * distance * zoom
	camera.look_at(target, Vector3.UP)
	sea.update_observer(camera.position)

func select(id: String) -> void:
	if not models.has(id) or not exercise.world.get_unit(id).active:
		return
	focused = id
	overview = false
	zoom = 1.0
	azimuth = 2.19 if DRILL.SHIPS.has(id) else 2.12
	elevation = 0.27 if DRILL.SHIPS.has(id) else 0.32
	refresh_s = 0
	_camera()

func toggle_view() -> void:
	if overview:
		select(focused)
	else:
		overview = true
		zoom = 1.0
		azimuth = 0.0
		elevation = 1.08
		refresh_s = 0.0

func recall() -> void:
	if not hud.pending_id.is_empty():
		return
	var receipt: Dictionary = exercise.recall(focused)
	hud.receipt(receipt)
	refresh_s = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if exercise.world == null:
		return
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		azimuth -= event.relative.x * 0.006
		elevation = clampf(elevation + event.relative.y * 0.006, 0.045 if DRILL.SHIPS.has(focused) or overview else -0.75, 1.52)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = maxf(0.45, zoom / 1.13)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = minf(6.0, zoom * 1.13)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: hud.pause()
			KEY_V: toggle_view()
			KEY_H: hud.visible = not hud.visible
			KEY_LEFT, KEY_RIGHT:
				var active: Array[String] = []
				for id: String in DRILL.SHIPS + DRILL.AIR:
					if exercise.world.get_unit(id).active:
						active.append(id)
				if not active.is_empty():
					select(active[posmod(active.find(focused) + (1 if event.keycode == KEY_RIGHT else -1), active.size())])
