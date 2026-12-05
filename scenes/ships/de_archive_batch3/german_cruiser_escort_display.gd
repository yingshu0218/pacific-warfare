extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Static gallery forms. Stations are visual proportions for the archive viewer.

enum Exhibit { HIPPER, PRINZ_EUGEN, NUERNBERG, KOELN, Z33, T35 }
@export var exhibit: Exhibit = Exhibit.HIPPER

const LENGTHS: Array[float] = [205.0, 207.7, 181.3, 174.0, 127.0, 102.5]
const HALF_BEAMS: Array[float] = [10.9, 10.85, 8.25, 7.62, 6.10, 5.12]
const DECK_LEVELS: Array[float] = [6.45, 6.51, 5.62, 5.15, 4.36, 3.53]
const DRAFTS: Array[float] = [6.5, 6.5, 4.83, 4.67, 3.92, 3.03]

# Longitudinal fraction, deck beam fraction, deck height ratio, waterline beam fraction.
const HIPPER_PROFILE: Array[Vector4] = [
	Vector4(-1.0, 0.012, 1.39, 0.005), Vector4(-0.97, 0.14, 1.34, 0.032),
	Vector4(-0.91, 0.34, 1.24, 0.17), Vector4(-0.82, 0.56, 1.14, 0.37),
	Vector4(-0.70, 0.76, 1.06, 0.62), Vector4(-0.53, 0.91, 1.02, 0.81),
	Vector4(-0.32, 0.98, 1.0, 0.93), Vector4(-0.08, 1.0, 0.992, 0.965),
	Vector4(0.18, 0.99, 0.981, 0.95), Vector4(0.33, 0.975, 0.976, 0.926),
	Vector4(0.36, 0.97, 0.803, 0.918), Vector4(0.53, 0.91, 0.795, 0.857),
	Vector4(0.69, 0.81, 0.781, 0.738), Vector4(0.81, 0.66, 0.766, 0.556),
	Vector4(0.91, 0.48, 0.754, 0.356), Vector4(0.974, 0.26, 0.751, 0.163),
	Vector4(1.0, 0.028, 0.748, 0.012),
]
const NUERNBERG_PROFILE: Array[Vector4] = [
	Vector4(-1.0, 0.011, 1.39, 0.006), Vector4(-0.965, 0.12, 1.32, 0.027),
	Vector4(-0.904, 0.28, 1.23, 0.132), Vector4(-0.819, 0.52, 1.14, 0.313),
	Vector4(-0.69, 0.72, 1.055, 0.568), Vector4(-0.51, 0.904, 1.009, 0.812),
	Vector4(-0.31, 0.978, 0.986, 0.929), Vector4(-0.06, 1.0, 0.978, 0.971),
	Vector4(0.16, 0.983, 0.96, 0.949), Vector4(0.31, 0.948, 0.91, 0.908),
	Vector4(0.47, 0.907, 0.815, 0.86), Vector4(0.64, 0.82, 0.797, 0.747),
	Vector4(0.80, 0.62, 0.775, 0.538), Vector4(0.914, 0.42, 0.758, 0.32),
	Vector4(0.974, 0.25, 0.756, 0.142), Vector4(1.0, 0.025, 0.750, 0.012),
]
const KOELN_PROFILE: Array[Vector4] = [
	Vector4(-1.0, 0.015, 1.38, 0.007), Vector4(-0.967, 0.12, 1.32, 0.035),
	Vector4(-0.908, 0.282, 1.217, 0.146), Vector4(-0.823, 0.501, 1.136, 0.299),
	Vector4(-0.71, 0.69, 1.062, 0.534), Vector4(-0.54, 0.87, 1.009, 0.757),
	Vector4(-0.326, 0.97, 0.973, 0.905), Vector4(-0.08, 1.0, 0.966, 0.951),
	Vector4(0.17, 0.991, 0.954, 0.944), Vector4(0.34, 0.962, 0.942, 0.912),
	Vector4(0.371, 0.951, 0.781, 0.896), Vector4(0.54, 0.90, 0.768, 0.834),
	Vector4(0.71, 0.76, 0.754, 0.665), Vector4(0.84, 0.58, 0.744, 0.469),
	Vector4(0.935, 0.383, 0.736, 0.271), Vector4(0.979, 0.21, 0.732, 0.112),
	Vector4(1.0, 0.025, 0.732, 0.009),
]
const Z33_PROFILE: Array[Vector4] = [
	Vector4(-1.0, 0.015, 1.42, 0.008), Vector4(-0.97, 0.17, 1.34, 0.033),
	Vector4(-0.912, 0.36, 1.24, 0.15), Vector4(-0.833, 0.54, 1.125, 0.33),
	Vector4(-0.707, 0.733, 1.068, 0.55), Vector4(-0.546, 0.88, 1.012, 0.765),
	Vector4(-0.35, 0.962, 0.999, 0.889), Vector4(-0.13, 1.0, 0.989, 0.946),
	Vector4(0.025, 0.996, 0.974, 0.95), Vector4(0.055, 0.994, 0.775, 0.945),
	Vector4(0.25, 0.969, 0.753, 0.922), Vector4(0.45, 0.92, 0.737, 0.871),
	Vector4(0.635, 0.805, 0.725, 0.749), Vector4(0.80, 0.638, 0.72, 0.557),
	Vector4(0.91, 0.46, 0.712, 0.383), Vector4(0.98, 0.34, 0.708, 0.264),
	Vector4(1.0, 0.18, 0.705, 0.12),
]
const T35_PROFILE: Array[Vector4] = [
	Vector4(-1.0, 0.009, 1.51, 0.004), Vector4(-0.972, 0.145, 1.435, 0.033),
	Vector4(-0.912, 0.32, 1.31, 0.149), Vector4(-0.825, 0.53, 1.19, 0.31),
	Vector4(-0.704, 0.72, 1.10, 0.538), Vector4(-0.515, 0.899, 1.02, 0.781),
	Vector4(-0.303, 0.983, 0.988, 0.917), Vector4(-0.08, 1.0, 0.965, 0.947),
	Vector4(0.115, 0.988, 0.943, 0.94), Vector4(0.28, 0.96, 0.906, 0.908),
	Vector4(0.43, 0.912, 0.847, 0.857), Vector4(0.62, 0.813, 0.796, 0.745),
	Vector4(0.79, 0.62, 0.760, 0.52), Vector4(0.912, 0.413, 0.752, 0.31),
	Vector4(0.979, 0.224, 0.744, 0.122), Vector4(1.0, 0.03, 0.74, 0.015),
]

var _profile: Array[Vector4] = []
var _glass: StandardMaterial3D
var _trim: StandardMaterial3D
var _cloth: StandardMaterial3D


func _ready() -> void:
	_make_profile()
	_hull_side = _paint("#4f6571" if exhibit != Exhibit.T35 else "#435966")
	_underbody = _paint("#533932")
	_steel = _paint("#5a707a")
	_deck = _paint("#655846" if exhibit < Exhibit.Z33 else "#525a56")
	_upper = _paint("#637a85")
	_dark = _paint("#26343b")
	_glass = _paint("#173034")
	_trim = _paint("#77909a")
	_cloth = _paint("#988f7d")

	_group = _layer("Hull")
	_hull()
	_ports()
	match exhibit:
		Exhibit.HIPPER:
			_build_hipper()
		Exhibit.PRINZ_EUGEN:
			_build_prinz_eugen()
		Exhibit.NUERNBERG:
			_build_nuernberg()
		Exhibit.KOELN:
			_build_koeln()
		Exhibit.Z33:
			_build_z33()
		Exhibit.T35:
			_build_t35()
	_weather_fittings()
	_weather_rails()


func _make_profile() -> void:
	var shape: Array[Vector4] = HIPPER_PROFILE
	match exhibit:
		Exhibit.NUERNBERG:
			shape = NUERNBERG_PROFILE
		Exhibit.KOELN:
			shape = KOELN_PROFILE
		Exhibit.Z33:
			shape = Z33_PROFILE
		Exhibit.T35:
			shape = T35_PROFILE
	for row: Vector4 in shape:
		var beam: float = HALF_BEAMS[exhibit]
		_profile.append(Vector4(row.x * _half_length(), row.y * beam,
			row.z * DECK_LEVELS[exhibit], row.w * beam))


func _stations() -> Array[Vector4]:
	return _profile


func _half_length() -> float:
	return LENGTHS[exhibit] * 0.5


func _draft() -> float:
	return DRAFTS[exhibit]


func _section(row: Vector4, side: float) -> PackedVector3Array:
	var section: PackedVector3Array = super._section(row, side)
	var along: float = row.x / _half_length()
	var rake: float = 0.061 if exhibit != Exhibit.Z33 else 0.074
	var stem: float = _half_length() * rake * smoothstep(0.78, 1.0, -along)
	var stern: float = _half_length() * 0.022 * smoothstep(0.85, 1.0, along)
	for index: int in range(section.size() - 1):
		var point: Vector3 = section[index]
		var depth: float = clampf((row.z - point.y) / (row.z + _draft() * 0.32), 0.0, 1.0)
		point.z += (stem - stern) * depth
		section[index] = point
	return section


func _section_at(z: float, side: float) -> PackedVector3Array:
	for index: int in range(_profile.size() - 1):
		var a: Vector4 = _profile[index]
		var b: Vector4 = _profile[index + 1]
		if z <= b.x:
			return _section(a.lerp(b, inverse_lerp(a.x, b.x, z)), side)
	return _section(_profile[-1], side)


func _build_hipper() -> void:
	_group = _layer("Deckhouses")
	var roof: float = _deckhouse("Forward deckhouse", -7.7, Vector3(15.1, 3.96, 51.0))
	var after: float = _deckhouse("After signal house", 29.3, Vector3(11.8, 3.05, 22.8))
	_group = _layer("Bridge")
	_tower("Hipper tapered forward tower", -22.8, roof, Vector3(10.28, 8.7, 13.3), 0.81)
	_bridge("Open lower bridge wings", -23.3, roof + 8.5, Vector3(13.9, 2.20, 11.7))
	_tower("Narrow upper tower", -22.1, roof + 10.91, Vector3(6.95, 4.35, 7.6), 0.83)
	_bridge("Flat upper bridge", -22.7, roof + 15.07, Vector3(9.25, 1.8, 8.0))

	_group = _layer("Funnels")
	_funnel("Broad overhanging funnel", -1.75, roof, 12.7, 3.58, 1.32, 1.32)
	_group = _layer("Masts")
	_mast("Forward signal mast", Vector3(0.0, roof + 17.12, -21.7), 7.4, 4.15, 0.32)
	_mast("After signal mast", Vector3(0.0, after - 0.06, 22.0), 26.0, 4.77, 1.31)
	_group = _layer("ServiceDeck")
	_boats(7.57, -8.7, roof, Vector2(2.66, 8.5))
	_boats(6.72, 13.7, roof, Vector2(2.48, 7.65))
	_vents(5.29, 4.8, roof)


func _build_prinz_eugen() -> void:
	_group = _layer("Deckhouses")
	var roof: float = _deckhouse("Forward deckhouse", -6.75, Vector3(15.35, 4.07, 54.5))
	var after: float = _deckhouse("Long after deckhouse", 29.7, Vector3(13.1, 3.41, 24.8))
	_group = _layer("Bridge")
	_tower("Prinz Eugen tower foundation", -23.1, roof, Vector3(11.1, 7.62, 13.3), 0.83)
	_bridge("Rounded lower bridge wings", -23.55, roof + 7.47, Vector3(14.9, 2.40, 12.1), 0.19)
	_pipe("Rounded lower platform lip", Vector3(0.0, roof + 7.44, -27.38),
		0.37, 5.64, 5.64, 0.70, _upper)
	_tower("Tapered upper bridge support", -22.6, roof + 10.11, Vector3(8.13, 4.78, 8.61), 0.82)
	_bridge("Rounded forward walkaround", -23.1, roof + 14.67, Vector3(11.46, 1.91, 9.7), 0.18)
	_pipe("Rounded upper platform lip", Vector3(0.0, roof + 14.64, -26.26),
		0.37, 4.36, 4.36, 0.70, _upper)

	_group = _layer("Funnels")
	_funnel("Rounded oval funnel", -2.30, roof, 11.53, 3.92, 1.37, 1.02)
	_group = _layer("Masts")
	var bridge_foot := Vector3(0.0, roof + 16.80, -22.4)
	_mast("Braced bridge signal mast", bridge_foot, 9.57, 3.8, 0.72)
	_mast_braces(bridge_foot, 4.99, 2.06, 0.72, 0.24)
	_pipe("Small signal mast ledge", bridge_foot + Vector3(0.0, 5.19, 0.38),
		0.31, 0.90, 0.94, 0.90, _upper)
	_mast("Aft main signal mast", Vector3(0.0, after - 0.06, 25.2), 26.75, 5.53, 1.24)
	_group = _layer("ServiceDeck")
	_boats(7.7, -10.42, roof, Vector2(2.65, 9.22))
	_boats(6.6, 10.4, roof, Vector2(2.61, 8.2))
	_vents(5.4, 3.95, roof)


func _build_nuernberg() -> void:
	_group = _layer("Deckhouses")
	var roof: float = _deckhouse("Forward deckhouse", -9.7, Vector3(11.55, 3.54, 50.0))
	var after: float = _deckhouse("Low quarterdeck cabin", 46.5, Vector3(9.4, 2.2, 16.7))
	_group = _layer("Bridge")
	_tower("Nuernberg bridge stair-step base", -23.35, roof, Vector3(8.92, 5.68, 11.76), 0.88)
	_bridge("Stepped navigation bridge", -24.0, roof + 5.56, Vector3(11.33, 2.05, 10.43))
	_tower("Raised compact bridge tower", -23.35, roof + 7.80, Vector3(6.32, 5.65, 7.73), 0.82)
	_bridge("Short upper bridge", -23.6, roof + 13.21, Vector3(8.29, 1.47, 7.80))

	_group = _layer("Funnels")
	_funnel("Wide low single funnel", -5.0, roof, 9.67, 3.17, 1.28, 1.27)
	_group = _layer("Masts")
	_mast("Short forward pole", Vector3(0.0, roof + 14.89, -23.0), 6.1, 3.82, 0.36)
	_mast("Single funnel adjacent signal mast", Vector3(0.0, roof - 0.06, 4.6), 24.6, 4.15, 0.47)
	_mast("Short quarterdeck staff", Vector3(0.0, after - 0.08, 46.5), 6.7, 1.91, 0.28)
	_group = _layer("ServiceDeck")
	_boats(5.80, 6.81, roof, Vector2(2.33, 7.0))
	_vents(3.9, -0.4, roof)


func _build_koeln() -> void:
	_group = _layer("Deckhouses")
	var roof: float = _deckhouse("Forward deckhouse", -12.0, Vector3(10.3, 2.78, 42.0))
	var after: float = _deckhouse("After funnel deckhouse", 10.92, Vector3(9.8, 2.32, 17.04))
	_group = _layer("Bridge")
	_tower("Koeln compact stepped bridge base", -24.0, roof, Vector3(8.38, 4.76, 11.33), 0.88)
	_bridge("Compact navigation bridge", -24.9, roof + 4.56, Vector3(10.20, 2.05, 9.55))
	_tower("Short window house", -24.08, roof + 6.77, Vector3(5.43, 2.75, 6.59), 0.9)
	_octagon("Compact bridge top", Vector3(0.0, roof + 9.44, -24.08),
		6.59, 0.36, 7.11, 1.02, _upper)

	_group = _layer("Funnels")
	_funnel("Tall forward slim funnel", -7.43, roof, 10.30, 2.02, 1.32, 0.71)
	_funnel("Shorter after slim funnel", 11.6, after, 8.86, 1.85, 1.33, 0.74)
	_group = _layer("Masts")
	_mast("High bridge mast", Vector3(0.0, roof + 9.53, -23.9), 12.15, 3.02, 0.44)
	_mast("After funnel pole", Vector3(0.0, after - 0.09, 17.4), 18.18, 3.29, 0.95)
	_group = _layer("ServiceDeck")
	_boats(5.13, -6.9, roof, Vector2(2.15, 7.41))
	_boats(4.95, 9.41, after, Vector2(1.91, 6.79))
	_vents(3.56, -12.4, roof)


func _build_z33() -> void:
	_group = _layer("Deckhouses")
	var roof: float = _deckhouse("Forward deckhouse", -15.6, Vector3(8.95, 2.79, 31.4))
	var after: float = _deckhouse("After funnel deckhouse", 12.2, Vector3(7.85, 2.48, 17.2))
	var aft_cabin: float = _deckhouse("Raised after cabin", 29.3, Vector3(6.88, 2.35, 16.5))
	_group = _layer("Bridge")
	_tower("Z33 split-level bridge foundation", -22.9, roof, Vector3(8.07, 4.86, 10.85), 0.90)
	var bridge_y: float = roof + 4.70
	_bridge("Wide forward bridge deck", -23.54, bridge_y, Vector3(9.85, 1.96, 8.79))
	# Record 56711 shows a broad, solid face below the central glazing.
	# Dimensions are display approximations, not measured historical plans.
	_box("Z33 solid bridge frontage", Vector3(0.0, bridge_y - 0.26, -27.65),
		Vector3(7.10, 0.98, 0.44), _steel)
	_box("Z33 bridge fascia cap", Vector3(0.0, bridge_y + 0.25, -27.65),
		Vector3(7.20, 0.12, 0.52), _upper)
	_octagon("Upper navigation shelter", Vector3(0.0, roof + 7.67, -21.3),
		4.49, 1.82, 5.20, 0.73, _steel, 0.91)
	_box("Z33 bridge number backing", Vector3(0.0, roof + 7.56, -23.87),
		Vector3(1.56, 1.02, 0.15), _dark)
	var number := Label3D.new()
	number.name = &"Z33 white bridge number"
	number.text = "33"
	number.font_size = 100
	number.pixel_size = 0.009
	number.outline_size = 0
	number.modulate = Color("#e6e5db")
	number.position = Vector3(0.0, roof + 7.56, -23.96)
	number.rotation.y = PI
	_group.add_child(number)

	_group = _layer("Funnels")
	_funnel("Tall forward funnel", -9.06, roof, 8.57, 1.84, 1.30, 0.92)
	_funnel("Separate after funnel", 13.41, after, 7.45, 1.75, 1.27, 0.72)
	_group = _layer("Masts")
	var top := Vector3(0.0, roof + 8.49, -21.3)
	_mast("High forward signal mast", top, 16.32, 3.8, 0.37)
	_mast_braces(top, 5.87, 1.32, 0.37, 0.14)
	var crown := top + Vector3(0.0, 13.94, 0.31)
	_octagon("Z33 mast lookout platform", crown, 2.64, 0.20, 1.86, 0.34, _steel)
	_octagon("Z33 mast lookout rim", crown + Vector3(0.0, 0.23, 0.0),
		2.32, 0.35, 1.68, 0.31, _upper)
	_mast("After cabin pole", Vector3(0.0, aft_cabin - 0.09, 29.3), 10.69, 2.7, 0.51)
	_group = _layer("ServiceDeck")
	_boats(4.55, -7.79, roof, Vector2(1.92, 6.19))
	_boats(3.87, 16.03, after, Vector2(1.73, 5.33))
	_vents(3.05, -4.19, roof)

	# Visible forward outline in photo 56711, not the obscured after deck.
	_group = _layer("Z33ForedeckDisplay")
	var fitting_z: float = -40.10
	var seat_height: float = _deck_height(fitting_z)
	_pipe("Foredeck adapter", Vector3(0,seat_height + 0.06,fitting_z),
		0.53, 2.28, 2.23, 1.0, _steel)
	var shell := preload("res://assets/naval/static_exterior/de/covered_foredeck_display.tscn").instantiate() as Node3D
	shell.name = &"Z33 visible foredeck shell"
	shell.position = Vector3(0,seat_height + 0.23,fitting_z)
	_group.add_child(shell)


func _build_t35() -> void:
	_group = _layer("Deckhouses")
	var roof: float = _deckhouse("Forward deckhouse", -18.2, Vector3(7.47, 2.07, 22.9))
	var after: float = _deckhouse("After funnel deckhouse", 8.75, Vector3(6.57, 1.76, 16.3))
	var cabin: float = _deckhouse("Low after cabin", 28.7, Vector3(5.78, 1.46, 12.9))
	_group = _layer("Bridge")
	_tower("T35 short bridge base", -23.6, roof, Vector3(6.69, 3.41, 8.65), 0.88)
	_bridge("Short trial navigation bridge", -24.0, roof + 3.27, Vector3(7.72, 1.63, 6.43))
	_octagon("Short upper shelter", Vector3(0.0, roof + 5.47, -23.24),
		4.17, 0.92, 4.23, 0.68, _upper, 0.92)

	_group = _layer("Funnels")
	_funnel("Forward raked funnel", -14.15, roof, 6.66, 1.58, 1.23, 1.16, 0.43)
	_funnel("Widely spaced after funnel", 9.9, after, 6.2, 1.56, 1.22, 0.83, 0.34)
	_group = _layer("Masts")
	var foot := Vector3(0.0, roof + 5.82, -21.55)
	_mast("High braced foremast", foot, 14.10, 3.22, 0.95)
	_mast_braces(foot, 5.77, 1.26, 0.95, 0.16)
	_mast("Short pole abaft after funnel", Vector3(0.0, cabin - 0.07, 23.0), 8.42, 2.32, 0.34)
	_group = _layer("ServiceDeck")
	_boats(3.63, -12.0, roof, Vector2(1.57, 4.76))
	_boats(3.18, 3.57, after, Vector2(1.4, 4.61))
	_vents(2.45, -10.4, roof)


func _deckhouse(label: String, z: float, size: Vector3) -> float:
	var base: float = minf(_deck_height(z - size.z * 0.5), _deck_height(z + size.z * 0.5)) - 0.15
	_octagon(label, Vector3(0.0, base + size.y * 0.5, z),
		size.x, size.y, size.z, size.x * 0.13, _steel, 0.94)
	var roof: float = base + size.y
	_octagon(label + " edge", Vector3(0.0, roof - 0.05, z),
		size.x * 0.97, 0.29, size.z * 0.95, size.x * 0.14, _upper)
	return roof


func _tower(label: String, z: float, base: float, size: Vector3, taper: float) -> void:
	_octagon(label, Vector3(0.0, base + size.y * 0.5 - 0.045, z),
		size.x, size.y + 0.09, size.z, size.x * 0.14, _steel, taper)


func _bridge(label: String, z: float, base: float, size: Vector3, bevel: float = 0.12) -> void:
	var floor_center := Vector3(0.0, base, z)
	_octagon(label + " platform", floor_center, size.x, 0.40, size.z, size.x * bevel, _upper)
	var cab_width: float = size.x * 0.78
	var cab_length: float = size.z * 0.80
	_octagon(label + " window house", floor_center + Vector3(0.0, size.y * 0.5 + 0.10, 0.19),
		cab_width, size.y, cab_length, cab_width * bevel, _steel)
	var window_height: float = size.y * 0.30
	var window_y: float = base + size.y * 0.76
	var window_z: float = z + 0.19 - cab_length * 0.5 - 0.03
	_box(label + " front glazing", Vector3(0.0, window_y, window_z),
		Vector3(cab_width * 0.62, window_height, 0.12), _glass)
	for side: float in [-1.0, 1.0]:
		_box(label + " side glazing", Vector3(side * (cab_width * 0.5 + 0.016), window_y, z + 0.18),
			Vector3(0.11, window_height, cab_length * 0.60), _glass)
	for division: int in range(-2, 3):
		_box(label + " window frame", Vector3(float(division) * cab_width * 0.116, window_y, window_z - 0.064),
			Vector3(size.x * 0.010, window_height + 0.05, 0.05), _upper)
	_octagon(label + " roof", Vector3(0.0, base + size.y + 0.15, z + 0.19),
		cab_width * 1.07, 0.23, cab_length * 1.07, cab_width * bevel, _upper)
	_bridge_rail(floor_center, size, bevel)


func _bridge_rail(center: Vector3, size: Vector3, bevel: float) -> void:
	var x: float = size.x * 0.5 - 0.14
	var z: float = -size.z * 0.5 + 0.14
	var cut: float = size.x * bevel
	var height: float = clampf(size.x * 0.052, 0.32, 0.78)
	var outline: Array[Vector3] = [
		Vector3(-x, 0.18, size.z * 0.18), Vector3(-x, 0.18, z + cut),
		Vector3(-x + cut, 0.18, z), Vector3(0.0, 0.18, z),
		Vector3(x - cut, 0.18, z), Vector3(x, 0.18, z + cut),
		Vector3(x, 0.18, size.z * 0.18),
	]
	var rise := Vector3.UP * height
	for i: int in range(outline.size()):
		var foot: Vector3 = center + outline[i]
		_spar("Bridge rail stanchion", foot, foot + rise, 0.104, _trim)
		if i > 0:
			_spar("Bridge handrail", center + outline[i - 1] + rise, foot + rise, 0.118, _trim)


func _funnel(label: String, z: float, base: float, height: float, radius: float,
		elongation: float, crown: float, lean: float = 0.0) -> void:
	_pipe(label + " base", Vector3(0.0, base + 0.18, z), 0.64,
		radius * 1.16, radius * 1.10, elongation, _upper)
	var chimney := _pipe(label + " casing", Vector3(0.0, base + height * 0.5, z + lean * 0.5),
		height, radius, radius * 0.84, elongation, _steel)
	chimney.rotation.x = atan2(lean, height)
	_pipe(label + " upper band", Vector3(0.0, base + height - 0.21, z + lean), 0.61,
		radius * 0.86, radius, elongation * 1.02, _upper)
	_pipe(label + " cap", Vector3(0.0, base + height + crown * 0.36, z + lean * 1.15),
		crown, radius * 1.03, radius * 0.84, elongation * 1.05, _dark)


func _mast(label: String, foot: Vector3, height: float, yard: float, rake: float) -> void:
	var tip: Vector3 = foot + Vector3(0.0, height, rake)
	var width: float = clampf(_half_length() * 0.0030, 0.14, 0.30)
	_spar(label, foot, tip, width, _trim)
	var bar: Vector3 = foot.lerp(tip, 0.73)
	_spar(label + " yard", bar - Vector3.RIGHT * yard, bar + Vector3.RIGHT * yard, width * 0.61, _trim)
	if height > 11.0:
		var upper_bar: Vector3 = foot.lerp(tip, 0.9)
		_spar(label + " upper yard", upper_bar - Vector3.RIGHT * yard * 0.49,
			upper_bar + Vector3.RIGHT * yard * 0.49, width * 0.49, _trim)


func _mast_braces(foot: Vector3, rise: float, width: float, rake: float, thickness: float) -> void:
	var joint: Vector3 = foot + Vector3(0.0, rise, rake * 0.36)
	for side: float in [-1.0, 1.0]:
		_spar("Signal mast brace", foot + Vector3(side * width, 0.0, 0.1), joint, thickness, _trim)


func _boats(x: float, z: float, roof: float, size: Vector2) -> void:
	var width: float = size.x
	var length: float = size.y
	for side: float in [-1.0, 1.0]:
		var p := Vector3(side * x, roof, z)
		_box("Boat shelf", Vector3(side * (x - width * 0.28), roof - 0.07, z),
			Vector3(width * 1.56, 0.39, length * 1.11), _steel)
		for fore_aft: float in [-0.25, 0.25]:
			_octagon("Boat cradle", p + Vector3(0.0, 0.24, length * fore_aft),
				width, 0.48, width * 0.61, width * 0.13, _steel, 0.84)
		_octagon("Boat hull", p + Vector3.UP * 0.59, width,
			0.54, length, width * 0.33, _cloth, 1.10)
		_octagon("Boat canvas cover", p + Vector3.UP * 0.85, width * 1.07,
			0.14, length * 1.04, width * 0.33, _deck, 0.92)


func _vents(x: float, z: float, roof: float) -> void:
	var size: float = _half_length() * 0.011
	for side: float in [-1.0, 1.0]:
		var p := Vector3(side * x, roof + size * 0.38, z)
		_pipe("Vent trunk", p, size * 0.91, size * 0.32, size * 0.29, 1.0, _upper)
		_box("Vent hood", p + Vector3(0.0, size * 0.46, -size * 0.14),
			Vector3(0.73, 0.35, 0.84) * size, _steel)


func _ports() -> void:
	_group = _layer("HullPortlights")
	var half_length: float = _half_length()
	var radius: float = 0.205 if exhibit < Exhibit.Z33 else 0.155
	for start: float in [-0.7, -0.27, 0.5]:
		for i: int in range(6):
			var z: float = half_length * (start + float(i) * 0.038)
			for side: float in [-1.0, 1.0]:
				var shell: PackedVector3Array = _section_at(z, side)
				var p: Vector3 = shell[4].lerp(shell[5], 0.44)
				p.x += side * 0.029
				var opening: MeshInstance3D = _pipe("Hull portlight", p, 0.15, radius, radius, 1.0, _glass)
				opening.rotation.z = PI * 0.5


func _weather_fittings() -> void:
	_group = _layer("WeatherFittings")
	var half_length: float = _half_length()
	var scale_ratio: float = half_length / 97.0
	for fraction: float in [-0.72, -0.56, 0.53, 0.67, 0.81]:
		var z: float = half_length * fraction
		var y: float = _deck_height(z)
		var width: float = scale_ratio * 3.16
		_box("Flush hatch coaming", Vector3(0.0, y + 0.05, z),
			Vector3(width, 0.29, width * 0.86), _steel)
		_box("Hatch cover", Vector3(0.0, y + 0.22, z),
			Vector3(width * 0.94, 0.15, width * 0.81), _upper)
	for fraction: float in [-0.87, -0.78, 0.73, 0.90]:
		var z: float = half_length * fraction
		for side: float in [-1.0, 1.0]:
			var edge: Vector3 = _section_at(z, side)[5]
			_pipe("Deck bollard", Vector3(edge.x * 0.68, edge.y + 0.12, z),
				0.48 * scale_ratio + 0.12, 0.27 * scale_ratio, 0.27 * scale_ratio, 1.0, _upper)

	var bow_z: float = -half_length * 0.84
	var bow_y: float = _deck_height(bow_z)
	var lead_z: float = -half_length * 0.901
	for side: float in [-1.0, 1.0]:
		var x: float = side * scale_ratio * 1.22
		_box("Mooring bed", Vector3(x, bow_y + 0.095, bow_z),
			Vector3(1.55, 0.44, 1.47) * scale_ratio, _steel)
		_pipe("Capstan", Vector3(x, bow_y + 0.385 * scale_ratio, bow_z),
			0.58 * scale_ratio, 0.37 * scale_ratio, 0.32 * scale_ratio, 1.0, _upper)
		_spar("Mooring chain", Vector3(x, bow_y + 0.13, bow_z - 0.49),
			Vector3(x * 0.72, _deck_height(lead_z) + 0.06, lead_z), 0.13 * scale_ratio, _dark)
	var aft_z: float = half_length * 0.941
	_spar("Quarterdeck staff", Vector3(0.0, _deck_height(aft_z) - 0.095, aft_z),
		Vector3(0.0, _deck_height(aft_z) + 2.65 * scale_ratio, aft_z + 0.34), 0.12, _trim)


func _weather_rails() -> void:
	_group = _layer("WeatherDeckRails")
	var half_length: float = _half_length()
	var positions: Array[float] = []
	for i: int in range(34):
		positions.append(half_length * lerpf(-0.968, 0.969, float(i) / 33.0))
	for row: Vector4 in _profile:
		if absf(row.x) < half_length * 0.968:
			positions.append(row.x)
	positions.sort()
	var height: float = 0.87 if exhibit < Exhibit.Z33 else 0.71
	for side: float in [-1.0, 1.0]:
		var last: Vector3 = Vector3.ZERO
		for i: int in range(positions.size()):
			var edge: Vector3 = _section_at(positions[i], side)[5]
			edge.x = side * maxf(absf(edge.x) - 0.21, 0.03)
			var top: Vector3 = edge + Vector3.UP * height
			if i % 2 == 0 or i == positions.size() - 1:
				_spar("Deck rail stanchion", edge - Vector3.UP * 0.10, top, 0.11, _trim)
			if i > 0 and not top.is_equal_approx(last):
				_spar("Deck handrail", last, top, 0.126, _trim)
				var down: Vector3 = Vector3.DOWN * height * 0.5
				_spar("Deck middle railing", last + down, top + down, 0.089, _trim)
			last = top


func _commit(label: String, surface: SurfaceTool, material: Material) -> void:
	if exhibit == Exhibit.HIPPER and label == "Hull plating":
		# Near-port tonal blocks visible on NH 71399. Approximate grayscale values and borders.
		var shader := Shader.new()
		shader.code = """
shader_type spatial;
varying vec3 shell;
uniform vec4 neutral_gray : source_color = vec4(0.31, 0.37, 0.41, 1.0);
uniform vec4 shaded_gray : source_color = vec4(0.24, 0.29, 0.32, 1.0);
void vertex() {
	shell = VERTEX;
}
void fragment() {
	float side = 1.0 - smoothstep(-0.22, -0.10, shell.x);
	float z = shell.z + 2.53 * shell.y;
	float first = smoothstep(-48.0, -46.5, z) * (1.0 - smoothstep(-21.5, -20.0, z));
	float second = smoothstep(4.0, 5.5, z) * (1.0 - smoothstep(45.0, 47.0, z));
	ALBEDO = mix(neutral_gray.rgb, shaded_gray.rgb, side * max(first, second));
	ROUGHNESS = 0.86;
	SPECULAR = 0.30;
}
"""
		var tone := ShaderMaterial.new()
		tone.shader = shader
		super._commit(label, surface, tone)
		return
	super._commit(label, surface, material)
