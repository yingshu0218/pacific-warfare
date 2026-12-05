extends SceneTree

const SHIP := preload("res://scenes/ships/de_archive_batch3/prinz_eugen_kiel_1941.tscn")
const STATIC_PROP := preload("res://assets/naval/weapons/shared_exterior/de/low_twin_silhouette.tscn")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	var layer := ship.get_node("KielSideExteriorArt")
	var art := layer.get_node("PortLowTwinExterior") as Node3D
	var shelf := layer.get_node("Port deck edge shelf") as MeshInstance3D
	var deckhouse := ship.get_node("Deckhouses/Forward deckhouse") as MeshInstance3D
	var aft_house := ship.get_node("Deckhouses/Long after deckhouse") as MeshInstance3D
	var hood_foot := layer.get_node("Port round hood footing") as MeshInstance3D
	var a := _world_box(shelf)
	if art.scene_file_path != STATIC_PROP.resource_path or not art.get_meta("display_only", false):
		return _fail("expected inert resource")
	if not a.intersects(_world_box(deckhouse)) or not _world_box(aft_house).intersects(_world_box(hood_foot)):
		return _fail("unseated shelf or hood")
	var meshes := art.find_children("*", "MeshInstance3D", true, false)
	if meshes.size() != 5 or not a.intersects(_world_box(meshes[0])):
		return _fail("unseated prop")
	for name: String in ["Port round hood footing", "Port round hood shadow", "Port round hood cap"]:
		meshes.append(layer.get_node(name))
	var checks := 0
	for mesh: MeshInstance3D in meshes:
		var box := _world_box(mesh)
		for group: String in ["Bridge", "ServiceDeck", "WeatherFittings", "WeatherDeckRails", "KielForwardDisplays", "KielAftDisplays", "KielAfterDeckFittings"]:
			for item: MeshInstance3D in ship.get_node(group).find_children("*", "MeshInstance3D", true, false):
				checks += 1
				if box.intersects(_world_box(item)):
					return _fail("overlap with %s/%s" % [group, item.name])
	if not layer.find_children("*", "CollisionObject3D", true, false).is_empty():
		return _fail("unexpected physics in exterior art")
	print("EUGEN_SIDE_OK exterior_meshes=%d clearance_checks=%d" % [meshes.size()+1, checks])
	quit()

func _world_box(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform * mesh.get_aabb()

func _fail(reason: String) -> void:
	printerr("EUGEN_SIDE_FAILED: ", reason)
	quit(1)
