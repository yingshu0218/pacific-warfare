extends SceneTree

const ID := "jp_17_zuikaku"
const ASSET := "res://scenes/ships/jp_fleet_exterior/models/jp_17_zuikaku.tscn"

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var cat = load("res://showcase/static_fleet/fleet_catalog.gd")
	var matches: Array = cat.ships().filter(func(x: Dictionary) -> bool: return x.id == ID)
	if matches.size() != 1 or matches[0].display_type != "carrier" or matches[0].display_country != "jp":
		return _fail("registry")
	var ship = load(ASSET).instantiate()
	root.add_child(ship)
	await process_frame
	var parts := {}
	var count := 0
	for part: MeshInstance3D in ship.find_children("*","MeshInstance3D",true,false):
		var b: AABB = part.global_transform * part.get_aabb()
		if not b.position.is_finite() or not b.size.is_finite() or b.size.length() <= 0.0:
			return _fail("invalid mesh: " + str(part.name))
		parts[str(part.name).to_lower()] = b
		count += 1
	if count < 30 or not ship.get_meta("archive_static_visual",false):
		return _fail("static exterior")
	if not ship.find_children("*","CollisionObject3D",true,false).is_empty():
		return _fail("unexpected gameplay node")
	for key: String in ["hull plating","continuous flight surface","fitted foot at flight deck","zuikaku recessed after gallery","zuikaku crossbeam across the original end columns"]:
		if not parts.has(key): return _fail("missing " + key)
	var hull: AABB = parts["hull plating"]
	var deck: AABB = parts["continuous flight surface"]
	var island: AABB = parts["fitted foot at flight deck"]
	var gallery: AABB = parts["zuikaku recessed after gallery"]
	if absf(hull.size.z-257.5)>.05 or absf(hull.size.x-26.0)>.06:
		return _fail("hull envelope %s" % hull)
	if absf(deck.size.z-239.475)>.08 or absf(deck.position.y-15.55)>.05:
		return _fail("deck envelope %s" % deck)
	if island.get_center().z >= -15 or island.get_center().x < 7 or not deck.grow(.055).intersects(island):
		return _fail("bridge seat or orientation")
	if gallery.get_center().z < 95 or gallery.end.y >= deck.position.y-1.0:
		return _fail("recess below aft deck")
	var seats: Dictionary = ship.get_meta("jp_v02_seats",{})
	for key in ["Zuikaku after gallery at transverse beam","Zuikaku after gallery guard at deck"]:
		if not seats.has(key) or float(seats[key]) > .11: return _fail(str(key))
	print("ZUIKAKU_OK meshes=%d hull=%.2fx%.2f flight_deck=%.2f stern_gallery=%s" % [count,hull.size.z,hull.size.x,deck.size.z,gallery])
	ship.queue_free()
	if "--fleet" in OS.get_cmdline_user_args():
		var display = load("res://showcase/static_fleet/fleet_display.tscn").instantiate()
		root.add_child(display)
		await display.fleet_ready
		var found := false
		for e: Dictionary in display.measured:
			if e.id == ID: found = absf(e.hull_length_m - 257.5)<.08
		if not found or not display.problems.is_empty() or display.measured.size()!=cat.ships().size(): return _fail("fleet integration")
		print("FLEET_OK %d/%d" % [display.measured.size(),cat.ships().size()])
	quit()

func _fail(reason: String) -> void:
	printerr("ZUIKAKU_FAILED ",reason)
	quit(1)
