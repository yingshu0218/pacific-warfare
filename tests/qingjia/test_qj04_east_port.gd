extends SceneTree

const PREVIEW := preload("res://scenes/qingjia/qj04_island.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)

func _run() -> void:
	var scene := PREVIEW.instantiate()
	root.add_child(scene)
	var chart: Dictionary = scene.terrain
	var source: Dictionary = chart.source
	var objects := {}
	for row: Dictionary in source.objects:
		objects[row.id] = row
	var county_link: Dictionary = source.roads[-1]
	var quay_names := ["south_cargo_quay","south_fleet_quay"]
	var points: Array = county_link.points_m
	_check(county_link.id == "south_terminal_road" and points[0] in source.roads.filter(func(r: Dictionary) -> bool: return r.id == "supply_lane")[0].points_m, "The new terminals join the town road network.")
	var outline_polygon := PackedVector2Array()
	var p_area := 0.
	var source_poly: Array = source.south_waterfront.profile_xz_m
	for i: int in source_poly.size():
		var a: Array = source_poly[i]
		var b: Array = source_poly[(i+1)%source_poly.size()]
		outline_polygon.append(Vector2(a[0],a[1]))
		p_area += (float(a[0])*b[1]-float(a[1])*b[0])*.5
	_check(absf(p_area)>65000. and not Geometry2D.triangulate_polygon(outline_polygon).is_empty(),"Unbroken custom waterfront has a large continuous platform")
	var basin: Dictionary = source.south_waterfront.slip
	var lane := float(source.south_waterfront.inner_lane_z_m)
	for x: float in [-190.,-92.,4.,90.,192.]:
		_check(Geometry2D.is_point_in_polygon(Vector2(x,lane),outline_polygon), "The central spine links both terminals")
	for z: float in [1091.,1102.,1115.,1130.]:
		var p := Vector3(3.,40.,z)
		_check(not Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),outline_polygon) and str(TerrainQueries.hit_data(chart,p,p-Vector3.UP*42.).get("surface",""))=="sea", "The inset slip is open water.")
	_check(float(basin.right_m)-float(basin.left_m)>60., "The water slip separates terminal fronts.")
	var area := 0.
	for id: String in quay_names:
		var row: Dictionary = objects[id]
		var p := SimData.vec3(row.position_m)
		var s := SimData.vec3(row.size_m)
		var rect := Rect2(Vector2(p.x-s.x*.5,p.z-s.z*.5),Vector2(s.x,s.z))
		area += rect.get_area()
		_check(s.x>=200. and p.z>1000., "Main terminal relocated to a full-length south coast front: "+id)
		_check(points.any(func(v: Array) -> bool: return v[0]>=rect.position.x and v[0]<=rect.end.x and is_equal_approx(float(v[2]), lane)), "South access road serves "+id)
		_check(TerrainQueries.land_data(chart, p-Vector3.BACK*(s.z*.5-2.)), "Port deck contacts land.")
		for x: float in [-.45,-.25,0.,.25,.45]:
			var sample := Vector3(p.x+s.x*x,p.y+s.y+4.,p.z+s.z*.5-2.)
			var hit := TerrainQueries.hit_data(chart,sample,sample-Vector3.UP*10.,true)
			_check(str(hit.get("target_id",""))==id, "Continuous terminal wall and deck: "+id)
			_check(not TerrainQueries.land_data(chart, sample+Vector3.BACK*12.), "Terminal faces clear water: "+id)

	var apron_area := 0.
	for yard: Dictionary in source.concrete_yards:
		if not str(yard.id).begins_with("south_"):
			continue
		var outline: Array = yard.points_xz_m
		for i: int in outline.size():
			var a: Array = outline[i]
			var b: Array = outline[(i+1)%outline.size()]
			apron_area += (a[0]*b[1]-b[0]*a[1])*.5
			_check(TerrainQueries.land_data(chart, Vector3(a[0],0.,a[1])), "Paved yard edge must be on land.")
		_check(scene.island_view.statistics.concrete_yards.get(yard.id,0)>300,"Extended concrete is rendered in panels.")
	_check(absf(apron_area)>53000.,"South port has a large continuous backland apron, excluding the two seawalls.")
	for x: float in [-205.,-148.,-84.,-22.,12.,62.,116.,172.,224.]:
		for z: float in [944.,975.,1005.]:
			_check(absf(TerrainQueries.height_data(chart,Vector3(x,0.,z))-5.72)<.65,"South port backland stays close to quay deck height.")
	_check(not objects.has("east_reclamation") and not objects.has("outer_service_apron") and not objects.has("outer_mooring"), "Old industrial platforms must not remain in east bay.")
	var east: Array[Dictionary] = scene.island_view.shore_berth_sections()
	var length_m: float = scene.island_view.statistics.east_landing_length_m
	_check(east.size()==2 and length_m>40. and length_m<65., "East bay is a small landing instead of the main port.")
	for station: Dictionary in east:
		_check(TerrainQueries.land_data(chart,station.land) and not TerrainQueries.land_data(chart,station.sea), "East landing straddles the shore.")
	_check(objects.has("east_landing_float") and objects.east_landing_float.size_m[0]<50., "Short timber float belongs to the small east pier.")
	for sample: Vector3 in [Vector3(1220,40,190),Vector3(1290,40,240),Vector3(1358,40,326)]:
		var hit := TerrainQueries.hit_data(chart,sample,sample-Vector3.UP*40.5,true)
		_check(str(hit.get("target_id","")) not in ["east_reclamation","outer_service_apron","outer_mooring","service_pier"], "Former apron and long service pier are gone.")
	_check(scene.island_view.has_node("QJ04_SouthPort") and scene.island_view.has_node("QJ04_EastLanding"), "Independent visual batches for both harbors.")
	_check(source.viewpoints.any(func(v: Dictionary) -> bool: return v.id == "harbor_relocation"), "Two-port overview is selectable.")
	print("QJ04_PORTS checks=",checks," failures=",failures," main deck m2=",area," east landing m=",length_m)
	quit(0 if failures==0 else 1)
