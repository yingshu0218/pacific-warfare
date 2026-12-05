extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Static exhibition silhouette derived from the selected archive photographs.

@export_enum("Scharnhorst 1939", "Gneisenau 1939–1940") var layout: int = 0

const SCHARNHORST: Array[Vector4] = [
	Vector4(-117.5, 0.18, 10.6, 0.06), Vector4(-114.0, 1.40, 10.3, 0.22),
	Vector4(-109.2, 3.25, 9.8, 1.20), Vector4(-103.4, 5.45, 9.3, 2.75),
	Vector4(-96.0, 7.45, 8.8, 4.65), Vector4(-85.5, 10.45, 8.2, 7.72),
	Vector4(-74.0, 12.65, 7.8, 10.55), Vector4(-59.0, 14.45, 7.55, 12.85),
	Vector4(-41.5, 15.25, 7.45, 14.23), Vector4(-21.5, 15.55, 7.37, 14.95),
	Vector4(0.0, 15.55, 7.32, 15.03), Vector4(23.0, 15.43, 7.29, 14.83),
	Vector4(40.0, 15.08, 7.24, 14.35), Vector4(45.0, 14.76, 6.25, 13.96),
	Vector4(59.0, 14.10, 6.14, 13.23), Vector4(75.0, 12.55, 6.01, 11.91),
	Vector4(89.0, 10.40, 5.86, 9.36), Vector4(101.0, 7.65, 5.73, 6.50),
	Vector4(109.0, 5.75, 5.60, 4.70), Vector4(114.5, 3.95, 5.52, 2.94),
	Vector4(116.7, 2.38, 5.49, 1.38), Vector4(117.5, 0.34, 5.48, 0.11),
]
const GNEISENAU: Array[Vector4] = [
	Vector4(-117.5, 0.18, 10.2, 0.06), Vector4(-113.8, 1.45, 9.86, 0.28),
	Vector4(-108.5, 3.19, 9.39, 1.17), Vector4(-102.7, 5.20, 8.98, 2.82),
	Vector4(-95.0, 7.43, 8.58, 4.90), Vector4(-84.0, 10.20, 8.07, 7.69),
	Vector4(-71.0, 12.58, 7.65, 10.66), Vector4(-56.0, 14.39, 7.39, 12.97),
	Vector4(-40.0, 15.15, 7.27, 14.21), Vector4(-20.5, 15.49, 7.19, 14.91),
	Vector4(0.0, 15.50, 7.14, 14.98), Vector4(20.0, 15.40, 7.11, 14.79),
	Vector4(34.5, 15.12, 7.08, 14.40), Vector4(41.0, 14.77, 6.08, 14.00),
	Vector4(57.0, 14.01, 5.99, 13.23), Vector4(74.0, 12.50, 5.86, 11.79),
	Vector4(89.0, 10.34, 5.74, 9.47), Vector4(102.0, 7.49, 5.64, 6.66),
	Vector4(109.5, 5.83, 5.52, 4.72), Vector4(114.4, 3.86, 5.49, 2.82),
	Vector4(116.7, 2.43, 5.46, 1.34), Vector4(117.5, 0.36, 5.43, 0.13),
]

var _rails: StandardMaterial3D
var _glazing: StandardMaterial3D
var _canvas: StandardMaterial3D


func _ready() -> void:
	_hull_side = _paint("#526977")
	_underbody = _paint("#583b36")
	_dark = _paint("#26343c")
	_deck = _paint("#6c5745")
	_steel = _paint("#5d727f")
	_upper = _paint("#71848d")
	_rails = _paint("#899ca4")
	_glazing = _paint("#14292f")
	_canvas = _paint("#a59f90")

	_group = _layer("Hull")
	_hull()
	_add_portlights()
	var bridge_z: float = _bridge_position()
	var funnel_z: float = _funnel_position()
	var deckhouse_y: float = _deck_height(bridge_z) - 0.15
	var roof_y: float = deckhouse_y + 5.0
	_build_center_house(bridge_z, deckhouse_y, roof_y)
	_build_bridge(bridge_z, roof_y)
	_build_funnel(funnel_z, roof_y)
	_build_masts(bridge_z, roof_y)
	_add_deck_fittings(funnel_z, roof_y)
	_add_rails()


func _build_center_house(bridge_z: float, deckhouse_y: float, roof_y: float) -> void:
	_group = _layer("Deckhouses")
	_octagon("Center deckhouse", Vector3(0.0, deckhouse_y + 2.4, _deckhouse_position(bridge_z)),
		20.9, 4.8, 63.0, 2.5, _steel, 0.93)
	_octagon("Deckhouse weather edge", Vector3(0.0, roof_y - 0.17, _deckhouse_position(bridge_z)),
		20.3, 0.56, 60.3, 2.35, _upper)

func _bridge_position() -> float:
	return -8.0 if layout == 0 else -12.0


func _funnel_position() -> float:
	return 17.0 if layout == 0 else 10.0


func _deckhouse_position(bridge_z: float) -> float:
	return bridge_z + 10.5


func _aft_mast_position() -> float:
	return 49.0 if layout == 0 else 26.0


func _stations() -> Array[Vector4]:
	return SCHARNHORST if layout == 0 else GNEISENAU


func _half_length() -> float:
	return 117.5


func _draft() -> float:
	return 6.4


func _section(row: Vector4, side: float) -> PackedVector3Array:
	var ring: PackedVector3Array = super._section(row, side)
	# Rake the outer stem under its flared deck edge while keeping deck and shell coincident.
	var rake: float = (9.7 if layout == 0 else 8.7) * smoothstep(94.0, 117.5, -row.x)
	var tuck: float = 2.6 * smoothstep(103.0, 117.5, row.x)
	for i: int in range(ring.size() - 1):
		var point: Vector3 = ring[i]
		var depth: float = clampf((row.z - point.y) / (row.z + 3.2), 0.0, 1.0)
		point.z += (rake - tuck) * depth
		ring[i] = point
	return ring


func _build_bridge(z: float, roof: float) -> void:
	_group = _layer("Bridge")
	var tower_width: float = 12.9 if layout == 0 else 13.6
	_octagon("Lower tapered tower", Vector3(0.0, roof + 4.18, z), tower_width,
		8.8, 17.3, 2.05, _steel, 0.82)
	_octagon("Lower bridge platform", Vector3(0.0, roof + 8.28, z - 0.5),
		16.4, 0.89, 17.4, 2.18, _upper)
	_octagon("Enclosed lower bridge", Vector3(0.0, roof + 9.9, z - 1.0),
		13.2, 2.64, 13.0, 1.8, _steel)
	_box("Lower bridge front window band", Vector3(0.0, roof + 10.35, z - 7.47),
		Vector3(8.8, 0.76, 0.24), _glazing)
	for side: float in [-1.0, 1.0]:
		_box("Lower bridge side windows", Vector3(side * 6.55, roof + 10.35, z - 1.12),
			Vector3(0.22, 0.76, 6.2), _glazing)
	for divider: int in range(-2, 3):
		_box("Lower bridge window frame", Vector3(float(divider) * 1.58, roof + 10.35, z - 7.60),
			Vector3(0.15, 0.80, 0.12), _upper)
	_octagon("Lower bridge roof", Vector3(0.0, roof + 11.33, z - 1.0),
		13.8, 0.48, 13.45, 1.95, _upper)
	_octagon("Upper tapered tower", Vector3(0.0, roof + 14.15, z + 0.7),
		8.55, 5.7, 9.4, 1.45, _steel, 0.86)
	_octagon("Upper walkaround platform", Vector3(0.0, roof + 16.77, z + 0.32),
		11.7, 0.65, 11.2, 1.82, _upper)
	_octagon("Upper bridge cab", Vector3(0.0, roof + 18.05, z + 0.12),
		8.6, 2.2, 8.8, 1.25, _steel)
	_box("Upper bridge front window band", Vector3(0.0, roof + 18.39, z - 4.23),
		Vector3(5.72, 0.68, 0.21), _glazing)
	for side: float in [-1.0, 1.0]:
		_box("Upper bridge side windows", Vector3(side * 4.25, roof + 18.39, z + 0.05),
			Vector3(0.22, 0.67, 4.95), _glazing)
	for divider: int in range(-1, 2):
		_box("Upper bridge window frame", Vector3(float(divider) * 1.5, roof + 18.39, z - 4.35),
			Vector3(0.13, 0.72, 0.10), _upper)
	_octagon("Upper bridge roof", Vector3(0.0, roof + 19.23, z + 0.12),
		9.25, 0.54, 9.24, 1.55, _upper)
	_octagon("Open navigation platform", Vector3(0.0, roof + 20.05, z + 0.72),
		5.9, 1.12, 6.0, 1.18, _upper, 0.93)


func _build_funnel(z: float, roof: float) -> void:
	_group = _layer("Funnel")
	var height: float = 12.0 if layout == 0 else 11.3
	var radius: float = 4.22 if layout == 0 else 4.68
	var top: float = roof + height
	_pipe("Raised funnel stool", Vector3(0.0, roof + 0.48, z), 1.23,
		radius + 0.7, radius + 0.5, 1.38, _upper)
	_pipe("Oval funnel casing", Vector3(0.0, roof + height * 0.5, z), height,
		radius, radius * 0.88, 1.4, _steel)
	_pipe("Funnel shoulder band", Vector3(0.0, top - 0.84, z), 0.83,
		radius * 0.91, radius * 0.98, 1.44, _upper)
	_pipe("Dark funnel cap", Vector3(0.0, top + 0.28, z), 1.5,
		radius * 0.99, radius * 0.88, 1.44, _dark)
	_pipe("Funnel lip", Vector3(0.0, top + 1.04, z), 0.27,
		radius * 0.89, radius * 0.89, 1.44, _dark)


func _build_masts(bridge_z: float, roof: float) -> void:
	_group = _layer("Masts")
	var fore_y: float = roof + 20.48
	var fore_z: float = bridge_z + 0.8
	_pipe("Fore signal mast", Vector3(0.0, fore_y + 4.75, fore_z),
		9.70, 0.27, 0.11, 1.0, _rails)
	_spar("Fore signal yard", Vector3(-3.65, fore_y + 6.6, fore_z),
		Vector3(3.65, fore_y + 6.6, fore_z), 0.19, _rails)
	var main_z: float = _aft_mast_position()
	var foot_y: float = _deck_height(main_z) if layout == 0 else roof
	if layout == 0:
		_octagon("Aft mast deckhouse", Vector3(0.0, foot_y + 1.45, main_z),
			12.25, 3.3, 17.5, 1.85, _steel, 0.91)
		foot_y += 2.94
	_octagon("Main mast platform", Vector3(0.0, foot_y + 0.25, main_z),
		7.48, 0.64, 7.2, 1.03, _upper)
	var join_y: float = foot_y + (15.2 if layout == 0 else 13.8)
	var top_y: float = 52.1 if layout == 0 else 49.4
	_spar("Main mast upright", Vector3(0.0, foot_y + 0.34, main_z + 0.8),
		Vector3(0.0, top_y, main_z - 0.75), 0.38, _rails)
	for side: float in [-1.0, 1.0]:
		_spar("Main mast brace", Vector3(side * 2.83, foot_y + 0.46, main_z + 2.5),
			Vector3(0.0, join_y, main_z + 0.18), 0.35, _steel)
	_pipe("Signal platform", Vector3(0.0, join_y, main_z + 0.26), 0.52,
		1.70, 1.80, 0.83, _upper)
	_spar("Main signal yard", Vector3(-6.1, top_y - 8.0, main_z - 0.45),
		Vector3(6.1, top_y - 8.0, main_z - 0.45), 0.22, _rails)
	_spar("Upper signal yard", Vector3(-3.57, top_y - 3.2, main_z - 0.5),
		Vector3(3.57, top_y - 3.2, main_z - 0.5), 0.16, _rails)


func _add_deck_fittings(funnel_z: float, roof: float) -> void:
	_group = _layer("DeckFittings")
	var hatch_positions: Array[Vector3] = [
		Vector3(0.0, 3.65, -89.0), Vector3(0.0, 4.65, -72.0),
		Vector3(-4.8, 2.35, -59.0), Vector3(4.8, 2.35, -59.0),
		Vector3(0.0, 5.15, 75.0), Vector3(0.0, 3.05, 93.0), Vector3(0.0, 2.0, 104.0),
	]
	for hatch: Vector3 in hatch_positions:
		var y: float = _deck_height(hatch.z)
		_box("Low deck hatch coaming", Vector3(hatch.x, y + 0.14, hatch.z),
			Vector3(hatch.y, 0.35, hatch.y * 0.81), _steel)
		_box("Flush hatch lid", Vector3(hatch.x, y + 0.35, hatch.z),
			Vector3(hatch.y - 0.19, 0.16, hatch.y * 0.76), _upper)
	for z: float in [-103.0, -80.0, 82.0, 108.0]:
		var w: float = _deck_edge(z) * 0.65
		for direction: float in [-1.0, 1.0]:
			_pipe("Mooring bollard", Vector3(direction * w, _deck_height(z) + 0.37, z),
				0.84, 0.37, 0.34, 1.0, _upper)
	var mooring_top: float = _deck_height(-97.0)
	_box("Anchor handling bed", Vector3(0.0, mooring_top + 0.23, -97.0),
		Vector3(4.8, 0.65, 2.4), _steel)
	for side: float in [-1.0, 1.0]:
		_pipe("Mooring capstan", Vector3(side * 1.38, mooring_top + 1.11, -97.0),
			1.29, 0.59, 0.49, 1.0, _upper)
		_spar("Bow chain run", Vector3(side * 1.38, mooring_top + 0.54, -98.05),
			Vector3(side * 1.04, _deck_height(-108.0) + 0.14, -108.0), 0.23, _dark)
	for direction: float in [-1.0, 1.0]:
		for boat_offset: float in [-9.5, 6.25]:
			_add_boat(direction, funnel_z + boat_offset, roof)
		for vent_offset: float in [-7.5, 7.5]:
			_pipe("Cowl base", Vector3(direction * 6.8, roof + 0.8, funnel_z + vent_offset),
				1.8, 0.59, 0.59, 1.0, _upper)
			_box("Cowl hood", Vector3(direction * 6.8, roof + 1.71, funnel_z + vent_offset - 0.22),
				Vector3(1.15, 0.8, 1.56), _steel)
	var stern_y: float = _deck_height(114.5)
	_spar("Stern staff", Vector3(0.0, stern_y - 0.13, 114.5),
		Vector3(0.0, stern_y + 3.6, 115.05), 0.16, _rails)


func _add_boat(side: float, z: float, roof: float) -> void:
	var x: float = side * 11.9
	_box("Boat gallery shelf", Vector3(side * 10.75, roof - 0.15, z),
		Vector3(5.32, 0.58, 12.0), _steel)
	for offset: float in [-2.75, 2.75]:
		_octagon("Boat cradle", Vector3(x, roof + 0.49, z + offset),
			3.45, 1.10, 1.86, 0.46, _steel, 0.86)
	_octagon("Lifeboat hull", Vector3(x, roof + 1.30, z), 3.52, 1.14, 9.24,
		1.16, _canvas, 1.08)
	_octagon("Lifeboat cover", Vector3(x, roof + 1.91, z), 3.34, 0.25, 8.9,
		1.11, _deck, 0.91)


func _add_portlights() -> void:
	_group = _layer("HullPortlights")
	var stations: Array[Vector4] = _stations()
	for row_start: float in [-86.0, -47.0, 57.0]:
		for index: int in range(7):
			var z: float = row_start + float(index) * 5.3
			for i: int in range(stations.size() - 1):
				var a: Vector4 = stations[i]
				var b: Vector4 = stations[i + 1]
				if z > b.x:
					continue
				var profile: Vector4 = a.lerp(b, inverse_lerp(a.x, b.x, z))
				for side: float in [-1.0, 1.0]:
					var outer: PackedVector3Array = _section(profile, side)
					var p: Vector3 = outer[4].lerp(outer[5], 0.67)
					p.x += side * 0.022
					var frame: MeshInstance3D = _pipe("Portlight frame", p, 0.17, 0.28, 0.28, 1.0, _steel)
					frame.rotate_z(PI * 0.5)
					p.x += side * 0.078
					var glass: MeshInstance3D = _pipe("Portlight glass", p, 0.12, 0.207, 0.207, 1.0, _glazing)
					glass.rotate_z(PI * 0.5)
				break


func _deck_edge(z: float) -> float:
	var stations: Array[Vector4] = _stations()
	for i: int in range(stations.size() - 1):
		var a: Vector4 = stations[i]
		var b: Vector4 = stations[i + 1]
		if z <= b.x:
			return lerpf(a.y, b.y, inverse_lerp(a.x, b.x, z))
	return stations[-1].y


func _add_rails() -> void:
	_group = _layer("WeatherDeckRailings")
	for side: float in [-1.0, 1.0]:
		var last_top: Vector3 = Vector3.ZERO
		for i: int in range(35):
			var z: float = lerpf(-114.0, 114.0, float(i) / 34.0)
			var at_deck := Vector3(side * maxf(_deck_edge(z) - 0.38, 0.08), _deck_height(z), z)
			var rail_top: Vector3 = at_deck + Vector3.UP * 1.03
			_spar("Rail stanchion", at_deck - Vector3.UP * 0.15, rail_top, 0.142, _rails)
			if i > 0:
				_spar("Rail handline", last_top, rail_top, 0.152, _rails)
			last_top = rail_top
