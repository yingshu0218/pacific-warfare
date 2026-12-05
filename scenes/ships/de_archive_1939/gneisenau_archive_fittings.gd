extends "res://scenes/ships/de_archive_1939/scharnhorst_class_display.gd"
## Gneisenau after the bow refit; exterior display only.
## Relative landmarks from DVM 10 Bild-23-63-21, not surveyed dimensions.
const CENTERLINE_DISPLAY := preload("res://assets/naval/weapons/shared_exterior/de/triple_centerline_silhouette.tscn")

func _bridge_position() -> float:
	return 23.0

func _funnel_position() -> float:
	return 39.0

func _aft_mast_position() -> float:
	return 45.0

func _build_center_house(_bridge_z: float, _deckhouse_y: float, roof_y: float) -> void:
	_group = _layer("Deckhouses")
	# The rear skirt follows the falling deck, rather than floating over its step.
	_octagon("Center deckhouse", Vector3(0., 8.67, 25.0), 20.60,
		6.30, 55.0, 2.45, _steel, .95)
	_octagon("Deckhouse weather edge", Vector3(0., roof_y - .17, 25.0), 19.98,
		.45, 54.0, 2.32, _upper)
	_octagon("Aft service shelter", Vector3(0., 8.11, 55.05), 13.35,
		4.36, 16.20, 1.65, _steel, .93)
	_octagon("Aft service roof", Vector3(0., 10.37, 55.05), 12.90,
		.39, 15.92, 1.51, _upper)

func _build_bridge(z: float, roof: float) -> void:
	super._build_bridge(z, roof)
	for i: int in range(2):
		var y := roof + (8.55 if i == 0 else 17.0)
		var width := 19.6 if i == 0 else 14.4
		var front := z - (8.6 if i == 0 else 5.5)
		_octagon("Stepped forward walkaround", Vector3(0., y, front + 1.5),
			width, .36, 5.1, 1.18, _upper)
		for side: float in [-1., 1.]:
			var x := side * (width * .5 - .27)
			for offset: float in [.52, 2.32]:
				var foot := Vector3(x, y + .14, front + offset)
				_spar("Walkaround stanchion", foot, foot + Vector3.UP * .72, .11, _rails)
			_spar("Walkaround rail", Vector3(x, y + .84, front + .52),
				Vector3(x, y + .84, front + 2.32), .11, _rails)

func _ready() -> void:
	super._ready()
	_build_port_service_outline()
	_build_forward_displays()
	_build_aft_display()

func _build_port_service_outline() -> void:
	_group = _layer("PortServiceFittings")
	var z := 63.0
	var y := _deck_height(z)
	# Only add the visible port-side diagonal shape; don't mirror it to starboard.
	var foot := Vector3(-9.24, y, z)
	_pipe("Service stand", foot + Vector3.UP * 1.04, 2.30,
		1.15, .95, .96, _steel)
	var heel := foot + Vector3.UP * 2.1
	var tip := heel + Vector3(.20, 6.6, -8.6)
	var chord_delta := Vector3(0., .84, .25)
	_spar("Sloping handling boom lower outline", heel, tip, .40, _upper)
	_spar("Sloping handling boom upper outline", heel + chord_delta, tip, .30, _upper)
	for i: int in range(3):
		var u := float(i) / 3.
		_spar("Boom outer silhouette brace", heel.lerp(tip, u),
			(heel + chord_delta).lerp(tip, u + .333), .17, _steel)

func _add_rails() -> void:
	_group = _layer("WeatherDeckRailings")
	var stops: Array[float] = []
	for i: int in range(35):
		stops.append(lerpf(-114.0, 114.0, float(i) / 34.0))
	for row: Vector4 in _stations():
		if row.x > -114.0 and row.x < 114.0 and not stops.has(row.x):
			stops.append(row.x)
	stops.sort()
	for side: float in [-1., 1.]:
		var previous := Vector3.ZERO
		for i: int in range(stops.size()):
			var z := stops[i]
			var edge := Vector3(side * (_deck_edge(z) - .38), _deck_height(z), z)
			var top := edge + Vector3.UP * 1.03
			_spar("Rail stanchion", edge - Vector3.UP * .15, top, .142, _rails)
			if i > 0:
				_spar("Rail handline", previous, top, .152, _rails)
			previous = top

func _build_forward_displays() -> void:
	_group = _layer("ForwardExteriorDisplays")
	# Archive broadside locates the forms; NH 97538 confirms the stagger visually.
	# Reuse solid display art. Nothing here participates in combat.
	for i: int in range(2):
		var z := -31.0 if i == 0 else -12.0
		var y := _deck_height(z)
		var rise := .24 if i == 0 else 3.35
		if i == 1:
			_octagon("Stepped forward terrace", Vector3(0., y + 1.22, z), 11.1, 3.05,
				10.6, 1.46, _steel, .90)
		var foot := y + (-.25 if i == 0 else 2.64)
		_pipe("Static display pedestal", Vector3(0., (y + rise + foot) * .5, z),
			y + rise - foot, 4.26, 4.11, 1., _steel).name = "Pedestal%d" % i
		var prop := CENTERLINE_DISPLAY.instantiate() as Node3D
		prop.name = "Housing%d" % i
		prop.position = Vector3(0., y + rise, z)
		prop.scale = Vector3(1.13, 1.16, 1.10)
		_group.add_child(prop)

func _build_aft_display() -> void:
	# DVM 10 Bild-23-63-21 shows the low aft centerline silhouette.
	# This is a fixed museum prop; the placement is in model space.
	_group = _layer("AftExteriorDisplay")
	var z := 76.0
	var y := _deck_height(z)
	_pipe("Static aft pedestal",Vector3(0., y-.005, z),.49,4.27,4.14,1.,_steel)
	var prop := CENTERLINE_DISPLAY.instantiate() as Node3D
	prop.name = "AftHousing"
	prop.position = Vector3(0., y+.24, z)
	prop.scale = Vector3(1.13,1.16,1.10)
	prop.rotation.y = PI
	_group.add_child(prop)
	var deck_fittings := get_node("DeckFittings")
	for child: Node in deck_fittings.get_children():
		if child is MeshInstance3D and absf(child.position.x)<.05 and absf(child.position.z-z)<3.:
			if str(child.name).to_lower().contains("hatch"):
				deck_fittings.remove_child(child)
				child.queue_free()
