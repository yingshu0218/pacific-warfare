extends SceneTree
const GALLERY := preload("res://showcase/archive_gallery/viewer.tscn")
const ANGLES: Array[Vector3] = [Vector3(1.15,.45,-.54),Vector3(1.3,.12,0),Vector3(-1.05,.58,.65)]

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	var gallery := GALLERY.instantiate()
	root.add_child(gallery)
	root.size = Vector2i(1360,840)
	var index: int = -1
	for i: int in range(gallery.catalog.size()):
		if gallery.catalog[i].id == "takao":
			index = i
			break
	if not gallery.select_model(index):
		quit(1)
		return
	gallery.get_node("UI").hide()
	var centers: Array[Vector3] = [Vector3(0,19,-18),Vector3(0,18,2),Vector3(0,17,13)]
	for i: int in range(ANGLES.size()):
		var cam: Camera3D = gallery.camera
		cam.position = centers[i] + ANGLES[i]*70.0
		cam.look_at(centers[i],Vector3.UP)
		cam.size = [36.,53.,43.][i]
		await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[0].path_join("detail_%d.png" % i)) != OK:
			quit(1)
			return
	quit()
