extends SceneTree
## Checks the geometry seen in the static archive showroom.

const SCENE := preload("res://scenes/ships/de_archive_1939/scharnhorst_1939_autumn.tscn")
const SISTER := preload("res://scenes/ships/de_archive_1939/gneisenau_1939_1940.tscn")

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var ship := SCENE.instantiate() as Node3D
	root.add_child(ship)
	var mirror := SISTER.instantiate() as Node3D
	root.add_child(mirror)
	if mirror.has_node("BowAnchors"):
		return _fail("sister geometry changed")
	var anchor := ship.get_node_or_null("BowAnchors/StarboardStowedAnchor") as Node3D
	if not anchor or anchor.get_child_count() != 6:
		return _fail("static anchor missing")
	var p := anchor.position
	var facing := anchor.basis.z.normalized()
	if p.x <= 0.0 or p.z > -90.0 or anchor.basis.y.normalized().y < .85 or facing.x < .65:
		return _fail("anchor orientation")
	var hull := ship.get_node("Hull/Hull plating") as MeshInstance3D
	var faces := hull.mesh.get_faces()
	var contact := false
	for i: int in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(p + facing, -facing, faces[i], faces[i+1], faces[i+2])
		if hit is Vector3 and p.distance_to(hit) < .03:
			contact = true
	if not contact:
		return _fail("anchor seat does not contact actual hull triangles")
	var count := 0
	for rail: MeshInstance3D in ship.get_node("WeatherDeckRailings").get_children():
		if not str(rail.name).begins_with("Rail handline"):
			continue
		for t: float in [-.5, -.25, 0., .25, .5]:
			var sample := rail.transform * Vector3(0, 0, (rail.mesh as BoxMesh).size.z * t)
			if absf(sample.y - float(ship.call("_deck_height", sample.z)) - 1.03) > .004:
				return _fail("rail does not follow deck at station transition")
			if absf(sample.x) > float(ship.call("_deck_edge", sample.z)) - .37:
				return _fail("rail overhang")
			count += 1
	if count <= 340:
		return _fail("station splitting missing")
	if not _check_new_exterior(ship, mirror):
		return _fail("display clearance and visible assemblies")
	print("SCHARNHORST_OK starboard_anchor=1 hull_contact=pass rail_samples=%d sister_unchanged=true static_housings=3 bridge_and_funnel=pass" % count)
	quit()

func _fail(reason: String) -> void:
	printerr("SCHARNHORST_FAILED ", reason)
	quit(1)

func _check_new_exterior(ship: Node3D, sister: Node3D) -> bool:
	var layer := ship.get_node("CenterlineExteriorDisplays")
	if sister.has_node("CenterlineExteriorDisplays") or sister.has_node("AfterDeckhouse"):
		return false
	if ship.get_node("Bridge").find_children("Projecting bridge gallery*", "MeshInstance3D", false, false).size() != 2:
		return false
	if not ship.has_node("Funnel/Raked funnel cap crown") or not ship.has_node("AfterDeckhouse/Low rear shelter"):
		return false
	var house := ship.get_node("Deckhouses/Center deckhouse") as MeshInstance3D
	var house_box := house.global_transform * house.get_aabb()
	var boxes: Array[AABB] = []
	for i: int in range(3):
		var prop := layer.get_node("StaticHousing%d" % i) as Node3D
		var seat := layer.get_node("DisplaySeat%d" % i) as MeshInstance3D
		if prop.get_child_count() != 9 or not prop.find_children("*", "CollisionObject3D", true, false).is_empty():
			return false
		var support := seat.global_transform * seat.get_aabb()
		if absf(prop.global_position.y - support.end.y) > .01:
			return false
		var bounds := AABB(prop.global_position, Vector3.ZERO)
		for mesh: MeshInstance3D in prop.get_children():
			var part := mesh.global_transform * mesh.get_aabb()
			if not part.position.is_finite() or not part.size.is_finite() or part.intersects(house_box):
				return false
			if absf(part.get_center().x) + part.size.x * .5 > float(ship.call("_deck_edge", part.get_center().z)):
				return false
			bounds = bounds.merge(part)
		for other: AABB in boxes:
			if other.intersects(bounds):
				return false
		boxes.append(bounds)
	return true
