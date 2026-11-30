extends "res://tests/fixtures/combat_test.gd"

const GALLERY := preload("res://showcase/jp_scenery/gallery.tscn")


func run_test() -> void:
	var shelf: Node3D = GALLERY.instantiate()
	root.add_child(shelf)
	var ids: Dictionary = {}
	var ground_count: int = 0
	var port_count: int = 0
	expect(shelf.current != null, "Standalone gallery opens a model")
	for i: int in range(shelf.records.size()):
		var row: Dictionary = shelf.records[i]
		expect(str(row.scene).begins_with("res://assets/") and not ids.has(row.id),
			"Unique authored standalone scene path under assets")
		ids[row.id] = true
		ground_count += int(row.category == "地面建筑")
		port_count += int(row.category == "码头构件")
		var opened: bool = shelf.select_model(i)
		expect(opened, "Selectable model: " + str(row.id))
		if not opened:
			continue
		var model: Node3D = shelf.current
		var meshes: Array[Node] = model.find_children("*", "MeshInstance3D", true, false)
		expect(meshes.size() >= 5 and model.find_children("*", "CollisionObject3D", true, false).is_empty(),
			"Original visual meshes only: " + str(row.id))
		expect(shelf.bounds.position.is_finite() and shelf.bounds.size.is_finite()
			and absf(shelf.bounds.position.y) <= .065 and shelf.bounds.size.length() > .5,
			"Finite, authored datum: " + str(row.id))
		var original: Vector3 = shelf.camera.position
		shelf.set_review_angle(1)
		expect(not shelf.camera.position.is_equal_approx(original), "Back angle works")
		shelf.set_review_angle(2)
		expect(shelf.camera.position.y > shelf.bounds.end.y, "Overhead angle works")
	expect(ground_count >= 3 and port_count >= 3, "Both independent production categories populated")
	for group: int in [1, 2]:
		shelf.groups.select(group)
		shelf.groups.item_selected.emit(group)
		expect(shelf.results.size() == (ground_count if group == 1 else port_count),
			"Category filters show only corresponding authored scenes")
	shelf.archive_view.button_pressed = true
	expect(shelf.current == null and not shelf.angle_buttons.visible,
		"Archive references cannot be mistaken for ready assets")
	for ref: Dictionary in shelf.old_references:
		expect(ResourceLoader.exists(ref.path), "Preserved legacy scene builder exists")
	shelf.archive_view.button_pressed = false
	expect(shelf.current != null and shelf.angle_buttons.visible, "Return to live 3D review")
	shelf.free()
	finish("JP period buildings and harbor scenery")
