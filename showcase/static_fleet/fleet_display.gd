extends Node3D
## A static visual portrait. Original scenes are temporary assembly stages; the
## displayed children are inert copies of visible mesh/marking resources only.
signal fleet_ready

const DATA := preload("res://showcase/static_fleet/fleet_catalog.gd")
const HUD := preload("res://showcase/static_fleet/fleet_hud.gd")
const BATCH := preload("res://scripts/presentation/models/static_model_batch.gd")
const COLUMNS := 8
const COLUMN_STEP_M := 314.0
const ROW_STEP_M := 100.0
const HEADER_STEP_M := 111.0
const GUTTER_M := 112.0
const COMPACT_COLUMNS := 4
var _centres: Dictionary = {}

@export_file("*.json") var catalog_path: String = DATA.CATALOG
var entries: Array[Dictionary] = []
var measured: Array[Dictionary] = []
var problems: Array[String] = []
var rows: Array[Dictionary] = []
var country_ranges: Dictionary = {}
var built: bool = false
var side_filter: String = "all"
var broadside_lean: bool = false
var chart_start_z: float = 0.0
var chart_end_z: float = 0.0
var chart_hud: Node2D
var _visuals: Node3D
var _stage: Node3D
var _chart: Camera3D
var _ocean: MeshInstance3D

func _ready() -> void:
	_set_environment()
	_visuals = Node3D.new()
	_visuals.name = "StaticShipVisuals"
	_visuals.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_visuals)
	_stage = Node3D.new()
	_stage.name = "ShortLivedAssemblyStage"
	_stage.process_mode = Node.PROCESS_MODE_DISABLED
	_stage.position.y = -1000.0
	add_child(_stage)
	_chart = Camera3D.new()
	_chart.name = "SharedScaleCamera"
	_chart.projection = Camera3D.PROJECTION_ORTHOGONAL
	_chart.far = 6000.0
	add_child(_chart)
	_chart.current = true
	var canvas: CanvasLayer = CanvasLayer.new()
	add_child(canvas)
	chart_hud = HUD.new()
	chart_hud.display = self
	canvas.add_child(chart_hud)
	get_viewport().size_changed.connect(_frame_chart)
	_load_fleet.call_deferred()

func _set_environment() -> void:
	var world_env: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("152936")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d2e4ed")
	env.ambient_light_energy = 0.73
	world_env.environment = env
	add_child(world_env)
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-44,-27,0)
	key.light_energy = 1.16
	add_child(key)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-40,151,0)
	fill.light_color = Color("c2d9f0")
	fill.light_energy = 0.34
	add_child(fill)
	_ocean = MeshInstance3D.new()
	_ocean.name = "StillWaterline"
	var sea: PlaneMesh = PlaneMesh.new()
	sea.size = Vector2(4600,4600)
	_ocean.mesh = sea
	var painted: ShaderMaterial = ShaderMaterial.new()
	var shader: Shader = Shader.new()
	shader.code = """
		shader_type spatial;
		render_mode unshaded;
		varying vec2 plane;
		void vertex() {
			plane=(MODEL_MATRIX*vec4(VERTEX,1.0)).xz;
		}
		void fragment() {
			vec2 px=clamp(fwidth(plane),vec2(0.08),vec2(3.0));
			vec2 distance=abs(mod(plane+25.0,50.0)-25.0);
			float grid=max(1.0-smoothstep(0.09,px.x,distance.x),1.0-smoothstep(0.09,px.y,distance.y));
			float ripple=.5*sin(plane.y*.070+1.7*sin(plane.x*.017))+.32*sin(plane.y*.178-plane.x*.052);
			vec3 sea=mix(vec3(.111,.244,.326),vec3(.140,.288,.364),.5+.5*ripple);
			ALBEDO=mix(sea,vec3(.258,.449,.526),grid*.17);
		}
	"""
	painted.shader = shader
	_ocean.material_override = painted
	_ocean.position.y = -.01
	_ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ocean)

func _load_fleet() -> void:
	entries = DATA.ships(catalog_path)
	var ids: Dictionary = {}
	if entries.is_empty():
		problems.append("Fleet catalog contains no ships")
	for entry: Dictionary in entries:
		var entry_id: String = str(entry.get("id",""))
		if entry_id.is_empty() or ids.has(entry_id):
			problems.append("Missing or duplicate archive ship id: "+entry_id)
			continue
		ids[entry_id] = true
		var result: Dictionary = await _snapshot(entry)
		if not result.is_empty():
			measured.append(result)
	_stage.free()
	_layout()
	built = true
	_frame_chart()
	fleet_ready.emit()
	print("STATIC_FLEET_READY ships=",measured.size()," planned=",entries.size()," errors=",problems.size())

func chart_width() -> float:
	var columns := COMPACT_COLUMNS if side_filter=="de" else COLUMNS
	return COLUMN_STEP_M*columns + GUTTER_M + 45.0

# Lay out the existing snapshots without reloading scenes or rescaling hulls.
func _layout() -> void:
	rows.clear()
	country_ranges.clear()
	var z: float = HEADER_STEP_M
	for country: String in DATA.COUNTRIES:
		var national := measured.filter(func(e: Dictionary) -> bool: return e.display_country==country)
		if national.is_empty(): continue
		var compact := side_filter=="de" and country==side_filter
		var start := z - 60.0
		for kind: String in DATA.TYPES:
			var category := national.filter(func(e: Dictionary) -> bool: return e.display_type==kind)
			if category.is_empty(): continue
			var columns := COLUMNS
			if compact:
				var count := ceili(float(category.size())/COMPACT_COLUMNS)
				columns = ceili(float(category.size())/count)
			for first: int in range(0,category.size(),columns):
				var row := {"z":z, "country":country, "type":kind, "models":[], "first_of_type":first==0}
				var end := mini(first+columns,category.size())
				var span := end-first if compact else COLUMNS
				for i: int in range(first,end):
					var result: Dictionary = category[i]
					var x := (i-first-(span-1)*.5)*COLUMN_STEP_M + GUTTER_M*.5
					var shown := _visuals.get_node(NodePath(result.id)) as Node3D
					shown.position = Vector3(x,0.,z)-_centres[result.id]
					row.models.append({"x":x, "measurement":result})
				rows.append(row)
				z += ROW_STEP_M
			z += 14.0
		country_ranges[country] = {"first":start,"last":z-52.0,"count":national.size()}
		z += HEADER_STEP_M
	chart_end_z = z-HEADER_STEP_M+12.0

func _snapshot(entry: Dictionary) -> Dictionary:
	var resource: PackedScene = load(str(entry.scene)) as PackedScene
	if resource == null:
		problems.append("Unable to load "+str(entry.scene))
		return {}
	var model: Node3D = resource.instantiate() as Node3D
	if model == null:
		problems.append("Not a three dimensional scene: "+str(entry.scene))
		return {}
	model.process_mode = Node.PROCESS_MODE_DISABLED
	_stage.add_child(model)
	await get_tree().process_frame
	var stage_inverse: Transform3D = _stage.global_transform.affine_inverse()
	var model_visuals: Node3D = Node3D.new()
	model_visuals.name = str(entry.id).validate_node_name()
	_visuals.add_child(model_visuals)
	var outline: AABB
	var hull: AABB
	var fallback: AABB
	var fallback_path: String = ""
	var hull_paths: Array[String] = []
	var drawn: int = 0
	for node: Node in model.find_children("*","MeshInstance3D",true,false):
		var part: MeshInstance3D = node as MeshInstance3D
		if part.mesh == null or not part.is_visible_in_tree():
			continue
		var path: String = str(model.get_path_to(part))
		# The plate is ships only. Omit the separately named parked outline on
		# Agano while keeping the original ship gallery and handling deck intact.
		if str(part.name).to_lower().begins_with("stationary aircraft"):
			continue
		var origin: Transform3D = stage_inverse * part.global_transform
		var aabb: AABB = origin * part.get_aabb()
		outline = aabb if drawn == 0 else outline.merge(aabb)
		if DATA.designated_shell(str(entry.id),path,aabb.size.z):
			var precise: AABB = _actual_surface(part.mesh,origin)
			hull = precise if hull_paths.is_empty() else hull.merge(precise)
			hull_paths.append(path)
		elif aabb.size.z > fallback.size.z and aabb.position.y < 2.0:
			fallback = aabb
			fallback_path = path
		var still: MeshInstance3D = MeshInstance3D.new()
		still.mesh = part.mesh
		still.transform = origin
		still.material_override = part.material_override
		still.material_overlay = part.material_overlay
		still.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if still.material_override == null:
			for s: int in range(part.mesh.get_surface_count()):
				still.set_surface_override_material(s,part.get_surface_override_material(s))
		model_visuals.add_child(still)
		drawn += 1
	for node: Node in model.find_children("*","Label3D",true,false):
		var label: Label3D = node as Label3D
		if not label.is_visible_in_tree(): continue
		var copy: Label3D = label.duplicate(0) as Label3D
		copy.transform = stage_inverse * label.global_transform
		for child: Node in copy.get_children(): child.free()
		copy.set_script(null)
		model_visuals.add_child(copy)
	model.free()
	if drawn <= 0:
		model_visuals.free()
		problems.append("Empty static exterior: "+str(entry.id))
		return {}
	var method: String = "named_hull_vertex_bounds"
	if hull_paths.is_empty():
		if fallback_path.is_empty():
			hull = outline
			method = "all_visible_mesh_bounds_fallback"
		else:
			hull = fallback
			hull_paths.append(fallback_path)
			method = "longest_near_waterline_mesh_bounds_fallback"
	# Keeping each source scale untouched is essential. Rotation aligns the bow
	# for comparison, while translation moves the hull centre, never the waterline.
	var yaw: float = PI*.5 if float(entry.get("nose_z_sign",-1.0)) < 0.0 else -PI*.5
	var offset: Vector3 = Basis(Vector3.UP,yaw) * hull.get_center()
	model_visuals.rotation.y = yaw
	_centres[entry.id] = Vector3(offset.x,0.0,offset.z)
	BATCH.apply(model_visuals,"static_fleet_"+str(entry.id))
	return DATA.measurement(entry,hull,outline,method,hull_paths,drawn)

func _actual_surface(mesh: Mesh, origin: Transform3D) -> AABB:
	var points: PackedVector3Array = mesh.get_faces()
	if points.is_empty():
		return origin * mesh.get_aabb()
	var bounds: AABB = AABB(origin*points[0],Vector3.ZERO)
	for point: Vector3 in points:
		bounds = bounds.expand(origin*point)
	return bounds

func show_group(country: String) -> bool:
	if country != "all" and not country_ranges.has(country):
		return false
	var reflow := side_filter=="de" or country=="de"
	side_filter = country
	if reflow: _layout()
	for entry: Dictionary in entries:
		var model: Node3D = _visuals.get_node_or_null(NodePath(str(entry.id))) as Node3D
		if model != null:
			model.visible = country == "all" or entry.display_country == country
	_frame_chart()
	return true

func set_broadside_lean(enabled: bool) -> void:
	broadside_lean = enabled
	_frame_chart()

func frame_z() -> Vector2:
	if side_filter != "all" and country_ranges.has(side_filter):
		var r: Dictionary = country_ranges[side_filter]
		return Vector2(float(r.first)-52.0,float(r.last)+78.0)
	return Vector2(chart_start_z,chart_end_z+62.0)

func chart_camera() -> Camera3D:
	return _chart

func _unhandled_key_input(event: InputEvent) -> void:
	if not built or not (event is InputEventKey and event.pressed and not event.echo): return
	match event.keycode:
		KEY_0: show_group("all")
		KEY_1: show_group("us")
		KEY_2: show_group("jp")
		KEY_3: show_group("de")
		KEY_V: set_broadside_lean(not broadside_lean)

func _frame_chart() -> void:
	if _chart == null:
		return
	var extent: Vector2 = frame_z()
	var center: float = (extent.x+extent.y)*.5
	var size: Vector2 = get_viewport().get_visible_rect().size
	var aspect: float = size.x/maxf(1.0,size.y)
	var target: Vector3 = Vector3(0.0,0.0,center)
	var distance := maxf(1., (extent.y-extent.x)/1450.)
	_chart.position = target + Vector3(0.0,720.0,445.0 if broadside_lean else 0.0)*distance
	_chart.look_at(target,Vector3.FORWARD)
	var vertical_extent: float = (extent.y-extent.x) * (0.895 if broadside_lean else 1.025)
	# Reserve the header and scale bar in screen pixels independently of the
	# number of rows. The first and last ship must remain inside that area.
	var content_ratio := maxf(.38,(size.y-146.)/maxf(1.,size.y))
	_chart.size = maxf(vertical_extent/content_ratio,chart_width()/maxf(.4,aspect))
	var sea := _ocean.mesh as PlaneMesh
	sea.size = Vector2(_chart.size*aspect+500., _chart.size*1.35+500.)
	_ocean.position.z = center
	if chart_hud != null: chart_hud.queue_redraw()
