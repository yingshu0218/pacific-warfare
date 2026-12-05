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


func _ready() -> void:
	super._ready()
	_build_aft_display_art()
	_build_forward_display_art()

func _build_aft_display_art() -> void:
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/cruiser_twin_display.tscn")
	_group = _layer("KielAftDisplays")
	var slots: Array[Vector2] = [Vector2(48.4,2.77),Vector2(66.2,.26)]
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
		art.rotation.y = PI
		_group.add_child(art)
		for c: Node in hatches.get_children():
			if c is MeshInstance3D and str(c.name).to_lower().contains("hatch") and absf(c.position.x)<.06 and absf(c.position.z - z)<4.:
				hatches.remove_child(c)
				c.queue_free()


func _build_forward_display_art() -> void:
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/cruiser_twin_display.tscn")
	_group = _layer("KielForwardDisplays")
	# Gallery composition in model space, not real mounting measurements.
	for slot: Vector2 in [Vector2(-64.0, 0.22), Vector2(-44.2, 2.60)]:
		var y := _deck_height(slot.x)
		_pipe("Static deck foot", Vector3(0.0, y + (slot.y - 0.19) * 0.5, slot.x),
			slot.y + 0.35, 3.56, 3.49, 1.0, _steel)
		var art := scene.instantiate() as Node3D
		art.name = "BowLowerDisplay" if slot.y < 1.0 else "BowRaisedDisplay"
		art.set_meta("display_only", true)
		art.position = Vector3(0.0, y + slot.y, slot.x)
		_group.add_child(art)
