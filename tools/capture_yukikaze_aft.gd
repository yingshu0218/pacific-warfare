extends SceneTree
const GALLERY := preload("res://showcase/archive_gallery/viewer.tscn")

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	var gallery := GALLERY.instantiate()
	root.add_child(gallery)
	root.size = Vector2i(1360, 840)
	for i: int in range(gallery.catalog.size()):
		var id: String = gallery.catalog[i].id
		if gallery.catalog[i].get("fleet_key","") != "jp03":
			continue
		if not gallery.select_model(i):
			quit(1)
			return
		gallery.get_node("UI").hide()
		for mode: int in range(3):
			var center := Vector3(0,4.55,36.0)
			var cam: Camera3D = gallery.camera
			var direction: Vector3 = [Vector3(-.97,.89,.78),Vector3(.05,1.1,.53),Vector3(1.4,.23,.12)][mode]
			cam.position = center + direction * 44.0
			cam.look_at(center,Vector3.UP)
			if mode == 1:
				cam.rotate_object_local(Vector3.BACK, PI * .5)
			cam.size = [29.0,34.0,26.0][mode]
			await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png(args[0].path_join("%s_%d.png" % [id,mode])) != OK:
				quit(1)
				return
		quit()
		return
	quit(1)
