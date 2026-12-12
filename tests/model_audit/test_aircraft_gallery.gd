extends SceneTree
## The orbit viewer and portable export use the same source scenes.
var failures: int
var checks: int
var seen := {}
var numbers := {}
var geometry := {}
var summary: Array[Dictionary]=[]

func _initialize() -> void:
	call_deferred("_audit")

func _check(ok: bool,reason: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(reason)

func _audit() -> void:
	var surface:=SubViewport.new()
	surface.size=Vector2i(1440,900)
	surface.own_world_3d=true
	root.add_child(surface)
	var scene: Node3D=load("res://showcase/aircraft_gallery/viewer.tscn").instantiate()
	surface.add_child(scene)
	await process_frame
	var limits := {"US":11,"JP":10,"DE":12}
	_check(scene.countries.item_count==limits.size(),"Wrong country selector")
	for c: int in scene.countries.item_count:
		scene.select_country(c)
		var code: String = scene.countries.get_item_metadata(c)
		_check(scene.entries.size()==limits[code] and scene.picker.item_count==limits[code],code+" selector count")
		_review_country(scene,code)
	_check(seen.size()==33 and seen.has("jp_a6m5a_1944") and not seen.has("a6m2"),"Incorrect Zero edition")
	if not OS.get_cmdline_user_args().is_empty():
		var file := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
		_check(file!=null,"Cannot write overview")
		if file!=null: file.store_string(JSON.stringify(summary,"\t"))
	surface.free()
	print("AIRCRAFT_GALLERY entries=",summary.size()," checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)

func _review_country(scene: Node3D,code: String) -> void:
	for i: int in scene.entries.size():
		scene.select_model(i)
		var item: Dictionary=scene.entries[i]
		_check(not seen.has(item.id) and item.air_key=="%s-A%02d"%[code,i+1],"Duplicate or unordered entry "+item.id)
		seen[item.id]=true
		var mark: String = scene.exhibit.get_meta("airframe_number","")
		_check(not mark.is_empty() and not numbers.has(mark),item.id+" wrong or repeated number")
		numbers[mark]=true
		var points:=PackedVector3Array()
		var valid:=true
		for part: MeshInstance3D in scene.exhibit.find_children("*","MeshInstance3D",true,false):
			if part.mesh==null or not part.is_visible_in_tree() or str(part.name).begins_with("DynamicAirframeNumber"): continue
			valid=valid and part.global_transform.is_finite()
			points.append_array(part.global_transform*part.mesh.get_faces())
		_check(not points.is_empty() and scene.camera.current and valid,"Invalid model "+item.id)
		if points.is_empty(): continue
		var signature:=hash(points)
		_check(not geometry.has(signature),item.id+" duplicate visible geometry")
		geometry[signature]=true
		var bounds := AABB(points[0],Vector3.ZERO)
		for p: Vector3 in points:
			if not p.is_finite():
				_check(false,item.id+" non-finite vertex")
				break
			bounds=bounds.expand(p)
		_check(bounds.size.x>5. and bounds.size.y>1. and bounds.size.z>5.,item.id+" implausible extent")
		_check(absf(bounds.get_center().x)<.02,item.id+" off-centre wingspan")
		_check_airframe_joins(scene.exhibit,item.id)
		summary.append({"id":item.id,"key":item.air_key,"number":mark,"span":bounds.size.x,
			"length":bounds.size.z,"height":bounds.size.y,"centre_x":bounds.get_center().x,"triangles":points.size()/3})
		for view: int in 6:
			scene.set_view(view)
			var screen:=Rect2(Vector2.ZERO,Vector2.ZERO)
			for p: Vector3 in scene.camera.global_transform.affine_inverse()*scene.vertices:
				screen=screen.expand(Vector2(p.x,p.y)/scene.camera.size)
			_check(screen.end.y<.411 and screen.position.y>-.408 and maxf(screen.end.x,-screen.position.x)<.77,
				"Preset overlaps interface for %s, view %d"%[item.id,view])
		var wheel:=InputEventMouseButton.new()
		wheel.button_index=MOUSE_BUTTON_WHEEL_UP
		wheel.pressed=true
		var distance: float=scene.camera.size
		scene._unhandled_input(wheel)
		_check(scene.camera.size<distance,"Zoom ignored")
		var motion:=InputEventMouseMotion.new()
		motion.relative=Vector2(45.,-30.)
		motion.button_mask=MOUSE_BUTTON_MASK_LEFT
		var start: Vector3=scene.camera.position
		scene._unhandled_input(motion)
		_check(start!=scene.camera.position,"Orbit ignored")
		motion.button_mask=MOUSE_BUTTON_MASK_RIGHT
		scene._unhandled_input(motion)
		_check(scene.pan!=Vector3.ZERO,"Pan ignored")
		scene._reset()
		_check(scene.pan==Vector3.ZERO and scene.zoom==1.,"View did not reset")
	scene._step(1)
	_check(scene.selected==0,"Selector must wrap")

# Intersect the actual wing and body triangles. A bounding-box overlap alone
# misses short gaps at the curved underside of a wing or a tapered tail.
func _crosses_skin(rod: MeshInstance3D, skin: MeshInstance3D) -> bool:
	var axis: Vector3 = Vector3.UP*rod.mesh.height*.5
	var frame := skin.global_transform.affine_inverse()*rod.global_transform
	var a: Vector3 = frame*axis
	var b: Vector3 = frame*(-axis)
	var faces := skin.mesh.get_faces()
	for i: int in range(0,faces.size(),3):
		if Geometry3D.segment_intersects_triangle(a,b,faces[i],faces[i+1],faces[i+2])!=null:
			return true
	return false

func _check_airframe_joins(model: Node3D,id: String) -> void:
	var hubs := {"f4u1a":1,"p38j":2,"fm2":1,"pby5a":2,
		"jpnew_ki43_ii":1,"jpnew_ki61_i":1,"jpnew_d3a1":1,"jpnew_b5n2":1}
	if not hubs.has(id): return
	var props := model.find_children("Propeller","Node3D",true,false)
	_check(props.size()==hubs[id],id+" propeller count")
	for prop: Node3D in props:
		var spinner: MeshInstance3D = prop.get_node("Spinner")
		var blades := prop.find_children("BladeSkin","MeshInstance3D",true,false)
		_check(blades.size()==3,id+" blade count")
		for blade: MeshInstance3D in blades:
			# Spinner is a scaled unit sphere. Check inside the actual local ellipsoid.
			var local := spinner.global_transform.affine_inverse()*blade.global_transform
			var reaches := false
			for point: Vector3 in local*blade.mesh.get_faces():
				if point.length_squared()<.95:
					reaches=true
					break
			_check(reaches,id+" floating propeller blade")
	if id in ["jpnew_ki43_ii","jpnew_ki61_i"]:
		var skin: MeshInstance3D = model.get_node("Fuselage/ClosedFuselageLoft")
		_check(_crosses_skin(model.get_node("TailLeg"),skin),id+" floating tail wheel")
		var wings := model.get_node("WingsAndTail").find_children("*","MeshInstance3D",true,false)
		for leg: String in ["PortLandingGear","StarboardLandingGear"]:
			for part: String in ["OleoLeg","Brace"]:
				var rod: MeshInstance3D = model.get_node(leg+"/"+part)
				var touches := false
				for wing: MeshInstance3D in wings:
					if wing.get_aabb().size.x>4. and _crosses_skin(rod,wing):
						touches=true
						break
				_check(touches,id+" detached "+leg+"/"+part)
	if id in ["jpnew_d3a1","jpnew_b5n2"]:
		var body: MeshInstance3D = model.find_child("AirframeSkin",true,false)
		for part: String in ["RadioMast","TailwheelSupport"]:
			_check(_crosses_skin(model.find_child(part,true,false),body),id+" detached "+part)
