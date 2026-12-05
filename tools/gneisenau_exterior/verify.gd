extends SceneTree

const SCENE := preload("res://scenes/ships/de_archive_1939/gneisenau_1939_1940.tscn")
const SISTER := preload("res://scenes/ships/de_archive_1939/scharnhorst_1939_autumn.tscn")

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var ship := SCENE.instantiate() as Node3D
	var sister := SISTER.instantiate() as Node3D
	root.add_child(ship)
	root.add_child(sister)
	var bridge := ship.get_node("Bridge/Lower tapered tower") as MeshInstance3D
	var funnel := ship.get_node("Funnel/Oval funnel casing") as MeshInstance3D
	var mast := ship.get_node("Masts/Main mast platform") as MeshInstance3D
	var shelter := ship.get_node("Deckhouses/Aft service shelter") as MeshInstance3D
	var foot := ship.get_node("PortServiceFittings/Service stand") as MeshInstance3D
	if not (bridge.position.z > 0. and bridge.position.z < funnel.position.z and funnel.position.z < mast.position.z and mast.position.z - funnel.position.z < 10.):
		return _fail("asymmetric archive landmarks")
	if sister.has_node("PortServiceFittings") or not sister.has_node("CenterlineExteriorDisplays"):
		return _fail("sister ship regression")
	for z: float in [23., 34., 38., 42., 51.]:
		var house := ship.get_node("Deckhouses/Center deckhouse") as MeshInstance3D
		var b: AABB = house.transform * house.get_aabb()
		var deck := float(ship.call("_deck_height", z))
		if b.position.y > deck or b.end.y < deck:
			return _fail("center house floats at the deck step")
	if not _bounds(shelter).grow(.05).intersects(AABB(Vector3(-.2, float(ship.call("_deck_height", shelter.position.z)) - .05, shelter.position.z - .2), Vector3(.4,.1,.4))):
		return _fail("aft deck shelter floats")
	if foot.position.x >= 0. or absf(_bounds(foot).position.y - float(ship.call("_deck_height", foot.position.z))) > .2:
		return _fail("handling outline stand seating")
	for mesh: MeshInstance3D in ship.get_node("PortServiceFittings").get_children():
		var box := _bounds(mesh)
		if box.intersects(_bounds(shelter)) or absf(box.get_center().x) + box.size.x * .5 > float(ship.call("_deck_edge", box.end.z)):
			return _fail("handling outline clearance")
	var layer := ship.get_node("ForwardExteriorDisplays")
	var extents: Array[AABB] = []
	var house := ship.get_node("Deckhouses/Center deckhouse") as MeshInstance3D
	for i: int in range(2):
		var art := layer.get_node("Housing%d" % i) as Node3D
		var base := layer.get_node("Pedestal%d" % i) as MeshInstance3D
		if art.get_child_count() != 9 or absf(art.position.y - _bounds(base).end.y) > .01:
			return _fail("forward silhouette seating")
		var extent := AABB(art.position, Vector3.ZERO)
		for mesh: MeshInstance3D in art.get_children():
			var box := _bounds(mesh)
			if box.intersects(_bounds(house)):
				return _fail("forward silhouette reaches centerhouse")
			extent = extent.merge(box)
		extents.append(extent)
	if extents[0].intersects(extents[1]):
		return _fail("overlapping exterior silhouettes")
	var layer_aft := ship.get_node("AftExteriorDisplay")
	var housing := layer_aft.get_node("AftHousing") as Node3D
	var pedestal := layer_aft.get_node("Static aft pedestal") as MeshInstance3D
	var seat := _bounds(pedestal)
	if housing.get_child_count()!=9 or absf(housing.position.y-seat.end.y)>.01 or seat.position.y>=float(ship.call("_deck_height",housing.position.z)):
		return _fail("aft display seating")
	for geom: MeshInstance3D in housing.get_children():
		for existing: MeshInstance3D in ship.find_children("*","MeshInstance3D",true,false):
			if layer_aft.is_ancestor_of(existing) or existing.get_parent().name == &"Hull": continue
			if _bounds(geom).intersects(_bounds(existing)) or seat.intersects(_bounds(existing)):
				return _fail("aft prop intersects "+str(existing.name))
	var samples := 0
	for rail: MeshInstance3D in ship.get_node("WeatherDeckRailings").get_children():
		if not str(rail.name).begins_with("Rail handline"):
			continue
		for t: float in [-.5, -.25, 0., .25, .5]:
			var sample := rail.transform * Vector3(0, 0, (rail.mesh as BoxMesh).size.z * t)
			if absf(sample.y - float(ship.call("_deck_height", sample.z)) - 1.03) > .004:
				return _fail("rail offset")
			samples += 1
	print("GNEISENAU_OK landmarks=pass sitting=pass boat_handling_clearance=pass static_forward=2 static_aft=1 rail_samples=%d sister=pass" % samples)
	quit()

func _bounds(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform * mesh.get_aabb()

func _fail(reason: String) -> void:
	printerr("GNEISENAU_FAILED ", reason)
	quit(1)
