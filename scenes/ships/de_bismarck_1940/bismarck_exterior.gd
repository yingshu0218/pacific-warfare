extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Static gallery silhouettes in display units, based on the selected photographs.

const CENTERLINE_DISPLAY := preload("res://assets/naval/weapons/shared_exterior/de/centerline_twin_display.tscn")

const BEVELED_SIDE_HOUSING := preload("res://assets/naval/weapons/shared_exterior/de/beveled_side_housing.tscn")

const COVERED_LAUNCH := preload("res://assets/naval/deck_fittings/covered_launch.tscn")

const STOWED_ANCHOR := preload("res://assets/naval/deck_fittings/stowed_anchor.tscn")

const CAPITAL_HULL: Array[Vector4] = [
	Vector4(-125.5, 0.12, 10.65, 0.04), Vector4(-122.0, 1.38, 10.25, 0.26),
	Vector4(-117.0, 3.24, 9.76, 1.18), Vector4(-109.5, 5.92, 9.18, 3.75),
	Vector4(-99.0, 9.62, 8.55, 7.16), Vector4(-85.0, 12.91, 8.03, 10.89),
	Vector4(-70.0, 15.53, 7.75, 14.17), Vector4(-51.0, 17.10, 7.55, 16.00),
	Vector4(-28.0, 17.86, 7.43, 17.12), Vector4(0.0, 17.96, 7.38, 17.35),
	Vector4(26.0, 17.81, 7.32, 17.22), Vector4(51.0, 17.33, 7.25, 16.55),
	Vector4(70.0, 15.88, 7.06, 14.88), Vector4(88.0, 13.71, 6.83, 12.18),
	Vector4(103.0, 10.49, 6.59, 8.71), Vector4(114.0, 7.48, 6.39, 5.15),
	Vector4(120.5, 5.54, 6.33, 3.01), Vector4(124.3, 2.74, 6.30, 1.09),
	Vector4(125.5, 0.20, 6.28, 0.08),
]
var _trim: StandardMaterial3D
var _glass: StandardMaterial3D


func _ready() -> void:
	_hull_side = _paint("#4f6573")
	_underbody = _paint("#533a37")
	_deck = _paint("#6b5847")
	_steel = _paint("#5d727f")
	_upper = _paint("#627784")
	_dark = _paint("#29373e")
	_trim = _paint("#778d98")
	_glass = _paint("#192c31")

	_group = _layer("Hull")
	_hull()
	_build_portlights()
	_build_bow_anchors()
	_build_bismarck()
	_build_weather_fittings()
	_build_weather_rails()
	_build_centerline_displays()
	_build_side_housing()


func _build_side_housing() -> void:
	var group := _layer("SideExteriorHousing")
	var fitting := BEVELED_SIDE_HOUSING.instantiate() as Node3D
	var stage_z := -30.8
	fitting.name = "StarboardForwardHousing"
	# Artwork placement only; exact position and identity are not established by the photos.
	fitting.position = Vector3(14.15, _deck_height(stage_z) - 0.03, stage_z)
	group.add_child(fitting)


func _build_centerline_displays() -> void:
	var mounts := _layer("CenterlineExteriorDisplays")
	# Composition values in model coordinates, not historical measurements.
	for placement: Dictionary in [
		{"label": "ForwardLower", "z": -74.0, "rise": 0.0, "aft": false},
		{"label": "ForwardUpper", "z": -49.0, "rise": 3.10, "aft": false},
		{"label": "AftUpper", "z": 55.0, "rise": 3.10, "aft": true},
		{"label": "AftLower", "z": 81.0, "rise": 0.0, "aft": true},
	]:
		var z: float = placement.z
		var rise: float = placement.rise
		var deck := _deck_height(z)
		var unit: Node3D = CENTERLINE_DISPLAY.instantiate()
		unit.name = placement.label
		unit.position = Vector3(0.0, deck - 0.08 + rise, z)
		unit.rotation.y = PI if placement.aft else 0.0
		if rise > 0.0:
			_group = mounts
			_pipe(placement.label + " plinth", Vector3(0, deck + rise * 0.5 - 0.10, z),
				rise + 0.12, 5.85, 5.85, 1.0, _steel)
		mounts.add_child(unit)


func _stations() -> Array[Vector4]:
	return CAPITAL_HULL


func _half_length() -> float:
	return CAPITAL_HULL[-1].x


func _draft() -> float:
	return 7.42


func _section(row: Vector4, side: float) -> PackedVector3Array:
	var ring: PackedVector3Array = super._section(row, side)
	var half_length: float = _half_length()
	var rake: float = half_length * 0.072 * smoothstep(half_length * 0.81, half_length, -row.x)
	var tuck: float = half_length * 0.023 * smoothstep(half_length * 0.88, half_length, row.x)
	for index: int in range(ring.size() - 1):
		var point: Vector3 = ring[index]
		var depth: float = clampf((row.z - point.y) / (row.z + _draft() * 0.38), 0.0, 1.0)
		point.z += (rake - tuck) * depth
		ring[index] = point
	return ring


func _build_bismarck() -> void:
	var roof: float = _central_deckhouse(-4.0, 74.0, 22.8, 5.2)
	_group = _layer("Bridge")
	_octagon("Bismarck tower", Vector3(0.0, roof + 5.15, -20.0),
		13.6, 10.6, 17.9, 2.5, _steel, 0.83)
	_bridge_level("Lower navigation bridge", Vector3(0.0, roof + 10.00, -22.0), 17.5, 12.6, 2.7)
	_octagon("Bismarck upper tower", Vector3(0.0, roof + 15.56, -19.9),
		8.4, 5.65, 9.6, 1.50, _steel, 0.85)
	_bridge_level("Flat upper navigation bridge", Vector3(0.0, roof + 18.18, -21.2), 10.8, 9.0, 2.18)
	_octagon("Low lookout roof", Vector3(0.0, roof + 20.97, -20.0),
		5.9, 0.90, 6.7, 1.13, _upper)
	_group = _layer("Funnels")
	_funnel("Single oval funnel", 5.8, roof, 12.65, 4.05, 1.44, 0.94)

	_group = _layer("Masts")
	_signal_mast("Short bridge signal mast", Vector3(0.0, roof + 21.30, -18.9), 7.6, 3.65, 0.20, 0.30)
	_aft_mast(29.5, roof, 38.4, 6.3, 2.65)
	_group = _layer("OrdinaryDeckhouses")
	_octagon("Aft navigation cabin", Vector3(0.0, roof + 1.38, 29.0),
		12.7, 3.05, 12.0, 1.65, _steel, 0.93)
	_boats(10.8, roof, -4.0, 3.15, 10.5)
	_boats(10.8, roof, 19.2, 3.05, 9.6)


func _central_deckhouse(z: float, length: float, width: float, height: float) -> float:
	_group = _layer("WeatherDeckhouse")
	var base: float = minf(_deck_height(z - length * 0.5), _deck_height(z + length * 0.5)) - 0.15
	var roof: float = base + height
	_octagon("Center deckhouse", Vector3(0.0, base + height * 0.5, z),
		width, height, length, width * 0.11, _steel, 0.94)
	_octagon("Weather deckhouse edge", Vector3(0.0, roof - 0.09, z),
		width * 0.97, 0.38, length * 0.96, width * 0.11, _upper)
	return roof


func _bridge_level(label: String, p: Vector3, width: float, length: float, height: float) -> void:
	_octagon(label + " deck", p, width, 0.47, length, width * 0.12, _upper)
	_bridge_rails(p, width, length)
	var cab_width: float = width * 0.79
	var cab_length: float = length * 0.82
	var cab_center := p + Vector3(0.0, height * 0.5 + 0.14, 0.16)
	_octagon(label + " cab", cab_center, cab_width, height, cab_length, width * 0.083, _steel)
	var window_y: float = p.y + height * 0.77
	var front_z: float = cab_center.z - cab_length * 0.5
	var window_height: float = height * 0.25
	_box(label + " front glazing", Vector3(0.0, window_y, front_z - 0.022),
		Vector3(cab_width * 0.71, window_height, 0.13), _glass)
	for divider: int in range(-2, 3):
		_box(label + " mullion", Vector3(float(divider) * cab_width * 0.107, window_y, front_z - 0.096),
			Vector3(width * 0.008, window_height + 0.06, 0.045), _upper)
	for side: float in [-1.0, 1.0]:
		_box(label + " side glazing", Vector3(side * (cab_width * 0.5 + 0.022), window_y, p.z + 0.16),
			Vector3(0.13, window_height, cab_length * 0.58), _glass)
	_octagon(label + " roof", cab_center + Vector3.UP * (height * 0.5 + 0.03),
		cab_width + width * 0.055, 0.28, cab_length * 1.06, width * 0.095, _upper)


func _bridge_rails(platform: Vector3, width: float, length: float) -> void:
	var beam: float = width * 0.5 - 0.18
	var front: float = -length * 0.5 + 0.18
	var cut: float = width * 0.12
	var rail_height: float = clampf(width * 0.048, 0.31, 0.82)
	var rim: Array[Vector3] = [
		platform + Vector3(-beam, 0.22, length * 0.16),
		platform + Vector3(-beam, 0.22, front + cut),
		platform + Vector3(-beam + cut, 0.22, front),
		platform + Vector3(0.0, 0.22, front),
		platform + Vector3(beam - cut, 0.22, front),
		platform + Vector3(beam, 0.22, front + cut),
		platform + Vector3(beam, 0.22, length * 0.16),
	]
	var rise: Vector3 = Vector3.UP * rail_height
	for index: int in range(rim.size()):
		var foot: Vector3 = rim[index]
		_spar("Gallery stanchion", foot, foot + rise, 0.11, _trim)
		if index > 0:
			_spar("Gallery handrail", rim[index - 1] + rise, foot + rise, 0.13, _trim)


func _funnel(label: String, z: float, base: float, height: float, radius: float,
		extent: float, lip_height: float) -> void:
	for side: float in [-1.0, 1.0]:
		var vent := Vector3(side * radius * 1.55, base + 0.56, z - radius * 0.47)
		_pipe("Service vent trunk", vent, 1.32, radius * 0.135, radius * 0.135, 1.0, _upper)
		_box("Service vent hood", vent + Vector3(0.0, 0.60, -radius * 0.05),
			Vector3(radius * 0.30, 0.40, radius * 0.42), _steel)
	_pipe(label + " stool", Vector3(0.0, base + 0.29, z), 0.82,
		radius * 1.13, radius * 1.08, extent, _upper)
	_pipe(label + " casing", Vector3(0.0, base + height * 0.5, z), height,
		radius, radius * 0.87, extent, _steel)
	_pipe(label + " rim support", Vector3(0.0, base + height - 0.21, z),
		0.62, radius * 0.89, radius * 0.99, extent * 1.02, _upper)
	_pipe(label + " dark cap", Vector3(0.0, base + height + lip_height * 0.38, z),
		lip_height, radius, radius * 0.88, extent * 1.03, _dark)


func _signal_mast(label: String, foot: Vector3, rise: float, yard: float, width: float, rake: float) -> void:
	var tip: Vector3 = foot + Vector3(0.0, rise, rake)
	_spar(label, foot, tip, width, _trim)
	var yard_center: Vector3 = foot.lerp(tip, 0.75)
	_spar(label + " yard", yard_center - Vector3.RIGHT * yard, yard_center + Vector3.RIGHT * yard,
		width * 0.62, _trim)


func _aft_mast(z: float, base: float, rise: float, yard: float, rake: float) -> void:
	_octagon("After mainmast foot", Vector3(0.0, base + 0.26, z),
		5.75, 0.78, 6.2, 0.82, _upper)
	var foot := Vector3(0.0, base + 0.46, z)
	_signal_mast("High after mainmast", foot, rise, yard, 0.34, rake)
	var join: Vector3 = foot + Vector3(0.0, rise, rake) * 0.46
	for side: float in [-1.0, 1.0]:
		_spar("Mainmast brace", Vector3(side * 2.36, base + 0.5, z + 1.8), join, 0.26, _steel)
	_pipe("Mainmast signal ledge", join, 0.49, 1.32, 1.40, 0.88, _upper)
	var upper_yard: Vector3 = foot + Vector3(0.0, rise, rake) * 0.92
	_spar("Upper mainmast yard", upper_yard - Vector3.RIGHT * yard * 0.56,
		upper_yard + Vector3.RIGHT * yard * 0.56, 0.13, _trim)


func _boats(x: float, roof: float, z: float, width: float, length: float) -> void:
	for side: float in [-1.0, 1.0]:
		var p := Vector3(side * x, roof, z)
		_box("Boat shelf", Vector3(side * (x - width * 0.32), roof - 0.11, z),
			Vector3(width * 1.66, 0.44, length * 1.08), _steel)
		var launch = COVERED_LAUNCH.instantiate()
		launch.display_width = width
		launch.display_length = length
		launch.position = p + Vector3.DOWN * 0.04
		launch.name = ("PortLaunch" if side < 0.0 else "StarboardLaunch") + ("Forward" if z < 0.0 else "Aft")
		_group.add_child(launch)


func _build_weather_fittings() -> void:
	_group = _layer("WeatherFittings")
	var half_length: float = _half_length()
	var scale_ratio: float = half_length / 125.5
	for fraction: float in [-0.78, 0.82]:
		var z: float = half_length * fraction
		var y: float = _deck_height(z)
		var width: float = 4.5 * scale_ratio
		_box("Flush hatch coaming", Vector3(0.0, y + 0.10 * scale_ratio, z),
			Vector3(width, 0.42 * scale_ratio, width * 0.75), _steel)
		_box("Flush hatch cover", Vector3(0.0, y + 0.32 * scale_ratio, z),
			Vector3(width * 0.96, 0.16 * scale_ratio, width * 0.72), _upper)

	for fraction: float in [-0.87, -0.77, 0.76, 0.9]:
		var z: float = half_length * fraction
		for side: float in [-1.0, 1.0]:
			var edge: Vector3 = _section_at(z, side)[5]
			var bollard := Vector3(edge.x * 0.64, edge.y + 0.21 * scale_ratio, z)
			_pipe("Mooring bollard", bollard, 0.61 * scale_ratio,
				0.37 * scale_ratio, 0.37 * scale_ratio, 1.0, _upper)

	var mooring_z: float = -half_length * 0.84
	var lead_z: float = -half_length * 0.90
	var mooring_y: float = _deck_height(mooring_z)
	for side: float in [-1.0, 1.0]:
		var x: float = side * scale_ratio * 1.72
		_box("Mooring bed", Vector3(x, mooring_y + 0.10 * scale_ratio, mooring_z),
			Vector3(2.30, 0.52, 2.16) * scale_ratio, _steel)
		_pipe("Mooring capstan", Vector3(x, mooring_y + 0.67 * scale_ratio, mooring_z),
			0.86 * scale_ratio, 0.53 * scale_ratio, 0.46 * scale_ratio, 1.0, _upper)
		_spar("Bow chain run", Vector3(x, mooring_y + 0.17 * scale_ratio, mooring_z - scale_ratio),
			Vector3(x * 0.90, _deck_height(lead_z) + 0.12 * scale_ratio, lead_z),
			0.22 * scale_ratio, _dark)
	var stern_z: float = half_length * 0.95
	_signal_mast("Stern staff", Vector3(0.0, _deck_height(stern_z) - 0.12, stern_z),
		3.6 * scale_ratio, 0.55 * scale_ratio, 0.15, 0.40)


func _section_at(z: float, side: float) -> PackedVector3Array:
	var stations: Array[Vector4] = _stations()
	for index: int in range(stations.size() - 1):
		var a: Vector4 = stations[index]
		var b: Vector4 = stations[index + 1]
		if z <= b.x:
			return _section(a.lerp(b, inverse_lerp(a.x, b.x, z)), side)
	return _section(stations[-1], side)


func _build_bow_anchors() -> void:
	var bow := _layer("BowAnchors")
	# Display placement estimated from the two archive views, not measurements.
	var z := -101.0
	for side: float in [-1.0, 1.0]:
		var section := _section_at(z, side)
		var p := section[4].lerp(section[5], .72)
		var next := _section_at(z + .5, side)
		var along := next[4].lerp(next[5], .72) - p
		var up := (section[5] - section[4]).normalized()
		var outward := up.cross(along).normalized()
		if outward.x * side < 0.0:
			outward *= -1.0
		var anchor := STOWED_ANCHOR.instantiate() as Node3D
		anchor.name = "PortStowedAnchor" if side < 0.0 else "StarboardStowedAnchor"
		anchor.transform = Transform3D(Basis(up.cross(outward).normalized(), up, outward), p)
		bow.add_child(anchor)


func _build_portlights() -> void:
	_group = _layer("HullPortlights")
	var half_length: float = _half_length()
	var radius: float = 0.245
	for start: float in [-0.75, -0.35, 0.44]:
		for index: int in range(7):
			var z: float = half_length * (start + float(index) * 0.035)
			for side: float in [-1.0, 1.0]:
				var shell: PackedVector3Array = _section_at(z, side)
				var p: Vector3 = shell[4].lerp(shell[5], 0.39)
				p.x += side * 0.03
				var glass: MeshInstance3D = _pipe("Portlight", p, 0.18, radius, radius, 1.0, _glass)
				glass.rotate_z(PI * 0.5)


func _build_weather_rails() -> void:
	_group = _layer("WeatherRails")
	var half_length: float = _half_length()
	var stops: Array[float] = []
	for index: int in range(37):
		stops.append(half_length * lerpf(-0.968, 0.968, float(index) / 36.0))
	for row: Vector4 in _stations().slice(1, -1):
		if absf(row.x) < half_length * 0.968 and not stops.has(row.x):
			stops.append(row.x)
	stops.sort()
	var height: float = 1.02
	for side: float in [-1.0, 1.0]:
		var previous: Vector3 = Vector3.ZERO
		for index: int in range(stops.size()):
			var p: Vector3 = _section_at(stops[index], side)[5]
			p.x -= side * 0.25
			var top: Vector3 = p + Vector3.UP * height
			if index % 2 == 0 or index == stops.size() - 1:
				_spar("Rail stanchion", p - Vector3.UP * 0.13, top, 0.13, _trim)
			if index > 0 and not previous.is_equal_approx(top):
				_spar("Rail handline", previous, top, 0.14, _trim)
				_spar("Rail middle line", previous - Vector3.UP * height * 0.48,
					top - Vector3.UP * height * 0.48, 0.10, _trim)
			previous = top
