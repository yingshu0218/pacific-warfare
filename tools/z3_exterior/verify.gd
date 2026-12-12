extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch2/z3_max_schultz_1937_1940.tscn")
func _initialize() -> void:
	call_deferred("_test")
func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	root.add_child(model)
	var g := model.get_node("Z3ArchiveMastBracing")
	var deck := model.get_node("WeatherDeckhouse/Center deckhouse") as MeshInstance3D
	var mast := model.get_node("Masts/High foremast") as MeshInstance3D
	var aft := model.get_node("Funnels/After funnel dark cap") as MeshInstance3D
	if g.get_child_count()!=7 or not _b(g.get_node("Rounded after cap crown")).intersects(_b(aft)):
		return _fail("cap seat")
	for m: MeshInstance3D in g.find_children("Foremast diagonal leg*","MeshInstance3D",false,false):
		if not _b(m).intersects(_b(deck).grow(.1)) or not _b(m).intersects(_b(mast)):
			return _fail("mast brace seat")
	print("Z3_OK bracing=seated after_cap=seated")
	quit()
func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform * m.get_aabb()
func _fail(reason: String) -> void:
	printerr("Z3_FAILED ",reason)
	quit(1)
