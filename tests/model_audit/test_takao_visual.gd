extends SceneTree

const VIEWER: PackedScene = preload("res://scenes/ships/takao_1944/takao_viewer.tscn")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var viewer := VIEWER.instantiate() as Node3D
	root.add_child(viewer)
	var model := viewer.get_node("Takao") as Node3D
	var hull := model.get_node("Hull and deck") as Node3D
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	var count: int = 0
	var body_count: int = 0
	var valid: bool = hull.get_child_count() == 4 and root.get_camera_3d() != null
	var hull_edges: Dictionary = {}
	var mounted_shapes: int = 0
	var pivots := model.get_node("ArchiveGunPivots")
	for rig: Node in pivots.get_children():
		var art := rig.get_node_or_null("Traverse/RebuiltExterior")
		if art != null and art.scene_file_path.ends_with("/jp_takao_203mm_rebuilt.tscn"):
			mounted_shapes += 1
	valid = _check_deck_connections(model) and _check_upperworks(model) and valid
	for item: Node in model.find_children("*","MeshInstance3D",true,false):
		var node := item as MeshInstance3D
		var faces: PackedVector3Array = node.mesh.get_faces()
		valid = valid and node.material_override != null and not faces.is_empty()
		count += faces.size() / 3
		if not pivots.is_ancestor_of(node):
			body_count += faces.size() / 3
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
			if node.get_parent() == hull:
				lo = lo.min(pos)
				hi = hi.max(pos)
	var bad_edges: int = 0
	for incident_count: int in hull_edges.values():
		if incident_count != 2:
			bad_edges += 1
	valid = valid and bad_edges == 0
	var bounds: Vector3 = hi-lo
	valid = valid and absf(bounds.z-203.760) < 0.005 and absf(bounds.x-20.730) < 0.005
	valid = valid and absf(lo.y+6.32) < 0.005 and mounted_shapes == 5 and body_count < 14000 and count < 60000
	var water := viewer.get("_water") as MeshInstance3D
	for mode: int in [1,2,3,4]:
		viewer.call("_set_view",mode)
		valid = valid and water.visible == (mode != 4)
		var camera: Camera3D = root.get_camera_3d()
		valid = valid and camera.global_position.length() > 180.0
		for point: Vector3 in [Vector3(0,9.45,lo.z),Vector3(0,4.98,hi.z),Vector3(0,35.5,-16.85)]:
			valid = valid and root.get_visible_rect().has_point(camera.unproject_position(point))
	print("TAKAO HULL | length %.3f m | beam %.3f m | design draft %.3f m | exterior %d triangles (%d excluding reused gallery rigs) | open/non-manifold hull edges %d" % [
		bounds.z,bounds.x,-lo.y,count,body_count,bad_edges])
	if not valid:
		printerr("TAKAO mesh or viewer validation failed")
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
			printerr("TAKAO GLB export failed: ",status)
			quit(2)
			return
	quit(0)


func _edge(a: Vector3, b: Vector3) -> String:
	var p: String = str(a.snapped(Vector3.ONE*0.0001))
	var q: String = str(b.snapped(Vector3.ONE*0.0001))
	return p+"|"+q if p<q else q+"|"+p


func _check_deck_connections(model: Node3D) -> bool:
	var aft := model.find_child("After deckhouse",true,false) as MeshInstance3D
	var overlook := model.find_child("After overlook",true,false) as MeshInstance3D
	var floor := model.find_child("TakaoAviationFloor",true,false) as MeshInstance3D
	var center := model.find_child("Long center deckhouse",true,false) as MeshInstance3D
	if aft == null or overlook == null or floor == null or center == null:
		return false
	var roof: AABB = _mesh_box(aft)
	var platform: AABB = _mesh_box(floor)
	if absf(roof.end.y-platform.position.y) > .03:
		return false
	if platform.intersects(_mesh_box(overlook)) or platform.end.z >= roof.end.z:
		return false
	var strips: Array[Node] = model.find_children("TakaoInsetStrip*","MeshInstance3D",true,false)
	strips.append_array(model.find_children("TakaoOuterTrim*","MeshInstance3D",true,false))
	if strips.size() != 4:
		return false
	for item: Node in strips:
		var strip: AABB = _mesh_box(item as MeshInstance3D)
		if absf(strip.position.y-platform.end.y) > .02 or strip.end.z > platform.end.z:
			return false
	var cradles: Array[Node] = model.find_children("TakaoBoatCradle*","MeshInstance3D",true,false)
	var boats: Array[Node] = model.find_children("TakaoBoatShell*","MeshInstance3D",true,false)
	if cradles.size() != 8 or boats.size() != 4:
		return false
	for node: Node in boats:
		var hull_box: AABB = _mesh_box(node as MeshInstance3D)
		var supports: int = 0
		for cradle: Node in cradles:
			var pad: AABB = _mesh_box(cradle as MeshInstance3D)
			if absf(pad.position.y-_mesh_box(center).end.y) > .022:
				return false
			if absf(pad.get_center().x-hull_box.get_center().x) < .02 					and pad.position.z > hull_box.position.z and pad.end.z < hull_box.end.z 					and absf(pad.end.y-hull_box.position.y) < .02:
				supports += 1
		if supports != 2:
			return false
	return true

func _mesh_box(mesh: MeshInstance3D) -> AABB:
	return mesh.global_transform * mesh.mesh.get_aabb()

func _check_upperworks(model: Node3D) -> bool:
	var bridge := model.get_node("Bridge and deckhouses")
	var stacks := model.get_node("Funnels and masts")
	var groups: Array[String] = ["TakaoMainWindows", "TakaoUpperWindows", "TakaoAftWindows"]
	for group: String in groups:
		var wall := bridge.get_node_or_null(group+" Enclosure") as MeshInstance3D
		var panes: Array[Node] = bridge.find_children(group+" Pane*", "MeshInstance3D", false, false)
		if wall == null or panes.size() < 13:
			return false
		var bounds: AABB = _mesh_box(wall)
		for node: Node in panes:
			var pane := node as MeshInstance3D
			var glass: AABB = _mesh_box(pane)
			if glass.position.y <= bounds.position.y or glass.end.y >= bounds.end.y:
				return false
			if not bounds.grow(.10).has_point(glass.get_center()):
				return false
	var seats: Array[Node] = stacks.find_children("TakaoMastPlatform*", "MeshInstance3D", false, false)
	if seats.size() != 2:
		return false
	var forward := stacks.get_node_or_null("TakaoForwardStack") as MeshInstance3D
	var aft := stacks.get_node_or_null("TakaoAfterStack") as MeshInstance3D
	if forward == null or aft == null:
		return false
	var f: AABB = _mesh_box(forward)
	var a: AABB = _mesh_box(aft)
	var body := bridge.get_node("Long center deckhouse") as MeshInstance3D
	var body_roof: float = _mesh_box(body).end.y
	return f.position.y < body_roof and a.position.y < body_roof and f.end.y > a.end.y and a.position.z-f.end.z > 4.0
