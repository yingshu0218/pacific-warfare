extends SceneTree
const ENTRY := preload("res://scenes/qingjia/qj04_island.tscn")
var errors := 0
var checks := 0
func _initialize() -> void: call_deferred("_run")
func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		errors += 1
		push_error(label)
func _xz(p: Array) -> Vector3: return Vector3(p[0],0.,p[1])
func _run() -> void:
	var scene := ENTRY.instantiate()
	root.add_child(scene)
	var works: Node3D = scene.island_view.get_node("IsletCrossingsAndLandscapes")
	var chart: Dictionary = scene.terrain
	var rows: Array = chart.source.island_crossings
	check(works.displayed_crossings==2 and rows.size()==2,"Two near islands, not the isolated lantern islet")
	check(works.shore_detail>=92,"Rock and brush dressing populates the three islets")
	var seen := {}
	for row: Dictionary in rows:
		var id: String = row.id
		seen[row.island] = true
		var start := _xz(row.ends_xz[0])
		var end := _xz(row.ends_xz[1])
		check(TerrainQueries.land_data(chart,start) and TerrainQueries.land_data(chart,end),id+" has land at both anchors")
		check(_xz(row.main_path[-1])==start and _xz(row.island_path[0])==end and row.island_path[-1]==row.plaza,id+" trail meets bridge and overlook")
		var joined := false
		for road: Dictionary in chart.source.roads:
			for point: Array in road.points_m:
				if _xz(row.main_path[0]).distance_to(SimData.vec3(point))<.1: joined = true
		check(joined,id+" main approach reaches the existing foot-road network")
		var wet := 0
		var low_clearance := 0
		for i: int in range(101):
			var t := float(i)*.01
			var p: Vector3 = works.deck_point(row,t)
			if not TerrainQueries.land_data(chart,p):
				wet+=1
				if p.y<2.: low_clearance+=1
			else: check(p.y+.18>=TerrainQueries.height_data(chart,p),id+" deck not under shore ground")
		check(wet>75 and low_clearance==0,id+" timber deck actually spans the strait and stays above water")
		for path: Array in [row.main_path,row.island_path]:
			for i: int in range(1,path.size()):
				var a := _xz(path[i-1]);var b := _xz(path[i])
				var n := ceili(a.distance_to(b)/4.)
				for j: int in range(n+1):
					var p := a.lerp(b,float(j)/n)
					check(TerrainQueries.land_data(chart,p),id+" approach stays on land")
					if j>0:
						var last := a.lerp(b,float(j-1)/n)
						check(absf(TerrainQueries.height_data(chart,p)-TerrainQueries.height_data(chart,last))<p.distance_to(last)*.69,id+" hiking grade does not become a cliff")
	check(seen.has("north_skerry") and seen.has("south_islet") and not seen.has("lantern_islet"),"Only the two intended islets are joined")
	print("QJ04_ISLETS checks=",checks," failures=",errors," shore_details=",works.shore_detail)
	quit(0 if errors==0 else 1)
