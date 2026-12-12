extends SceneTree
const SHIP := preload("res://scenes/ships/de_bismarck_1940/bismarck_1940.tscn")
func _initialize() -> void:
	call_deferred("_test")
func _test() -> void:
	var ship := SHIP.instantiate()
	root.add_child(ship)
	await process_frame
	var launched := 0
	var layer := ship.get_node("OrdinaryDeckhouses")
	var shelves: Array[AABB] = []
	for p: MeshInstance3D in layer.find_children("Boat shelf*", "MeshInstance3D",false,false):
		shelves.append(p.global_transform * p.get_aabb())
	var previous: Array[AABB] = []
	for launch: Node in layer.get_children():
		if not launch.name.contains("Launch"): continue
		if launch.scene_file_path != "res://assets/naval/deck_fittings/covered_launch.tscn" or launch.get_child_count() != 14:
			push_error("not a complete shared launch");quit(1);return
		var own := AABB()
		for p: MeshInstance3D in launch.get_children():
			var b := p.global_transform * p.get_aabb()
			if not b.size.is_finite() or not b.position.is_finite():
				quit(1);return
			own = b if own == AABB() else own.merge(b)
		for b in previous:
			if own.intersects(b): quit(1);return
		if shelves.filter(func(b: AABB) -> bool: return b.intersects(own)).size()!=1:
			push_error("launch does not meet its own shelf");quit(1);return
		previous.append(own)
		launched += 1
	if launched != 4 or not layer.find_children("*","CollisionObject3D",true,false).is_empty():
		quit(1); return
	print("DECK_LAUNCH_OK shared=%d fitted=%d" % [launched, shelves.size()])
	quit()
