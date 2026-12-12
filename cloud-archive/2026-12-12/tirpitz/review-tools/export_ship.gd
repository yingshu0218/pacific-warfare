extends SceneTree

func _initialize() -> void:
	call_deferred("_save")

func _save() -> void:
	var ship = load("res://scenes/ships/de_tirpitz_1941/tirpitz_1941.tscn").instantiate()
	root.add_child(ship)
	await process_frame
	await process_frame
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(ship, state)
	if err == OK:
		err = doc.write_to_filesystem(state, OS.get_environment("SHIP_GLTF"))
	print("Geometry export: ",err)
	quit(err)
