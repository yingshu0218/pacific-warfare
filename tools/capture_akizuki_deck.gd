extends SceneTree
const GALLERY := preload("res://showcase/archive_gallery/viewer.tscn")
const SHIP_ID := "jpnew_akizuki"
const ANGLES: Array[Vector3] = [Vector3(1.0, .86, -.63), Vector3(0, 1, .1), Vector3(1,.24,.07)]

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
		if gallery.catalog[i].id == SHIP_ID:
			index = i
			break
	if not gallery.select_model(index):
		quit(1)
		return
	gallery.get_node("UI").hide()
	gallery.view = 1
	gallery.frame_model()
	if not await _save(args[0].path_join("full.png")):
		return
	var center := Vector3(0,6.0,7.5)
	for i: int in range(ANGLES.size()):
		var cam: Camera3D = gallery.camera
		cam.position = center + ANGLES[i]*55.0
		cam.look_at(center,Vector3.UP)
		if i == 1:
			cam.rotate_object_local(Vector3.BACK, PI*.5)
		cam.size = 19.4
		if not await _save(args[0].path_join("detail_%d.png" % i)):
			return
	quit()

func _save(path: String) -> bool:
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(path) == OK:
		return true
	quit(1)
	return false
