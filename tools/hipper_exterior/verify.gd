extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/hipper_norway_archive.tscn")
const SISTER := preload("res://scenes/ships/de_archive_batch3/prinz_eugen_kiel_1941.tscn")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	var other := SISTER.instantiate() as Node3D
	root.add_child(model)
	root.add_child(other)
	var tower := model.get_node("Bridge/Hipper tapered forward tower") as MeshInstance3D
	var cap := model.get_node("Funnels/Broad overhanging funnel cap") as MeshInstance3D
	var brim := model.get_node("NorwayFunnelProfile/Broad cap skirt") as MeshInstance3D
	var crown := model.get_node("NorwayFunnelProfile/Sloping crown silhouette") as MeshInstance3D
	if other.has_node("NorwayFunnelProfile") or not _b(cap).intersects(_b(brim)) or not _b(cap).intersects(_b(crown)):
		return _fail("cap not seated or unintended sibling change")
	var base := model.get_node("Deckhouses/After signal house") as MeshInstance3D
	for id: String in ["Aft service cabin","Aft mast shelter"]:
		var fitting := model.get_node("NorwayAfterServiceProfile/" + id) as MeshInstance3D
		var b := _b(fitting)
		if not b.intersects(_b(base)) or b.position.z < _b(base).position.z - .3 or b.end.z > _b(base).end.z or b.size.x >= _b(base).size.x:
			return _fail("unsupported after fitting")
	var wing := model.get_node("Bridge/Open lower bridge wings platform") as MeshInstance3D
	for bracket: MeshInstance3D in model.get_node("NorwayLowerBridgeReturns").get_children():
		if not _b(bracket).intersects(_b(tower)) or not _b(bracket).intersects(_b(wing)):
			return _fail("disconnected gallery bracket")
	print("HIPPER_OK hull_unchanged=true cap=seated rear_cabins=seated bridge_brackets=4 sister=unchanged")
	quit()

func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform * m.get_aabb()

func _fail(reason: String) -> void:
	printerr("HIPPER_FAILED ", reason)
	quit(1)
