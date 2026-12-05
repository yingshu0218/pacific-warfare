extends "res://scenes/ships/de_archive_batch3/german_cruiser_escort_display.gd"
## Exterior-only details using the single NH 71399 archive profile.

func _build_hipper() -> void:
	super._build_hipper()
	_add_funnel_cap_profile()
	_build_after_service_profile()
	_add_lower_bridge_returns()

func _add_funnel_cap_profile() -> void:
	var cap := get_node("Funnels/Broad overhanging funnel cap") as MeshInstance3D
	_group = _layer("NorwayFunnelProfile")
	# Low overhanging brim with the photographed raised, sloping cap silhouette.
	var p := cap.position
	var brim := _pipe("Broad cap skirt", p - Vector3.UP * .41, .40, 4.07, 4.20, 1.30, _dark)
	brim.rotation.x = -.03
	var crown := _pipe("Sloping crown silhouette", p + Vector3(0., .84, -.32),
		1.43, 3.48, 3.07, 1.24, _dark)
	crown.rotation.x = .18

func _build_after_service_profile() -> void:
	var house := get_node("Deckhouses/After signal house") as MeshInstance3D
	var roof := house.position.y + house.get_aabb().size.y * .5
	_group = _layer("NorwayAfterServiceProfile")
	# The photograph supports modest stepped masses around the mast.
	# Its covered face and top detail are not resolved.
	_octagon("Aft service cabin", Vector3(0., roof + 1.05, 31.4),
		8.6, 2.25, 10.8, 1.42, _steel, .90)
	_octagon("Aft service cover", Vector3(0., roof + 2.27, 31.4),
		8.32, .36, 10.5, 1.35, _upper)
	_octagon("Aft mast shelter", Vector3(0., roof + 1.15, 20.8),
		7.45, 2.43, 6.10, 1.2, _steel, .90)
	_octagon("Low shelter top", Vector3(0., roof + 2.4, 20.8),
		7.25, .34, 5.94, 1.10, _upper)
	var foot := Vector3(0., roof + .04, 22.0)
	_mast_braces(foot, 10.3, 2.34, 1.44, .23)

func _add_lower_bridge_returns() -> void:
	var lower := get_node("Bridge/Open lower bridge wings platform") as MeshInstance3D
	var p := lower.position
	_group = _layer("NorwayLowerBridgeReturns")
	for side: float in [-1.,1.]:
		var inner := Vector3(side * 4.02, p.y - 2.13, p.z - 1.37)
		var outer := Vector3(side * 6.52, p.y - .15, p.z - 2.76)
		_spar("Bridge wing bracket", inner, outer, .31, _steel)
		_spar("Bridge wing rear bracket", inner + Vector3(0.,0.,3.85),
			outer + Vector3(0.,0.,3.85), .29, _steel)


func _ready() -> void:
	super._ready()
	_build_centerline_art()


func _build_centerline_art() -> void:
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/cruiser_twin_display.tscn")
	_group = _layer("NorwayCenterlineDisplays")
	var slots: Array[Vector2] = [Vector2(-61.,.26),Vector2(-43.8,2.63),Vector2(45.9,2.64),Vector2(63.,.26)]
	var hatches := get_node("WeatherFittings")
	for i: int in range(slots.size()):
		var z := slots[i].x
		var height := slots[i].y
		var y := _deck_height(z)
		var pedestal := _pipe("Pedestal",Vector3(0.,y+(height-.26)*.5,z),
			height+.26,3.56,3.49,1.,_steel)
		pedestal.name = "Pedestal%d" % i
		var art := scene.instantiate() as Node3D
		art.name = "StaticHullFitting%d" % i
		art.position = Vector3(0.,y+height,z)
		if i >= 2:
			art.rotation.y = PI
		_group.add_child(art)
		for c: Node in hatches.get_children():
			if c is MeshInstance3D and str(c.name).to_lower().contains("hatch") and absf(c.position.x)<.06 and absf(c.position.z - z)<4.0:
				hatches.remove_child(c)
				c.queue_free()
