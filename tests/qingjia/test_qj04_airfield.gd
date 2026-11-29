extends SceneTree
const MOTION := preload("res://scripts/qingjia/qj04/runway_preview.gd")
const PREVIEW := preload("res://scenes/qingjia/qj04_island.tscn")
var failures: int = 0
var checks: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var map := PREVIEW.instantiate()
	root.add_child(map)
	var terrain: Dictionary = map.terrain
	var features: Dictionary = terrain.source.features
	var apron: Rect2 = _footprint(features.apron)
	var runway: Rect2 = _footprint(features.runway)
	var secondary: Rect2 = _footprint(features.secondary_runway)
	expect(runway.size.x > 1160. and secondary.size.x >= 900. and not runway.intersects(secondary),"Two distinct runway forms including expanded main")
	expect(apron.size.y > 68.,"Apron grew toward the runway, leaving hangars in place")
	for row: Dictionary in [features.runway, features.secondary_runway, features.apron]:
		var rect := _footprint(row)
		for i: int in range(0,21):
			for j: int in range(0,3):
				var pt := Vector3(rect.position.x+rect.size.x*i/20.,0.,rect.position.y+rect.size.y*j/2.)
				expect(TerrainQueries.land_data(terrain,pt) and absf(TerrainQueries.height_data(terrain,pt)-16.)<.24,"Pavement is on graded land")
	var main_contacts: int = 0
	var secondary_contacts: int = 0
	var apron_contacts: int = 0
	for route: Dictionary in features.taxiways:
		var from_ := Vector2(route.points_m[0][0],route.points_m[0][2])
		var end := Vector2(route.points_m[-1][0],route.points_m[-1][2])
		main_contacts += int(runway.has_point(from_) or runway.has_point(end))
		secondary_contacts += int(secondary.has_point(from_) or secondary.has_point(end))
		apron_contacts += int(apron.has_point(from_) or apron.has_point(end))
		for i: int in range(0,route.points_m.size()-1):
			var a := SimData.vec3(route.points_m[i])
			var b := SimData.vec3(route.points_m[i+1])
			var side := (b-a).normalized().cross(Vector3.UP)*float(route.width_m)*.5
			for fraction: float in [0.,.25,.5,.75,1.]:
				for n: float in [-1.,1.]:
					var pt := a.lerp(b,fraction)+side*n
					expect(TerrainQueries.land_data(terrain,pt) and absf(TerrainQueries.height_data(terrain,pt)-16.)<.24,"Taxi shoulders stay flush with graded land")
	expect(main_contacts>=5 and secondary_contacts>=3 and apron_contacts>=2,"Multiple taxiway links land on all three pavement groups")
	expect(map.island_view.statistics.airfield_runways==4 and map.island_view.statistics.airfield_taxiways==8,"Four runways and eight taxiways render.")
	expect(runway.get_center().distance_to(Vector2(-270,525))>350. and runway.size.x==1320.,"Paved airfield remains inland.")
	var main_rows: Array = [features.runway,features.secondary_runway]+features.cross_runways
	var fixed: Array[PackedVector2Array] = []
	var crossing_pairs: Array[String] = []
	for i: int in main_rows.size():
		var row: Dictionary = main_rows[i]
		var poly := _strip_polygon(row)
		expect(row.surface in ["concrete","gravel"],"Only concrete and crushed stone on the main runways.")
		expect(row.surface == ("concrete" if i < 2 else "gravel"),"Main pair is concrete; auxiliary pair is compacted gravel.")
		for j: int in fixed.size():
			if not Geometry2D.intersect_polygons(poly,fixed[j]).is_empty():
				crossing_pairs.append("%d:%d" % [j,i])
		fixed.append(poly)
		_check_graded(terrain,row,false)
	expect(crossing_pairs==["0:2"],"Only the north gravel strip and the north concrete main intersect.")
	var spur: Dictionary = features.taxiways.back()
	var spur_begin := SimData.vec3(spur.points_m.front())
	var spur_end := SimData.vec3(spur.points_m.back())
	expect(spur.id=="south_service_connector" and secondary.has_point(Vector2(spur_begin.x,spur_begin.z)) and Geometry2D.is_point_in_polygon(Vector2(spur_end.x,spur_end.z),fixed[3]),"South gravel joins the south main via a taxi connector without crossing another runway.")
	fixed.append(_strip_polygon(features.apron))
	var fields: Array = features.auxiliary_strips
	expect(fields.size()==5 and map.island_view.statistics.auxiliary_strips==5,"Five short perimeter strips render.")
	for row: Dictionary in fields:
		expect(absf(float(row.heading_deg))>20. and row.group=="perimeter","Peripheral strip must be diagonal: "+str(row.id))
		var poly := _strip_polygon(row,47.)
		var h := SimData.vec3(row.hangar.position_m)
		var a := SimData.vec3(row.lead_in.start_m)
		var b := SimData.vec3(row.lead_in.end_m)
		var axis := (Basis(Vector3.UP,-deg_to_rad(float(row.heading_deg)))*Vector3.RIGHT).normalized()
		expect(a.is_equal_approx(SimData.vec3(row.hangar.door_m)) and (h+axis*12.).distance_to(a)<.01 and (b-a).normalized().dot(axis)>.999 and Geometry2D.is_point_in_polygon(Vector2(b.x,b.z),_strip_polygon(row)), "Shed opens directly onto the rotated strip: "+str(row.id))
		for prior: PackedVector2Array in fixed:
			expect(Geometry2D.intersect_polygons(poly,prior).is_empty(),"Peripheral strips and access are clear: "+str(row.id))
		fixed.append(poly)
		_check_graded(terrain,row,true)
		expect(not terrain.solids.any(func(site: Dictionary)->bool: return Geometry2D.is_point_in_polygon(Vector2(site.center.x,site.center.z),poly)),"No site blocks the approach: "+str(row.id))
	_check_preview(map)
	print("QJ04_AIRFIELD checked=",checks," failures=",failures," routes=",features.taxiways.size())
	quit(0 if failures==0 else 1)

func _check_preview(map: Node) -> void:
	var demo: Node3D = map.runway_preview
	expect(not demo.visible,"Schematic motion is off in the default review view.")
	var idx: int = map.terrain.source.viewpoints.find_custom(func(row): return row.id=="airfield_demo")
	map.show_view(idx)
	expect(demo.visible and demo.readout.visible,"The review picker activates the motion and readout.")
	var start := MOTION.sample(3.0,demo.schedule)
	var after := MOTION.sample(7.25,demo.schedule)
	expect(start.states==["滑行","滑行","等交叉口"] and start.progress[2]==0.0,"Two main strips move independently, and the crossing marker waits.")
	expect(after.states==["已清空","滑行","滑行"] and after.progress[2]>0.0,"The crossing opens when A is clear, while B continues.")
	var initial: Vector3 = demo.markers[1].position
	demo.advance(7.25)
	expect(demo.markers[1].position.distance_to(initial)>10.0 and not demo.markers[2].position.is_equal_approx(demo.paths[2][0]),"Visible markers follow the same slots as the readout.")
	map.show_view(0)
	expect(not demo.visible and not demo.readout.visible,"Leaving the demo restores the static preview.")

func _strip_polygon(row: Dictionary,lead: float=0.) -> PackedVector2Array:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var yaw := Basis(Vector3.UP,-deg_to_rad(float(row.get("heading_deg",0.))))
	var out := PackedVector2Array()
	for q: Vector3 in [Vector3(-s.x*.5-lead,0,-s.z*.5),Vector3(-s.x*.5-lead,0,s.z*.5),Vector3(s.x*.5,0,s.z*.5),Vector3(s.x*.5,0,-s.z*.5)]:
		var v := p+yaw*q
		out.append(Vector2(v.x,v.z))
	return out

func _check_graded(chart: Dictionary,row: Dictionary,with_shed: bool) -> void:
	var center := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var yaw := Basis(Vector3.UP,-deg_to_rad(float(row.heading_deg)))
	for col: int in 14:
		for side: float in [-.45,0.,.45]:
			var p := center+yaw*Vector3(lerpf(-s.x*.5-(47. if with_shed else 0.),s.x*.5,float(col)/13.),0,s.z*side)
			var y := TerrainQueries.height_data(chart,p)
			expect(TerrainQueries.land_data(chart,p) and absf(y-16.)<.31,"Runway and apron are level near "+str(p)+": "+str(y))

func _footprint(row: Dictionary) -> Rect2:
	var center := Vector2(row.position_m[0],row.position_m[2])
	var extent := Vector2(row.size_m[0],row.size_m[2])
	return Rect2(center-extent*.5,extent)

func expect(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)
