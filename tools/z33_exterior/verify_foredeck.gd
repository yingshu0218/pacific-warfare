extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/z33_wilhelmshaven_1946_01.tscn")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	root.add_child(model)
	var layer := model.get_node("Z33ForedeckDisplay")
	var art := layer.get_node("Z33 visible foredeck shell") as Node3D
	var adapter := layer.get_node("Foredeck adapter") as MeshInstance3D
	var base := art.get_node("Static base") as MeshInstance3D
	var y := float(model.call("_deck_height",art.position.z))
	if _bounds(adapter).position.y >= y or not _bounds(adapter).intersects(_bounds(base)) or art.get_child_count()!=7:
		return _fail("incomplete or unsupported exterior")
	if not art.find_children("*","CollisionObject3D",true,false).is_empty():
		return _fail("expected inert geometry")
	for m: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if layer.is_ancestor_of(m) or m.get_parent().name == &"Hull": continue
		if _bounds(adapter).intersects(_bounds(m)): return _fail("adapter intersects "+str(m.name))
		for p: MeshInstance3D in art.get_children():
			if _bounds(p).intersects(_bounds(m)): return _fail("shell intersects "+str(m.name))
	print("Z33_FOREDECK_OK seating=true external_overlap=0 inert=true")
	quit()

func _bounds(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform*mesh.get_aabb()

func _fail(reason: String) -> void:
	printerr(reason)
	quit(1)
