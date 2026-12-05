extends "res://scenes/ships/de_archive_batch3/german_cruiser_escort_display.gd"
## Braced exterior deck structure on the hull shown in NH 69735.

func _build_prinz_eugen() -> void:
	super._build_prinz_eugen()
	var house := get_node("Deckhouses/Long after deckhouse") as MeshInstance3D
	var roof := house.position.y + house.get_aabb().size.y * .5
	var mast := get_node("Masts/Aft main signal mast") as MeshInstance3D
	var foot := Vector3(0., roof - .06, 25.2)
	_group = _layer("KielAfterDeckFittings")
	_octagon("Braced mast base island", foot + Vector3(0., .80, 0.),
		7.8, 1.68, 9.2, 1.20, _steel, .90)
	var lower := foot + Vector3(0., 4.95, .25)
	_octagon("Lower wraparound landing", lower, 8.5, .47, 7.7, 1.48, _upper)
	_bridge_rail(lower, Vector3(8.5,.47,7.7), .17)
	var upper := foot + Vector3(0., 7.9, .40)
	_octagon("Upper mast gallery", upper, 6.85, .58, 6.25, 1.20, _upper)
	_bridge_rail(upper, Vector3(6.85,.58,6.25), .17)
	var join := foot + Vector3(0., 16.02, .72)
	for side: float in [-1.,1.]:
		var start := foot + Vector3(side * 2.45, 1.54, 2.40)
		_spar("Visible tripod leg", start, join, .44, _steel)
		_spar("Gallery strut", start, lower + Vector3(side * 3.40, -.14, .35), .24, _trim)
	_pipe("Mast upper collar", join, .33, .77, .70, 1.0, _dark)
	# Scale the apparent upright whilst retaining its original height and stance.
	mast.scale *= Vector3(1.38,1.38,1.0)
