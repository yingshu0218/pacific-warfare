extends SceneTree
const PREVIEW := preload("res://scenes/qingjia/qj04_island.tscn")
const CLUSTERS := preload("res://scripts/qingjia/qj04/scenic_clusters.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(reason)

func _rect(center: Vector3, half: Vector2, yaw: float) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for corner: Vector2 in [-half,Vector2(half.x,-half.y),half,Vector2(-half.x,half.y)]:
		polygon.append(Vector2(center.x,center.z)+corner.rotated(-yaw))
	return polygon

func _run() -> void:
	var scene := PREVIEW.instantiate()
	root.add_child(scene)
	var terrain: Dictionary = scene.terrain
	var rows: Array = terrain.source.scenic_clusters
	var group: Node = scene.island_view.get_node("ScenicAATableaux")
	var sizes := {}
	var count := {"airport":0, "fleet_quay":0, "outskirts":0}
	var structures: Array = terrain.source.objects.duplicate()
	for row: Dictionary in [terrain.source.features.runway,terrain.source.features.secondary_runway,terrain.source.features.apron]+terrain.source.features.cross_runways+terrain.source.features.auxiliary_strips:
		var item := row.duplicate()
		item.yaw_rad = -deg_to_rad(float(row.get("heading_deg",0)))
		structures.append(item)
	var routes: Array = terrain.source.roads+terrain.source.features.taxiways
	_check(group.get_child_count()==rows.size(),"Each authored tableau appears once")
	for row: Dictionary in rows:
		var id: String = row.id
		count[row.district] += 1
		var p := SimData.vec3(row.position_m)
		var yaw: float = row.yaw_rad
		var basis := Basis(Vector3.UP,yaw)
		var polygon := _rect(p,Vector2(9.4,6.3),yaw)
		for corner: Vector2 in polygon:
			_check(TerrainQueries.land_data(terrain,Vector3(corner.x,0,corner.y)),id+" footprint above land")
		var range_y := CLUSTERS.height_range(terrain,p,basis)
		_check(range_y.y-range_y.x<1.5,id+" foundation avoids steep steps")
		var node := group.get_node(id) as Node3D
		_check(is_equal_approx(node.position.y,range_y.y+.035),id+" rests on sampled grade")
		_check(node.get_child_count()>=7,id+" rendered material batches")
		_check(node.get_meta("scenic_asset_id")==("navy_96" if row.district=="fleet_quay" else "army_98"),id+" uses the correct existing service exterior")
		_check(node.get_meta("scenic_bag_style")==("individual" if row.district=="outskirts" else "connected"),id+" uses the authored sandbag silhouette")
		_check(node.get_meta("scenic_piece_count")==int(row.display_count),id+" scene carries its prescribed number of silhouettes")
		sizes[int(row.display_count)]=true
		_check(int(row.display_count)<=2 or node.get_meta("scenic_hub_propped"),id+" expanded tableau has central props")
		var only_meshes := true
		for child: Node in node.get_children():
			only_meshes = only_meshes and child is MeshInstance3D and child.get_child_count()==0
		_check(only_meshes,id+" contains meshes only, no functional or collision children")
		for other: Dictionary in structures:
			var c := SimData.vec3(other.position_m)
			var size := SimData.vec3(other.get("visual_size_m",other.size_m))
			var footprint := _rect(c,Vector2(size.x,size.z)*.5,float(other.get("yaw_rad",other.get("heading_rad",0))))
			_check(Geometry2D.intersect_polygons(footprint,polygon).is_empty(),id+" clear of structures and pavement: "+str(other.get("id","runway")))
		for route: Dictionary in routes:
			for i: int in range(1,route.points_m.size()):
				var first := SimData.vec3(route.points_m[i-1])
				var next := SimData.vec3(route.points_m[i])
				var a := Vector2(first.x,first.z)
				var b := Vector2(next.x,next.z)
				var n := (b-a).orthogonal().normalized()*float(route.width_m)*.5
				var strip := PackedVector2Array([a-n,a+n,b+n,b-n])
				_check(Geometry2D.intersect_polygons(strip,polygon).is_empty(),id+" clear of "+route.id)
	_check(sizes.has(2) and sizes.has(3) and sizes.has(4),"Double, triple and quadruple tableaux remain distinctly authored")
	_check(count=={"airport":3,"fleet_quay":2,"outskirts":1},"Readability hierarchy is retained across the three districts")
	_check(terrain.source.deployment_sites.is_empty(),"No combat deployment was added to the scenic map")
	print("QJ04_SCENIC_CLUSTERS checks=",checks," failures=",failures," props=",group.get_child_count())
	quit(0 if failures==0 else 1)
