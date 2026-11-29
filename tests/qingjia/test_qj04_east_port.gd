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
	var source: Dictionary = scene.terrain.source
	var objects := {}
	for row: Dictionary in source.objects:
		objects[row.id] = row
	var inner: Dictionary = objects.east_reclamation
	var apron: Dictionary = objects.outer_service_apron
	var face: float = apron.position_m[0]+apron.size_m[0]*.5-.7
	var deck: float = apron.position_m[1]+apron.size_m[1]
	var total: float = inner.size_m[0]*inner.size_m[2]+apron.size_m[0]*apron.size_m[2]
	_check(total>=54000., "Concrete cargo footprint was not expanded.")
	_check(is_equal_approx(apron.position_m[0]-apron.size_m[0]*.5,inner.position_m[0]+inner.size_m[0]*.5), "Apron and reclamation are not connected.")
	_check(apron.size_m[2]>=200., "Expected a continuous longer cargo edge.")
	var shore_berth: Array[Dictionary] = scene.island_view.shore_berth_sections()
	var length_m: float = scene.island_view.statistics.east_shore_berth_m
	_check(shore_berth.size()>=5 and length_m>350., "The long quay is continuous along the coast.")
	_check(not objects.has("quay_extension_n") and not scene.terrain.solids.any(func(v: Dictionary)->bool: return v.id=="quay_extension_n"), "The former straight pier is still in the scene.")
	var outline: Array = source.islands[0].outline_m
	for row: Dictionary in shore_berth:
		var shore: Vector3 = row.shore
		var inland: Vector3 = row.land
		var outside: Vector3 = row.sea
		_check(outline.any(func(v: Array)->bool: return SimData.vec3(v).is_equal_approx(shore)), "Berth station is not on island outline.")
		_check(TerrainQueries.land_data(scene.terrain,inland) and not TerrainQueries.land_data(scene.terrain,outside), "Section must straddle the coast.")
		_check(Vector2(outside.x-shore.x,outside.z-shore.z).length()<=25.0, "Seaward edge deviates too far from the shore.")
		_check(inland.y>TerrainQueries.height_data(scene.terrain,inland) and outside.y>0., "Berth is submerged or its inland edge fails to meet the graded shore.")
	var last: Vector3 = shore_berth[-1].sea
	var cargo_rect := Rect2(Vector2(inner.position_m[0]-inner.size_m[0]*.5,inner.position_m[2]-inner.size_m[2]*.5),Vector2(inner.size_m[0],inner.size_m[2]))
	_check(cargo_rect.has_point(Vector2(last.x,last.z)), "Coast berth does not reach the cargo-side terminal footprint.")
	for z: int in range(107,304,8):
		var sample := Vector3(face,deck+4.,z)
		var hit := TerrainQueries.hit_data(scene.terrain,sample,sample-Vector3.UP*10.,true)
		_check(str(hit.get("target_id",""))==apron.id and absf(hit.position_m.y-deck)<.03, "The new face is inconsistent at z="+str(z))
	_check(scene.island_view.has_node("QJ04_EastPort_Berths"),"Expanded detail geometry is absent.")
	print("QJ04_EAST_PORT ",checks," checks; ",failures," failures; apron ",total," m2; cargo face ",apron.size_m[2]," m; shoreline berth ",length_m," m")
	quit(0 if failures==0 else 1)
