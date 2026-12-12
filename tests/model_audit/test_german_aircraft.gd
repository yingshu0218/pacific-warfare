extends SceneTree
## Exercise the same selector, numbering and camera the complete archive uses.
const GALLERY := preload("res://showcase/archive_gallery/viewer.tscn")
const NUMBERS := preload("res://scripts/presentation/models/aircraft_numbering.gd")
const FAMILIES := ["ar196","fw200","bf109","bv138","fw190","ju87","ju88","he111","do24","ju52","bf110","me262"]
var failures: int
var checks: int

func _initialize() -> void:
	call_deferred("_audit")

func _check(ok: bool,reason: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(reason)

func _audit() -> void:
	var gallery: Node3D=GALLERY.instantiate()
	root.add_child(gallery)
	await process_frame
	var keys: Dictionary={}
	var scenes: Dictionary={}
	var profiles: Dictionary={}
	for index: int in gallery.catalog.size():
		var item: Dictionary=gallery.catalog[index]
		if not item.get("air_key","").begins_with("DE-A"): continue
		var key: String=item.air_key
		var slot := FAMILIES.find(item.id.trim_prefix("de_air_"))
		_check(slot>=0 and key=="DE-A%02d"%(slot+1),key+" family mismatch")
		_check(not keys.has(key) and not scenes.has(item.scene),key+" repeated edition")
		keys[key]=true
		scenes[item.scene]=true
		_check(item.kind=="aircraft" and not item.has("fleet_key"),key+" wrong catalogue")
		_check(gallery.select_model(index),key+" not selectable")
		await process_frame
		var model: Node3D=gallery.model
		var design: Dictionary=model.design
		if key=="DE-A05":
			_check(item.label=="Fw 190 D-13" and design.cabin.size()>=7,"D-13 canopy or edition missing")
		if key=="DE-A08":
			_check(item.label=="He 111 H-20" and item.date=="1944 · 静态外观","H-20 catalogue drift")
			_check(model.has_node("Cabin/Side windows") and not model.has_node("Cabin/Glazing"),"H-20 requires continuous nose glass")
			var windows: Array = design.window_centres
			_check(windows.size()==4 and windows[2]-windows[1]>2.*(windows[1]-windows[0]),"H-20 paired windows")
		var bounds: AABB=gallery.bounds
		_check(not gallery.water.visible and gallery.picker.selected==index,key+" incorrect display state")
		_check(model.get_meta("archive_static_visual",false) and model.has_meta("airframe_number"),key+" missing finish or number")
		_check(model.find_children("*","CollisionObject3D",true,false).is_empty(),key+" physics in display model")
		_check(absf(bounds.size.z-design.length)<.05 and absf(bounds.size.x-design.span)<.05,key+" exceeds visual envelope")
		_check(absf(bounds.get_center().x)<.01 and bounds.size.y>1.,key+" off-centre or flat")
		var signature := hash([design.body,design.wing,design.fin,design.tail])
		_check(not profiles.has(signature),key+" duplicate silhouette")
		profiles[signature]=key
		for side: String in ["Port","Starboard"]:
			var wing := model.get_node("Airframe/"+side+" wing") as MeshInstance3D
			var detail := model.get_node("Surface trim/"+side+" cover") as MeshInstance3D
			_check(wing.get_aabb().intersects(detail.get_aabb()),key+" detached "+side+" detail")
		for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			var valid := part.mesh!=null and part.mesh.get_surface_count()>0
			if valid:
				for surface: int in part.mesh.get_surface_count():
					var arrays:=part.mesh.surface_get_arrays(surface)
					var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
					var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
					valid=valid and vertices.size()>0 and vertices.size()==normals.size()
					for i: int in vertices.size():
						if not valid or not vertices[i].is_finite() or not normals[i].is_finite() or normals[i].length_squared()<.98:
							valid=false
							break
			_check(valid,key+" invalid geometry in "+str(part.name))
		for view: int in gallery.VIEWS.size():
			gallery.view=view
			gallery.frame_model()
			_check(gallery.camera.size>0. and gallery.camera.transform.is_finite(),key+" invalid view")
		for digits: String in ["88","703","888"]:
			_check(NUMBERS.apply(model,item.id,digits),key+" digit projection failed for "+digits)
		print("AIRCRAFT ",key," ",item.id," triangles=",gallery.visual_triangles," bounds=",bounds.size)
	_check(keys.size()==FAMILIES.size(),"incomplete DE air gallery")
	gallery.free()
	print("AIR_DE count=",keys.size()," checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
