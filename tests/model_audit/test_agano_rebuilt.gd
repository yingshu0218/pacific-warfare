extends SceneTree

const VIEWER: PackedScene = preload("res://scenes/ships/agano_1942/agano_viewer.tscn")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var viewer := VIEWER.instantiate() as Node3D
	root.add_child(viewer)
	var model := viewer.get_node("Agano") as Node3D
	var hull := model.get_node("Hull and deck") as Node3D
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	var count: int = 0
	var valid: bool = hull.get_child_count() == 4 and root.get_camera_3d() != null
	var mounted_shapes: int = 0
	var hull_edges: Dictionary = {}
	var silhouette := PackedVector3Array()
	# The gallery poses the existing display silhouettes under their pivots.
	var pivots := model.get_node("ArchiveGunPivots") as Node3D
	for node: Node in pivots.find_children("*","MeshInstance3D",true,false):
		if str(node.name).begins_with("Closed twin-silhouette casing"):
			mounted_shapes += 1
	valid = _aircraft_display_has_clearance(model) and valid
	for item: Node in model.find_children("*","MeshInstance3D",true,false):
		var node := item as MeshInstance3D
		var faces: PackedVector3Array = node.mesh.get_faces()
		valid = valid and node.material_override != null and not faces.is_empty()
		count += faces.size() / 3
		if node.get_parent() == hull:
			for index: int in range(0,faces.size(),3):
				var a: Vector3 = faces[index]
				var b: Vector3 = faces[index+1]
				var c: Vector3 = faces[index+2]
				valid = valid and (b-a).cross(c-a).length_squared() > 0.000000001
				for key: String in [_edge(a,b),_edge(b,c),_edge(c,a)]:
					hull_edges[key] = int(hull_edges.get(key,0)) + 1
		for point: Vector3 in faces:
			var pos: Vector3 = node.global_transform * point
			valid = valid and pos.is_finite()
			silhouette.append(pos)
			if node.get_parent() == hull:
				lo = lo.min(pos)
				hi = hi.max(pos)
	var bad_edges: int = 0
	for incident_count: int in hull_edges.values():
		if incident_count != 2:
			bad_edges += 1
	valid = valid and bad_edges == 0
	var bounds: Vector3 = hi-lo
	valid = valid and absf(bounds.z-174.100) < 0.005 and absf(bounds.x-15.200) < 0.005
	valid = valid and absf(lo.y+5.63) < 0.005 and mounted_shapes == 3 and count < 14000
	var water := viewer.get("_water") as MeshInstance3D
	for mode: int in [1,2,3,4]:
		viewer.call("_set_view",mode)
		valid = valid and water.visible == (mode != 4)
		var camera: Camera3D = root.get_camera_3d()
		valid = valid and camera.global_position.length() > 180.0
		for point: Vector3 in silhouette:
			valid = valid and not camera.is_position_behind(point)
			valid = valid and root.get_visible_rect().has_point(camera.unproject_position(point))
	print("AGANO HULL | length %.3f m | beam %.3f m | design draft %.3f m | exterior %d triangles | open/non-manifold hull edges %d" % [
		bounds.z,bounds.x,-lo.y,count,bad_edges])
	if not valid:
		printerr("AGANO mesh or viewer validation failed")
		quit(1)
		return
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if not arguments.is_empty():
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		var status: Error = document.append_from_scene(model,state)
		if status == OK:
			status = document.write_to_filesystem(state,arguments[0])
		if status != OK:
			printerr("AGANO GLB export failed: ",status)
			quit(2)
			return
	quit(0)


func _edge(a: Vector3, b: Vector3) -> String:
	var p: String = str(a.snapped(Vector3.ONE*0.0001))
	var q: String = str(b.snapped(Vector3.ONE*0.0001))
	return p+"|"+q if p<q else q+"|"+p


func _aircraft_display_has_clearance(model: Node3D) -> bool:
	var tray := model.get_node("Visible aircraft platform") as Node3D
	var aircraft := model.get_node("Parked aircraft silhouette") as Node3D
	var casing := model.find_child("After casing",true,false) as MeshInstance3D
	var lookout := model.find_child("After lookout",true,false) as MeshInstance3D
	var panel := tray.get_node("AircraftTray") as MeshInstance3D
	var center_float := aircraft.find_child("Stationary aircraft float",true,false) as MeshInstance3D
	if casing == null or lookout == null or center_float == null:
		return false
	var platform: AABB = _span(panel)
	var roof: AABB = _span(casing)
	var float_box: AABB = _span(center_float)
	if absf(platform.position.y-roof.end.y) > .02:
		return false
	if not (platform.position.z > roof.position.z and platform.end.z < _span(lookout).position.z):
		return false
	var pads: int = 0
	for part: Node in tray.get_children():
		if not str(part.name).begins_with("CradleContact"):
			continue
		pads += 1
		var box: AABB = _span(part as MeshInstance3D)
		if absf(box.end.y-float_box.position.y) > .012 or box.position.z < float_box.position.z 				or box.end.z > float_box.end.z:
			return false
	if pads != 2:
		return false
	for part: Node in aircraft.get_children():
		var box: AABB = _span(part as MeshInstance3D)
		if box.intersects(roof) or box.intersects(_span(lookout)) or box.end.z > platform.end.z:
			return false
	return true

func _span(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform * mesh.mesh.get_aabb()
