extends SceneTree
## Checks the exhibit itself, not the live game. Optional output folder + PNG capture.
const DISPLAY := preload("res://showcase/static_fleet/fleet_display.tscn")
const DATA := preload("res://showcase/static_fleet/fleet_catalog.gd")
const REPORT := "static_fleet_dimensions.json"
var errors: int = 0
var audited: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var save_to: String = ""
	var make_pictures: bool = false
	if not args.is_empty():
		save_to = ProjectSettings.globalize_path(args[0])
		_check(DirAccess.make_dir_recursive_absolute(save_to) == OK,"Could not make output directory")
		make_pictures = args.has("png")
	var view: SubViewport = SubViewport.new()
	view.size = Vector2i(1664,1616)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	# Don't redraw the growing fleet after every individual scene load.
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(view)
	var display: Node3D = DISPLAY.instantiate() as Node3D
	view.add_child(display)
	await display.fleet_ready
	await process_frame
	_check(display.problems.is_empty(),str(display.problems))
	var original: Array[Dictionary] = DATA.ships()
	var stated_ids: Dictionary = {}
	for item: Dictionary in original:
		stated_ids[item.id] = item
	var by_id: Dictionary = {}
	var report: Dictionary = {"ship_count":0,"scale":"one world unit = one metre","ships":display.measured,
		"match_count":0,"review_count":0,"reference_missing_count":0,"length_reference_basis_counts":{}}
	_check(original.size()==display.measured.size(),"Every archived ship should have exactly one measurement")
	_check(display.get_node_or_null("ShortLivedAssemblyStage")==null,"Scene builders must leave no live nodes")
	var static_root: Node3D = display.get_node("StaticShipVisuals") as Node3D
	_check(static_root.get_child_count()==original.size(),"All models must be held together in the same display scene")
	for row: Dictionary in display.measured:
		_check(stated_ids.has(row.id) and not by_id.has(row.id),"Unexpected/duplicate id: "+str(row.id))
		_check(float(row.hull_length_m)>5.0 and float(row.hull_width_m)>2.0,"Invalid mesh dimensions: "+str(row.id))
		_check(float(row.visual_extents_m[2])+0.005 >= float(row.hull_length_m),"Hull must be inside visual envelope: "+str(row.id))
		var shown: Node3D = static_root.get_node(str(row.id)) as Node3D
		_check(shown.scale.is_equal_approx(Vector3.ONE) and is_zero_approx(shown.position.y),"No per-ship scale or height adjustment: "+str(row.id))
		var key: String = str(row.declared_basis)
		report.length_reference_basis_counts[key] = int(report.length_reference_basis_counts.get(key,0))+1
		print("STATIC_FLEET_LENGTH %s hull=%.3f m envelope=%.3f m comparison=%s basis=%s" % [
			row.id,row.hull_length_m,row.visual_extents_m[2],row.status,key])
		match row.status:
			"matches_reference": report.match_count += 1
			"review_length": report.review_count += 1
			_: report.reference_missing_count += 1
		by_id[row.id] = row
	report.ship_count = by_id.size()
	_check(display.find_children("*","CollisionObject3D",true,false).is_empty(),"Static display must have no physics objects")
	_check(display.find_children("*","AudioStreamPlayer3D",true,false).is_empty(),"Static display must have no audio playback")
	for node: Node in static_root.find_children("*","Node3D",true,false):
		_check(node.get_script()==null,"Snapshot contains a non-inert node: "+str(node.name))
	var before := {}
	var shapes := {}
	for node: Node3D in static_root.get_children():
		before[node.name]=node.transform
		var signature: Array[int] = []
		for part: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
			var points := part.transform * part.mesh.get_faces()
			var valid := part.transform.is_finite()
			for point: Vector3 in points:
				if not point.is_finite():
					valid = false
					break
			_check(valid,"Non-finite mesh: "+str(node.name))
			if not points.is_empty(): signature.append(hash(points))
		var shape := hash(signature)
		_check(not signature.is_empty() and not shapes.has(shape),"Empty or repeated geometry: %s / %s"%[node.name,shapes.get(shape,"")])
		shapes[shape] = node.name
	var full_width: float = display.chart_width()
	var counts := {"us":54,"jp":51,"de":24}
	_check(display.country_ranges.size()==counts.size(),"Unexpected nation count")
	for country: String in counts:
		_check(display.show_group(country),"Missing exhibit: "+country)
		if country=="de":
			_check(display.chart_width()<full_width,"Use the compact chart for the smaller fleet")
		var positions := {}
		for item: Dictionary in original:
			var exhibit: Node3D = static_root.get_node(str(item.id)) as Node3D
			_check(exhibit.visible == (item.display_country == country), "Country filter visibility: "+str(item.id))
			if exhibit.visible:
				_check(exhibit.scale.is_equal_approx(Vector3.ONE) and is_zero_approx(exhibit.position.y),"Scale and waterline: "+str(item.id))
				_check(not positions.has(exhibit.position),"Duplicate chart position: "+str(item.id))
				positions[exhibit.position]=true
		_check(positions.size()==counts[country],"Incorrect country total: "+country)
		_check(display.show_group("all"), "Restore all exhibits after filtering")
		for exhibit: Node3D in static_root.get_children():
			_check(exhibit.visible, "Restore exhibit: "+str(exhibit.name))
			_check(exhibit.transform.is_equal_approx(before[exhibit.name]), "Restore placement: "+str(exhibit.name))
	var camera: Camera3D = display.chart_camera()
	_check(camera.projection==Camera3D.PROJECTION_ORTHOGONAL,"Size comparison must be orthographic")
	var sample: Vector2 = camera.unproject_position(Vector3(50.0,0.0,100.0))
	var sample2: Vector2 = camera.unproject_position(Vector3(150.0,0.0,100.0))
	var sample3: Vector2 = camera.unproject_position(Vector3(150.0,0.0,850.0))
	var sample4: Vector2 = camera.unproject_position(Vector3(250.0,0.0,850.0))
	_check(is_equal_approx(sample.distance_to(sample2),sample3.distance_to(sample4)),"100 m scale differs across chart")
	_check(_at_least_matches(by_id,["jp_yamato_1945_04","jpnew_musashi"]),"Yamato-class longitudinal parity")
	if not save_to.is_empty():
		var file: FileAccess = FileAccess.open(save_to.path_join(REPORT),FileAccess.WRITE)
		_check(file!=null,"Cannot write report")
		if file!=null:
			file.store_string(JSON.stringify(report,"\t")+"\n")
			file.close()
		if make_pictures:
			await _record(view,display,save_to)
	print("STATIC_FLEET_RESULT checks=",audited," ships=",report.ship_count,
		" against_reference=",report.match_count," review=",report.review_count,
		" missing=",report.reference_missing_count," errors=",errors)
	display.free()
	view.free()
	quit(0 if errors==0 else 1)

func _at_least_matches(by_id: Dictionary, pairs: Array[String]) -> bool:
	if not by_id.has(pairs[0]) or not by_id.has(pairs[1]): return true
	return absf(float(by_id[pairs[0]].hull_length_m)-float(by_id[pairs[1]].hull_length_m))<.10

func _record(view: SubViewport, display: Node3D, output: String) -> void:
	for view_mode: String in ["all","us","jp","de","all_angled"]:
		var group: String = "all" if view_mode == "all_angled" else view_mode
		display.set_broadside_lean(view_mode=="all_angled")
		if view_mode=="all_angled":
			view.size = Vector2i(1760,1460)
		if group!="all":
			view.size = Vector2i(1900,1400 if group=="us" else 1170)
		_check(display.show_group(group),"Invalid nationality filter "+group)
		for frame: int in range(3): await process_frame
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		RenderingServer.force_draw(false,0)
		var image: Image = view.get_texture().get_image()
		_check(image!=null and not image.is_empty(),"Empty native screenshot "+group)
		if image!=null and not image.is_empty():
			_check(image.save_png(output.path_join("fleet_"+view_mode+".png"))==OK,"Could not save native screenshot "+group)

func _check(ok: bool, message: String) -> void:
	audited += 1
	if not ok:
		push_error(message)
		errors += 1
