extends SceneTree

const SHIP := preload("res://scenes/ships/de_bismarck_1940/bismarck_1940.tscn")
const ANCHOR_PATH := "res://assets/naval/deck_fittings/stowed_anchor.tscn"

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	await process_frame
	var bow := ship.get_node("BowAnchors")
	if bow.get_child_count() != 2:
		return _fail("expected a port and starboard visual")
	var anchors: Array[Node] = bow.get_children()
	for part: Node3D in anchors:
		if part.scene_file_path != ANCHOR_PATH or not part.get_meta("display_only", false):
			return _fail("unexpected prop")
		if not is_equal_approx(part.basis.determinant(), 1.0) or part.basis.z.x * part.position.x <= 0.0:
			return _fail("anchor faces away from its proper side")
		if part.get_child_count() != 6 or not part.find_children("*","CollisionObject3D",true,false).is_empty():
			return _fail("invalid visual assembly")
		var section: PackedVector3Array = ship._section_at(part.position.z, signf(part.position.x))
		if (part.position - section[4].lerp(section[5], .72)).length() > 0.001:
			return _fail("anchor is offset from the hull skin")
		for mesh: MeshInstance3D in part.get_children():
			var bounds := mesh.get_aabb()
			if not bounds.size.is_finite() or bounds.size.length() <= .01:
				return _fail("empty anchor visual")
	if not is_equal_approx(anchors[0].position.x, -anchors[1].position.x):
		return _fail("port/starboard mirror mismatch")
	print("BISMARCK_BOW_DISPLAY_OK pair=2 meshes_each=6 docked_to_hull=2")
	quit()

func _fail(reason: String) -> void:
	printerr("BISMARCK_BOW_DISPLAY_FAILED: ",reason)
	quit(1)
