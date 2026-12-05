extends "res://scenes/ships/de_archive_batch3/german_cruiser_escort_display.gd"
## Repositions only visible silhouette landmarks using NH 80983 (oblique, not a plan).

func _build_koeln() -> void:
	_group = _layer("Deckhouses")
	var front: float = _deckhouse("Forward deckhouse", -23.55, Vector3(10.3, 2.78, 40.1))
	var rear: float = _deckhouse("After funnel deckhouse", 2.35, Vector3(9.8, 2.32, 18.1))
	_group = _layer("Bridge")
	_tower("Koeln compact stepped bridge base", -32.1, front, Vector3(8.38,4.76,11.33),.88)
	_bridge("Compact navigation bridge", -33., front + 4.56, Vector3(10.20,2.05,9.55))
	_tower("Short window house", -32.18, front + 6.77, Vector3(5.43,2.75,6.59),.90)
	_octagon("Compact bridge top", Vector3(0.,front + 9.44,-32.18),
		6.59,.36,7.11,1.02,_upper)
	_group = _layer("Funnels")
	_funnel("Tall forward slim funnel", -21.2, front, 10.3, 2.02, 1.32, .71)
	_funnel("Shorter after slim funnel", -2.95, rear, 8.86, 1.85, 1.33, .74)
	_group = _layer("Masts")
	_mast("High bridge mast", Vector3(0.,front+9.53,-31.92),12.15,3.02,.44)
	var foot := Vector3(0.,rear-.09,4.5)
	_octagon("After pole platform", foot + Vector3.UP * .30, 3.84,.73,3.65,.59,_upper)
	_mast("After funnel pole",foot,18.18,3.29,.95)
	_mast_braces(foot + Vector3.UP * .32,7.1,1.28,.82,.16)
	_group = _layer("ServiceDeck")
	_boats(5.13,-17.5,front,Vector2(2.15,7.41))
	_boats(4.95,5.9,rear,Vector2(1.91,6.79))
	_vents(3.56,-24.,front)

func _ready() -> void:
	super._ready()
	_place_archive_displays()

func _place_archive_displays() -> void:
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/light_cruiser_triple_display.tscn")
	_group = _layer("ArchiveDeckDisplays")
	# Relative side offsets are visible in NH 98267; these are Godot art positions.
	var offsets: Array[Vector3] = [Vector3(0.,.22,-52.),
		Vector3(-1.36,2.15,40.5),Vector3(1.38,.22,57.4)]
	var hatches := get_node("WeatherFittings")
	for i: int in range(offsets.size()):
		var p := offsets[i]
		var y := _deck_height(p.z)
		var base := _pipe("Display pedestal",Vector3(p.x,y+(p.y-.26)*.5,p.z),
			p.y+.26,2.36,2.40,1.,_steel)
		base.name = "Pedestal%d" % i
		var art := scene.instantiate() as Node3D
		art.name = "StaticHullFitting%d" % i
		art.position = Vector3(p.x,y+p.y,p.z)
		if i >= 1:
			art.rotation.y = PI
		_group.add_child(art)
		for c: Node in hatches.get_children():
			if c is MeshInstance3D and str(c.name).to_lower().contains("hatch") and absf(c.position.z - p.z)<3.7:
				hatches.remove_child(c)
				c.queue_free()
