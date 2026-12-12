extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/t35_boston_1945_09_14.tscn")
func _initialize() -> void:
	call_deferred("_test")
func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	root.add_child(model)
	var g := model.get_node("BostonTrialVisibleFittings")
	var f := model.get_node("Funnels/Forward raked funnel cap") as MeshInstance3D
	var a := model.get_node("Funnels/Widely spaced after funnel casing") as MeshInstance3D
	var fore := model.get_node("Masts/High braced foremast") as MeshInstance3D
	var after := model.get_node("Masts/Short pole abaft after funnel") as MeshInstance3D
	var base := g.get_node("Aft pole platform") as MeshInstance3D
	var house := model.get_node("Deckhouses/After funnel deckhouse") as MeshInstance3D
	if not (fore.position.z < f.position.z and f.position.z < a.position.z and a.position.z < after.position.z and after.position.z - a.position.z < 6.):
		return _fail("landmark order")
	if not _b(f).intersects(_b(g.get_node("Visible raked cap brow"))) or not _b(after).intersects(_b(base)) or not _b(base).intersects(_b(house)):
		return _fail("unsupported exterior")
	print("T35_OK trial_profile=true cap_contact=true aft_pole_contact=true")
	quit()
func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform * m.get_aabb()
func _fail(reason: String) -> void:
	printerr("T35_FAILED ",reason)
	quit(1)
