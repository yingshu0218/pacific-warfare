extends SceneTree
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
	expect(map.island_view.statistics.airfield_runways==2 and map.island_view.statistics.airfield_taxiways==7,"Expanded geometry is rendered by the actual QJ04 scene")
	expect(Vector2(runway.get_center().x,runway.get_center().y).distance_to(Vector2(-270,525))>350. and runway.size.x==1320.,"Paved airfield moved inland as a unit without resizing.")
	var fields: Array = features.auxiliary_strips
	expect(fields.size()==5 and map.island_view.statistics.auxiliary_strips==5,"Five short strips render alongside the two paved runways.")
	var remote_count := 0
	var prior := [runway,secondary,apron]
	for field: Dictionary in fields:
		remote_count += int(field.group=="outfield")
		var rect := _footprint(field)
		var h := SimData.vec3(field.hangar.position_m)
		var a := SimData.vec3(field.lead_in.start_m)
		var b := SimData.vec3(field.lead_in.end_m)
		expect(a.is_equal_approx(SimData.vec3(field.hangar.door_m)) and absf(a.z-h.z)<.01 and absf(b.z-a.z)<.01 and rect.has_point(Vector2(b.x,b.z)), "Shed opens directly onto its own short runway: "+str(field.id))
		var corridor := Rect2(Vector2(h.x-12.,rect.position.y),Vector2(rect.end.x-h.x+12.,rect.size.y))
		for other: Rect2 in prior:
			expect(not corridor.intersects(other), "Access and strip do not cross another strip: "+str(field.id))
		prior.append(corridor)
		for col: int in 12:
			for side: float in [-.45,0.,.45]:
				var p := Vector3(lerpf(corridor.position.x,corridor.end.x,float(col)/11.),0,rect.get_center().y+side*rect.size.y)
				expect(TerrainQueries.land_data(terrain,p) and absf(TerrainQueries.height_data(terrain,p)-16.)<.25, "Loaded runway and lead-in grade: "+str(field.id)+" at "+str(p))
		expect(not terrain.solids.any(func(site: Dictionary)->bool: return corridor.grow(3.).has_point(Vector2(site.center.x,site.center.z))),"No map object blocks the hangar-to-strip corridor.")
	expect(remote_count==3,"Three stand-alone field strips beyond the airport.")
	print("QJ04_AIRFIELD checked=",checks," failures=",failures," routes=",features.taxiways.size())
	quit(0 if failures==0 else 1)

func _footprint(row: Dictionary) -> Rect2:
	var center := Vector2(row.position_m[0],row.position_m[2])
	var extent := Vector2(row.size_m[0],row.size_m[2])
	return Rect2(center-extent*.5,extent)

func expect(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)
