extends SceneTree
const PREVIEW := preload("res://scenes/qingjia/qj04_island.tscn")
const TARGET_MAIN_AREA_M2 := 36552000.0
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var map := PREVIEW.instantiate()
	root.add_child(map)
	var chart: Dictionary = map.terrain
	var source: Dictionary = chart.source
	for p: Vector3 in [Vector3(-900,0,941),Vector3(-1150,0,1010),Vector3(-1560,0,1130)]:
		var h := TerrainQueries.height_data(chart,p)
		expect(TerrainQueries.land_data(chart,p) and h>3. and h<24.,"West shore is now a continuous lowland strip.")
	expect(not TerrainQueries.land_data(chart,Vector3(-650,0,1200)),"The south islet channel remains open.")
	var double_signed_area_m2 := 0.0 # Horizontal polygon, not the area of the terrain triangles.
	var coastline: Array = chart.islands[0].outline
	for i: int in coastline.size():
		var a: Vector3 = coastline[i]
		var b: Vector3 = coastline[(i+1)%coastline.size()]
		double_signed_area_m2 += a.x*b.z-b.x*a.z
	expect(absf(absf(double_signed_area_m2)*.5-TARGET_MAIN_AREA_M2)<100.,"Main island horizontal land area stays within 100 m² of 36.552 km²")
	for island: Dictionary in chart.islands.slice(1):
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		for p: Vector3 in coastline: a.append(Vector2(p.x,p.z))
		for p: Vector3 in island.outline: b.append(Vector2(p.x,p.z))
		expect(Geometry2D.intersect_polygons(a,b).is_empty(),"Satellite island stays separate: "+island.id)
	expect(TerrainQueries.land_data(chart,Vector3(-5200,0,-1100)) and TerrainQueries.height_data(chart,Vector3(-5200,0,-1100))>300., "The far-west interior has real elevated terrain")
	expect(TerrainQueries.land_data(chart,Vector3(-4900,0,475)) and TerrainQueries.height_data(chart,Vector3(-4900,0,475))<315., "A lower western belt separates the ridges")
	expect(map.island_view.statistics.west_woods_trees>450 and map.island_view.has_node("QJ04_WestForest"), "Wooded far-west terrain is rendered")
	var seen := {}
	var remaining: Array = source.roads.duplicate()
	var first: Dictionary = remaining.pop_front()
	for row: Array in first.points_m:
		seen[SimData.vec3(row)] = true
	var changed := true
	while changed:
		changed = false
		for i: int in range(remaining.size()-1,-1,-1):
			var road: Dictionary = remaining[i]
			if not road.points_m.any(func(p:Array)->bool: return seen.has(SimData.vec3(p))):
				continue
			remaining.remove_at(i)
			changed = true
			for p: Array in road.points_m:
				seen[SimData.vec3(p)] = true
	expect(chart.islands.size()==4 and source.roads.size()==25 and remaining.is_empty(),"All 25 paths connect within the main island network")
	var facades := {}
	for obj: Dictionary in source.objects:
		if not obj.has("frontage_m"): continue
		var at := SimData.vec3(obj.position_m)
		var facing := Basis(Vector3.UP,obj.heading_rad)*Vector3.BACK
		var off := SimData.vec3(obj.frontage_m) - at
		off.y = 0.
		expect(facing.dot(off.normalized())>.995,"Facade faces street: " + obj.id)
		expect(TerrainQueries.land_data(chart,at) and TerrainQueries.land_data(chart,SimData.vec3(obj.frontage_m)), "Street parcel on main island")
		facades[roundi(rad_to_deg(obj.heading_rad))]=true
	expect(facades.size()>=16 and map.island_view.statistics.frontage_houses==124,"Streets do not all share a building orientation")
	var infill: Array = source.objects.filter(func(o: Dictionary)->bool: return o.get("infill",false))
	expect(infill.size()==40 and map.island_view.statistics.infill_houses==40,"Forty street-facing infill homes in addition to the original 84")
	var districts := {}
	for obj: Dictionary in infill:
		var house := _lot_outline(obj)
		var valid := true
		for other: Dictionary in source.objects:
			if other.id != obj.id and not Geometry2D.intersect_polygons(house,_lot_outline(other)).is_empty():
				valid = false
				break
		expect(valid,"Added home roof does not overlap neighboring structure: "+obj.id)
		for road: Dictionary in source.roads:
			if str(obj.id).begins_with("civil_infill_"+str(road.id)+"_"):
				districts[road.id] = true
			for i: int in road.points_m.size()-1:
				var start := Vector2(road.points_m[i][0],road.points_m[i][2])
				var end := Vector2(road.points_m[i+1][0],road.points_m[i+1][2])
				var across := (end-start).normalized().orthogonal()*float(road.width_m)*.5
				var ribbon := PackedVector2Array([start-across,start+across,end+across,end-across])
				if not Geometry2D.intersect_polygons(house,ribbon).is_empty():
					valid = false
		expect(valid,"Added home roof leaves walkable road width intact: "+obj.id)
	expect(districts.size()>=6,"Infill appears in several connected street clusters")
	var yards: Dictionary = map.island_view.statistics.concrete_yards
	expect(yards.size()==4,"Four separate usage-driven concrete yards")
	for row: Dictionary in source.concrete_yards:
		expect(int(yards.get(row.id,0))>40,"Concrete yard is surfaced in terrain-following panels: "+row.id)
		for corner: Array in row.points_xz_m:
			expect(TerrainQueries.land_data(chart,Vector3(corner[0],0,corner[1])),"Concrete boundary stays on land: "+row.id)
	var paving: MeshInstance3D = map.island_view.get_node("QJ04_ConcreteYards")
	expect(paving.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and paving.mesh.get_surface_count()==1,"Paving is one non-shadowing visual mesh")
	for id: String in ["shrine_honden","shrine_haiden","shrine_office","shrine_store",
			"upland_weather","upland_keeper","upland_water_house","upland_rest",
			"south_cargo_quay","south_cargo_annex","hospital_main","fire_station","supply_store"]:
		expect(chart.solids.any(func(v:Dictionary)->bool: return v.id==id),"Compiled chart contains "+id)
	expect(map.island_view.statistics.canvas_tents == 8,"Eight individually shaped canvas tents")
	expect(map.island_view.statistics.small_support == 3,"Three support cottages")
	expect(map.island_view.statistics.traditional_halls == 3,"Three larger timber/tile halls")
	for row: Dictionary in source.objects:
		var style := str(row.get("style",""))
		if style not in ["canvas_tent","camp_one","camp_two","wood_hall"]:
			continue
		var at := SimData.vec3(row.position_m)
		expect(TerrainQueries.land_data(chart,at),"Campus scenery stands on main-island terrain: "+row.id)
		expect(TerrainQueries.height_data(chart,at) <= at.y+.15, "Campus footing sits at terrain grade: "+row.id)
		if style == "wood_hall":
			expect(float(row.visual_size_m[0]) >= 21.0,"Traditional larger building is distinguishable")
	var port := TerrainQueries.hit_data(chart,Vector3(-120,30,1128),Vector3(-120,-5,1128),true)
	expect(str(port.get("target_id",""))=="south_cargo_quay" and float(port.position_m.y)>5.,"Concrete extension is a contiguous solid surface")
	var props: Node3D = map.island_view.get_node("StaticCoastalScenery")
	expect(props.get_child_count()==2 and props.find_children("*","CollisionObject3D",true,false).is_empty(),"Two non-interactive shore exhibits")
	for i: int in range(source.viewpoints.size()):
		map.show_view(i)
		expect(map.camera.position.y>TerrainQueries.height_data(chart,map.camera.position,true)+.3,"Observation camera stays above terrain")
	print("QJ04_ISLAND checked=",checks," failures=",failures," roads=",source.roads.size()," facades=",facades.size()," houses=",map.island_view.statistics.frontage_houses)
	quit(0 if failures==0 else 1)

func _lot_outline(obj: Dictionary) -> PackedVector2Array:
	var at := Vector2(obj.position_m[0],obj.position_m[2])
	var size: Array = obj.get("visual_size_m",obj.size_m)
	var bx := float(size[0])*.56
	var bz := float(size[2])*.60
	var yaw := -float(obj.get("heading_rad",0.))
	var outline := PackedVector2Array()
	for p: Vector2 in [Vector2(-bx,-bz),Vector2(bx,-bz),Vector2(bx,bz),Vector2(-bx,bz)]:
		outline.append(at+p.rotated(yaw))
	return outline

func expect(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)
