extends SceneTree
## Default to the German package. --all renders every archived airframe,
## including retired comparison scenes, with the full catalogue numbers.
## All views are real captures of the same Godot exhibit. No external textures needed.
const NUMBERS := preload("res://scripts/presentation/models/aircraft_numbering.gd")

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		printerr("A display and an output path are required")
		quit(2)
		return
	var out := ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(out)!=OK:
		quit(2)
		return
	var view := SubViewport.new()
	view.size = Vector2i(1440,960)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	var env := WorldEnvironment.new()
	var stage := Environment.new()
	stage.background_mode = Environment.BG_COLOR
	stage.background_color = Color("#dce4e6")
	stage.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	stage.ambient_light_color = Color("#e0e9fa")
	stage.ambient_light_energy = .48
	env.environment = stage
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-138,0)
	sun.light_energy = .695
	sun.light_color = Color("#fff2df")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 105.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25,40,0)
	fill.light_energy = .354
	fill.light_color = Color("#cedff0")
	world.add_child(fill)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.far = 700.
	world.add_child(cam)
	cam.current = true
	var count := 0
	var numbers := NUMBERS.new()
	var all_aircraft := args.has("--all")
	var subset: PackedStringArray = args.slice(1)
	if all_aircraft: subset.remove_at(subset.find("--all"))
	var catalog: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/visual_catalogs/all_exteriors.json"))
	for entry: Dictionary in catalog:
		if entry.kind!="aircraft": continue
		var key: String = entry.get("air_key","")
		var number := numbers.allocate(entry.id) if all_aircraft else key.right(2)
		if key.is_empty() or (not all_aircraft and not key.begins_with("DE-A")): continue
		if not subset.is_empty() and not subset.has(key): continue
		var exhibit := (load(entry.scene) as PackedScene).instantiate() as Node3D
		exhibit.process_mode=Node.PROCESS_MODE_DISABLED
		world.add_child(exhibit)
		await process_frame
		if not NUMBERS.apply(exhibit,entry.id,number):
			printerr("No number: ",key)
			quit(1)
			return
		var points := PackedVector3Array()
		for node: MeshInstance3D in exhibit.find_children("*","MeshInstance3D",true,false):
			if node.mesh!=null and node.is_visible_in_tree():
				points.append_array(node.global_transform*node.mesh.get_faces())
		if points.is_empty():
			printerr("No visible geometry: ",key)
			quit(1)
			return
		var shots := {
			"angle":Vector3(-.84,.49,-.69), "side":Vector3(-1.,0.,0.),
			"top":Vector3.UP, "front":Vector3.FORWARD,
			"belly":Vector3(.51,-.89,-.493), "rear":Vector3(.725,.27,.823),
		}
		for angle: String in shots:
			fill.rotation_degrees = Vector3(44,40,0) if angle=="belly" else Vector3(-25,40,0)
			fill.light_energy = .67 if angle=="belly" else .354
			var dir: Vector3=shots[angle]
			cam.position = dir.normalized()*55.
			cam.look_at(Vector3.ZERO,Vector3.FORWARD if angle=="top" else Vector3.UP)
			var local := Transform3D(cam.basis.inverse(),Vector3.ZERO)*points
			var rect := Rect2(Vector2(local[0].x,local[0].y),Vector2.ZERO)
			for p: Vector3 in local:
				rect=rect.expand(Vector2(p.x,p.y))
			cam.position += cam.basis*Vector3(rect.get_center().x,rect.get_center().y,0.)
			cam.size=maxf(rect.size.x,rect.size.y*1.5)*1.103
			view.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var picture := view.get_texture().get_image()
			if picture.save_webp(out.path_join(key+"-"+angle+".webp"),true,.955)!=OK:
				printerr("Cannot save ",key)
				quit(1)
				return
			count+=1
		print("RENDERED ",key," ",entry.label," vertices=",points.size()," number=",number)
		exhibit.free()
	print("AIRCRAFT_IMAGES ",count)
	view.free()
	quit(0 if count>0 and (subset.is_empty() or count==subset.size()*6) else 1)
