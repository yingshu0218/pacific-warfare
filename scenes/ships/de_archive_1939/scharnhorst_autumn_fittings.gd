extends "res://scenes/ships/de_archive_1939/scharnhorst_class_display.gd"
## Single-ship static exterior pass. Does not alter the sister ship.

const STOWED_ANCHOR := preload("res://assets/naval/deck_fittings/stowed_anchor.tscn")

func _ready() -> void:
	super._ready()
	_add_starboard_anchor()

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
