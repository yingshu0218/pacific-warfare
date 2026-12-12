extends SceneTree

const SHIP := preload("res://scenes/ships/de_tirpitz_1941/tirpitz_1941.tscn")
const OPEN_SHIELD := preload("res://assets/naval/weapons/shared_exterior/de/open_aa_display.tscn")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	var layer := ship.get_node_or_null("SideExteriorDisplays") as Node3D
	var study := OPEN_SHIELD.instantiate() as Node3D
	root.add_child(study)
	if layer == null or layer.get_child_count() != 6 or study.get_child_count() != 7:
		return _fail("incomplete side display or shield sample")
	var count := 0
	for unit: Node3D in layer.get_children():
		var seat: float = ship._deck_height(unit.position.z)
		var base := unit.get_node_or_null("Low round-profile base") as MeshInstance3D
		if base == null or absf(unit.position.y - seat) > .05 or unit.get_child_count() != 6:
			return _fail("missing mesh or bad seating at " + str(unit.name))
		var casing := unit.get_node_or_null("Continuous chamfered casing") as MeshInstance3D
		if casing == null or casing.mesh.get_surface_count() != 2:
			return _fail("incomplete case or roof at " + str(unit.name))
		var footprint: AABB = base.get_aabb()
		for offset: float in [footprint.position.z, 0.0, footprint.end.z]:
			var deck: float = ship._deck_height(unit.position.z + offset)
			if unit.position.y + footprint.position.y > deck + .025 or unit.position.y + footprint.end.y < deck:
				return _fail("base does not straddle deck plane at " + str(unit.name))
		for piece: MeshInstance3D in unit.get_children():
			var bounds := (unit.transform * piece.transform) * piece.get_aabb()
			for i: int in range(8):
				var corner := bounds.get_endpoint(i)
				var deck_edge: Vector3 = ship._section_at(corner.z, signf(unit.position.x))[5]
				if absf(corner.x) > absf(deck_edge.x) - .45 or absf(corner.x) < 11.85:
					return _fail("outer rail or deckhouse clearance at " + str(unit.name))
			count += 1
	var upper := ship.get_node_or_null("UpperworkDetails") as Node3D
	if upper == null:
		return _fail("upperwork detail group missing")
	var posts := 0
	var rails := 0
	for detail: Node in upper.get_children():
		if detail.get_meta("side_platform_detail", "") == "post":
			posts += 1
		if detail.get_meta("side_platform_detail", "") == "rail":
			rails += 1
	if posts != 30 or rails != 48:
		return _fail("side platform rail closure incomplete")
	print("TIRPITZ_SIDE_DISPLAYS_OK instances=6 meshes=", count, " unmounted_shield_sample=1")
	quit()

func _fail(reason: String) -> void:
	printerr("TIRPITZ_SIDE_DISPLAYS_FAILED: ", reason)
	quit(1)
