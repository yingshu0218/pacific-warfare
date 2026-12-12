extends SceneTree
## Native render test: compare each digit stencil alone and depth-tested
## against its actual aircraft. Do not include the stencil on the far side.
const NUMBER := preload("res://scripts/presentation/models/aircraft_numbering.gd")
const CATALOG := "res://data/visual_catalogs/all_exteriors.json"
var viewport := SubViewport.new()
var camera := Camera3D.new()

func _initialize() -> void:
	call_deferred("_run")

func _solid(color: Color) -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.cull_mode=BaseMaterial3D.CULL_DISABLED
	finish.albedo_color=color
	return finish

func _pixels(mask: int) -> int:
	camera.cull_mask=mask
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var image:=viewport.get_texture().get_image()
	image.convert(Image.FORMAT_L8)
	return image.get_data().count(255)

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		printerr("Native renderer required for marking visibility")
		quit(2)
		return
	viewport.size=Vector2i(256,192)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	viewport.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.background_color=Color.BLACK
	camera.current=true
	var paint:=_solid(Color.WHITE)
	var body:=_solid(Color.BLACK)
	var allocator:=NUMBER.new()
	var failures:=0
	var checked:=0
	for entry: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(CATALOG)):
		if entry.kind!="aircraft": continue
		var number:=allocator.allocate(entry.id)
		if entry.has("superseded_by"): continue
		var model: Node3D=load(entry.scene).instantiate()
		model.process_mode=Node.PROCESS_MODE_DISABLED
		viewport.add_child(model)
		await process_frame
		if not NUMBER.apply(model,entry.id,number):
			push_error("Missing markings "+entry.id)
			failures+=1
			model.free()
			continue
		var stencils: Array[MeshInstance3D]=[]
		for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			if part.mesh==null or not part.is_visible_in_tree(): continue
			if str(part.name).begins_with("DynamicAirframeNumber"):
				part.layers=2 if str(part.name).ends_with("Port") else 4
				part.material_override=paint
				stencils.append(part)
			else:
				part.layers=1
				part.material_override=body
		if stencils.size()!=2: failures+=1
		for stencil: MeshInstance3D in stencils:
			var box:=stencil.global_transform*stencil.get_aabb()
			var center:=box.get_center()
			var side:=Vector3.LEFT if stencil.layers==2 else Vector3.RIGHT
			camera.position=center+side*55.
			camera.look_at(center,Vector3.UP)
			camera.size=maxf(box.size.z,box.size.y*1.4)
			var full:=await _pixels(stencil.layers)
			var shown:=await _pixels(stencil.layers|1)
			var visibility:=float(shown)/maxi(1,full)
			checked+=1
			print("STENCIL ",entry.air_key," ",stencil.name," ",visibility)
			if full<100 or visibility<.97:
				failures+=1
				printerr("OBSCURED ",entry.air_key," ",stencil.name," ",shown,"/",full)
		model.free()
	viewport.free()
	print("AIRCRAFT_MARKINGS sides=",checked," failures=",failures)
	quit(0 if checked==66 and failures==0 else 1)
