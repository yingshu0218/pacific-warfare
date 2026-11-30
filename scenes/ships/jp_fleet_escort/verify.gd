extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var checks := 0
	var problems: Array[String] = []
	for id: String in ["tone","akizuki"]:
		var scene := load("res://scenes/ships/jp_fleet_escort/%s_visual.tscn" % id) as PackedScene
		if scene == null:
			problems.append(id + " scene missing")
			continue
		var ship := scene.instantiate() as Node3D
		root.add_child(ship)
		await process_frame
		checks += 3
		var pivots := ship.get_node_or_null("ArchiveGunPivots")
		if pivots == null:
			problems.append(id + " no rigs")
			continue
		var rigs := pivots.get_children()
		if rigs.size() != (10 if id == "tone" else 6):
			problems.append(id + " wrong rig count")
		if ship.find_children("*","MeshInstance3D",true,false).size() < 200:
			problems.append(id + " exterior missing")
		if id == "akizuki":
			checks += 8
			problems.append_array(_check_akizuki_deck(ship, pivots))
		else:
			checks += 10
			problems.append_array(_check_tone_aft(ship))
			if not ship.find_children("AkizukiSealedDeckCover","Node3D",true,false).is_empty():
				problems.append("Tone must not inherit the Akizuki deck art")
		for rig: Node3D in rigs:
			var housing: Node3D = rig.train.get_children().filter(func(n: Node) -> bool: return n != rig.pitch)[0]
			var spar: Node3D = rig.pitch.get_child(0)
			var idle_hull := ship.global_transform
			var neutral_hull := housing.global_transform
			var neutral_spar := spar.global_transform
			var neighbours: Dictionary = {}
			for other: Node3D in rigs:
				if other != rig:
					neighbours[other] = other.pitch.global_transform
			checks += 5 + neighbours.size()
			if not rig.pose(.35, .23): problems.append("%s pose failed" % str(rig.name))
			if housing.global_transform.is_equal_approx(neutral_hull): problems.append("%s no traverse" % str(rig.name))
			if spar.global_transform.is_equal_approx(neutral_spar): problems.append("%s no pose" % str(rig.name))
			for other: Node3D in neighbours:
				if not other.pitch.global_transform.is_equal_approx(neighbours[other]):
					problems.append("%s moved adjacent turret %s" % [str(rig.name), str(other.name)])
			if not ship.global_transform.is_equal_approx(idle_hull): problems.append("Hull moved")
			rig.pose(0.,0.)
			if not neutral_hull.is_equal_approx(housing.global_transform) or not neutral_spar.is_equal_approx(spar.global_transform):
				problems.append("%s neutral reset failure" % str(rig.name))
		ship.free()
	for msg: String in problems:
		push_error(msg)
	print("JP_ESCORT checks=",checks," failures=",problems.size())
	quit(1 if not problems.is_empty() else 0)


func _check_akizuki_deck(ship: Node3D, pivots: Node) -> Array[String]:
	var issues: Array[String] = []
	var prop := ship.find_child("AkizukiSealedDeckCover",true,false) as Node3D
	var shoe := ship.find_child("AkizukiDeckShoe",true,false) as MeshInstance3D
	if prop == null or shoe == null:
		issues.append("Akizuki visual deck shoe or cover missing")
		return issues
	if not prop.get_meta("display_only",false) or not prop.scene_file_path.ends_with("/jp_display_deck_quad_cover.tscn"):
		issues.append("Akizuki should use the shared inert gallery exterior")
	var bounds := _visual_bounds(prop)
	var slab: AABB = shoe.global_transform * shoe.mesh.get_aabb()
	if absf(bounds.position.y - slab.end.y) > .02 or slab.position.y > ship._deck_height(slab.end.z):
		issues.append("Akizuki cover or foundation is not in contact with the game deck")
	for i: int in [1,2]:
		var rig := pivots.get_node("WaistDisplay%d" % i) as Node3D
		var local_at: Vector3 = ship.to_local(rig.global_position)
		if not is_equal_approx(local_at.y - .46, ship._deck_height(local_at.z)):
			issues.append("Akizuki waist display is not seated on the weather deck")
		if bounds.intersects(_visual_bounds(rig)):
			issues.append("Deck cover overlaps a neighboring display at rest")
		var clears_cover := true
		for yaw: float in [-.35, .35]:
			for pitch: float in [0.0, .23]:
				rig.pose(yaw,pitch)
				clears_cover = clears_cover and not bounds.intersects(_visual_bounds(rig))
		rig.pose(0,0)
		if not clears_cover:
			issues.append("Deck cover overlaps the neighboring gallery pose")
	return issues

func _visual_bounds(prop: Node3D) -> AABB:
	var started := false
	var box := AABB()
	for node: Node in prop.find_children("*","MeshInstance3D",true,false):
		var inst := node as MeshInstance3D
		if inst.mesh == null:
			continue
		var at: AABB = inst.global_transform * inst.mesh.get_aabb()
		box = box.merge(at) if started else at
		started = true
	return box


func _check_tone_aft(ship: Node3D) -> Array[String]:
	var issues: Array[String] = []
	var deck := ship.find_child("ToneAftGalleryDeck",true,false) as MeshInstance3D
	var tower := ship.find_child("Aft socket tower",true,false) as MeshInstance3D
	var collar := ship.find_child("DerrickCollar",true,false) as MeshInstance3D
	if deck == null or tower == null or collar == null:
		issues.append("Tone stern deck, roof or collar missing")
		return issues
	var deck_box: AABB = deck.global_transform * deck.mesh.get_aabb()
	var contacts: int = 0
	var outline_ok := true
	var rows: Array[Vector4] = ship._stations()
	for local: Vector3 in deck.mesh.get_faces():
		var point: Vector3 = ship.to_local(deck.global_transform * local)
		if is_equal_approx(point.y, deck_box.end.y):
			continue
		if absf(point.y-ship._deck_height(point.z)) < .04:
			contacts += 1
		else:
			outline_ok = false
		for i: int in range(rows.size()-1):
			if point.z <= rows[i+1].x:
				var ratio: float = inverse_lerp(rows[i].x,rows[i+1].x,point.z)
				outline_ok = outline_ok and absf(point.x) + .40 < lerpf(rows[i].y,rows[i+1].y,ratio)
				break
	if contacts < 16 or not outline_ok:
		issues.append("Tone deck skirt must follow weather deck and stay within its outline")
	var tower_bounds: AABB = tower.global_transform * tower.mesh.get_aabb()
	if tower_bounds.position.y > ship._deck_height(tower_bounds.end.z) or tower_bounds.intersects(deck_box):
		issues.append("Tone aft tower must sit on the deck and clear the platform")
	var foot: AABB = collar.global_transform * collar.mesh.get_aabb()
	if absf(foot.position.y-deck_box.end.y) > .02:
		issues.append("Tone derrick collar must touch the raised deck")
	for tag: String in ["HandlingBeamSeat","AftBoatCradle"]:
		var pads: Array[Node] = ship.find_children(tag + "*","MeshInstance3D",true,false)
		if pads.size() != 4:
			issues.append("Tone visual seats missing: " + tag)
		for node: Node in pads:
			var pad := node as MeshInstance3D
			var bounds: AABB = pad.global_transform * pad.mesh.get_aabb()
			var base: float = deck_box.end.y if tag == "HandlingBeamSeat" else ship._deck_height(pad.position.z)
			if absf(bounds.position.y-base) > .04:
				issues.append("Tone prop seat is floating: " + str(pad.name))
	var boats: Array[Node] = ship.find_children("AftBoatShell*","MeshInstance3D",true,false)
	if boats.size() != 2:
		issues.append("Tone aft boat shells missing")
	for node: Node in boats:
		var boat := node as MeshInstance3D
		var bounds: AABB = boat.global_transform * boat.mesh.get_aabb()
		var count: int = 0
		for cradle_node: Node in ship.find_children("AftBoatCradle*","MeshInstance3D",true,false):
			var cradle := cradle_node as MeshInstance3D
			var cradle_box: AABB = cradle.global_transform * cradle.mesh.get_aabb()
			if is_equal_approx(boat.position.x,cradle.position.x) and absf(bounds.position.y-cradle_box.end.y) < .025:
				count += 1
		if count != 2:
			issues.append("Tone boat shell must meet its paired cradles")
	return issues
