extends SceneTree
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var problems: int
	for file: String in ["showcase/all_units.tscn","showcase/carrier_harbor.tscn"]:
		var scene: Node3D = load("res://"+file).instantiate()
		root.add_child(scene)
		var seen: Dictionary = {}
		for id: String in scene.models:
			var model: Node3D = scene.models[id]
			if scene.session.catalog.unit(scene.session.units[id].definition_id).domain != "aircraft": continue
			var value: String = str(model.get_meta("airframe_number",""))
			if value.is_empty() or seen.has(value):
				problems += 1
			seen[value] = id
		if file.ends_with("carrier_harbor.tscn"):
			for id: String in scene.static_models:
				var value: String = str(scene.static_models[id].get_meta("airframe_number",""))
				if value.is_empty() or seen.has(value): problems += 1
				seen[value]=id
		if seen.size()==0: problems += 1
		scene._reset_presentation()
		for id: String in scene.models:
			var model: Node3D = scene.models[id]
			if not model.has_meta("airframe_number"): continue
			if str(seen.get(str(model.get_meta("airframe_number")),"missing")) != id: problems += 1
		print("VIEW_NUMBER ",file," unique=",seen.size()," failures=",problems)
		scene.free()
	quit(0 if problems==0 else 1)
