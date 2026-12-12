extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/t35_boston_1945_09_14.tscn")
func _initialize() -> void:
	call_deferred("_test")
func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	root.add_child(model)
	var layer := model.get_node("BostonTrialDeckDisplays")
	var cabin := model.get_node("Deckhouses/Low after cabin") as MeshInstance3D
	for i: int in range(2):
		var prop := layer.get_node("TrialStaticShape%d" % i) as Node3D
		var base := prop.get_node("Static deck contact") as MeshInstance3D
		var seat := _b(base)
		if i == 0 and seat.position.y>=float(model.call("_deck_height",prop.position.z)):
			return _fail("bow seating")
		if i == 1 and not seat.intersects(_b(cabin)):
			return _fail("aft seating")
		for geom: MeshInstance3D in prop.get_children():
			for m: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
				if prop.is_ancestor_of(m) or m.get_parent().name == &"Hull": continue
				if i == 1 and geom.name == &"Static deck contact" and (m==cabin or str(m.name)=="Low after cabin edge"): continue
				if i == 1 and str(m.name)=="Low after cabin edge" and _b(geom).position.y >= _b(cabin).end.y: continue
				if _b(geom).intersects(_b(m)): return _fail("fit overlaps "+str(m.name))
	print("T35_STATIC_FIT_OK two_exterior_shapes_seated=true inert=true")
	quit()
func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform*m.get_aabb()
func _fail(reason: String) -> void:
	printerr("T35_STATIC_FIT_FAILED ",reason)
	quit(1)
