extends SceneTree

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var out: String = OS.get_environment("Z_CAPTURE")
	var world := Node3D.new()
	root.add_child(world)
	root.size = Vector2i(1440, 860)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#1d3544")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#cddced")
	env.environment.ambient_light_energy = .38
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-51, -35, 6)
	sun.light_energy = .59
	sun.shadow_enabled = true
	world.add_child(sun)
	var side_fill := DirectionalLight3D.new()
	side_fill.rotation_degrees = Vector3(-14, 90, 0)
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
	world.add_child(load("res://scenes/ships/jp_fleet_exterior/models/jp_17_zuikaku.tscn").instantiate())
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.keep_aspect = Camera3D.KEEP_WIDTH
	c.far = 650.0
	world.add_child(c)
	c.current = true
	for shot: Array in [
		["bow",Vector3(250,128,-193),Vector3(0,14,0),289.0],
		["side",Vector3(349,24,0),Vector3(0,20,0),289.0],
		["top",Vector3(0,359,.01),Vector3(0,0,0),289.0],
		["stern",Vector3(-52,37,186),Vector3(0,10.5,106),72.0]
	]:
		p.visible = shot[0] != "side"
		c.position = shot[1]
		var up := Vector3.UP if shot[0] != "top" else Vector3.LEFT
		c.look_at(shot[2],up)
		c.size = shot[3]
		for frame in range(4):
			await RenderingServer.frame_post_draw
		var err := root.get_texture().get_image().save_png(out.path_join(shot[0] + ".png"))
		if err != OK:
			printerr("capture failed: ", err)
			quit(1)
			return
	print("Godot captures: bow/side/top/stern")
	quit()
