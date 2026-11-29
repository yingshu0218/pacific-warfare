extends SceneTree
const ZONES := preload("res://scripts/qingjia/qj04/zones_view.gd")
var checked := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func check(ok: bool,label: String) -> void:
	checked += 1
	if not ok:
		failures += 1
		push_error(label)
func _point(a: Array) -> Vector3:
	return Vector3(a[0],0,a[1])
func _run() -> void:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/qj04_island.json"))
	var chart := TerrainQueries.compile(source)
	var zones := ZONES.new()
	root.add_child(zones)
	zones.build(chart)
	var plan: Dictionary = zones.layout
	var art_nodes := zones.find_children("*","MeshInstance3D",true,false)
	check(art_nodes.size()>200,"Zoning is active scene geometry")
	check(zones.find_children("*","CollisionObject3D",true,false).is_empty(),"Scenery is separate from simulation")
	check(zones.get_node_or_null("HarborBreakwater/SouthHarborLighthouse")!=null,"Lighthouse is on the breakwater")
	var anchors: Array[Vector3] = []
	for group: Dictionary in plan.hamlets:
		var origin := _point(group.origin_xz)
		var access := _point(group.access_xz)
		check(source.roads.any(func(r: Dictionary) -> bool: return r.points_m.any(func(q: Array) -> bool: return SimData.vec3(q).is_equal_approx(access))),"Hamlet joins an existing town route")
		for house: Array in group.cottages:
			var at := origin+Vector3(house[0],0,house[1])
			anchors.append(at)
			check(Vector2(at.x-plan.central_town.center_xz[0],at.z-plan.central_town.center_xz[1]).length()>270.,"Hamlets are detached from central district")
			check(not chart.solids.any(func(s: Dictionary)->bool: return absf(at.x-s.center.x)<s.half.x+5. and absf(at.z-s.center.z)<s.half.z+6.),"Hamlet lot does not clip existing structures: "+str(at))
	for row: Array in plan.camp.stores:
		anchors.append(_point(row))
	for key: String in ["lookout_xz","weather_xz","shelter_xz"]:
		var at := _point(plan.uplands[key])
		check(TerrainQueries.height_data(chart,at)>55.,"Upland site actually on a ridge: "+key)
		anchors.append(at)
	for at: Vector3 in anchors:
		check(TerrainQueries.land_data(chart,at),"Scenic lot on dry ground: "+str(at))
		check(not (at.x < 220. and at.z>-270. and at.z<720.),"Scenic zones do not occupy the main airfield: "+str(at))
	var wall: Array = plan.breakwater.centerline_xz
	check(TerrainQueries.land_data(chart,_point(wall[0])),"Breakwater ties to existing shore")
	for i in range(2,wall.size()):
		check(not TerrainQueries.land_data(chart,_point(wall[i])),"Breakwater face runs in open water")
		check(wall[i][0] < -360.,"Breakwater is outside working harbor quay")
	print("QJ04_ZONES checks=",checked," failures=",failures," meshes=",art_nodes.size())
	quit(0 if failures==0 else 1)
