extends SceneTree

const SHIP := preload("res://scenes/ships/de_bismarck_1940/bismarck_1940.tscn")
const HOUSING := preload("res://assets/naval/weapons/shared_exterior/de/beveled_side_housing.tscn")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	var group := ship.get_node("SideExteriorHousing")
	var fitting := group.get_node("StarboardForwardHousing") as Node3D
	var meshes := fitting.find_children("*", "MeshInstance3D", true, false)
	if group.get_child_count() != 1 or fitting.scene_file_path != HOUSING.resource_path or meshes.size() != 3:
		return _fail("unexpected silhouette layout")
	if not fitting.get_meta("display_only", false) or not group.find_children("*", "CollisionObject3D", true, false).is_empty():
		return _fail("housing must be static art only")
	var deck: float = ship._deck_height(fitting.position.z)
	var base: MeshInstance3D = meshes[0]
	var underside: AABB = base.global_transform * base.get_aabb()
	if not (underside.position.y < deck and underside.end.y > deck):
		return _fail("housing foot does not seat on deck")
	var contacts: int = 0
	for mesh: MeshInstance3D in meshes:
		var bounds: AABB = mesh.global_transform * mesh.get_aabb()
		for layer: String in ["Bridge", "WeatherDeckhouse", "OrdinaryDeckhouses", "WeatherFittings", "WeatherRails", "CenterlineExteriorDisplays"]:
			for neighbor: MeshInstance3D in ship.get_node(layer).find_children("*", "MeshInstance3D", true, false):
				contacts += 1
				if bounds.intersects(neighbor.global_transform * neighbor.get_aabb()):
					return _fail("overlap with %s/%s" % [layer, neighbor.name])
	print("BISMARCK_SIDE_HOUSING_OK static_meshes=%d clearance_checks=%d" % [meshes.size(), contacts])
	quit()

func _fail(reason: String) -> void:
	printerr("BISMARCK_SIDE_HOUSING_FAILED: ", reason)
	quit(1)
