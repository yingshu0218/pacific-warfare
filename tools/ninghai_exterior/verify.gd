extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog = load("res://showcase/static_fleet/fleet_catalog.gd")
	var entries: Array = catalog.ships()
	var count := 0
	for item: Dictionary in entries:
		if item.id == "cn_ninghai_1937":
			count += 1
			if item.display_type != "cruiser" or item.display_country != "other":
				return _fail("gallery classification")
	if count != 1:
		return _fail("expected one gallery entry")
	var packed: PackedScene = load("res://scenes/ships/cn_ninghai_1937/ninghai_visual.tscn")
	if packed == null:
		return _fail("scene failed to import")
	var ship := packed.instantiate()
	root.add_child(ship)
	var count_mesh := 0
	var hull := AABB()
	for node: Node in ship.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		var bounds := part.global_transform * part.get_aabb()
		if not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.length() <= 0.0:
			return _fail("non-finite or empty mesh: " + str(part.name))
		count_mesh += 1
		if "ContinuousHull" in str(part.name):
			hull = bounds
	if count_mesh < 25 or not is_equal_approx(hull.size.z, 109.5) or not is_equal_approx(hull.size.x, 12.0):
		return _fail("gallery scale, alignment or mesh count: %s %s" % [hull, count_mesh])
	print("宁海号：展厅登记唯一；巡洋舰；%s 网格；船壳 %.1f×%.1f 游戏米。" % [count_mesh, hull.size.z, hull.size.x])
	ship.queue_free()
	if "--fleet" in OS.get_cmdline_user_args():
		var display = load("res://showcase/static_fleet/fleet_display.tscn").instantiate()
		root.add_child(display)
		await display.fleet_ready
		var located := false
		for item: Dictionary in display.measured:
			if item.id == "cn_ninghai_1937":
				located = absf(item.hull_length_m - 109.5) < 0.1
		if not located:
			return _fail("ship missing from the static fleet display")
		print("宁海号已在静态舰艇图鉴实装。")
		display.queue_free()
	quit(0)

func _fail(msg: String) -> void:
	printerr("宁海号：", msg)
	quit(1)
