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

func _ready() -> void:
	super._ready()
	_place_inert_deck_silhouettes()

func _place_inert_deck_silhouettes() -> void:
	# The near-period imagery is a shape reference, not an equipment inventory.
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/light_cruiser_triple_display.tscn")
	_group = _layer("ArchiveDeckDisplays")
	var slots: Array[Vector2] = [Vector2(-56.5,.23),Vector2(32.4,1.98),Vector2(58.5,.23)]
	var hatches := get_node("WeatherFittings")
	for i: int in range(slots.size()):
		var z := slots[i].x
		var rise := slots[i].y
		var y := _deck_height(z)
		var base := _pipe("Display pedestal",Vector3(0., y+(rise-.24)*.5,z),
			rise+.24,2.38,2.39,1.,_steel)
		base.name = "Pedestal%d" % i
		var art := scene.instantiate() as Node3D
		art.name = "StaticHullFitting%d" % i
		art.position = Vector3(0., y+rise, z)
		if i >= 1:
			art.rotation.y = PI
		_group.add_child(art)
		for c: Node in hatches.get_children():
			if c is MeshInstance3D and str(c.name).to_lower().contains("hatch") and absf(c.position.z - z)<3.8:
				hatches.remove_child(c)
				c.queue_free()
