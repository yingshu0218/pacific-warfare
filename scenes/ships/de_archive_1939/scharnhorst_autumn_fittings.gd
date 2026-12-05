extends "res://scenes/ships/de_archive_1939/scharnhorst_class_display.gd"
## Single-ship static exterior pass. Does not alter the sister ship.

const STOWED_ANCHOR := preload("res://assets/naval/deck_fittings/stowed_anchor.tscn")

const CENTERLINE_DISPLAY := preload("res://assets/naval/weapons/shared_exterior/de/triple_centerline_silhouette.tscn")

func _ready() -> void:
	super._ready()
	_add_starboard_anchor()
	_build_after_deckhouse()
	_place_centerline_displays()

func _add_starboard_anchor() -> void:
	# Approximate position of the dark bow anchor visible in NH 101558/101559.
	# This triangle is part of the outer hull mesh, so the recess seats on its face.
	var a := _section(SCHARNHORST[3], 1.0)
	var b := _section(SCHARNHORST[4], 1.0)
	var p := a[4] * .07 + b[5] * .79 + a[5] * .14
	var along := (b[5] - a[5]).normalized()
	var outward := (a[5] - a[4]).cross(along).normalized()
	if outward.x < 0.0:
		outward = -outward
	var up := along.cross(outward).normalized()
	var anchor := STOWED_ANCHOR.instantiate() as Node3D
	anchor.name = "StarboardStowedAnchor"
	anchor.transform = Transform3D(Basis(up.cross(outward), up, outward).scaled(Vector3.ONE * .88), p)
	_layer("BowAnchors").add_child(anchor)

func _add_rails() -> void:
	_group = _layer("WeatherDeckRailings")
	var stops: Array[float] = []
	for i: int in range(35):
		stops.append(lerpf(-114.0, 114.0, float(i) / 34.0))
	# Split rails at shell stations so they follow the sheer and deck edge.
	for row: Vector4 in _stations():
		if row.x > -114.0 and row.x < 114.0 and not stops.has(row.x):
			stops.append(row.x)
	stops.sort()
	for side: float in [-1.0, 1.0]:
		var previous := Vector3.ZERO
		for i: int in range(stops.size()):
			var z := stops[i]
			var at_deck := Vector3(side * (_deck_edge(z) - .38), _deck_height(z), z)
			var top := at_deck + Vector3.UP * 1.03
			_spar("Rail stanchion", at_deck - Vector3.UP * .15, top, .142, _rails)
			if i > 0:
				_spar("Rail handline", previous, top, .152, _rails)
			previous = top

func _bridge_position() -> float:
	return 6.0

func _funnel_position() -> float:
	return 25.0

func _deckhouse_position(_bridge_z: float) -> float:
	return 12.5

func _aft_mast_position() -> float:
	return 56.0

func _build_bridge(z: float, roof: float) -> void:
	super._build_bridge(z, roof)
	# Overhanging walkways give the bridge the stepped profile seen in NH 97504.
	for i: int in range(2):
		var y := roof + (8.55 if i == 0 else 16.93)
		var w := 20.05 if i == 0 else 15.3
		var edge := z - (8.7 if i == 0 else 5.45)
		_octagon("Projecting bridge gallery", Vector3(0., y, edge + 1.15),
			w, .34, 5.4, 1.15, _upper)
		for side: float in [-1., 1.]:
			_spar("Gallery outer rail", Vector3(side * (w * .5 - .16), y + .93, edge),
				Vector3(side * (w * .5 - .16), y + .93, edge + 2.2), .105, _rails)
			for dez: float in [0., 2.2]:
				var foot := Vector3(side * (w * .5 - .16), y + .145, edge + dez)
				_spar("Gallery stanchion", foot, foot + Vector3.UP * .83, .105, _rails)

func _build_funnel(z: float, roof: float) -> void:
	_group = _layer("Funnel")
	_pipe("Raised funnel stool", Vector3(0., roof + .48, z), 1.23, 4.92, 4.72, 1.38, _upper)
	_pipe("Oval funnel casing", Vector3(0., roof + 5.85, z), 11.7, 4.22, 3.86, 1.4, _steel)
	# The cap in the archive profile projects aft; no internal duct geometry.
	var lower := _pipe("Raked funnel cap apron", Vector3(0., roof + 11.51, z + .2),
		1.42, 3.87, 4.68, 1.45, _dark)
	lower.rotation.x = .11
	var upper := _pipe("Raked funnel cap crown", Vector3(0., roof + 12.54, z + .47),
		.89, 4.72, 4.25, 1.46, _dark)
	upper.rotation.x = .11

func _build_after_deckhouse() -> void:
	_group = _layer("AfterDeckhouse")
	var z := 36.7
	var lower := _deck_height(_bridge_position()) + 4.82
	_octagon("Low rear shelter", Vector3(0, lower + 1.55, z), 13.15, 3.15,
		8.4, 1.45, _steel, .94)
	_octagon("Rear shelter roof", Vector3(0, lower + 3.1, z), 12.9, .40,
		8.25, 1.26, _upper)

func _place_centerline_displays() -> void:
	_group = _layer("CenterlineExteriorDisplays")
	var art_positions: Array[float] = [-44., -25.2, 73.]
	var deck_fittings := get_node("DeckFittings")
	for child: Node in deck_fittings.get_children():
		if not child is MeshInstance3D or not (str(child.name).begins_with("Low deck hatch coaming") or str(child.name).begins_with("Flush hatch lid")):
			continue
		if absf(child.position.x) < .1 and (absf(child.position.z + 72.) < .1 or absf(child.position.z - 75.) < .1):
			deck_fittings.remove_child(child)
			child.queue_free()
	for i: int in range(art_positions.size()):
		var z := art_positions[i]
		var y := _deck_height(z)
		var high := 3.30 if i == 1 else .22
		if i == 1:
			_octagon("Raised exterior terrace", Vector3(0., y + 1.24, z), 10.95,
				3.04, 10.1, 1.24, _steel, .91)
		var foot := y + (2.62 if i == 1 else -.30)
		var support := _pipe("Exterior display seat", Vector3(0., (foot + y + high) * .5, z),
			y + high - foot, 4.32, 4.26, 1.0, _steel)
		support.name = "DisplaySeat%d" % i
		var art := CENTERLINE_DISPLAY.instantiate() as Node3D
		art.name = "StaticHousing%d" % i
		art.position = Vector3(0., y + high, z)
		art.scale = Vector3(1.13, 1.16, 1.10)
		if i == 2:
			art.rotation.y = PI
		_group.add_child(art)
