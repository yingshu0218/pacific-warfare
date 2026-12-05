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
