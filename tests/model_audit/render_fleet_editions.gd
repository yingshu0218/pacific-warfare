extends SceneTree
## Use a rendering driver. Pass a directory, followed by optional fleet keys.
## All views are real captures of the same Godot exhibit. No external textures needed.
const CATALOG := preload("res://showcase/static_fleet/fleet_catalog.gd")
# At 1680 × 780 the pale highlights at the bow of both cruisers nearly match
# the gallery background. Check coverage in a second pass before WebP encoding.
const PROFILE_PROBES := {
	"us09":[Vector2i(1190,425),Vector2i(1235,422),Vector2i(1340,442)],
	"us10":[Vector2i(1190,425),Vector2i(1233,421),Vector2i(1332,437)],
}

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
	view.size = Vector2i(1680,780)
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
	sun.rotation_degrees = Vector3(-47,126,0)
	sun.light_energy = .555
	sun.light_color = Color("#fff2df")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 620.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-24,-50,0)
	fill.light_energy = .265
	fill.light_color = Color("#cedff0")
	world.add_child(fill)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.far = 700.
	world.add_child(cam)
	cam.current = true
	var count := 0
	for entry: Dictionary in CATALOG.ships():
		var key: String = entry.get("fleet_key","")
		if key.is_empty() or (args.size()>1 and not args.has(key)): continue
		var exhibit := (load(entry.scene) as PackedScene).instantiate() as Node3D
		exhibit.process_mode = Node.PROCESS_MODE_DISABLED
		world.add_child(exhibit)
		await process_frame
		await process_frame
		var box := AABB()
		for node: MeshInstance3D in exhibit.find_children("*","MeshInstance3D",true,false):
			if node.mesh != null and node.is_visible_in_tree():
				box = box.merge(node.global_transform*node.get_aabb())
		if box.size.z < 60.:
			printerr("Empty assembly ",key)
			quit(1)
			return
		var width := box.size.z
		var mid := box.get_center()
		for shot: Array in [["angle",Vector3(.93,.55,-.72)],["side",Vector3(1.,.017,0)],["top",Vector3(0,1,.0001)]]:
			var dir: Vector3 = shot[1]
			var target := Vector3(0,mid.y*.58 if shot[0]=="angle" else mid.y,mid.z)
			cam.position = target+dir.normalized()*321.
			cam.look_at(target,Vector3.LEFT if shot[0]=="top" else Vector3.UP)
			cam.size = width*(.992 if shot[0]=="angle" else 1.095)
			view.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var picture := view.get_texture().get_image()
			if picture.save_webp(out.path_join(key+"-"+shot[0]+".webp"),true,.95)!=OK:
				printerr("Cannot save ",key)
				quit(1)
				return
			if shot[0]=="side" and PROFILE_PROBES.has(key):
				view.transparent_bg = true
				view.render_target_update_mode = SubViewport.UPDATE_ONCE
				await RenderingServer.frame_post_draw
				var coverage := view.get_texture().get_image()
				view.transparent_bg = false
				if not _profile_connected(coverage,PROFILE_PROBES[key]):
					printerr("DISCONNECTED_PROFILE ",key)
					quit(1)
					return
				print("PROFILE_CONTINUOUS ",key)
		print("RENDERED ",key," ",entry.label," ",box.size)
		world.remove_child(exhibit)
		exhibit.free()
		count += 1
	print("FLEET_IMAGES ",count*3)
	quit(0 if count>0 else 1)

func _profile_connected(image: Image, probes: Array) -> bool:
	if image.get_pixel(0,0).a>.01: return false
	var region := Rect2i(1150,388,240,82)
	var pending: Array[Vector2i] = [probes[0]]
	var visited := {}
	while not pending.is_empty():
		var point: Vector2i = pending.pop_back()
		if visited.has(point) or not region.has_point(point): continue
		if image.get_pixelv(point).a<.5: continue
		visited[point] = true
		for offset: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			pending.append(point+offset)
	return visited.has_all(probes)
