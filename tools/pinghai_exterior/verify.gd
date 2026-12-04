extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog = load("res://showcase/static_fleet/fleet_catalog.gd")
	var entries: Array = catalog.ships()
	var count := 0
	for item: Dictionary in entries:
		if item.id == "cn_pinghai_1937":
			count += 1
			if item.display_type != "cruiser" or item.display_country != "other":
				return _fail("gallery classification")
	if count != 1:
		return _fail("expected one gallery entry")
	var packed: PackedScene = load("res://scenes/ships/cn_pinghai_1937/pinghai_visual.tscn")
	if packed == null:
		return _fail("scene failed to import")
	var ship := packed.instantiate()
	root.add_child(ship)
	var count_mesh := 0
	var hull := AABB()
	var hull_mesh: MeshInstance3D
	var funnel_mesh: MeshInstance3D
	for node: Node in ship.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		var bounds := part.global_transform * part.get_aabb()
		if not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.length() <= 0.0:
			return _fail("non-finite or empty mesh: " + str(part.name))
		count_mesh += 1
		if "ContinuousHull" in str(part.name):
			hull = bounds
			hull_mesh = part
		if "one_raked_oval_funnel" in str(part.name).to_lower().replace(" ", "_"):
			funnel_mesh = part
	if count_mesh < 25 or not is_equal_approx(hull.size.z, 109.7) or not is_equal_approx(hull.size.x, 12.0):
		return _fail("gallery scale, alignment or mesh count: %s %s" % [hull, count_mesh])
	if hull_mesh == null or funnel_mesh == null:
		return _fail("profile landmarks missing")
	var bow_top := -INF
	var stern_top := -INF
	for a in _vertices(hull_mesh):
		if a.z < -50.0: bow_top = maxf(bow_top,a.y)
		if a.z > 50.0: stern_top = maxf(stern_top,a.y)
	if absf(bow_top - stern_top - 2.08) > 0.12:
		return _fail("forecastle and quarterdeck heights: %s / %s" % [bow_top,stern_top])
	var high := Vector2.ZERO
	var low := Vector2.ZERO
	for a in _vertices(funnel_mesh):
		if a.y > 10.2: high += Vector2(a.z,1)
		if a.y < 5.45: low += Vector2(a.z,1)
	if high.y == 0 or low.y == 0 or high.x / high.y - low.x / low.y < 1.0:
		return _fail("expected aft-raked funnel")
	print("平海号：艏艉甲板高差及烟囱后倾检查通过。")
	print("平海号：展厅登记唯一；巡洋舰；%s 网格；船壳 %.1f×%.1f 游戏米。" % [count_mesh, hull.size.z, hull.size.x])
	ship.queue_free()
	if "--fleet" in OS.get_cmdline_user_args():
		var display = load("res://showcase/static_fleet/fleet_display.tscn").instantiate()
		root.add_child(display)
		await display.fleet_ready
		var located := false
		for item: Dictionary in display.measured:
			if item.id == "cn_pinghai_1937":
				located = absf(item.hull_length_m - 109.7) < 0.1
		if not located:
			return _fail("ship missing from the static fleet display")
		print("平海号已在静态舰艇图鉴实装。")
		display.queue_free()
	quit(0)

func _vertices(part: MeshInstance3D) -> PackedVector3Array:
	var vertices := PackedVector3Array()
	for i in range(part.mesh.get_surface_count()):
		var points: PackedVector3Array = part.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
		for a in points:
			vertices.append(part.global_transform * a)
	return vertices

func _fail(msg: String) -> void:
	printerr("平海号：", msg)
	quit(1)
