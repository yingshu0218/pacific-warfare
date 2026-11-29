extends SceneTree
## Calibration capture: no mission, targets, or weapons.

var camera := Camera3D.new()
var output: String = ".local/surface-calibration"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(840, 460)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("223349")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("fff9e4")
	sky.environment.ambient_light_energy = 0.72
	root.add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -18, 0)
	sun.light_energy = 1.4
	root.add_child(sun)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(camera)
	camera.current = true
	for definition_id: String in ["us_f6f5_1944", "jp_a6m5a_1944"]:
		var world: SimulationWorld = AircraftFixture.world([AircraftFixture.spawn("plane", ("us" if definition_id.begins_with("us") else "jp"), Vector3(0, 2200, 0), definition_id, 0, 110)])
		var unit: UnitState = world.get_unit("plane")
		var model := AircraftAdapter.new()
		model.model_id = definition_id
		root.add_child(model)
		for panel: Node3D in model.model_root.animated_surfaces:
			var name_lc: String = str(panel.name).to_lower()
			if not ("aileron" in name_lc or "elevator" in name_lc):
				continue
			var axis: Vector3 = panel.get_meta("hinge_axis")
			_mark(panel, .0 * axis, .055, Color("ffc125"))
			var mesh: MeshInstance3D = panel.get_child(0) as MeshInstance3D
			if mesh != null and mesh.mesh != null:
				var aabb: AABB = mesh.mesh.get_aabb()
				var sample: Vector3 = _trailing_midpoint(mesh.mesh, aabb.size.x)
				_mark(panel, sample, .051, Color("25e1fe"))
		for phase: int in range(3):
			if phase == 1:
				var forward: Vector3 = unit.velocity_mps.normalized()
				var requested_up: Vector3 = Vector3.UP.rotated(forward, deg_to_rad(-35))
				unit.module_data["aircraft_control"] = {"lift_plane_normal": forward.cross(requested_up), "load_factor_g": 2.0, "speed_mps": 110.0}
				world.step_ticks(1)
			if phase == 2: world.step_ticks(35)
			var state: Dictionary = unit.snapshot()
			state.position_m = Vector3.ZERO # comparison uses fixed camera and centered model, not a forced simulation pose
			model.apply_state(state)
			camera.position = Vector3(-0.8, 7, 19)
			camera.size = 9.3
			camera.look_at(Vector3(0, 0, .7))
			await _save("%s_%d.png" % [definition_id, phase])
		model.free()
	quit(0)

func _trailing_midpoint(mesh: Mesh, span: float) -> Vector3:
	var result: Vector3 = Vector3.ZERO
	for vertex: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(vertex.x) <= span * 0.12 and vertex.z > result.z: result = vertex
	return result

func _mark(panel: Node3D, position_m: Vector3, radius: float, color: Color) -> void:
	var mark := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.no_depth_test = true
	sphere.material = mat
	mark.mesh = sphere
	mark.position = position_m
	panel.add_child(mark)

func _save(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var error: Error = root.get_texture().get_image().save_png(ProjectSettings.globalize_path(output.path_join(name)))
	if error != OK:
		push_error("Surface calibration capture failed: " + name)
		quit(1)
