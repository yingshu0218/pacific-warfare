extends SceneTree

const ID := "de_tirpitz_1941"
const ASSET := "res://scenes/ships/de_tirpitz_1941/tirpitz_1941.tscn"

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var cat = load("res://showcase/static_fleet/fleet_catalog.gd")
	var matches: Array = cat.ships().filter(func(x: Dictionary) -> bool: return x.id == ID)
	if matches.size()!=1 or matches[0].display_country!="de" or matches[0].display_type!="battleship":
		return _fail("catalog identity")
	var ship: Node3D = load(ASSET).instantiate()
	root.add_child(ship)
	await process_frame
	await process_frame
	var parts := {}
	var count := 0
	for part: MeshInstance3D in ship.find_children("*","MeshInstance3D",true,false):
		var b: AABB = part.global_transform * part.get_aabb()
		if not b.position.is_finite() or not b.size.is_finite() or b.size.length() <= 0.0:
			return _fail("nonfinite geometry: "+str(part.name))
		parts[str(part.name).to_lower()] = b
		count += 1
	if count<100 or not ship.get_meta("archive_static_visual",false) or not ship.find_children("*","CollisionObject3D",true,false).is_empty():
		return _fail("static geometry")
	for key: String in ["hull plating","continuous weather deck","center deckhouse","tirpitz tower","partly screened oval funnel casing","high after mainmast"]:
		if not parts.has(key): return _fail("missing "+key)
	for key: String in ["projecting front navigation gallery deck","wide upper front gallery deck","bridge side rail return"]:
		if not parts.has(key): return _fail("missing "+key)
	var lower: AABB = parts["projecting front navigation gallery deck"]
	var upper: AABB = parts["wide upper front gallery deck"]
	if lower.size.x <= upper.size.x or lower.position.y >= upper.position.y:
		return _fail("gallery levels")
	var hull: AABB = parts["hull plating"]
	var deck: AABB = parts["continuous weather deck"]
	var house: AABB = parts["center deckhouse"]
	var bridge: AABB = parts["tirpitz tower"]
	var funnel: AABB = parts["partly screened oval funnel casing"]
	if absf(hull.size.z-251.0)>.03 or absf(hull.size.x-35.92)>.06:
		return _fail("envelope %s"%hull)
	if absf(deck.size.z-hull.size.z)>.03 or not deck.grow(.05).intersects(house):
		return _fail("deck extent or seating")
	if bridge.get_center().z>=funnel.get_center().z or bridge.position.y>house.end.y+.08 or funnel.position.y>house.end.y+.08:
		return _fail("bridge/funnel seating")
	print("TIRPITZ_OK meshes=%d hull=%.2fx%.2f" % [count,hull.size.z,hull.size.x])
	ship.queue_free()
	if "--fleet" in OS.get_cmdline_user_args():
		var fleet = load("res://showcase/static_fleet/fleet_display.tscn").instantiate()
		root.add_child(fleet)
		await fleet.fleet_ready
		var found := false
		if not fleet.show_group("de") or int(fleet.country_ranges["de"].count) != cat.ships().filter(func(e: Dictionary) -> bool: return e.display_country == "de").size(): return _fail("German gallery group")
		fleet.show_group("all")
		for e: Dictionary in fleet.measured:
			if e.id==ID: found = absf(e.hull_length_m-251.0)<.08
		if not found or not fleet.problems.is_empty() or fleet.measured.size()!=cat.ships().size(): return _fail("fleet integration")
		print("FLEET_OK %d/%d" %[fleet.measured.size(),cat.ships().size()])
	quit()

func _fail(reason: String) -> void:
	printerr("TIRPITZ_FAILED ",reason)
	quit(1)
