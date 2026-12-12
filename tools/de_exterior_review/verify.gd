extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 4:
		return _fail("expected id, type, length, model scene")
	var id: String = args[0]
	var length: float = args[2].to_float()
	var cat = load("res://showcase/static_fleet/fleet_catalog.gd")
	var matches: Array = cat.ships().filter(func(x: Dictionary) -> bool: return x.id == id)
	if matches.size() != 1 or matches[0].display_country != "de" or matches[0].display_type != args[1]:
		return _fail("catalog identity")
	var ship: Node3D = load(args[3]).instantiate()
	root.add_child(ship)
	await process_frame
	await process_frame
	var parts := {}
	var count := 0
	for part: MeshInstance3D in ship.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = part.global_transform * part.get_aabb()
		if not b.position.is_finite() or not b.size.is_finite() or b.size.length() <= 0.0:
			return _fail("invalid geometry: "+str(part.name))
		parts[str(part.name).to_lower()] = b
		count += 1
	if count < 60 or not ship.get_meta("archive_static_visual", false) or not ship.find_children("*", "CollisionObject3D", true, false).is_empty():
		return _fail("not an original static exterior")
	for key: String in ["hull plating","continuous weather deck"]:
		if not parts.has(key): return _fail("missing "+key)
	var hull: AABB = parts["hull plating"]
	var deck: AABB = parts["continuous weather deck"]
	if absf(hull.size.z-length)>.15 or hull.size.x<=5.0 or absf(deck.size.z-hull.size.z)>.15:
		return _fail("envelope %s"%hull)
	print("GERMAN_EXTERIOR_OK id=%s meshes=%d hull=%.2fx%.2f" % [id,count,hull.size.z,hull.size.x])
	ship.queue_free()
	if args.has("solo"):
		quit()
		return
	var fleet = load("res://showcase/static_fleet/fleet_display.tscn").instantiate()
	root.add_child(fleet)
	await fleet.fleet_ready
	var found := false
	for e: Dictionary in fleet.measured:
		if e.id==id: found = absf(e.hull_length_m-length)<.15
	var de_count: int = cat.ships().filter(func(e: Dictionary) -> bool: return e.display_country == "de").size()
	if not found or not fleet.problems.is_empty() or fleet.measured.size()!=cat.ships().size() or not fleet.show_group("de") or int(fleet.country_ranges["de"].count)!=de_count:
		return _fail("fleet integration")
	print("FLEET_OK %d/%d German=%d" % [fleet.measured.size(),cat.ships().size(),de_count])
	quit()

func _fail(reason: String) -> void:
	printerr("GERMAN_EXTERIOR_FAILED ",reason)
	quit(1)
