extends SceneTree

const ID := "cn_minquan_1937"
const ASSET := "res://scenes/ships/cn_minquan_1937/minquan_visual.tscn"

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var cat = load("res://showcase/static_fleet/fleet_catalog.gd")
	var matches: Array = cat.ships().filter(func(x: Dictionary) -> bool: return x.id == ID)
	if matches.size() != 1 or matches[0].display_type != "other":
		return _fail("registry or category")
	var packed: PackedScene = load(ASSET)
	if packed == null: return _fail("import")
	var ship := packed.instantiate()
	root.add_child(ship)
	var meshes := 0
	var stack_centers: Array[Vector3] = []
	var shell: MeshInstance3D
	for raw: Node in ship.find_children("*","MeshInstance3D",true,false):
		var part := raw as MeshInstance3D
		var b := part.global_transform * part.get_aabb()
		if not b.size.is_finite() or not b.position.is_finite() or b.size.length() <= 0.0:
			return _fail("non-finite mesh: " + str(part.name))
		meshes += 1
		var key := str(part.name).to_lower().replace("_"," ")
		if "continuoushull" in key: shell = part
		if "funnel body" in key: stack_centers.append(b.get_center())
	if shell == null or meshes < 25 or stack_centers.size() != 2:
		return _fail("hull, separate stacks, or mesh count")
	var hull: AABB = shell.global_transform * shell.get_aabb()
	if absf(hull.size.z - 58.0) > .05 or absf(hull.size.x - 8.40) > .05:
		return _fail("visual envelope %s" % hull)
	if absf(stack_centers[0].x) > .05 or absf(stack_centers[1].x) > .05 or absf(stack_centers[0].z - stack_centers[1].z) < 3.0:
		return _fail("confirmed visible funnel not amidships")
	var fore := -INF
	var aft := -INF
	for i in range(shell.mesh.get_surface_count()):
		var points: PackedVector3Array = shell.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
		for v in points:
			var p := shell.global_transform * v
			if p.z < -27.: fore = maxf(fore,p.y)
			if p.z > 27.: aft = maxf(aft,p.y)
	if absf(fore - aft - 1.06) > .12:
		return _fail("bow orientation/step %s vs %s" % [fore,aft])
	print("民权号：独立网格 %d；艏向、甲板落差与可辨烟囱检查通过。" % meshes)
	ship.queue_free()
	if "--fleet" in OS.get_cmdline_user_args():
		var display = load("res://showcase/static_fleet/fleet_display.tscn").instantiate()
		root.add_child(display)
		await display.fleet_ready
		var found := false
		for e: Dictionary in display.measured:
			if e.id == ID: found = absf(e.hull_length_m - 58.0) < .1
		if not found or not display.problems.is_empty():
			return _fail("fleet drawing")
		print("民权号在静态图鉴通过；总计 %d 艘，无装配错误。" % display.measured.size())
		display.queue_free()
	quit()

func _fail(reason: String) -> void:
	printerr("民权号未通过：",reason)
	quit(1)
