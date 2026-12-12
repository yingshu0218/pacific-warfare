extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Static gallery silhouettes in display units, based on the selected photographs.

const CENTERLINE_DISPLAY := preload("res://assets/naval/weapons/shared_exterior/de/centerline_twin_display.tscn")
const SIDE_TWIN_DISPLAY := preload("res://assets/naval/weapons/shared_exterior/de/side_twin_display.tscn")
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
	Vector4(120.5, 4.96, 6.33, 2.54), Vector4(124.3, 2.21, 6.30, 0.82),
	Vector4(125.5, 0.20, 6.28, 0.08),
]
var _trim: StandardMaterial3D
var _glass: StandardMaterial3D
var _canvas: StandardMaterial3D


func _ready() -> void:
	_hull_side = _paint("#4f6573")
	_underbody = _paint("#533a37")
	_deck = _paint("#6b5847")
	_steel = _paint("#5d727f")
	_upper = _paint("#627784")
	_dark = _paint("#29373e")
	_trim = _paint("#778d98")
	_glass = _paint("#192c31")
	_canvas = _paint("#a39d8d")

	_group = _layer("Hull")
	_hull()
	_build_portlights()
	_build_tirpitz()
	_build_weather_fittings()
	_build_trials_bow_staff()
	_build_weather_rails()
	_build_stern_rail_return()
	_build_centerline_displays()
	_build_side_displays()
	_build_stern_fitting()


func _build_centerline_displays() -> void:
	var mounts := _layer("CenterlineExteriorDisplays")
	# Composition values in model coordinates, not historical measurements.
	for placement: Dictionary in [
		{"label": "ForwardLower", "z": -76.0, "rise": 0.0, "aft": false},
		{"label": "ForwardUpper", "z": -51.0, "rise": 3.10, "aft": false},
		{"label": "AftUpper", "z": 52.0, "rise": 3.10, "aft": true},
		{"label": "AftLower", "z": 77.0, "rise": 0.0, "aft": true},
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


func _build_side_displays() -> void:
	var layer := _layer("SideExteriorDisplays")
	# Game-art placements from the low assemblies visible in profile.
	# Symmetry and precise seats are visual assumptions, not archival measurements.
	for side: float in [-1.0, 1.0]:
		for z: float in [-33.0, -6.0, 32.0]:
			var unit := SIDE_TWIN_DISPLAY.instantiate() as Node3D
			unit.name = "%sSide%d" % ["Port" if side < 0.0 else "Starboard", roundi(z + 40.0)]
			unit.position = Vector3(side * 14.3, _deck_height(z) - 0.035, z)
			unit.rotation.y = PI if z > 0.0 else 0.0
			layer.add_child(unit)


func _build_stern_fitting() -> void:
	var layer := _layer("SternFittings")
	# External silhouette only; the ship shell is not cut.
	var z := 123.45
	var section := _section_at(z, -1.0)
	var base := section[4].lerp(section[5], .64)
	var step := _section_at(z + .30, -1.0)
	var along := step[4].lerp(step[5], .64) - base
	var up := (section[5] - section[4]).normalized()
	var normal := along.cross(up).normalized()
	if normal.z < 0.0:
		normal *= -1.0
	var item := STOWED_ANCHOR.instantiate() as Node3D
	item.name = "AftStowedAnchor"
	item.transform = Transform3D(Basis(up.cross(normal).normalized(), up, normal).scaled(Vector3.ONE * .83), base)
	layer.add_child(item)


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


func _build_tirpitz() -> void:
	var roof: float = _central_deckhouse(-2.5, 72.5, 23.2, 5.0)
	_group = _layer("Bridge")
	_octagon("Tirpitz tower", Vector3(0.0, roof + 5.06, -19.0),
		14.65, 10.42, 18.4, 2.92, _steel, 0.83)
	_bridge_level("Projecting front navigation gallery", Vector3(0.0, roof + 9.97, -22.80),
		19.75, 13.2, 2.68)
	_octagon("Tirpitz upper tower", Vector3(0.0, roof + 15.26, -19.6),
		9.65, 5.5, 9.75, 1.66, _steel, 0.88)
	_bridge_level("Wide upper front gallery", Vector3(0.0, roof + 17.88, -21.15), 13.8, 10.0, 2.35)
	_octagon("Stepped lookout roof", Vector3(0.0, roof + 20.83, -19.4),
		6.7, 1.22, 6.7, 1.25, _upper, 0.85)
	_add_gallery_returns(Vector3(0.0, roof + 9.97, -22.80), 19.75, 13.2)
	_add_gallery_returns(Vector3(0.0, roof + 17.88, -21.15), 13.8, 10.0)
	_group = _layer("Funnels")
	_funnel("Partly screened oval funnel", 4.5, roof, 11.7, 4.6, 1.34, 1.25)

	_group = _layer("Masts")
	_signal_mast("Bridge signal mast", Vector3(0.0, roof + 21.31, -18.7), 9.4, 4.04, 0.22, 0.25)
	_aft_mast(25.4, roof, 38.0, 7.4, 1.53)
	_group = _layer("OrdinaryDeckhouses")
	_octagon("Compact aft navigation cabin", Vector3(0.0, roof + 1.36, 28.1),
		10.95, 3.04, 11.35, 1.42, _steel, 0.91)
	_boats(10.5, roof, -3.1, 3.22, 9.66)
	_boats(10.5, roof, 18.05, 2.9, 9.05)
	_build_archival_upperwork(roof)


func _add_gallery_returns(p: Vector3, width: float, length: float) -> void:
	var height: float = clampf(width * 0.048, 0.31, 0.82)
	for side: float in [-1.0, 1.0]:
		var x: float = side * (width * 0.5 - 0.18)
		var start := p + Vector3(x, 0.22, length * 0.16)
		var end := p + Vector3(x, 0.22, length * 0.34)
		_spar("Bridge side rail return", start + Vector3.UP * height, end + Vector3.UP * height, 0.13, _trim)
		_spar("Bridge side rail return post", end, end + Vector3.UP * height, 0.11, _trim)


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
	# NH 59655 shows the terminal silhouette rising toward the bow.
	# These are cosmetic display proportions, not measured construction data.
	var rim_y := base + height
	_funnel_band(label + " casing", z, base - 0.04, rim_y - 0.32,
		radius, radius * 0.87, extent, 0.0, -0.10, _steel)
	_funnel_band(label + " rim support", z, rim_y - 0.35, rim_y + 0.21,
		radius * 0.869, radius * 1.02, extent, -0.10, -0.10, _upper)
	_funnel_band(label + " dark cap", z, rim_y + 0.19, rim_y + lip_height,
		radius * 1.02, radius * 0.89, extent, -0.10, -0.24, _dark)


func _funnel_band(label: String, z: float, bottom: float, top: float,
		lower_radius: float, upper_radius: float, length_scale: float,
		bottom_slope: float, top_slope: float, paint: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEGMENTS := 32
	for index in range(SEGMENTS):
		var a := Vector2.from_angle(TAU * index / SEGMENTS)
		var b := Vector2.from_angle(TAU * (index + 1) / SEGMENTS)
		var al := Vector3(a.x * lower_radius, bottom + a.y * lower_radius * length_scale * bottom_slope, a.y * lower_radius * length_scale)
		var bl := Vector3(b.x * lower_radius, bottom + b.y * lower_radius * length_scale * bottom_slope, b.y * lower_radius * length_scale)
		var at := Vector3(a.x * upper_radius, top + a.y * upper_radius * length_scale * top_slope, a.y * upper_radius * length_scale)
		var bt := Vector3(b.x * upper_radius, top + b.y * upper_radius * length_scale * top_slope, b.y * upper_radius * length_scale)
		_quad(surface, al, bl, bt, at, Vector3(a.x + b.x, 0.0, a.y + b.y))
		_tri(surface, Vector3(0.0, bottom, 0.0), al, bl, Vector3.DOWN)
		_tri(surface, Vector3(0.0, top, 0.0), at, bt, Vector3.UP)
	surface.generate_normals()
	_instance(label, surface.commit(), paint, Vector3(0.0, 0.0, z))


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
		for offset: float in [-0.26, 0.26]:
			_octagon("Boat cradle", p + Vector3(0.0, 0.28, length * offset),
				width, 0.50, width * 0.54, width * 0.17, _steel, 0.87)
		_octagon("Boat shell", p + Vector3.UP * 0.70,
			width, 0.69, length, width * 0.34, _canvas, 1.10)
		_octagon("Boat cover", p + Vector3.UP * 1.05,
			width * 1.045, 0.18, length * 1.04, width * 0.36, _deck, 0.93)


func _build_weather_fittings() -> void:
	_group = _layer("WeatherFittings")
	var half_length: float = _half_length()
	var scale_ratio: float = half_length / 125.5
	for fraction: float in [-0.79, 0.82]:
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


func _build_trials_bow_staff() -> void:
	# NH 59668 shows the slender foredeck staff in the trials silhouette.
	# The 26 April photograph corroborates the form, not precise dimensions.
	_group = _layer("TrialsBowStaff")
	var z := -_half_length() + 3.3
	var y := _deck_height(z)
	_pipe("Bow staff socket", Vector3(0.0, y + 0.13, z),
		0.45, 0.29, 0.25, 1.0, _steel)
	_spar("Bow staff", Vector3(0.0, y + 0.17, z),
		Vector3(0.0, y + 4.95, z + 0.11), 0.13, _trim)


func _section_at(z: float, side: float) -> PackedVector3Array:
	var stations: Array[Vector4] = _stations()
	for index: int in range(stations.size() - 1):
		var a: Vector4 = stations[index]
		var b: Vector4 = stations[index + 1]
		if z <= b.x:
			return _section(a.lerp(b, inverse_lerp(a.x, b.x, z)), side)
	return _section(stations[-1], side)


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


func _build_stern_rail_return() -> void:
	# Continue the existing weather rail around the tapering deck edge.
	# The photograph resolves the low silhouette, not the spacing of posts.
	_group = _layer("SternRailReturn")
	var start: float = _half_length() * 0.968
	var height := 1.02
	var points := PackedVector3Array()
	for side: float in [-1.0, 1.0]:
		var side_points := PackedVector3Array()
		for z: float in [start, 122.75, 124.3, 125.05]:
			var p: Vector3 = _section_at(z, side)[5]
			p.x -= side * 0.25
			side_points.append(p)
		if side > 0.0:
			side_points.reverse()
		points.append_array(side_points)
	var top := Vector3.UP * height
	var middle := Vector3.UP * height * 0.52
	for index: int in range(1, points.size()):
		var a: Vector3 = points[index - 1]
		var b: Vector3 = points[index]
		_spar("Stern upper rail return", a + top, b + top, 0.14, _trim)
		_spar("Stern middle rail return", a + middle, b + middle, 0.10, _trim)
		if index < points.size() - 1:
			_spar("Stern seated rail post", b - Vector3.UP * 0.13, b + top, 0.13, _trim)


func _side_platform_rail(p: Vector3, side: float) -> void:
	# Short returns follow the clipped deck corners; exact historical rail spacing is unverified.
	var rim := PackedVector2Array([
		Vector2(1.25, -1.97), Vector2(2.17, -1.14), Vector2(2.17, 0.0),
		Vector2(2.17, 1.14), Vector2(1.25, 1.97),
	])
	var previous := Vector3.ZERO
	for i: int in range(rim.size()):
		var foot := p + Vector3(side * rim[i].x, 0.20, rim[i].y)
		_spar("Platform stanchion", foot, foot + Vector3.UP * 0.76, 0.095, _trim)
		_group.get_child(-1).set_meta("side_platform_detail", "post")
		if i > 0:
			for rise: float in [0.40, 0.76]:
				_spar("Platform return rail", previous + Vector3.UP * rise,
					foot + Vector3.UP * rise, 0.10, _trim)
				_group.get_child(-1).set_meta("side_platform_detail", "rail")
		previous = foot


func _build_archival_upperwork(roof: float) -> void:
	# Circa-1941 photos establish these silhouettes; local scale is illustrative.
	_group = _layer("UpperworkDetails")
	var crown := Vector3(0.0, roof + 21.38, -20.9)
	_octagon("Bridge crown sill", crown + Vector3.UP * 0.22,
		5.9, 0.44, 4.8, 0.83, _steel, 0.90)
	_octagon("Bridge crown enclosure", crown + Vector3.UP * 1.06,
		4.6, 1.42, 3.7, 0.75, _upper, 0.77)
	_box("Bridge crown dark face", crown + Vector3(0.0, 1.37, -1.73),
		Vector3(2.27, 0.40, 0.18), _glass)
	_octagon("Bridge crown cap", crown + Vector3.UP * 1.85,
		4.1, 0.29, 3.5, 0.81, _upper, 0.86)
	for side: float in [-1.0, 1.0]:
		for row: Vector2 in [Vector2(-31.4, 4.0), Vector2(-12.0, 6.1), Vector2(17.1, 3.0)]:
			var p := Vector3(side * 9.2, roof + row.y, row.x)
			_octagon("Upperwork side platform", p,
				5.16, 0.43, 4.7, 0.84, _upper, 0.92)
			_octagon("Stepped side casing", Vector3(side * 8.05, roof + row.y * 0.5 - 0.08, row.x),
				4.28, row.y, 3.72, 0.65, _steel, 0.88)
			_side_platform_rail(p, side)

		# The prominent diagonal booms are unmistakable on the early photos.
		var foot := Vector3(side * 7.45, roof + 0.05, 11.8)
		_pipe("Boat crane base", foot + Vector3.UP * 0.22,
			0.52, 1.55, 1.49, 0.96, _upper)
		_pipe("Boat crane pedestal", foot + Vector3.UP * 1.59,
			2.55, 1.20, 0.98, 1.0, _steel)
		var low := foot + Vector3(0.0, 3.0, -0.7)
		var high := Vector3(side * 13.0, roof + 13.15, -10.1)
		_spar("Stowed crane boom lower edge", low, high, 0.33, _steel)
		_spar("Stowed crane boom upper edge", low + Vector3.UP * 0.85,
			high + Vector3.UP * 0.24, 0.32, _trim)
		for i: int in range(5):
			var a := float(i) / 5.0
			var b := float(i + 1) / 5.0
			_spar("Crane boom lattice", low.lerp(high, a),
				(low + Vector3.UP * 0.85).lerp(high + Vector3.UP * 0.24, b), 0.14, _steel)

	_group = _layer("AftDeckDetail")
	var aft := Vector3(0.0, roof + 2.90, 28.1)
	_octagon("Aft navigation cabin roof", aft,
		11.25, 0.31, 11.61, 1.3, _upper, 0.99)
	for side: float in [-1.0, 1.0]:
		_box("Aft cabin side lights", aft + Vector3(side * 5.44, -0.74, -0.30),
			Vector3(0.14, 0.50, 4.50), _glass)
		for offset: float in [-1.55, -0.52, 0.52, 1.55]:
			_box("Aft cabin window mullion", aft + Vector3(side * 5.54, -0.74, offset - 0.30),
				Vector3(0.09, 0.59, 0.14), _trim)
		var p := Vector3(side * 7.4, roof - 0.07, 31.4)
		_octagon("Aft side locker", p + Vector3.UP * 0.67,
			2.52, 1.34, 2.10, 0.32, _steel, 0.92)
		_octagon("Aft side locker lid", p + Vector3.UP * 1.40,
			2.43, 0.23, 2.02, 0.31, _upper, 0.96)
		for z: float in [-92.0, 94.0, 111.0]:
			var x: float = side * absf(_section_at(z, side)[5].x) * 0.69
			var on_deck := Vector3(x, _deck_height(z), z)
			_box("Mooring fairlead bed", on_deck + Vector3.UP * 0.17,
				Vector3(1.25, 0.37, 1.66), _steel)
			for off: float in [-0.43, 0.43]:
				_pipe("Mooring fairlead horn", on_deck + Vector3(0.0, 0.51, off),
					0.57, 0.31, 0.29, 0.9, _trim)
