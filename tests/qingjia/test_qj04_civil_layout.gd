extends SceneTree
const MAP := "res://data/maps/qj04_island.json"
const ZONES := "res://data/maps/qj04_zones.json"
const AREA_TOLERANCE_M2 := .20
var checked := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, reason: String) -> void:
	checked += 1
	if not ok:
		failures += 1
		push_error(reason)
func _xz(p: Array) -> Vector2: return Vector2(p[0],p[2])
func _v2(p: Array) -> Vector2: return Vector2(p[0],p[1])
func _v3(p: Vector2) -> Vector3: return Vector3(p.x,0,p.y)
func _lot(p: Vector2, size: Vector2, yaw: float) -> PackedVector2Array:
	var h := size*.5
	var shape := PackedVector2Array()
	for k: Vector2 in [Vector2(-h.x,-h.y),Vector2(h.x,-h.y),Vector2(h.x,h.y),Vector2(-h.x,h.y)]:
		shape.append(p+k.rotated(-yaw))
	return shape
func _bbox(shape: PackedVector2Array) -> Rect2:
	var r := Rect2(shape[0],Vector2.ZERO)
	for p: Vector2 in shape:
		r = r.expand(p)
	return r
func _area(poly: PackedVector2Array) -> float:
	var sum := 0.
	for i: int in poly.size():
		sum += poly[i].cross(poly[(i+1)%poly.size()])
	return absf(sum*.5)
func _overlaps(a: Dictionary,b: Dictionary) -> bool:
	if not (a.bounds as Rect2).intersects(b.bounds as Rect2):
		return false
	for p: PackedVector2Array in Geometry2D.intersect_polygons(a.shape,b.shape):
		if _area(p)>AREA_TOLERANCE_M2:
			return true
	return false
func _row(id: String,shape: PackedVector2Array) -> Dictionary:
	return {"id":id,"shape":shape,"bounds":_bbox(shape)}
func _run() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP))
	var z: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ZONES))
	var terrain := TerrainQueries.compile(d)
	var roads := {}
	var segment_shapes: Array[Dictionary] = []
	for r: Dictionary in d.roads:
		var points: Array = r.points_m
		for i: int in points.size():
			var node := _xz(points[i])
			if not roads.has(node):
				roads[node] = []
			if i==0:
				continue
			var prev := _xz(points[i-1])
			roads[prev].append(node)
			roads[node].append(prev)
			var length := prev.distance_to(node)
			var normal := (node-prev).orthogonal().normalized()*float(r.width_m)*.5
			var ribbon := PackedVector2Array([prev-normal,prev+normal,node+normal,node-normal])
			segment_shapes.append(_row(r.id,ribbon))
			for j: int in range(ceili(length/12.)+1):
				var sample := prev.lerp(node,float(j)/ceili(length/12.))
				_check(TerrainQueries.land_data(terrain,_v3(sample)),"Road center supported by island land: "+r.id+" at "+str(sample))
	var visited := {}
	var todo: Array = [roads.keys()[0]]
	while not todo.is_empty():
		var k: Vector2 = todo.pop_back()
		if visited.has(k):
			continue
		visited[k] = true
		todo.append_array(roads[k])
	_check(visited.size()==roads.size(),"All authored roads and hamlet routes share one network")
	var lots: Array[Dictionary] = []
	var industry := 0
	for o: Dictionary in d.objects:
		if str(o.kind) not in ["house","warehouse"]:
			continue
		var s: Array = o.get("visual_size_m",o.size_m)
		var shape := _lot(_xz(o.position_m),Vector2(s[0],s[2]),float(o.get("heading_rad",0.)))
		lots.append(_row(o.id,shape))
		for p: Vector2 in shape:
			_check(TerrainQueries.land_data(terrain,_v3(p)),"Building footprint on land: "+str(o.id))
		if o.has("access_m"):
			industry += 1
			var access := _xz(o.access_m)
			var road_match := roads.has(access)
			if not road_match:
				for road: Dictionary in segment_shapes:
					if Geometry2D.is_point_in_polygon(access,road.shape):
						road_match = true
						break
			_check(road_match and TerrainQueries.land_data(terrain,_v3(access)),"Industry access ties to a roadway: "+str(o.id))
	_check(industry==6,"Three port industry buildings and three local frontage workshops")
	for hamlet: Dictionary in z.hamlets:
		_check(roads.has(_v2(hamlet.access_xz)) and roads.has(_v2(hamlet.trail[-1])),"Hamlet road endpoints are integrated")
		for i: int in hamlet.cottages.size():
			var cottage: Array = hamlet.cottages[i]
			lots.append(_row(hamlet.id+str(i),_lot(_v2(hamlet.origin_xz)+_v2(cottage),Vector2(7.,9.),float(cottage[2]))))
	for i: int in z.camp.stores.size():
		var store: Array = z.camp.stores[i]
		lots.append(_row("CampScenicStore"+str(i),_lot(_v2(store),Vector2(9.5,6.),float(store[2]))))
	for i: int in lots.size():
		var lot := lots[i]
		for road: Dictionary in segment_shapes:
			_check(not _overlaps(lot,road),"Road overlaps building "+str(lot.id)+" against "+str(road.id))
		for j: int in range(i+1,lots.size()):
			_check(not _overlaps(lot,lots[j]),"Two building footprints overlap: "+str(lot.id)+" and "+str(lots[j].id))
	print("QJ04_CIVIL_LAYOUT checks=",checked," failures=",failures," buildings=",lots.size()," roads=",d.roads.size()," road_segments=",segment_shapes.size()," linked_nodes=",visited.size())
	quit(0 if failures==0 else 1)
