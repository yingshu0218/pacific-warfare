extends "res://scenes/ships/de_archive_batch2/german_exhibition_hulls.gd"
## Braced mast exterior in DVM 10 Bild-23-63-42; no naval systems.

func _build_max_schultz() -> void:
	super._build_max_schultz()
	var mast := get_node("Masts/High foremast") as MeshInstance3D
	var deckhouse := get_node("WeatherDeckhouse/Center deckhouse") as MeshInstance3D
	var roof := deckhouse.position.y + deckhouse.get_aabb().size.y * .5
	var starting := Vector3(0.,roof,-11.4)
	var center := Vector3(mast.position.x,mast.position.y+2.6,mast.position.z)
	_group = _layer("Z3ArchiveMastBracing")
	for side: float in [-1.,1.]:
		var start := starting + Vector3(side*2.35,.04,-1.45)
		_pipe("Foremast foot plate",start,.29,.45,.39,1.,_steel)
		_spar("Foremast diagonal leg",start,center,.24,_trim)
	_octagon("Foremast crossbar perch",center + Vector3(0.,.26,0.),
		3.6,.24,2.95,.58,_upper)
	_spar("Upper cross yard",center + Vector3(-3.34,2.45,.18),
		center + Vector3(3.34,2.45,.18),.10,_trim)
	var aft := get_node("Funnels/After funnel dark cap") as MeshInstance3D
	var c := _pipe("Rounded after cap crown",aft.position + Vector3(0.,.36,0.),
		.63,1.35,.92,1.22,_dark)
	c.rotation.x = -.10

func _ready() -> void:
	super._ready()
	_place_visible_bow_prop()

func _place_visible_bow_prop() -> void:
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/z3_bow_shield_display.tscn")
	_group = _layer("Z3ArchiveBowDisplay")
	var z := -31.4
	var y := _deck_height(z)
	var base := _pipe("Display pedestal",Vector3(0.,y+.006,z),.25,1.13,1.10,1.,_steel)
	base.name = "Pedestal0"
	var art := scene.instantiate() as Node3D
	art.name = "StaticHullFitting0"
	art.position = Vector3(0.,base.position.y+.125,z)
	_group.add_child(art)
	var deck_fittings := get_node("WeatherFittings")
	for child: Node in deck_fittings.get_children():
		if child is MeshInstance3D and str(child.name).to_lower().contains("hatch") and absf(child.position.z - z)<2.7:
			deck_fittings.remove_child(child)
			child.queue_free()
