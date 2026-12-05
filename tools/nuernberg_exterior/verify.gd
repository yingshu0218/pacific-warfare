extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch3/nuernberg_copenhagen_1945_04.tscn")
const SISTER := preload("res://scenes/ships/de_archive_batch3/koeln_1939_03_02.tscn")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var model := MODEL.instantiate() as Node3D
	var other := SISTER.instantiate() as Node3D
	root.add_child(model)
	root.add_child(other)
	var g := model.get_node("CopenhagenVisibleCenter")
	if other.has_node("CopenhagenVisibleCenter"):
		return _fail("Köln changed")
	var rim := g.get_node("Funnel lookout rim") as MeshInstance3D
	var casing := model.get_node("Funnels/Wide low single funnel casing") as MeshInstance3D
	var base := g.get_node("Signal mast adjacent base") as MeshInstance3D
	var house := model.get_node("Deckhouses/Forward deckhouse") as MeshInstance3D
	if not _b(rim).intersects(_b(casing)) or not _b(base).intersects(_b(house)):
		return _fail("visible fittings do not seat")
	var mast := model.get_node("Masts/Single funnel adjacent signal mast") as MeshInstance3D
	var braces := g.find_children("Signal mast brace*", "MeshInstance3D", false, false)
	if braces.size() != 2:
		return _fail("mast braces count")
	for b: MeshInstance3D in braces:
		if not _b(b).intersects(_b(base)) or not _b(b).intersects(_b(mast)):
			return _fail("unseated mast brace")
	print("NUERNBERG_OK rim=seated mast_base=seated braces=2 sister=unchanged")
	quit()

func _b(m: MeshInstance3D) -> AABB:
	return m.global_transform * m.get_aabb()

func _fail(reason: String) -> void:
	printerr("NUERNBERG_FAILED ", reason)
	quit(1)
