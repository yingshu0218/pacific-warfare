extends SceneTree

const SHIP := preload("res://scenes/ships/de_tirpitz_1941/tirpitz_1941.tscn")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var ship := SHIP.instantiate() as Node3D
	root.add_child(ship)
	await process_frame
	var layer := ship.get_node_or_null("TrialsBowStaff")
	if layer == null:
		return _fail("missing static staff layer")
	var socket := layer.get_node_or_null("Bow staff socket") as MeshInstance3D
	var staff := layer.get_node_or_null("Bow staff") as MeshInstance3D
	if socket == null or staff == null or layer.get_child_count() != 2:
		return _fail("missing decoration components")
	var deck_y: float = ship._deck_height(socket.position.z)
	var staff_end := staff.position - staff.basis.z * (staff.mesh as BoxMesh).size.z * 0.5
	var bow: float = -ship._half_length()
	if absf(socket.position.x) > .001 or socket.position.z <= bow or socket.position.z > bow + 5.0:
		return _fail("socket is off center or beyond forward deck")
	if socket.position.y - (socket.mesh as CylinderMesh).height * 0.5 > deck_y:
		return _fail("socket floats above deck")
	if staff_end.distance_to(socket.position) > .16:
		return _fail("staff is disconnected from socket")
	if staff.position.y <= staff_end.y or not is_finite(staff_end.y):
		return _fail("invalid vertical staff")
	print("TIRPITZ_BOW_STAFF_OK connected=2")
	quit()

func _fail(reason: String) -> void:
	printerr("TIRPITZ_BOW_STAFF_FAILED: ", reason)
	quit(1)
