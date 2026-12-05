extends "res://scenes/ships/de_archive_batch3/german_cruiser_escort_display.gd"
## Visible amidships silhouette in FHM-214703, without reconstructing the obscured ends.

func _build_nuernberg() -> void:
	super._build_nuernberg()
	_group = _layer("CopenhagenVisibleCenter")
	var cap := get_node("Funnels/Wide low single funnel cap") as MeshInstance3D
	var p := cap.position - Vector3.UP * .81 + Vector3(0.,0.,.62)
	_octagon("Funnel lookout rim", p, 8.47, .39, 10.1, 1.32, _upper)
	_bridge_rail(p + Vector3.UP * .02, Vector3(8.47,.39,10.1), .15)
	var casing := get_node("Funnels/Wide low single funnel casing") as MeshInstance3D
	var foot := Vector3(0., casing.position.y - 4.92, 4.6)
	_octagon("Signal mast adjacent base", foot + Vector3(0., .41, 0.),
		3.55, .88, 4.43, .60, _steel, .90)
	_mast_braces(foot + Vector3.UP * .72, 10.6, 1.30, .49, .16)
	var wing := get_node("Bridge/Stepped navigation bridge platform") as MeshInstance3D
	var wp := wing.position
	for side: float in [-1.,1.]:
		var inner := wp + Vector3(side * 3.80, -1.78, -.60)
		var outer := wp + Vector3(side * 5.08, -.14, -2.40)
		_spar("Lower bridge outboard support", inner, outer, .23, _steel)
