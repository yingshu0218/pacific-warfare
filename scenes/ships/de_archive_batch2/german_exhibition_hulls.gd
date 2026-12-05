extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Static gallery silhouettes in display units, based on the selected photographs.

enum Exhibit { BISMARCK, TIRPITZ, GRAF_SPEE, MAX_SCHULTZ }
@export var exhibit: Exhibit = Exhibit.BISMARCK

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
const GRAF_SPEE_HULL: Array[Vector4] = [
	Vector4(-93.2, 0.11, 8.30, 0.08), Vector4(-89.8, 1.06, 8.02, 0.30),
	Vector4(-84.5, 2.81, 7.63, 1.64), Vector4(-77.0, 5.31, 7.20, 4.10),
	Vector4(-66.0, 7.93, 6.82, 6.79), Vector4(-51.0, 9.62, 6.60, 8.82),
	Vector4(-34.0, 10.57, 6.47, 10.05), Vector4(-14.0, 10.91, 6.37, 10.52),
	Vector4(8.0, 10.87, 6.33, 10.50), Vector4(26.0, 10.57, 6.30, 10.15),
	Vector4(38.0, 10.19, 6.27, 9.66), Vector4(39.0, 10.16, 5.14, 9.61),
	Vector4(54.0, 9.51, 5.09, 8.88), Vector4(69.0, 8.08, 5.04, 7.21),
	Vector4(80.5, 6.33, 4.94, 5.25), Vector4(87.0, 4.75, 4.89, 3.23),
	Vector4(91.7, 2.74, 4.88, 1.52), Vector4(93.2, 0.29, 4.87, 0.12),
]
const Z3_HULL: Array[Vector4] = [
	Vector4(-59.5, 0.09, 5.62, 0.045), Vector4(-57.9, 0.55, 5.37, 0.21),
	Vector4(-54.8, 1.56, 5.02, 0.82), Vector4(-50.0, 2.66, 4.62, 1.77),
	Vector4(-43.0, 3.74, 4.20, 2.94), Vector4(-35.0, 4.48, 3.91, 3.93),
	Vector4(-23.0, 5.08, 3.79, 4.69), Vector4(-8.0, 5.43, 3.75, 5.15),
	Vector4(5.0, 5.46, 3.70, 5.23), Vector4(9.0, 5.43, 3.66, 5.18),
	Vector4(10.1, 5.41, 2.88, 5.17), Vector4(22.0, 5.20, 2.84, 4.99),
	Vector4(34.0, 4.63, 2.79, 4.40), Vector4(45.0, 3.68, 2.73, 3.39),
	Vector4(53.1, 2.52, 2.69, 2.01), Vector4(57.4, 1.63, 2.64, 1.02),
	Vector4(59.5, 0.19, 2.63, 0.075),
]

var _trim: StandardMaterial3D
var _glass: StandardMaterial3D
var _canvas: StandardMaterial3D


func _ready() -> void:
	_hull_side = _paint("#4f6573" if exhibit != Exhibit.GRAF_SPEE else "#45505a")
	_underbody = _paint("#533a37")
	_deck = _paint("#6b5847" if exhibit != Exhibit.MAX_SCHULTZ else "#5d605b")
	_steel = _paint("#5d727f")
	_upper = _paint("#627784")
	_dark = _paint("#29373e")
	_trim = _paint("#778d98")
	_glass = _paint("#192c31")
	_canvas = _paint("#a39d8d")

	_group = _layer("Hull")
	_hull()
	_build_portlights()
	match exhibit:
		Exhibit.BISMARCK:
			_build_bismarck()
		Exhibit.TIRPITZ:
			_build_tirpitz()
		Exhibit.GRAF_SPEE:
			_build_graf_spee()
		Exhibit.MAX_SCHULTZ:
			_build_max_schultz()
	_build_weather_fittings()
	_build_weather_rails()


func _stations() -> Array[Vector4]:
	match exhibit:
		Exhibit.GRAF_SPEE:
			return GRAF_SPEE_HULL
		Exhibit.MAX_SCHULTZ:
			return Z3_HULL
	return CAPITAL_HULL


func _half_length() -> float:
	return _stations()[-1].x


func _draft() -> float:
	match exhibit:
		Exhibit.GRAF_SPEE:
			return 5.65
		Exhibit.MAX_SCHULTZ:
			return 3.24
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


func _commit(label: String, surface: SurfaceTool, material: Material) -> void:
	if exhibit == Exhibit.GRAF_SPEE and label == "Hull plating":
		# NH 59658 shows brighter local patches on the visible port shell.
		# Colors and exact edges are interpreted for the game.
		var paint_shader := Shader.new()
		paint_shader.code = """
shader_type spatial;
varying vec3 shell_pos;
uniform vec4 dark_paint : source_color = vec4(0.272, 0.314, 0.352, 1.0);
uniform vec4 light_paint : source_color = vec4(0.566, 0.582, 0.575, 1.0);

void vertex() {
	shell_pos = VERTEX;
}

void fragment() {
	float port = 1.0 - smoothstep(-0.18, -0.06, shell_pos.x);
	float bow_top = mix(0.75, 3.6, 1.0 - smoothstep(-86.0, -47.0, shell_pos.z));
	float bow = 1.0 - smoothstep(bow_top - 0.24, bow_top + 0.24, shell_pos.y);
	float middle_top = 0.44 + 1.15 * (1.0 - smoothstep(2.0, 10.0, abs(shell_pos.z + 14.0)));
	float middle = 1.0 - smoothstep(middle_top - 0.19, middle_top + 0.19, shell_pos.y);
	ALBEDO = mix(dark_paint.rgb, light_paint.rgb, port * max(bow, middle));
	ROUGHNESS = 0.86;
	SPECULAR = 0.31;
}
"""
		var paint_material := ShaderMaterial.new()
		paint_material.shader = paint_shader
		super._commit(label, surface, paint_material)
		return
	super._commit(label, surface, material)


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


func _build_graf_spee() -> void:
	var roof: float = _central_deckhouse(-1.0, 56.0, 15.5, 3.75)
	_group = _layer("Bridge")
	_octagon("Tower foot", Vector3(0.0, roof + 1.23, -15.9),
		12.4, 2.65, 14.4, 1.84, _steel, 0.91)
	_octagon("Tall tapering forward tower", Vector3(0.0, roof + 8.31, -15.6),
		10.6, 12.08, 12.0, 1.66, _steel, 0.62)
	_octagon("Lower service walk", Vector3(0.0, roof + 6.45, -15.7),
		11.4, 0.51, 10.8, 1.37, _upper)
	_bridge_rails(Vector3(0.0, roof + 6.45, -15.7), 11.4, 10.8)
	_bridge_level("Forward tower top bridge", Vector3(0.0, roof + 14.19, -16.25), 13.8, 9.7, 2.45)
	_octagon("Stepped tower cap", Vector3(0.0, roof + 18.51, -15.0),
		6.68, 3.65, 6.85, 1.28, _steel, 0.76)
	_pipe("Tower lookout ledge", Vector3(0.0, roof + 20.45, -15.0),
		0.43, 2.27, 2.35, 0.93, _upper)
	_group = _layer("Funnels")
	_funnel("Flat capped funnel", 6.9, roof, 11.75, 3.55, 1.35, 1.05)
	_group = _layer("Masts")
	_signal_mast("Fore signal staff", Vector3(0.0, roof + 20.59, -14.3), 7.6, 3.3, 0.17, 0.44)
	_aft_mast(13.4, roof, 27.0, 6.1, 2.05)
	_group = _layer("OrdinaryDeckhouses")
	_octagon("Lower aft deckhouse", Vector3(0.0, _deck_height(49.0) + 1.30, 49.0),
		11.2, 2.85, 14.0, 1.32, _steel, 0.91)
	_boats(7.85, roof, -2.7, 2.65, 8.4)
	_boats(7.6, roof, 19.8, 2.42, 7.1)


func _build_max_schultz() -> void:
	var roof: float = _central_deckhouse(-14.0, 24.0, 7.7, 2.03)
	_group = _layer("Bridge")
	_octagon("Low rectangular bridge base", Vector3(0.0, roof + 1.48, -21.7),
		6.42, 3.12, 8.6, 0.78, _steel, 0.97)
	_bridge_level("Compact enclosed bridge", Vector3(0.0, roof + 2.96, -23.0), 7.04, 6.6, 1.42)
	_box("Bridge top", Vector3(0.0, roof + 4.75, -22.28), Vector3(4.2, 0.63, 3.5), _steel)

	_group = _layer("OrdinaryDeckhouses")
	var after_roof: float = _deck_height(12.4) + 1.85
	_octagon("After funnel deckhouse", Vector3(0.0, after_roof - 1.02, 13.2),
		6.52, 2.04, 13.7, 0.78, _steel, 0.94)
	var passage_y: float = _deck_height(3.6)
	_octagon("Low amidships passage", Vector3(0.0, passage_y + 0.56, 3.8),
		4.9, 1.26, 10.4, 0.65, _upper, 0.88)
	_octagon("Low after cabin", Vector3(0.0, _deck_height(37.0) + 0.97, 37.0),
		5.63, 2.06, 10.9, 0.81, _steel, 0.94)
	_boats(3.82, roof, -11.7, 1.7, 5.62)
	_boats(3.54, after_roof, 12.25, 1.7, 5.38)

	_group = _layer("Funnels")
	_funnel("Forward funnel", -7.2, roof, 7.38, 1.59, 1.30, 0.81)
	_funnel("After funnel", 15.6, after_roof - 0.1, 6.03, 1.52, 1.22, 0.71)
	_group = _layer("Masts")
	_signal_mast("High foremast", Vector3(0.0, roof - 0.10, -11.4), 21.2, 4.47, 0.20, 1.1)
	_signal_mast("Low aftermast", Vector3(0.0, _deck_height(37.6) + 1.80, 37.6),
		8.1, 2.0, 0.13, 0.32)

	var mark := Label3D.new()
	mark.name = "Archive side marking 11"
	mark.text = "11"
	mark.font_size = 112
	mark.pixel_size = 0.021
	mark.modulate = Color("#e0dfd2")
	mark.outline_size = 0
	mark.double_sided = false
	var shell: PackedVector3Array = _section_at(-6.9, 1.0)
	mark.position = shell[4].lerp(shell[5], 0.24)
	mark.position.x += 0.12
	mark.rotation.y = PI * 0.5
	_group.add_child(mark)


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
	for fraction: float in [-0.70, -0.57, -0.46, 0.52, 0.66, 0.82]:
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


func _build_portlights() -> void:
	_group = _layer("HullPortlights")
	var half_length: float = _half_length()
	var radius: float = 0.245 if exhibit != Exhibit.MAX_SCHULTZ else 0.16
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
		if absf(row.x) < half_length * 0.968:
			stops.append(row.x)
	stops.sort()
	var height: float = 1.02 if exhibit != Exhibit.MAX_SCHULTZ else 0.71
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
