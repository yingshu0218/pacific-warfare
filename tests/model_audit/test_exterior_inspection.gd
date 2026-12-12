extends SceneTree
## Exercise the same country, category, item and view signals as the inspection UI.
const COUNTS := {"US":[54,11], "JP":[51,10], "DE":[24,12]}
const EXAMPLES := ["US01","US03","JP03","JP49","DE01","DE23","US-A01","US-A06","JP-A06","JP-A09","DE-A04","DE-A12"]
var errors := 0
var checks := 0
var seen := {}
var frames := 0
var captures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(valid: bool,message: String) -> void:
	checks+=1
	if not valid:
		errors+=1
		push_error(message)

func _run() -> void:
	var output := ""
	if not OS.get_cmdline_user_args().is_empty():
		output=OS.get_cmdline_user_args()[0]
		_check(DirAccess.make_dir_recursive_absolute(output)==OK,"Cannot create screenshot folder")
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(1440,900)
	viewport.own_world_3d=true
	viewport.msaa_3d=Viewport.MSAA_4X
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var display: Node3D=load("res://showcase/archive_gallery/inspection.tscn").instantiate()
	viewport.add_child(display)
	await process_frame
	_check(display.countries.item_count==3 and display.categories.item_count==2,"Country/category controls")
	for country: int in display.countries.item_count:
		display.countries.item_selected.emit(country)
		var code: String=display.countries.get_item_metadata(country)
		for category: int in 2:
			display.categories.item_selected.emit(category)
			_check(display.entries.size()==COUNTS[code][category] and display.picker.item_count==display.entries.size(),code+" count")
			for i: int in display.entries.size():
				display.picker.item_selected.emit(i)
				await process_frame
				var item: Dictionary=display.entries[i]
				var key: String=display._key(item)
				_check(key.begins_with(code) and display.selected==i and not seen.has(item.id),key+" identity")
				seen[item.id]=true
				_check((category==0)==(item.kind=="ship") and not item.has("superseded_by"),key+" category")
				_check(display.exhibit.scene_file_path==item.scene and not display.vertices.is_empty(),key+" loaded")
				_check(not display.exhibit.can_process(),key+" inspection must keep the exhibit paused")
				_check(display.view_buttons[-1].get_global_rect().end.x<viewport.size.x-65,key+" controls clipped")
				for j: int in 6:
					display.view_buttons[j].pressed.emit()
					var camera: Camera3D=display.camera
					var points: PackedVector3Array=camera.global_transform.affine_inverse()*display.vertices
					var bounds:=AABB(points[0],Vector3.ZERO)
					for p: Vector3 in points: bounds=bounds.expand(p)
					_check(display.preset==j and bounds.is_finite() and bounds.end.z < -camera.near and bounds.position.z > -camera.far
						and maxf(bounds.end.x,-bounds.position.x)<camera.size*.77 and maxf(bounds.end.y,-bounds.position.y)<camera.size*.409,
						"%s framing at preset %s"%[key,j])
					frames+=1
					if not output.is_empty() and key in EXAMPLES and j==0:
						viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
						await RenderingServer.frame_post_draw
						var picture:=viewport.get_texture().get_image()
						_check(picture.save_webp(output.path_join(key+".webp"),true,.965)==OK,"Screenshot "+key)
						captures+=1
			print("INSPECTED ",code," ",category," count=",display.entries.size())
	_check(seen.size()==162 and frames==972,"Inspection coverage")
	_check(output.is_empty() or captures==EXAMPLES.size(),"Screenshot count")
	viewport.free()
	print("EXTERIOR_INSPECTION units=",seen.size()," frames=",frames," captures=",captures," checks=",checks," errors=",errors)
	quit(0 if errors==0 else 1)
