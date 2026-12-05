extends SceneTree
const MODEL := preload("res://scenes/ships/de_archive_batch2/graf_spee_1939.tscn")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var ship := MODEL.instantiate() as Node3D
	root.add_child(ship)
	var hull := ship.get_node("Hull/Hull plating") as MeshInstance3D
	var faces := hull.mesh.get_faces()
	var anchor_layer := ship.get_node("MontevideoBowAnchors")
	if anchor_layer.get_child_count() != 2:
		return _fail("incomplete anchor silhouettes")
	for anchor: Node3D in anchor_layer.get_children():
		var p := anchor.position
		var forward := anchor.basis.z.normalized()
		if p.x * forward.x <= 0. or anchor.basis.y.normalized().y < .8 or anchor.get_child_count() != 6:
			return _fail("anchor orientation")
		var hits := false
		for i: int in range(0, faces.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(p + forward, -forward, faces[i], faces[i+1], faces[i+2])
			if hit is Vector3 and p.distance_to(hit) < .02:
				hits = true
		if not hits:
			return _fail("anchor not seated")
	var tower := ship.get_node("Bridge/Tall tapering forward tower") as MeshInstance3D
	var walk := ship.get_node("MontevideoTowerWalkways/Projecting mid gallery deck") as MeshInstance3D
	if not _aabb(tower).intersects(_aabb(walk)) or _aabb(walk).size.x <= _aabb(tower).size.x:
		return _fail("gallery contact")
	var art := ship.get_node("MontevideoForwardExterior/ForwardStaticSilhouette") as Node3D
	var base := ship.get_node("MontevideoForwardExterior/Forward display seat") as MeshInstance3D
	var deckhouse := ship.get_node("WeatherDeckhouse/Center deckhouse") as MeshInstance3D
	if absf(art.position.y - _aabb(base).end.y) > .01:
		return _fail("art seat")
	for m: MeshInstance3D in art.get_children():
		if _aabb(m).intersects(_aabb(deckhouse)):
			return _fail("art overlap")
	print("GRAF_SPEE_OK anchors=2 seated=true tower_walk=true forward_static_clear=true")
	quit()

func _aabb(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform * mesh.get_aabb()

func _fail(reason: String) -> void:
	printerr("GRAF_SPEE_FAILED ", reason)
	quit(1)
