extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/koeln_1939_03_02.tscn")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	root.add_child(model)
	var tower := model.get_node("Bridge/Koeln compact stepped bridge base") as MeshInstance3D
	var f := model.get_node("Funnels/Tall forward slim funnel casing") as MeshInstance3D
	var a := model.get_node("Funnels/Shorter after slim funnel casing") as MeshInstance3D
	var mast := model.get_node("Masts/After funnel pole") as MeshInstance3D
	var foot := model.get_node("Masts/After pole platform") as MeshInstance3D
	if not (tower.position.z < f.position.z and f.position.z < a.position.z and a.position.z < mast.position.z and mast.position.z - a.position.z < 10.):
		return _fail("landmark ordering")
	var after := model.get_node("Deckhouses/After funnel deckhouse") as MeshInstance3D
	var front := model.get_node("Deckhouses/Forward deckhouse") as MeshInstance3D
	if not _b(after).intersects(_b(foot)) or _b(f).intersects(_b(a)):
		return _fail("base contact or overlap")
	if not _b(model.get_node("Funnels/Tall forward slim funnel base")).intersects(_b(front)) or not _b(model.get_node("Funnels/Shorter after slim funnel base")).intersects(_b(after)):
		return _fail("funnel feet float")
	print("KOELN_OK landmark_order=true close_aft_mast=true funnel_seating=true")
	quit()

func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform * m.get_aabb()

func _fail(reason: String) -> void:
	printerr("KOELN_FAILED ",reason)
	quit(1)
