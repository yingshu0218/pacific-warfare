extends SceneTree
const GALLERY := preload("res://showcase/archive_gallery/viewer.tscn")
const ANGLES: Array[Vector3] = [Vector3(-1,.91,.43),Vector3(0,1,.06),Vector3(1.25,.18,.17)]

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
	var centers: Array[Vector3] = [Vector3(0,10,24),Vector3(0,9.5,20),Vector3(0,10,8)]
	for i: int in range(ANGLES.size()):
		var cam: Camera3D = gallery.camera
		cam.position = centers[i] + ANGLES[i]*70.0
		cam.look_at(centers[i],Vector3.UP)
		if i == 1:
			cam.rotate_object_local(Vector3.BACK, PI*.5)
		cam.size = [39.,42.,29.][i]
		await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[0].path_join("detail_%d.png" % i)) != OK:
			quit(1)
			return
	quit()
