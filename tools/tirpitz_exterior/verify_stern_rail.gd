extends SceneTree

const SHIP := preload("res://scenes/ships/de_tirpitz_1941/tirpitz_1941.tscn")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	await process_frame
	var aft := ship.get_node("SternRailReturn") as Node3D
	var upper: Array[MeshInstance3D] = []
	var middle: Array[MeshInstance3D] = []
	var posts := 0
	for part: MeshInstance3D in aft.get_children():
		if str(part.name).begins_with("Stern upper rail return"):
			upper.append(part)
		elif str(part.name).begins_with("Stern middle rail return"):
			middle.append(part)
		elif str(part.name).begins_with("Stern seated rail post"):
			var end := part.position.y - (part.mesh as BoxMesh).size.z * 0.5
			var edge: Vector3 = ship._section_at(part.position.z, signf(part.position.x))[5]
			if absf(edge.x) - absf(part.position.x) < 0.16 or absf(end - edge.y + 0.13) > 0.001:
				return _fail("post beyond deck edge or not seated")
			posts += 1
	if upper.size() != 7 or middle.size() != 7 or posts != 6:
		return _fail("missing components")
	for run: Array[MeshInstance3D] in [upper, middle]:
		for i in range(run.size() - 1):
			if not _end(run[i], 1.0).is_equal_approx(_end(run[i + 1], -1.0)):
				return _fail("disconnected segments")
		if _end(run[0], -1.0).z < 121.0 or _end(run[-1], 1.0).z > 122.0:
			return _fail("rail does not terminate at weather rail")
		for side: float in [-1.0, 1.0]:
			var terminal: Vector3 = _end(run[0], -1.0) if side < 0.0 else _end(run[-1], 1.0)
			var found := false
			for previous: MeshInstance3D in ship.get_node("WeatherRails").get_children():
				if not str(previous.name).begins_with("Rail handline" if run == upper else "Rail middle line"):
					continue
				if _end(previous, 1.0).is_equal_approx(terminal):
					found = true
					break
			if not found:
				return _fail("no shared terminal with existing weather rail")
	print("TIRPITZ_STERN_RAIL_OK rails=14 posts=6")
	quit()

func _end(part: MeshInstance3D, side: float) -> Vector3:
	return part.position + part.basis.z * ((part.mesh as BoxMesh).size.z * 0.5 * side)

func _fail(reason: String) -> void:
	printerr("TIRPITZ_STERN_RAIL_FAILED: ", reason)
	quit(1)
