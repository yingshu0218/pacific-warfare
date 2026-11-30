extends "res://tests/fixtures/combat_test.gd"

const GALLERY := preload("res://showcase/jp_scenery/gallery.tscn")


func run_test() -> void:
	var shelf: Node3D = GALLERY.instantiate()
	root.add_child(shelf)
	var ids: Dictionary = {}
	var group_counts: Dictionary = {}
	expect(shelf.current != null, "Standalone gallery opens a model")
	for i: int in range(shelf.records.size()):
		var row: Dictionary = shelf.records[i]
		expect(str(row.scene).begins_with("res://assets/") and not ids.has(row.id),
			"Unique authored standalone scene path under assets")
		ids[row.id] = true
		group_counts[row.category] = int(group_counts.get(row.category, 0)) + 1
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
		if str(row.category).contains("车辆"):
			var wheels: int = 0
			for mesh: MeshInstance3D in meshes:
				if not mesh.get_meta("wheel_tread", false):
					continue
				wheels += 1
				var bound: AABB = mesh.global_transform * mesh.mesh.get_aabb()
				expect(absf(bound.position.y) <= .025, "Wheel touches display ground: " + str(row.id))
			expect(wheels == (3 if row.id == "jp_service_sidecar" else 4),
				"All characteristic wheels present: " + str(row.id))
		var original: Vector3 = shelf.camera.position
		shelf.set_review_angle(1)
		expect(not shelf.camera.position.is_equal_approx(original), "Back angle works")
		shelf.set_review_angle(2)
		expect(shelf.camera.position.y > shelf.bounds.end.y, "Overhead angle works")
	expect(int(group_counts.get("地面建筑", 0)) >= 7 and int(group_counts.get("码头构件", 0)) >= 6
		and int(group_counts.get("民用车辆", 0)) >= 4 and int(group_counts.get("日军勤务车辆", 0)) >= 3,
		"All independent production categories populated")
	for group: int in range(1, shelf.groups.item_count):
		shelf.groups.select(group)
		shelf.groups.item_selected.emit(group)
		expect(shelf.results.size() == int(group_counts.get(shelf.groups.get_item_text(group), 0)),
			"Category filters show only corresponding authored scenes")
	shelf.groups.select(2)
	shelf.groups.item_selected.emit(2)
	shelf.archive_view.button_pressed = true
	expect(shelf.current == null and not shelf.angle_buttons.visible,
		"Archive references cannot be mistaken for ready assets")
	for ref: Dictionary in shelf.old_references:
		expect(ResourceLoader.exists(ref.path), "Preserved legacy scene builder exists")
	shelf.archive_view.button_pressed = false
	expect(shelf.current != null and shelf.angle_buttons.visible, "Return to live 3D review")
	shelf.free()
	finish("JP period buildings and harbor scenery")
