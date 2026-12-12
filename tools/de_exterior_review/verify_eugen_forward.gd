extends SceneTree

const SHIP := preload("res://scenes/ships/de_archive_batch3/prinz_eugen_kiel_1941.tscn")
const DISPLAY := "res://assets/naval/weapons/shared_exterior/de/cruiser_twin_display.tscn"

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	var group := ship.get_node("KielForwardDisplays")
	var bounds: Array[AABB] = []
	var checks := 0
	for name: String in ["BowLowerDisplay", "BowRaisedDisplay"]:
		var art := group.get_node(name) as Node3D
		if art.scene_file_path != DISPLAY or not art.get_meta("display_only", false):
			return _fail("expected shared static resource")
		var meshes := art.find_children("*", "MeshInstance3D", true, false)
		if meshes.size() != 7:
			return _fail("missing exterior geometry")
		var whole: AABB = meshes[0].global_transform * meshes[0].get_aabb()
		var support: MeshInstance3D = group.get_child(0 if bounds.is_empty() else 2)
		var foot := support.global_transform * support.get_aabb()
		if not (foot.position.y < ship._deck_height(art.position.z) and foot.intersects(whole)):
			return _fail("display foot must touch deck and shell")
		var assembly := meshes.duplicate()
		assembly.append(support)
		for item: MeshInstance3D in assembly:
			var box: AABB = item.global_transform * item.get_aabb()
			whole = whole.merge(box)
			for layer: String in ["Bridge", "Deckhouses", "ServiceDeck", "WeatherFittings", "WeatherDeckRails", "KielAftDisplays"]:
				for other: MeshInstance3D in ship.get_node(layer).find_children("*", "MeshInstance3D", true, false):
					checks += 1
					if box.intersects(other.global_transform * other.get_aabb()):
						return _fail("overlap with %s/%s" % [layer, other.name])
		bounds.append(whole)
	if bounds[0].intersects(bounds[1]) or not group.find_children("*", "CollisionObject3D", true, false).is_empty():
		return _fail("overlap between displays or unexpected physics")
	print("EUGEN_FORWARD_OK props=%d clearance_checks=%d" % [bounds.size(), checks])
	quit()

func _fail(reason: String) -> void:
	printerr("EUGEN_FORWARD_FAILED: ", reason)
	quit(1)
