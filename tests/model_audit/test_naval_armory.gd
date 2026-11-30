extends "res://tests/fixtures/combat_test.gd"

const GALLERY := preload("res://showcase/naval_armory/armory.tscn")

func run_test() -> void:
	var shelf: Node3D = GALLERY.instantiate()
	root.add_child(shelf)
	var keys: Dictionary = {}
	var paths: Dictionary = {}
	var novel: int = 0
	for i: int in range(shelf.catalog.size()):
		var row: Dictionary = shelf.catalog[i]
		var id: String = row.id
		expect(not keys.has(id) and not paths.has(row.scene), "Distinct canonical asset " + id)
		keys[id] = true
		paths[row.scene] = true
		novel += int(row.mode != "native")
		expect(shelf.select_asset(i), "Browse and instantiate standalone: " + id)
		var current: Node3D = shelf.current
		expect(current.get_meta("weapon_exterior_id","") == id, "Stable art identifier")
		var meshes: Array[Node] = current.find_children("*","MeshInstance3D",true,false)
		expect(not meshes.is_empty() and current.find_children("*","CollisionObject3D",true,false).is_empty(),
			"Only presentation meshes, no battle objects: " + id)
		var rect: AABB = shelf._bounds(current)
		expect(rect.size.length() > .5 and rect.position.y > -.05, "Correct deck registration: " + id)
		var count: int = current.visible_tips.size()
		expect(count == int(row.tips), "Expected number of display barrels: " + id)
		var duplicate: Node3D = load(row.scene).instantiate()
		root.add_child(duplicate)
		var train: Node3D = duplicate.get_node_or_null("Traverse") as Node3D
		if train != null:
			var before: Transform3D = train.transform
			shelf.yaw.value = 12
			expect(is_equal_approx(current.train_axis.rotation.y,deg_to_rad(12.)), "Preview turns one instance")
			expect(train.transform.is_equal_approx(before), "First instance cannot move another")
		if count > 0:
			var point: Marker3D = current.visible_tips[0]
			var start: Vector3 = point.global_position
			shelf.pitch.value = 14
			expect(not point.global_position.is_equal_approx(start), "Preview pitches the visible end")
		expect(not current.has_method("fire") and not current.has_method("launch"), "No simulation or operation")
		if row.mode != "native":
			var dependencies: PackedStringArray = ResourceLoader.get_dependencies(row.scene)
			expect(dependencies.size() == 1 and dependencies[0].ends_with("articulation.gd"),
				"Extracted asset is entirely independent of its source hull: " + id)
		duplicate.free()

	shelf.search.text = "Mk 24"
	shelf._filter(shelf.search.text)
	expect(shelf.list.item_count == 1, "Search by exact model")
	shelf._filter("甲板武装")
	expect(shelf.list.item_count >= 3, "Search by equipment category")
	expect(keys.size() >= 43 and novel >= 31, "First fleet-wide wave has distinct standalone variants")
	shelf.free()
	finish("Reusable naval armory")
