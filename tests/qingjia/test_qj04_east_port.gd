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
	var pier: Dictionary = objects.quay_extension_n
	var face: float = apron.position_m[0]+apron.size_m[0]*.5-.7
	var deck: float = apron.position_m[1]+apron.size_m[1]
	var total: float = inner.size_m[0]*inner.size_m[2]+apron.size_m[0]*apron.size_m[2]
	_check(total>=54000., "Concrete cargo footprint was not expanded.")
	_check(is_equal_approx(apron.position_m[0]-apron.size_m[0]*.5,inner.position_m[0]+inner.size_m[0]*.5), "Apron and reclamation are not connected.")
	_check(apron.size_m[2]>=200., "Expected a continuous longer cargo edge.")
	_check(pier.size_m[0]>=338., "Expected a longer northern pier.")
	_check(apron.position_m[2]-apron.size_m[2]*.5>pier.position_m[2]+pier.size_m[2]*.5, "North pier obstructs the cargo waterline.")
	for z: int in range(107,304,8):
		var sample := Vector3(face,deck+4.,z)
		var hit := TerrainQueries.hit_data(scene.terrain,sample,sample-Vector3.UP*10.,true)
		_check(str(hit.get("target_id",""))==apron.id and absf(hit.position_m.y-deck)<.03, "The new face is inconsistent at z="+str(z))
	_check(scene.island_view.has_node("QJ04_EastPort_Berths"),"Expanded detail geometry is absent.")
	print("QJ04_EAST_PORT ",checks," checks; ",failures," failures; apron ",total," m2; cargo face ",apron.size_m[2]," m; north pier ",pier.size_m[0]," m")
	quit(0 if failures==0 else 1)
