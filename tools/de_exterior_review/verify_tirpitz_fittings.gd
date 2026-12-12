extends SceneTree

const SHIP := preload("res://scenes/ships/de_tirpitz_1941/tirpitz_1941.tscn")
const DISPLAY := "res://assets/naval/weapons/shared_exterior/de/centerline_twin_display.tscn"

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	await process_frame
	await process_frame
	var layer: Node3D = ship.get_node("CenterlineExteriorDisplays")
	var boxes: Array[AABB] = []
	var count := 0
	var elevated := 0
	for child: Node in layer.get_children():
		if child is MeshInstance3D:
			elevated += 1
			continue
		if child.scene_file_path != DISPLAY or not child.get_meta("display_only", false):
			return _fail("model should use the shared display resource")
		var children := child.find_children("*", "MeshInstance3D", true, false)
		if children.size() != 7:
			return _fail("incomplete display")
		var combined: AABB = children[0].global_transform * children[0].get_aabb()
		for item: MeshInstance3D in children:
			combined = combined.merge(item.global_transform * item.get_aabb())
		for prior: AABB in boxes:
			if combined.intersects(prior):
				return _fail("display groups overlap")
		boxes.append(combined)
		count += 1
	if count != 4 or elevated != 2 or not layer.find_children("*", "CollisionObject3D", true, false).is_empty():
		return _fail("unexpected groups or physics components")
	for name: String in ["Bridge", "WeatherDeckhouse", "Funnels", "OrdinaryDeckhouses", "WeatherFittings", "WeatherRails"]:
		for item: MeshInstance3D in ship.get_node(name).find_children("*", "MeshInstance3D", true, false):
			var volume: AABB = item.global_transform * item.get_aabb()
			for box: AABB in boxes:
				if volume.intersects(box):
					return _fail("display overlaps %s (%s)" % [str(item.name), name])
	var stern := ship.get_node("SternFittings/AftStowedAnchor") as Node3D
	if stern.get_child_count() != 6 or stern.position.x >= 0 or stern.basis.z.z <= 0 or not stern.get_meta("display_only", false):
		return _fail("invalid stern fitting")
	if not stern.find_children("*", "CollisionObject3D", true, false).is_empty():
		return _fail("stern fitting is not inert")
	print("TIRPITZ_STATIC_DISPLAY_OK shared_instances=%d raised_supports=%d" % [count, elevated])
	quit()

func _fail(reason: String) -> void:
	printerr("TIRPITZ_STATIC_DISPLAY_FAILED: ", reason)
	quit(1)
