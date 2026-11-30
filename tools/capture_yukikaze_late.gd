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
	for id: String in ["jp_yukikaze_1942_06", "jp_yukikaze_1945_study"]:
		for i: int in range(gallery.catalog.size()):
			if gallery.catalog[i].id != id:
				continue
			if not gallery.select_model(i):
				quit(1)
				return
			gallery.get_node("UI").hide()
			for view: int in [1,2,3]:
				gallery.view = view
				gallery.frame_model()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png(args[0].path_join("%s_%d.png" % [id,view])) != OK:
					quit(1)
					return
	quit()
