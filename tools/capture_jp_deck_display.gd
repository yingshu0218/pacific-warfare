extends SceneTree
## Evidence capture; render actual gallery assets in one light rig.
const GALLERY := preload("res://showcase/naval_armory/armory.tscn")
const VIEWS := {"threeq": Vector3(1.0,.72,-1.45), "side": Vector3(1,0,0),
	"top": Vector3(0,1,0)}
var art: Array[String] = ["deck_quad_cover","deck_triple_cover","stern_drum",
	"stern_rack","light_single","zuiho_rack"]

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Pass an existing output directory after --")
		quit(1)
		return
	var output := args[0]
	var shelf = GALLERY.instantiate()
	root.add_child(shelf)
	shelf.search.text = "静态展件"
	shelf.search.text_changed.emit(shelf.search.text)
	if shelf.results.size() != 6:
		printerr("Expected the six default-gallery exhibits, got ", shelf.results.size())
		quit(1)
		return
	root.size = Vector2i(1280, 840)
	await _save_frame(output.path_join("gallery.png"))
	for ui: Node in shelf.find_children("*","CanvasLayer",false,false):
		(ui as CanvasLayer).hide()
	var env_node := shelf.find_children("*","WorldEnvironment",false,false)[0] as WorldEnvironment
	env_node.environment.background_color = Color("#192633")
	env_node.environment.ambient_light_energy = .76
	for label: String in art:
		var index: int = art.find(label)
		var row_index: int = shelf.results[index]
		if shelf.catalog[row_index].id != "jp_display_" + label or not shelf.select_asset(row_index):
			printerr("Unexpected or missing: ", label)
			quit(1)
			return
		var bounds: AABB = shelf._bounds(shelf.current)
		var center: Vector3 = bounds.get_center()
		var radius: float = maxf(bounds.size.length(),1)
		shelf.camera.h_offset = 0
		shelf.camera.size = radius * .89
		for view: String in VIEWS:
			var eye: Vector3 = VIEWS[view]
			shelf.camera.position = center + eye.normalized() * radius * 2.6
			shelf.camera.look_at(center, Vector3.BACK if view == "top" else Vector3.UP)
			await _save_frame(output.path_join(label + "_" + view + ".png"))
	quit()

func _save_frame(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var status: Error = img.save_png(path)
	if status != OK:
		printerr(path, ": ", error_string(status))
		quit(status)
