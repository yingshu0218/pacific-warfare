extends SceneTree

const ID := "jp_soryu_1939"
const ASSET := "res://scenes/ships/jp_soryu_1939/soryu_visual.tscn"

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var cat = load("res://showcase/static_fleet/fleet_catalog.gd")
	var matches: Array = cat.ships().filter(func(x: Dictionary) -> bool: return x.id == ID)
	if matches.size() != 1 or matches[0].display_type != "carrier":
		return _fail("registry or category")
	var packed: PackedScene = load(ASSET)
	if packed == null: return _fail("import")
	var ship := packed.instantiate()
	root.add_child(ship)
	var meshes := 0
	var shell: MeshInstance3D
	var flight: AABB
	var island: AABB
	var columns: AABB
	for raw: Node in ship.find_children("*","MeshInstance3D",true,false):
		var part := raw as MeshInstance3D
		var b := part.global_transform * part.get_aabb()
		if not b.size.is_finite() or not b.position.is_finite() or b.size.length() <= 0.0:
			return _fail("non-finite mesh: " + str(part.name))
		meshes += 1
		var key := str(part.name).to_lower().replace("_"," ")
		if "continuoushull" in key: shell = part
		if "continuous flight deck" in key: flight = b
		if "island lower foot" in key: island = b
		if "deck overhang columns" in key: columns = b
	if shell == null or meshes < 25 or not flight.has_volume() or not island.has_volume() or not columns.has_volume():
		return _fail("required exterior assemblies")
	var hull: AABB = shell.global_transform * shell.get_aabb()
	if absf(hull.size.z - 222.0) > .05 or absf(hull.size.x - 26.40) > .05:
		return _fail("visual envelope %s" % hull)
	if absf(flight.size.z - 220.0) > .05 or island.get_center().z > -25.0 or island.get_center().x < 10.0:
		return _fail("deck length or forward off-center bridge")
	if not columns.intersects(flight) or not island.intersects(flight):
		return _fail("columns or bridge not seated to flight deck")
	print("苍龙号：独立网格 %d；船壳、连贯甲板、悬挑承柱和前段右舷舰岛通过。舰岛包围盒 %s" % [meshes,island])
	ship.queue_free()
	if "--fleet" in OS.get_cmdline_user_args():
		var display = load("res://showcase/static_fleet/fleet_display.tscn").instantiate()
		root.add_child(display)
		await display.fleet_ready
		var found := false
		for e: Dictionary in display.measured:
			if e.id == ID: found = absf(e.hull_length_m - 222.0) < .1
		if not found or not display.problems.is_empty():
			return _fail("fleet drawing")
		print("苍龙号在静态图鉴通过；总计 %d 艘，无装配错误。" % display.measured.size())
		display.queue_free()
	quit()

func _fail(reason: String) -> void:
	printerr("苍龙号未通过：",reason)
	quit(1)
