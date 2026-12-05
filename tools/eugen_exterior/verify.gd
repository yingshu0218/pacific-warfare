extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/prinz_eugen_kiel_1941.tscn")
const SISTER := preload("res://scenes/ships/de_archive_batch3/hipper_norway_archive.tscn")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	var other := SISTER.instantiate() as Node3D
	root.add_child(model)
	root.add_child(other)
	var g := model.get_node("KielAfterDeckFittings")
	var legs := g.find_children("Visible tripod leg*", "MeshInstance3D", false, false)
	var mast := model.get_node("Masts/Aft main signal mast") as MeshInstance3D
	var base := g.get_node("Braced mast base island") as MeshInstance3D
	var house := model.get_node("Deckhouses/Long after deckhouse") as MeshInstance3D
	if other.has_node("KielAfterDeckFittings") or legs.size() != 2 or not _b(base).intersects(_b(house)):
		return _fail("aft grouping or seating")
	var lower := g.get_node("Lower wraparound landing") as MeshInstance3D
	var upper := g.get_node("Upper mast gallery") as MeshInstance3D
	if lower.position.y >= upper.position.y or _b(upper).size.x >= _b(lower).size.x:
		return _fail("gallery order")
	for leg: MeshInstance3D in legs:
		var b := _b(leg)
		if not b.intersects(_b(lower)) or not b.intersects(_b(upper)) or not b.intersects(_b(mast)) or not b.intersects(_b(base)):
			return _fail("detached leg")
	print("EUGEN_OK mast_base=seated legs=2 stacked_galleries=2 sister=unchanged")
	quit()

func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform * m.get_aabb()

func _fail(reason: String) -> void:
	printerr("EUGEN_FAILED ", reason)
	quit(1)
