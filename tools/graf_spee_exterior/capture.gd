extends SceneTree

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 3:
		quit(2)
		return
	var out: String = args[1]
	var width: float = args[2].to_float() * 1.13
	var direction: float = -1.0 if args.has("port") else 1.0
	var world := Node3D.new()
	root.add_child(world)
	root.size = Vector2i(1440, 860)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#1d3544")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#cddced")
	env.environment.ambient_light_energy = .51
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-51, -35, 6)
	sun.light_energy = .59
	sun.shadow_enabled = true
	world.add_child(sun)
	var side_fill := DirectionalLight3D.new()
	side_fill.rotation_degrees = Vector3(-14, 90 * direction, 0)
	side_fill.light_energy = .38
	world.add_child(side_fill)
	var p := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(900,.1,900)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#2f6477")
	m.roughness = .76
	bm.material = m
	p.mesh = bm
	p.position.y = -.06
	world.add_child(p)
	world.add_child(load(args[0]).instantiate())
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.keep_aspect = Camera3D.KEEP_WIDTH
	c.far = 650.0
	world.add_child(c)
	c.current = true
	for shot: Array in [
		["bow",Vector3(direction*245,110,-190),Vector3(0,12,0),width],
		["side",Vector3(direction*349,15,0),Vector3(0,15,0),width],
		["top",Vector3(0,350,.01),Vector3(0,0,0),width],
		["bridge",Vector3(direction*104,49,-50),Vector3(0,18,-16),width*.38],
		["aft",Vector3(direction*120,50,158),Vector3(0,14,24),width*.52],
		["port_fittings",Vector3(-65,31,34),Vector3(-6,7,18),43.0]
	]:
		p.visible = shot[0] != "side"
		c.position = shot[1]
		var up := Vector3.UP if shot[0] != "top" else Vector3.LEFT * direction
		c.look_at(shot[2],up)
		c.size = shot[3]
		for frame in range(4):
			await RenderingServer.frame_post_draw
		var err := root.get_texture().get_image().save_png(out.path_join(shot[0] + ".png"))
		if err != OK:
			printerr("capture failed: ", err)
			quit(1)
			return
	print("Godot captures: bow/side/top/bridge")
	quit()
