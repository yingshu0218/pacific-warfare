extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/koeln_1939_03_02.tscn")
func _initialize() -> void:
	call_deferred("_test")
func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	root.add_child(model)
	var layer := model.get_node("ArchiveDeckDisplays")
	var boxes: Array[AABB] = []
	if (layer.get_node("StaticHullFitting1") as Node3D).position.x >= 0. or (layer.get_node("StaticHullFitting2") as Node3D).position.x <= 0.:
		return _fail("aft silhouette offsets flattened")
	for i: int in range(3):
		var art := layer.get_node("StaticHullFitting%d" % i) as Node3D
		var seat := layer.get_node("Pedestal%d" % i) as MeshInstance3D
		var low := _b(seat)
		if art.get_child_count()!=6 or absf(low.end.y-art.global_position.y)>.01 or low.position.y>=float(model.call("_deck_height",art.position.z)):
			return _fail("incomplete or unsupported exterior")
		if not art.find_children("*","CollisionObject3D",true,false).is_empty():
			return _fail("decor geometry must stay inert")
		var box := low
		for m: MeshInstance3D in art.get_children():
			box=box.merge(_b(m))
		for p: AABB in boxes:
			if p.intersects(box): return _fail("decor parts overlap")
		for sub: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			if layer.is_ancestor_of(sub) or sub.get_parent().name == &"Hull": continue
			if low.intersects(_b(sub)): return _fail("seat collides with "+str(sub.name))
			for geom: MeshInstance3D in art.get_children():
				if _b(geom).intersects(_b(sub)): return _fail("decor collides with "+str(sub.name))
		boxes.append(box)
	print("KOELN_STATIC_FIT_OK installations=3 collisions=0 inert=true")
	quit()
func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform*m.get_aabb()
func _fail(reason: String) -> void:
	printerr("KOELN_STATIC_FIT_FAILED ",reason)
	quit(1)
