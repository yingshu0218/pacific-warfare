extends SceneTree

const SCENE := preload("res://scenes/ships/de_archive_batch3/z33_wilhelmshaven_1946_01.tscn")

func _initialize() -> void:
	call_deferred("_review")

func _review() -> void:
	var model := SCENE.instantiate() as Node3D
	root.add_child(model)
	var number := model.get_node_or_null("Bridge/Z33 white bridge number") as Label3D
	var plate := model.get_node_or_null("Bridge/Z33 bridge number backing") as MeshInstance3D
	var shelter := model.get_node_or_null("Bridge/Upper navigation shelter") as MeshInstance3D
	var frontage := model.get_node_or_null("Bridge/Z33 solid bridge frontage") as MeshInstance3D
	var floor := model.get_node_or_null("Bridge/Wide forward bridge deck platform") as MeshInstance3D
	var crown := model.get_node_or_null("Masts/Z33 mast lookout platform") as MeshInstance3D
	var mast := model.get_node_or_null("Masts/High forward signal mast") as MeshInstance3D
	if number == null or plate == null or shelter == null or frontage == null or floor == null or crown == null or mast == null:
		return _fail("Missing static bridge or mast detail")
	var plate_box := _bounds(plate)
	if number.text != "33" or number.position.z >= plate_box.position.z or not plate_box.intersects(_bounds(shelter)):
		return _fail("Bridge number not seated on forward face")
	if not _bounds(frontage).intersects(_bounds(floor)) or not _bounds(crown).intersects(_bounds(mast)):
		return _fail("Detached cladding or mast platform")
	if not model.find_children("*", "CollisionObject3D", true, false).is_empty():
		return _fail("Expected inert geometry only")
	print("Z33_STATIC_REVIEW_OK bridge_number_and_panel_seated=true mast_platform_seated=true")
	quit()

func _bounds(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform * mesh.get_aabb()

func _fail(reason: String) -> void:
	printerr(reason)
	quit(1)
