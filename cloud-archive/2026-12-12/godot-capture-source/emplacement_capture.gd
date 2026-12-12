extends SceneTree
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var game: FirstPlayableGame = load("res://showcase/carrier_harbor.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	if not game.running: quit(1); return
	game.hud.root.hide()
	root.msaa_3d=Viewport.MSAA_2X
	var cam: Camera3D = game.camera
	cam.near=.10
	cam.fov=47
	for id: String in ["jp_harbor_aa_service","jp_harbor_aa_ridge","jp_airfield_aa"]:
		var node: Node3D = game.models[id]
		cam.position=node.position+Vector3(4.75,3.25,5.85)
		cam.look_at(node.position+Vector3(0,.7,0))
		game.environment_view.update_observer(cam.position)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(".local/"+id+".png")
	quit()
