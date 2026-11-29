class_name IowaShip
extends Node3D

const GEOMETRY = preload("iowa_geometry.gd")
const FOUNDATION_SCRIPT = preload("iowa_mount_foundation.gd")
const MAIN_TURRET_SCENE: PackedScene = preload("../scenes/weapons/main_16in_three_gun.tscn")
const SECONDARY_TWIN_SCENE: PackedScene = preload("../scenes/weapons/secondary_5in38_twin.tscn")
const BOFORS_QUAD_SCENE: PackedScene = preload("../scenes/weapons/bofors_40mm_quad.tscn")
const OERLIKON_SINGLE_SCENE: PackedScene = preload("../scenes/weapons/oerlikon_20mm_single.tscn")
const AIRCRAFT_CATAPULT_SCENE: PackedScene = preload("../scenes/equipment/aircraft_catapult_turntable.tscn")
const AIRCRAFT_CRANE_SCENE: PackedScene = preload("../scenes/equipment/aircraft_crane_lattice.tscn")
const SIMULATION_SCRIPT = preload("iowa_simulation.gd")

@export var viewer_motion_enabled: bool = true
@export var batch_static_parts: bool = true

var geometry_parent: Node3D
var hull_root: Node3D
var superstructure_root: Node3D
var bridge_root: Node3D
var platforms_root: Node3D
var mast_root: Node3D
var funnel_root: Node3D
var aft_tower_root: Node3D
var mount_foundations_root: Node3D
var equipment_root: Node3D
var simulation: IowaSimulation
# Gallery can depict date-specific equipment without replacing the abstract game socket.
var archive_verified_aa_only: bool = true
var weapon_mounts: Array[IowaWeaponMount] = []
var mount_index: Dictionary = {}
var configuration: Dictionary = {}
var palette: Dictionary = {}
var hull_stations: Array[Dictionary] = []
var main_mounts: Dictionary = {}
var platform_hosts: Dictionary = {}
var battery_deck_root: Node3D

func _ready() -> void:
	configuration = _load_configuration()
	_make_palette()
	_create_module_hierarchy()
	geometry_parent = hull_root
	_build_hull()
	_build_superstructure()
	geometry_parent = equipment_root
	_build_deck_equipment()
	_build_mounts()
	for mount: IowaWeaponMount in weapon_mounts:
		mount.apply_fleet_gray(palette.turret)
	if batch_static_parts:
		_batch_static_tree(self)
	if viewer_motion_enabled:
		simulation = SIMULATION_SCRIPT.new() as IowaSimulation
		simulation.name = "IowaFixedStepSimulation"
		add_child(simulation)
		simulation.configure(self, weapon_mounts)

func _create_module_hierarchy() -> void:
	hull_root = _add_module(self, "Hull")
	superstructure_root = _add_module(self, "Superstructure")
	bridge_root = _add_module(superstructure_root, "Bridge")
	platforms_root = _add_module(superstructure_root, "Platforms")
	mast_root = _add_module(superstructure_root, "Mast")
	funnel_root = _add_module(superstructure_root, "Funnel")
	aft_tower_root = _add_module(superstructure_root, "AfterTower")
	mount_foundations_root = _add_module(self, "MountFoundations")
	equipment_root = _add_module(self, "Equipment")

func _add_module(parent: Node3D, module_name: String) -> Node3D:
	var module: Node3D = Node3D.new()
	module.name = module_name
	parent.add_child(module)
	return module

func _load_configuration() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir().path_join("../data/december_1944.json")))
	if parsed is Dictionary:
		return parsed
	push_error("Could not read Iowa configuration data")
	return {}

func _make_palette() -> void:
	# Shared fleet gray. Retain historic paint data on disk for research, not as a UI style.
	var fleet_gray: StandardMaterial3D = GEOMETRY.material(Color("596169"))
	palette = {
		"hull": fleet_gray,
		"hull_below": fleet_gray,
		"hull_edge": GEOMETRY.material(Color("454f57"), 0.72),
		"deck": GEOMETRY.material(Color("474e53"), 0.9),
		"deck_detail": GEOMETRY.material(Color("46535c"), 0.82),
		"superstructure": fleet_gray,
		"superstructure_dark": GEOMETRY.material(Color("555e66"), 0.82),
		"turret": fleet_gray,
		"turret_roof": GEOMETRY.material(Color("596169"), 0.82),
		"barbettes": fleet_gray,
		"gunmetal": GEOMETRY.material(Color("414a50"), 0.68, 0.18),
		"steel": GEOMETRY.material(Color("778087"), 0.72, 0.12),
		"railings": GEOMETRY.material(Color("81898d"), 0.74, 0.08),
		"dark_glass": GEOMETRY.material(Color("202d34"), 0.32, 0.16),
		"port_buckler": GEOMETRY.material(Color("343d42"), 0.96),
		"seat": GEOMETRY.material(Color("465056"), 0.86),
		"mast": GEOMETRY.material(Color("64717b"), 0.78),
		"waterline": fleet_gray
	}

func _make_hull_stations() -> void:
	hull_stations.clear()
	var raw: Array[Array] = [
		[-135.2, 0.18, 8.5, -8.5], [-130.0, 1.5, 8.2, -10.0], [-120.0, 3.0, 7.8, -11.3],
		[-105.0, 5.5, 7.0, -11.3], [-88.0, 8.2, 6.2, -11.3], [-72.0, 10.7, 5.7, -11.3],
		[-58.8, 12.0, 5.5, -11.3], [-40.0, 14.1, 5.4, -11.3], [-23.0, 15.5, 5.35, -11.3],
		[-5.0, 16.5, 5.3, -11.3], [15.0, 16.5, 5.3, -11.3], [35.0, 16.3, 5.25, -11.3],
		[55.0, 15.7, 5.2, -11.3], [75.0, 14.0, 5.2, -11.3], [95.0, 11.2, 5.2, -11.3],
		[113.0, 8.3, 5.2, -10.9], [125.0, 6.0, 5.2, -9.6], [132.0, 4.0, 5.2, -7.6], [135.2, 0.3, 5.2, -6.0]
	]
	for row: Array in raw:
		hull_stations.append({"z": float(row[0]), "breadth": float(row[1]), "deck_y": float(row[2]), "keel_y": float(row[3])})
	var control_stations: Array[Dictionary] = []
	for station: Dictionary in hull_stations:
		control_stations.append(station)
	hull_stations = _interpolate_hull_stations(control_stations, 4)

func _interpolate_hull_stations(control_stations: Array[Dictionary], subdivisions: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if control_stations.size() < 2:
		return control_stations.duplicate()
	for section_index: int in range(control_stations.size() - 1):
		var first: Dictionary = control_stations[section_index]
		var second: Dictionary = control_stations[section_index + 1]
		for subdivision: int in range(subdivisions):
			var amount: float = float(subdivision) / float(subdivisions)
			var sample: Dictionary = {
				"z": lerpf(float(first["z"]), float(second["z"]), amount),
				"breadth": _interpolate_hull_value(control_stations, section_index, amount, "breadth"),
				"deck_y": _interpolate_hull_value(control_stations, section_index, amount, "deck_y"),
				"keel_y": _interpolate_hull_value(control_stations, section_index, amount, "keel_y")
			}
			result.append(sample)
	result.append(control_stations.back().duplicate())
	return result

func _interpolate_hull_value(stations: Array[Dictionary], section_index: int, amount: float, component: String) -> float:
	var first: Dictionary = stations[section_index]
	var second: Dictionary = stations[section_index + 1]
	var previous: Dictionary = stations[maxi(0, section_index - 1)]
	var following: Dictionary = stations[mini(stations.size() - 1, section_index + 2)]
	var z0: float = float(first["z"])
	var z1: float = float(second["z"])
	var interval: float = z1 - z0
	var v0: float = float(first[component])
	var v1: float = float(second[component])
	var slope0: float = (v1 - v0) / interval
	var slope1: float = slope0
	if section_index > 0:
		slope0 = (v1 - float(previous[component])) / (z1 - float(previous["z"]))
	if section_index + 2 < stations.size():
		slope1 = (float(following[component]) - v0) / (float(following["z"]) - z0)
	var amount_squared: float = amount * amount
	var amount_cubed: float = amount_squared * amount
	var value: float = (2.0 * amount_cubed - 3.0 * amount_squared + 1.0) * v0
	value += (amount_cubed - 2.0 * amount_squared + amount) * slope0 * interval
	value += (-2.0 * amount_cubed + 3.0 * amount_squared) * v1
	value += (amount_cubed - amount_squared) * slope1 * interval
	return clampf(value, minf(v0, v1), maxf(v0, v1))

func _deck_height_at(z_value: float) -> float:
	if hull_stations.is_empty():
		_make_hull_stations()
	if z_value <= float(hull_stations[0]["z"]):
		return float(hull_stations[0]["deck_y"])
	for index: int in range(hull_stations.size() - 1):
		var first: Dictionary = hull_stations[index]
		var second: Dictionary = hull_stations[index + 1]
		if z_value <= float(second["z"]):
			var amount: float = inverse_lerp(float(first["z"]), float(second["z"]), z_value)
			return lerpf(float(first["deck_y"]), float(second["deck_y"]), amount)
	return float(hull_stations.back()["deck_y"])

func _half_breadth_at(z_value: float) -> float:
	for index: int in range(hull_stations.size() - 1):
		var first: Dictionary = hull_stations[index]
		var second: Dictionary = hull_stations[index + 1]
		if z_value <= float(second["z"]):
			var amount: float = inverse_lerp(float(first["z"]), float(second["z"]), z_value)
			return lerpf(float(first["breadth"]), float(second["breadth"]), amount)
	return float(hull_stations.back()["breadth"])

func _build_hull() -> void:
	_make_hull_stations()
	GEOMETRY.add_lofted_hull(geometry_parent, hull_stations, palette.hull)
	GEOMETRY.add_weather_deck(geometry_parent, hull_stations, palette.deck)
	_build_waterline_details()
	_build_propulsion_and_rudder()
	_build_hull_bulwarks()

func _build_waterline_details() -> void:
	GEOMETRY.add_beam(geometry_parent, "CenterlineKeel", Vector3(0.0, -10.9, -89.0), Vector3(0.0, -10.9, 112.0), 0.6, palette.hull_edge, 10)
	for side: float in [-1.0, 1.0]:
		GEOMETRY.add_beam(geometry_parent, "BilgeKeel", Vector3(side * 11.0, -6.3, -50.0), Vector3(side * 12.1, -6.3, 68.0), 0.42, palette.hull_edge, 8)

func _build_hull_bulwarks() -> void:
	for side: float in [-1.0, 1.0]:
		for index: int in range(2, hull_stations.size() - 2):
			var first: Dictionary = hull_stations[index]
			var second: Dictionary = hull_stations[index + 1]
			var first_point: Vector3 = Vector3(side * (float(first["breadth"]) - 0.08), float(first["deck_y"]) + 0.3, float(first["z"]))
			var second_point: Vector3 = Vector3(side * (float(second["breadth"]) - 0.08), float(second["deck_y"]) + 0.3, float(second["z"]))
			GEOMETRY.add_beam(geometry_parent, "DeckEdgeBulwark", first_point, second_point, 0.2, palette.superstructure_dark, 6)

	# Thin, batched railings show the deck edge in close inspection without hundreds of nodes.
	var lines: Array[Dictionary]=[]
	for side: float in [-1.,1.]:
		for index: int in range(95):
			var z1: float=-131.+float(index)*2.74
			var z2: float=z1+2.74
			var one:=Vector3(side*(_half_breadth_at(z1)-.26),_deck_height_at(z1),z1)
			var two:=Vector3(side*(_half_breadth_at(z2)-.26),_deck_height_at(z2),z2)
			lines.append({"from":one,"to":one+Vector3.UP*.96,"diameter":.043})
			for height: float in [.47,.94]:
				lines.append({"from":one+Vector3.UP*height,"to":two+Vector3.UP*height,"diameter":.028})
	GEOMETRY.add_beam_batch(geometry_parent,"WeatherDeckRailings",lines,palette.railings,5)

func _build_propulsion_and_rudder() -> void:
	for shaft_index: int in range(4):
		var side: float = -1.0 if shaft_index < 2 else 1.0
		var inner: bool = shaft_index % 2 == 0
		var x_value: float = side * (5.3 if inner else 11.0)
		var prop_z: float = 124.2 if inner else 121.5
		var hull_y: float = -8.1 if inner else -7.8
		GEOMETRY.add_beam(geometry_parent, "PropellerShaft_%02d" % shaft_index, Vector3(x_value * 0.62, hull_y + 1.0, 103.0), Vector3(x_value, hull_y, prop_z), 0.52 if inner else 0.4, palette.hull_edge, 12)
		GEOMETRY.add_beam(geometry_parent, "ShaftStrut_%02d" % shaft_index, Vector3(x_value * 0.82, hull_y + 0.8, 112.0), Vector3(x_value, hull_y - 1.4, prop_z), 0.34, palette.hull_edge, 10)
		GEOMETRY.add_beam(geometry_parent, "PropellerHub_%02d" % shaft_index, Vector3(x_value, hull_y, prop_z - 0.5), Vector3(x_value, hull_y, prop_z + 0.5), 0.84, palette.steel, 16)
		for blade_index: int in range(4):
			var angle: float = TAU * float(blade_index) / 4.0 + float(shaft_index) * 0.27
			var blade_center: Vector3 = Vector3(x_value + cos(angle) * 1.05, hull_y + sin(angle) * 1.05, prop_z)
			GEOMETRY.add_box(geometry_parent, "PropellerBlade", blade_center, Vector3(0.48, 1.9, 0.16), palette.steel, Vector3(0.0, 0.0, -angle))
	for side: float in [-1.0, 1.0]:
		var rudder: MeshInstance3D = GEOMETRY.add_prism(geometry_parent, "Rudder", GEOMETRY.chamfered_outline(2.2, 7.0, 0.65, 131.0), -8.9, -0.5, palette.hull_edge)
		rudder.position.x = side * 3.2
		GEOMETRY.add_cylinder(geometry_parent, "RudderStock", Vector3(side * 3.2, -4.6, 127.2), 0.2, 8.7, palette.steel, 10)

func _add_deckhouse(part_name: String, center_z: float, width: float, length: float, bottom_y: float, top_y: float, mat: Material, chamfer: float = 1.7) -> void:
	GEOMETRY.add_prism(geometry_parent, part_name, GEOMETRY.chamfered_outline(width, length, chamfer, center_z), bottom_y, top_y, mat)

func _add_tapered_deckhouse(part_name: String, center_z: float, bottom_size: Vector2, top_size: Vector2, bottom_y: float, top_y: float, bottom_chamfer: float, top_chamfer: float, mat: Material, top_shift_z: float = 0.0) -> void:
	var bottom_outline: PackedVector2Array = GEOMETRY.chamfered_outline(bottom_size.x, bottom_size.y, bottom_chamfer, center_z)
	var top_outline: PackedVector2Array = GEOMETRY.chamfered_outline(top_size.x, top_size.y, top_chamfer, center_z + top_shift_z)
	GEOMETRY.add_tapered_prism(geometry_parent, part_name, bottom_outline, top_outline, bottom_y, top_y, mat)

func _build_superstructure() -> void:
	geometry_parent = platforms_root
	_build_battery_deck()
	geometry_parent = bridge_root
	_build_forward_bridge()
	geometry_parent = platforms_root
	_build_forward_bridge_wings()
	geometry_parent = mast_root
	_build_forward_mast()
	_build_after_mast()
	var rigging: Array[Dictionary]=[]
	for side: float in [-1.,1.]:
		rigging.append({"from":Vector3(0.,43.7,-3.1),"to":Vector3(side*5.4,37.8,-3.1),"diameter":.041})
		rigging.append({"from":Vector3(side*4.4,37.8,-3.1),"to":Vector3(side*4.4,31.6,30.3),"diameter":.036})
		rigging.append({"from":Vector3(side*4.4,31.6,30.3),"to":Vector3(side*5.2,22.0,49.8),"diameter":.036})
	GEOMETRY.add_beam_batch(mast_root,"DisplayMastRigging",rigging,palette.mast,6)
	geometry_parent = funnel_root
	_build_funnel()
	geometry_parent = aft_tower_root
	_build_after_tower()
	geometry_parent = hull_root

func _build_forward_bridge() -> void:
	# Iowa's round armored conning tower and open navigation galleries in 1944.
	# The broad squared enclosed navigation bridge belongs to the 1945 refit.
	_add_rounded_house("ForwardBridgeBase", -12.0, Vector2(10.6, 25.0), Vector2(9.4, 23.0), 10.5, 14.1, 4.0, 3.5, palette.superstructure, 0.0)
	GEOMETRY.add_cylinder(geometry_parent, "ArmoredConningTower", Vector3(0.0, 15.6, -16.0), 3.2, 5.0, palette.superstructure_dark, 32)
	_add_rounded_deck("OpenNavigationDeck", -13.0, 16.6, 19.8, 17.36, 17.8, palette.deck_detail)
	_add_platform_railings(bridge_root,_rounded_outline(15.9,19.35,-13.),17.8,.83)
	_add_tapered_deckhouse("PilotHouse1944", -9.2, Vector2(8.0, 7.4), Vector2(7.6, 6.8), 17.8, 20.1, 1.7, 1.6, palette.superstructure, 0.0)
	# Slender director-support tower behind the open bridge; no stacked broad boxes.
	_add_rounded_house("DirectorSupportTower", -3.6, Vector2(7.6, 10.6), Vector2(6.0, 8.0), 14.1, 33.0, 1.3, 1.0, palette.superstructure_dark, 0.7)
	_add_deckhouse("LowerDirectorGallery", -3.9, 11.2, 10.7, 22.88, 23.28, palette.deck_detail, 1.62)
	_add_deckhouse("UpperDirectorGallery", -3.1, 9.8, 9.2, 29.4, 29.8, palette.deck_detail, 1.35)
	_add_platform_railings(bridge_root, GEOMETRY.chamfered_outline(10.8, 10.26, 1.48, -3.9), 23.28, .80)
	_add_platform_railings(bridge_root, GEOMETRY.chamfered_outline(9.4, 8.8, 1.21, -3.1), 29.80, .80)
	_build_bridge_platform_detail()
	_add_tapered_deckhouse("ForwardMk38Director", -3.1, Vector2(6.6, 7.0), Vector2(5.6, 6.2), 33.0, 35.7, 1.0, 0.8, palette.superstructure, 0.0)
	GEOMETRY.add_box(geometry_parent, "Mk38OpticalRangefinder", Vector3(0.0, 34.8, -3.1), Vector3(9.1, 0.5, 0.65), palette.superstructure)
	# Forward Mk37 director stands forward of the main director tower.
	_add_tapered_deckhouse("ForwardMk37", -15.6, Vector2(4.0, 4.6), Vector2(3.6, 4.0), 20.0, 22.9, 0.7, 0.6, palette.superstructure, 0.0)
	GEOMETRY.add_box(geometry_parent, "ForwardMk37Rangefinder", Vector3(0.0, 22.0, -15.6), Vector3(4.6, 0.3, 0.35), palette.dark_glass)

# Period-photo exterior cues only. Their thickness and spacing are authored estimates.
func _build_bridge_platform_detail() -> void:
	var braces: Array[Dictionary] = []
	var fittings: Array[Dictionary] = []
	var glazing: Array[Dictionary] = []
	for side: float in [-1., 1.]:
		for gallery: Vector3 in [Vector3(5.1, 23.1, -3.9), Vector3(4.55, 29.62, -3.1)]:
			for offset: float in [-3.1, 1.0, 3.1]:
				braces.append({"from":Vector3(side * (gallery.x - 1.85), gallery.y - 1.32, gallery.z+offset), "to":Vector3(side * gallery.x, gallery.y, gallery.z+offset), "diameter":.11})
		for z: float in [-9.1, -8.45, -7.8, -7.15]:
			glazing.append({"center":Vector3(side*3.98, 19.25, z), "size":Vector3(.07,.34,.42)})
		for stage: Vector3 in [Vector3(3.82, 25.04, -7.42), Vector3(3.59, 31.08, -7.26)]:
			for index: int in range(3):
				glazing.append({"center":Vector3(side*(stage.x-float(index)*.77),stage.y,stage.z+float(index)*.01), "size":Vector3(.42,.29,.08)})
		# Low bridge-wing canvases and thin, open equipment uprights.
		fittings.append({"center":Vector3(side*6.45,18.03,-16.5),"size":Vector3(1.14,.48,.42)})
		fittings.append({"center":Vector3(side*4.73,23.67,-3.48),"size":Vector3(.48,.70,1.22)})
		fittings.append({"center":Vector3(side*4.18,30.16,-2.84),"size":Vector3(.45,.68,1.12)})
		for zig: float in [-1.12,1.12]:
			braces.append({"from":Vector3(side*5.2,29.74,-3.1+zig),"to":Vector3(side*3.61,30.87,-3.1+zig),"diameter":.064})
	GEOMETRY.add_box_batch(bridge_root,"BridgeGalleryLockers",fittings,palette.superstructure)
	GEOMETRY.add_box_batch(bridge_root,"PilotHouseAndDirectorIndividualWindows",glazing,palette.dark_glass)
	GEOMETRY.add_beam_batch(bridge_root,"BridgeVisiblePlatformKnees",braces,palette.steel,6)
	# The December photographs show faceted plating around the bridge wings rather
	# than the tall all-enclosing later navigation bridge.
	var wing_screens: Array[Dictionary] = []
	for side: float in [-1., 1.]:
		for z: float in [-17.65, -16.69, -15.73]:
			wing_screens.append({"center":Vector3(side*6.78,18.03,z),"size":Vector3(.08,.46,.89)})
		wing_screens.append({"center":Vector3(side*5.24,23.50,-4.67),"size":Vector3(.08,.44,2.1)})
	GEOMETRY.add_box_batch(bridge_root,"LowSegmentedBridgeWindScreens",wing_screens,palette.superstructure)
	_add_open_ladder(bridge_root,"SignalGalleryLadder",Vector3(3.96,23.28,-.53),Vector3(4.28,29.80,-1.26),.78)
	_add_open_ladder(bridge_root,"NavigationGalleryLadder",Vector3(-6.06,17.80,-4.95),Vector3(-4.62,23.28,-4.36),.78)

func _add_open_ladder(parent: Node3D, mesh_name: String, foot: Vector3, head: Vector3, width_m: float) -> void:
	var across: Vector3 = Vector3.RIGHT * (.5*width_m)
	var pieces: Array[Dictionary] = [
		{"from":foot-across,"to":head-across,"diameter":.075},
		{"from":foot+across,"to":head+across,"diameter":.075},
	]
	var rungs: int = maxi(2, ceili(foot.distance_to(head)/.34))
	for i: int in range(1,rungs+1):
		var rung: Vector3=foot.lerp(head,float(i)/float(rungs+1))
		pieces.append({"from":rung-across,"to":rung+across,"diameter":.062})
	GEOMETRY.add_beam_batch(parent,mesh_name,pieces,palette.steel,6)

func _build_forward_bridge_face_windows(deck_y: float) -> void:
	var window_y: float = 10.55
	var bottom_y: float = deck_y - 0.05
	var top_y: float = 14.2
	var bottom_front_z: float = -28.0 - 37.0 * 0.5
	var top_front_z: float = -28.0 + 1.0 - 33.5 * 0.5
	var amount: float = inverse_lerp(bottom_y, top_y, window_y)
	var face_z: float = lerpf(bottom_front_z, top_front_z, amount)
	var face_angle: float = atan((top_front_z - bottom_front_z) / (top_y - bottom_y))
	var face_normal: Vector3 = Vector3(0.0, sin(face_angle), -cos(face_angle))
	var window_count: int = 11
	var window_spacing: float = 0.93
	for index: int in range(window_count):
		var x_value: float = (float(index) - float(window_count - 1) * 0.5) * window_spacing
		var window_name: String = "%02d" % index
		var face_center: Vector3 = Vector3(x_value, window_y, face_z)
		GEOMETRY.add_box(geometry_parent, "BridgeForwardWindowFrame_" + window_name, face_center + face_normal * 0.085, Vector3(0.82, 0.58, 0.14), palette.superstructure_dark, Vector3(face_angle, 0.0, 0.0))
		GEOMETRY.add_box(geometry_parent, "BridgeForwardWindowGlass_" + window_name, face_center + face_normal * 0.145, Vector3(0.61, 0.36, 0.045), palette.dark_glass, Vector3(face_angle, 0.0, 0.0))
	var brow_center: Vector3 = Vector3(0.0, window_y + 0.39, face_z) + face_normal * 0.25
	GEOMETRY.add_box(geometry_parent, "BridgeForwardWindowBrow", brow_center, Vector3(10.5, 0.16, 0.46), palette.deck_detail, Vector3(face_angle, 0.0, 0.0))

func _build_forward_bridge_wings() -> void:
	# Galleries belong to the bridge, rather than invented pillars under weapons.
	for side: float in [-1.0, 1.0]:
		var side_name: String = "Port" if side < 0.0 else "Starboard"
		var wing: Node3D = _add_module(platforms_root, "OpenBridgeWing_" + side_name)
		wing.position = Vector3(side * 5.9, 17.8, -12.6)
		var outline: PackedVector2Array = GEOMETRY.chamfered_outline(5.7, 13.5, 1.0)
		GEOMETRY.add_prism(wing, "OpenWingParapetDeck", outline, -0.10, 0.12, palette.deck_detail)
		_add_platform_railings(wing, outline, 0.12, 0.82)
		platform_hosts["forward_bridge_wing_" + side_name.to_lower()] = wing
		platform_hosts["after_director_wing_" + side_name.to_lower()] = battery_deck_root
		platform_hosts["bridge_battery_sponson_" + side_name.to_lower()] = battery_deck_root

func _build_bridge_access_ladders() -> void:
	var segments: Array[Dictionary] = []
	var lower_y: float = 14.65
	var upper_y: float = 20.35
	var lower_x: float = 8.22
	var upper_x: float = 7.52
	var center_z: float = -25.3
	var half_width_z: float = 0.34
	var rung_count: int = 10
	for side: float in [-1.0, 1.0]:
		for rail_side: float in [-1.0, 1.0]:
			segments.append({
				"from": Vector3(side * lower_x, lower_y, center_z + rail_side * half_width_z),
				"to": Vector3(side * upper_x, upper_y, center_z + rail_side * half_width_z),
				"diameter": 0.09
			})
		for rung_index: int in range(rung_count):
			var amount: float = float(rung_index + 1) / float(rung_count + 1)
			var x_value: float = lerpf(lower_x, upper_x, amount)
			var y_value: float = lerpf(lower_y, upper_y, amount)
			segments.append({
				"from": Vector3(side * x_value, y_value, center_z - half_width_z),
				"to": Vector3(side * x_value, y_value, center_z + half_width_z),
				"diameter": 0.07
			})
	GEOMETRY.add_beam_batch(platforms_root, "BridgeExteriorAccessLadders", segments, palette.railings, 6)

func _add_platform_railings(parent: Node3D, outline: PackedVector2Array, deck_height: float, railing_height: float) -> void:
	var segments: Array[Dictionary] = []
	for point_index: int in range(outline.size()):
		var first: Vector2 = outline[point_index]
		var second: Vector2 = outline[(point_index + 1) % outline.size()]
		var edge_length: float = first.distance_to(second)
		var post_intervals: int = maxi(1, ceili(edge_length / 1.7))
		var first_point: Vector3 = Vector3(first.x, deck_height, first.y)
		var second_point: Vector3 = Vector3(second.x, deck_height, second.y)
		segments.append({
			"from": first_point + Vector3.UP * railing_height,
			"to": second_point + Vector3.UP * railing_height,
			"diameter": 0.07
		})
		segments.append({
			"from": first_point + Vector3.UP * railing_height * 0.5,
			"to": second_point + Vector3.UP * railing_height * 0.5,
			"diameter": 0.055
		})
		for post_index: int in range(post_intervals + 1):
			var amount: float = float(post_index) / float(post_intervals)
			var post_base: Vector3 = first_point.lerp(second_point, amount)
			segments.append({
				"from": post_base,
				"to": post_base + Vector3.UP * railing_height,
				"diameter": 0.065
			})
	GEOMETRY.add_beam_batch(parent, "ProvisionalPlatformRailings", segments, palette.railings, 6)

func _build_forward_mast() -> void:
	var mast: Node3D = _add_module(mast_root, "ForwardRadarMast")
	mast.position.z = -3.1
	GEOMETRY.add_beam(mast, "MastPole", Vector3(0.0, 34.9, 0.0), Vector3(0.0, 44.3, 0.0), 0.30, palette.mast, 10)
	GEOMETRY.add_box(mast, "MastYard", Vector3(0.0, 37.8, 0.0), Vector3(11.5, 0.23, 0.3), palette.mast)
	# Preserve the dated open-screen silhouette, not the fully enclosed later optics.
	var mesh_lattice: Array[Dictionary]=[]
	for row: int in range(10):
		var level: float=39.29+float(row)*.38
		mesh_lattice.append({"from":Vector3(-2.66,level,-.13),"to":Vector3(2.66,level,-.13),"diameter":.060 if row in [0,9] else .029})
	for column: int in range(14):
		var x: float=-2.66+float(column)*5.32/13.
		mesh_lattice.append({"from":Vector3(x,39.29,-.13),"to":Vector3(x,42.71,-.13),"diameter":.060 if column in [0,13] else .031})
	for side: float in [-1.,1.]:
		mesh_lattice.append({"from":Vector3(0.,40.10,.71),"to":Vector3(side*2.54,42.6,-.13),"diameter":.071})
	GEOMETRY.add_beam_batch(mast,"SKRadarOpenScreen",mesh_lattice,palette.mast,5)

func _build_funnel() -> void:
	_build_single_funnel("ForwardFunnel", 4.8, 26.2, Vector2(9.5, 13.0), Vector2(8.3, 11.8), Vector2(7.8, 10.4), Vector2(7.0, 9.6), 15.0, 0.6)
	_build_single_funnel("AfterFunnel", 30.5, 28.0, Vector2(9.4, 13.4), Vector2(8.0, 11.8), Vector2(7.6, 10.9), Vector2(6.8, 9.8), 15.2, 0.7)

func _build_single_funnel(module_name: String, world_z: float, top_y: float, uptake_bottom_size: Vector2, uptake_top_size: Vector2, casing_bottom_size: Vector2, casing_top_size: Vector2, casing_bottom_y: float, upper_shift_z: float) -> void:
	var stack_root: Node3D = _add_module(funnel_root, module_name)
	stack_root.position.z = world_z
	geometry_parent = stack_root
	var deck_y: float = _deck_height_at(world_z)
	_add_tapered_deckhouse("UptakeTrunk", 0.0, uptake_bottom_size, uptake_top_size, deck_y - 0.04, casing_bottom_y + 0.25, 2.8, 2.25, palette.superstructure_dark, 0.55)
	_add_tapered_deckhouse("FunnelCasing", 0.5, casing_bottom_size, casing_top_size, casing_bottom_y, top_y - 0.8, 2.0, 1.6, palette.superstructure, upper_shift_z)
	var lip_z: float=0.5+upper_shift_z
	var throat_y: float=top_y - .8
	var outer: PackedVector2Array = _rounded_outline(casing_top_size.x+.64,casing_top_size.y+.93,lip_z)
	var inner: PackedVector2Array = _rounded_outline(casing_top_size.x-.54,casing_top_size.y-.51,lip_z)
	# Dark opening is visibly below the crown. The lip remains a real open band.
	_add_deckhouse("RecessedUptake",lip_z,casing_top_size.x-.73,casing_top_size.y-.73,throat_y-.05,throat_y+.014,palette.dark_glass,1.45)
	_build_funnel_rim(stack_root,outer,inner,throat_y,upper_shift_z)
	var rungs: Array[Dictionary] = []
	for side: float in [-1.,1.]:
		for z_loc: float in [-3.47, 1.92]:
			rungs.append({"from":Vector3(side*(casing_bottom_size.x*.50-.21),casing_bottom_y+.24,z_loc),"to":Vector3(side*(casing_top_size.x*.49-.04),top_y-1.06,z_loc+.52),"diameter":.083})
		var collar: float = casing_bottom_y+1.1
		rungs.append({"from":Vector3(side*(casing_bottom_size.x*.50+.03),collar,-2.75),"to":Vector3(side*(casing_bottom_size.x*.50+.03),collar,3.12),"diameter":.093})
	GEOMETRY.add_beam_batch(stack_root,"VisibleCasingSeams",rungs,palette.steel,6)
	var landing_y: float=casing_bottom_y+.65
	var landing_x: float=-(casing_bottom_size.x*.50+.54)
	var outline: PackedVector2Array=GEOMETRY.chamfered_outline(1.3,4.75,.25,.71)
	for i: int in range(outline.size()):
		outline[i].x+=landing_x
	GEOMETRY.add_prism(stack_root,"UptakeServiceLanding",outline,landing_y-.15,landing_y,palette.deck_detail)
	_add_platform_railings(stack_root,outline,landing_y,.73)
	_add_open_ladder(stack_root,"UptakeExteriorLadder",Vector3(landing_x,landing_y,1.87),Vector3(-casing_top_size.x*.5-.18,top_y-.98,2.5),.67)
	var landing_supports: Array[Dictionary] = []
	for z: float in [-1.01, .78, 2.26]:
		landing_supports.append({"from":Vector3(landing_x+.89,landing_y-.93,z),
			"to":Vector3(landing_x-.49,landing_y-.12,z),"diameter":.115})
	GEOMETRY.add_beam_batch(stack_root,"UptakeLandingBraces",landing_supports,palette.steel,6)

func _build_funnel_rim(parent: Node3D, outer: PackedVector2Array, inner: PackedVector2Array, base_y: float, raked: float) -> void:
	var lip: SurfaceTool=SurfaceTool.new()
	lip.begin(Mesh.PRIMITIVE_TRIANGLES)
	var braces: Array[Dictionary]=[]
	for i: int in range(outer.size()):
		var j: int=(i+1)%outer.size()
		# Slight longitudinal rake, not a straight dark plate floating at the top.
		var h_i: float=.38 + ((outer[i].y-inner[0].y)*.052*raked)
		var h_j: float=.38 + ((outer[j].y-inner[0].y)*.052*raked)
		var a:=Vector3(outer[i].x,base_y+h_i,outer[i].y)
		var b:=Vector3(outer[j].x,base_y+h_j,outer[j].y)
		var c:=Vector3(inner[i].x,base_y+h_i,inner[i].y)
		var d:=Vector3(inner[j].x,base_y+h_j,inner[j].y)
		for v: Vector3 in [a,b,c,b,d,c,a,a-Vector3.UP*h_i,b,b,a-Vector3.UP*h_i,b-Vector3.UP*h_j,c,d,c-Vector3.UP*h_i,d,d-Vector3.UP*h_j,c-Vector3.UP*h_i]:
			lip.add_vertex(v)
		braces.append({"from":a,"to":b,"diameter":.078})
	lip.set_material(palette.turret_roof)
	lip.generate_normals()
	var part:=MeshInstance3D.new()
	part.name="RakedOpenFunnelLip"
	part.mesh=lip.commit()
	parent.add_child(part)
	GEOMETRY.add_beam_batch(parent,"CrownEdgeBead",braces,palette.steel,6)

func _build_after_tower() -> void:
	var tower_z: float = 49.8
	_add_tapered_deckhouse("AfterDirectorSupport", tower_z, Vector2(7.6, 12.5), Vector2(5.2, 7.6), 10.5, 20.1, 1.4, 1.0, palette.superstructure, 0.0)
	_add_deckhouse("AfterDirectorGallery", tower_z, 10.6, 11.6, 18.0, 18.28, palette.deck_detail, 1.8)
	_add_platform_railings(aft_tower_root,GEOMETRY.chamfered_outline(10.25,11.24,1.80,tower_z),18.28,.78)
	_add_tapered_deckhouse("AfterMk38Director", tower_z, Vector2(6.2, 6.8), Vector2(5.4, 6.0), 20.1, 22.7, 0.9, 0.8, palette.superstructure_dark, 0.0)
	GEOMETRY.add_box(geometry_parent, "AfterMk38Rangefinder", Vector3(0.0, 21.8, tower_z), Vector3(9.1, 0.45, 0.6), palette.superstructure)
	GEOMETRY.add_box(geometry_parent, "AfterDirectorRadar", Vector3(0.0, 23.1, tower_z), Vector3(3.0, 0.8, 0.16), palette.mast)
	_add_open_ladder(aft_tower_root,"AfterDirectorAccessLadder",Vector3(-3.84,10.50,tower_z+3.85),Vector3(-4.22,18.28,tower_z+3.34),.82)
	var aft_braces: Array[Dictionary]=[]
	for side: float in [-1.,1.]:
		for offset: float in [-3.3, 3.15]:
			aft_braces.append({"from":Vector3(side*2.84,16.11,tower_z+offset),"to":Vector3(side*4.94,18.05,tower_z+offset),"diameter":.115})
		for z_offset: float in [-1.62, -.79, .04]:
			GEOMETRY.add_box(aft_tower_root,"AfterTowerExteriorLight",Vector3(side*3.18,16.94,tower_z+z_offset),Vector3(.11,.31,.35),palette.dark_glass)
	GEOMETRY.add_beam_batch(aft_tower_root,"AfterGalleryKnees",aft_braces,palette.steel,6)

	for side: float in [-1.0, 1.0]:
		GEOMETRY.add_cylinder(geometry_parent, "WingDirectorTrunk", Vector3(side * 7.3, 12.9, 16.5), 1.35, 4.8, palette.superstructure, 16)
		var director: MeshInstance3D = GEOMETRY.add_cylinder(geometry_parent, "WingMk37Director", Vector3(side * 7.3, 16.8, 16.5), 1.5, 2.0, palette.superstructure, 16)
		director.set_meta("role", "5inch_fire_control")

func _build_after_tower_windows(tower_z: float) -> void:
	var windows: Array[Dictionary] = []
	_add_window_row(windows, 10.9, tower_z - 10.0, 7.1, 14, 1.0, Vector3(0.08, 0.36, 0.6))
	_add_window_row(windows, 10.9, tower_z + 1.2, 7.1, 12, 0.8, Vector3(0.08, 0.36, 0.6))
	_add_window_row(windows, 15.6, tower_z - 5.0, 5.2, 10, 0.78, Vector3(0.08, 0.34, 0.54))
	GEOMETRY.add_box_batch(geometry_parent, "AfterTowerWindows", windows, palette.dark_glass)

func _build_after_mast() -> void:
	var mast: Node3D = _add_module(mast_root, "AfterFunnelMast")
	mast.position.z = 30.3
	GEOMETRY.add_beam(mast, "AfterMastPole", Vector3(0.0, 25.0, 0.0), Vector3(0.0, 37.0, 0.0), 0.28, palette.mast, 10)
	GEOMETRY.add_box(mast, "AfterMastYard", Vector3(0.0, 31.5, 0.0), Vector3(10.4, 0.23, 0.28), palette.mast)
	# Fine rack instead of a solid opaque slab; retain signal-mast silhouette.
	var rack: Array[Dictionary]=[]
	for i: int in range(4):
		var y: float=34.99+float(i)*.28
		rack.append({"from":Vector3(-2.18,y,0.),"to":Vector3(2.18,y,0.),"diameter":.054 if i in [0,3] else .035})
	for i: int in range(9):
		var x: float=-2.18+float(i)*.545
		rack.append({"from":Vector3(x,34.99,0.),"to":Vector3(x,35.83,0.),"diameter":.048})
	for side: float in [-1.,1.]:
		rack.append({"from":Vector3(0.,29.0,0.),"to":Vector3(side*4.57,31.54,0.),"diameter":.11})
		rack.append({"from":Vector3(0.,34.53,0.),"to":Vector3(side*1.52,35.29,0.),"diameter":.078})
	GEOMETRY.add_beam_batch(mast,"AfterMastOpenCrossbars",rack,palette.mast,6)

func _build_windows() -> void:
	var windows: Array[Dictionary] = []
	_add_window_row(windows, 10.55, -43.2, 8.35, 14, 0.95, Vector3(0.08, 0.38, 0.6))
	_add_window_row(windows, 10.55, -11.5, 8.35, 8, 0.86, Vector3(0.08, 0.38, 0.6))
	_add_window_row(windows, 16.15, -36.5, 6.8, 11, 0.76, Vector3(0.08, 0.34, 0.54))
	_add_window_row(windows, 16.15, -16.0, 6.8, 8, 0.68, Vector3(0.08, 0.34, 0.54))
	_add_window_row(windows, 22.15, -29.8, 5.15, 8, 0.62, Vector3(0.08, 0.3, 0.48))
	GEOMETRY.add_box_batch(geometry_parent, "BridgeWindows", windows, palette.dark_glass)

func _add_window_row(records: Array[Dictionary], y_value: float, z_start: float, x_side: float, count: int, step: float, size: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		for index: int in range(count):
			var z_value: float = z_start + float(index) * step
			records.append({"center": Vector3(side * x_side, y_value, z_value), "size": size})

func _build_small_superstructure_details() -> void:
	for level: int in range(3):
		var y_value: float = 12.3 + float(level) * 1.25
		var z_value: float = -28.0 - float(level) * 1.5
		GEOMETRY.add_box(geometry_parent, "BridgeForwardWindowBand", Vector3(0.0, y_value, z_value), Vector3(8.0 - float(level) * 0.7, 0.32, 0.12), palette.dark_glass)
	for side: float in [-1.0, 1.0]:
		GEOMETRY.add_cylinder(geometry_parent, "Searchlight", Vector3(side * 10.2, 17.3, -27.0), 0.42, 0.55, palette.steel, 16)
		GEOMETRY.add_box(geometry_parent, "SearchlightLens", Vector3(side * 10.2, 17.3, -26.71), Vector3(0.55, 0.35, 0.08), palette.dark_glass)
		GEOMETRY.add_cylinder(geometry_parent, "SignalLamp", Vector3(side * 4.5, 24.1, -24.0), 0.14, 0.18, palette.steel, 10)

func _build_deck_equipment() -> void:
	geometry_parent = _add_module(equipment_root, "AircraftCatapults")
	_build_aircraft_catapults()
	geometry_parent = _add_module(equipment_root, "AircraftCranes")
	_build_aircraft_cranes()
	geometry_parent = _add_module(equipment_root, "AnchorsAndDeckFittings")
	_build_anchors_and_deck_fittings()

func _build_aircraft_catapults() -> void:
	for record: Dictionary in configuration.get("aircraft_catapults", []):
		var catapult_x: float = float(record.get("x", 0.0))
		var catapult_z: float = float(record.get("z", 0.0))
		var side_name: String = "Port" if catapult_x < 0.0 else "Starboard"
		var catapult: IowaEquipmentModule = AIRCRAFT_CATAPULT_SCENE.instantiate() as IowaEquipmentModule
		catapult.name = "AircraftCatapult_%s" % side_name
		catapult.position = Vector3(catapult_x, _deck_height_at(catapult_z), catapult_z)
		catapult.set_meta("station_id", str(record.get("id", "aircraft_catapult_%s" % side_name.to_lower())))
		catapult.set_meta("host_module", "Hull")
		catapult.set_meta("surface", str(record.get("surface", "weather_deck")))
		catapult.set_meta("source_status", str(record.get("source_status", "provisional")))
		catapult.set_meta("confidence", str(record.get("confidence", "low")))
		var train_axis: Node3D = catapult.get_node("TrainPivot") as Node3D
		train_axis.rotation.y = deg_to_rad(float(record.get("initial_train_deg", 0.0)))
		geometry_parent.add_child(catapult)

func _build_aircraft_cranes() -> void:
	for record: Dictionary in configuration.get("aircraft_cranes", []):
		var crane_x: float = float(record.get("x", 0.0))
		var crane_z: float = float(record.get("z", 0.0))
		var side_name: String = "Port" if crane_x < 0.0 else "Starboard"
		var crane: IowaEquipmentModule = AIRCRAFT_CRANE_SCENE.instantiate() as IowaEquipmentModule
		crane.name = "AircraftCrane_%s" % side_name
		crane.position = Vector3(crane_x, _deck_height_at(crane_z), crane_z)
		crane.set_meta("station_id", str(record.get("id", "aircraft_crane_%s" % side_name.to_lower())))
		crane.set_meta("host_module", "Hull")
		crane.set_meta("surface", str(record.get("surface", "weather_deck")))
		crane.set_meta("source_status", str(record.get("source_status", "provisional")))
		crane.set_meta("confidence", str(record.get("confidence", "low")))
		var train_axis: Node3D = crane.get_node("TrainPivot") as Node3D
		train_axis.rotation.y = deg_to_rad(float(record.get("initial_train_deg", 0.0)))
		geometry_parent.add_child(crane)

func _build_anchors_and_deck_fittings() -> void:
	for side: float in [-1.0, 1.0]:
		GEOMETRY.add_beam(geometry_parent, "AnchorChain", Vector3(side * 4.8, 5.1, -117.5), Vector3(side * 6.4, 1.0, -126.0), 0.16, palette.gunmetal, 8)
		GEOMETRY.add_box(geometry_parent, "AnchorFluke", Vector3(side * 6.4, 0.35, -126.0), Vector3(1.3, 2.0, 0.42), palette.gunmetal, Vector3(0.0, 0.0, side * -0.28))
		for bollard_z: float in [-114.0, -97.0, -54.0, -6.0, 42.0, 75.0, 114.0]:
			var x_value: float = side * maxf(3.0, _half_breadth_at(bollard_z) - 1.2)
			GEOMETRY.add_cylinder(geometry_parent, "MooringBollard", Vector3(x_value, _deck_height_at(bollard_z) + 0.25, bollard_z), 0.26, 0.5, palette.gunmetal, 10)
		# These pieces must follow the actual sheered deck instead of floating.
		var forward: Vector3=Vector3(side*1.85,_deck_height_at(-112.)+.29,-112.)
		var after: Vector3=Vector3(side*5.75,_deck_height_at(-108.3)+.29,-108.3)
		GEOMETRY.add_beam(geometry_parent,"ForedeckBreakwaterCap",forward+Vector3.UP*.14,after+Vector3.UP*.14,.095,palette.steel,10)
		var center: Vector3=(forward+after)*.5
		GEOMETRY.add_box(geometry_parent,"ForedeckBreakwater",center,Vector3(.15,.61,forward.distance_to(after)),palette.deck_detail,Vector3(0.,atan2(after.x-forward.x,after.z-forward.z),0.))
		GEOMETRY.add_box(geometry_parent, "HawsePipeRim", Vector3(side * 7.1, 5.3, -119.2), Vector3(0.5, 0.25, 1.1), palette.gunmetal)

	for side: float in [-1.,1.]:
		var capstan_z: float=-116.2
		var base: Vector3=Vector3(side*1.5,_deck_height_at(capstan_z),capstan_z)
		GEOMETRY.add_cylinder(geometry_parent,"ForedeckCapstanBase",base+Vector3.UP*.10,.47,.19,palette.deck_detail,18)
		GEOMETRY.add_cylinder(geometry_parent,"ForedeckCapstanDrum",base+Vector3.UP*.33,.31,.39,palette.steel,18,.27)
		GEOMETRY.add_cylinder(geometry_parent,"ForedeckCapstanHead",base+Vector3.UP*.56,.37,.095,palette.steel,18)

func _build_mounts() -> void:
	var phase_index: int = 0
	for source_record: Dictionary in configuration.get("main_batteries", []):
		var record: Dictionary = source_record.duplicate(true)
		record["type"] = "main_16in"
		if str(record.id) == "main_03":
			record["initial_heading_deg"] = 180.0
		_new_main_mount(record, phase_index)
		phase_index += 1
	for source_record: Dictionary in configuration.get("secondary_batteries", []):
		var record: Dictionary = source_record.duplicate(true)
		record["type"] = "secondary_5in"
		record["name"] = "5-inch/38 Twin Mount " + str(record.id).replace("secondary_", "")
		record["initial_heading_deg"] = 90.0 if float(record.x) < 0.0 else -90.0
		_new_modular_mount(record, _create_deck_station_marker(record, "secondary_5in"), phase_index)
		phase_index += 1
	var bofors_count: int = 0
	for pair_record: Dictionary in configuration.get("bofors_40mm_pairs", []):
		for side: float in [-1.0, 1.0]:
			var record: Dictionary = {"id":"bofors_%02d" % (bofors_count + 1), "name":"40mm Quad Bofors %02d" % (bofors_count + 1), "type":"bofors_40mm", "x":side * float(pair_record.half_x), "z":float(pair_record.z), "surface":str(pair_record.get("surface", "weather_deck")), "initial_heading_deg":90.0 if side < 0.0 else -90.0}
			_new_modular_mount(record, _create_deck_station_marker(record, "bofors_40mm"), phase_index)
			phase_index += 1
			bofors_count += 1
	for source_record: Dictionary in configuration.get("bofors_40mm_singles", []):
		var record: Dictionary = source_record.duplicate(true)
		record["id"] = "bofors_%02d" % (bofors_count + 1)
		record["name"] = "40mm Quad Bofors %02d" % (bofors_count + 1)
		record["type"] = "bofors_40mm"
		_new_modular_mount(record, _create_deck_station_marker(record, "bofors_40mm"), phase_index)
		phase_index += 1
		bofors_count += 1
	for source_record: Dictionary in configuration.get("bofors_40mm_turret_roofs", []):
		var record: Dictionary = source_record.duplicate(true)
		record["name"] = "40mm Quad Bofors on " + str(record.turret_id)
		record["type"] = "bofors_40mm"
		record["initial_heading_deg"] = 0.0
		_new_modular_mount(record, _create_turret_roof_station_marker(record, "bofors_40mm"), phase_index)
		phase_index += 1
	if not archive_verified_aa_only:
		for id: String in ["bofors_01","bofors_02","bofors_13","bofors_18"]:
			var gun: IowaWeaponMount=mount_index[id] as IowaWeaponMount
			_add_forecastle_tub(id,gun.station_marker.position)

	var oerlikon_count: int = 0
	for pair_record: Dictionary in configuration.get("oerlikon_20mm_pairs", []):
		for side: float in [-1.0, 1.0]:
			var record: Dictionary = {"id":"oerlikon_%02d" % (oerlikon_count + 1), "name":"20mm Oerlikon Single", "type":"oerlikon_20mm", "x":side * float(pair_record.half_x), "z":float(pair_record.z), "surface":str(pair_record.surface), "initial_heading_deg":90.0 if side < 0.0 else -90.0}
			_new_modular_mount(record, _create_deck_station_marker(record, "oerlikon_20mm"), phase_index)
			phase_index += 1
			oerlikon_count += 1
	for source_record: Dictionary in configuration.get("oerlikon_20mm_singles", []):
		var record: Dictionary = source_record.duplicate(true)
		record["id"] = "oerlikon_%02d" % (oerlikon_count + 1)
		record["name"] = "20mm Oerlikon Single"
		record["type"] = "oerlikon_20mm"
		_new_modular_mount(record, _create_deck_station_marker(record, "oerlikon_20mm"), phase_index)
		phase_index += 1
		oerlikon_count += 1
	for source_record: Dictionary in configuration.get("oerlikon_20mm_turret_ii", []):
		var record: Dictionary = source_record.duplicate(true)
		record["id"] = "oerlikon_%02d" % (oerlikon_count + 1)
		record["name"] = "20mm Oerlikon on Turret II"
		record["type"] = "oerlikon_20mm"
		record["initial_heading_deg"] = 0.0
		_new_modular_mount(record, _create_turret_roof_station_marker(record, "oerlikon_20mm"), phase_index)
		phase_index += 1
		oerlikon_count += 1

	for source_record: Dictionary in configuration.get("oerlikon_20mm_display_stations", []):
		var record: Dictionary = source_record.duplicate(true)
		record["id"] = "oerlikon_%02d" % (oerlikon_count + 1)
		record["type"] = "oerlikon_20mm"
		record["name"] = "20mm Oerlikon Single · display"
		record["initial_heading_deg"] = -80.0
		var station: Marker3D = _create_deck_station_marker(record, "oerlikon_20mm")
		_attach_display_mount(record, station, phase_index)
		oerlikon_count += 1
		phase_index += 1
	for source_record: Dictionary in configuration.get("oerlikon_20mm_display_turret_ii", []):
		var record: Dictionary = source_record.duplicate(true)
		record["id"] = "oerlikon_%02d" % (oerlikon_count + 1)
		record["type"] = "oerlikon_20mm"
		record["name"] = "20mm Oerlikon · Turret II display"
		record["placement_status"] = "handbook_december_1944_roof_group"
		var station: Marker3D = _create_turret_roof_station_marker(record, "oerlikon_20mm")
		_attach_display_mount(record, station, phase_index)
		oerlikon_count += 1
		phase_index += 1
	# Roof weapons share the same low splinter shield visible in the archive angle.
	var second: IowaWeaponMount=main_mounts.get("main_02")
	if second!=null:
		var host: Node3D=second.housing_root.get_node("StationMountPoints") as Node3D
		GEOMETRY.add_box(host,"ArchiveT2FrontSplinterShield",Vector3(0.,.32,-6.18),Vector3(5.85,.64,.11),palette.turret)
		for side: float in [-1.,1.]:
			GEOMETRY.add_box(host,"ArchiveT2SideSplinterShield",Vector3(side*2.89,.32,-5.03),Vector3(.105,.64,2.35),palette.turret)
	# In the December evidence view, leave unconstrained regions blank. Preserve
	# normal gameplay mount counts and transforms in its distinct abstract fit.
	if archive_verified_aa_only:
		for mount: IowaWeaponMount in weapon_mounts:
			if mount.mount_type not in ["bofors_40mm","oerlikon_20mm"]: continue
			if mount.station_marker.get_meta("display_only",false): continue
			mount.foundation_base_node.hide()
			mount.station_marker.set_meta("historical_hidden",true)
			mount.automatic_demo=false
			mount.moving=false
		var fit: int=0
		for pair: Dictionary in configuration.get("bofors_evidence_bow_pairs",[]):
			for side: float in [-1.,1.]:
				var record: Dictionary={"id":"bofors_archive_bow_%02d" % (fit+1),
					"name":"40mm Quad Bofors · December bow group", "type":"bofors_40mm",
					"x":side*float(pair.half_x),"z":pair.z,"surface":"weather_deck",
					"initial_heading_deg":35.0*side,"placement_status":"december_bow_group_visual_estimate"}
				var station: Marker3D=_create_deck_station_marker(record,"bofors_40mm")
				_attach_display_mount(record,station,phase_index)
				_add_forecastle_tub(str(record.id),station.position)
				var mounted: IowaWeaponMount=mount_index[record.id] as IowaWeaponMount
				# Separate open front screen; rails at the sides and rear stay open.
				for panel: int in range(5):
					var x: float=(float(panel)-2.)*.39
					GEOMETRY.add_box(mounted.housing_root,"ArchiveBowSlotPanel_%d" % panel,
						Vector3(x,1.27,-.74),Vector3(.22,.63,.075),palette.turret)
				fit+=1
				phase_index+=1

	geometry_parent = hull_root

func _add_forecastle_tub(id: String, at: Vector3) -> void:
	var screen: Array[Dictionary]=[]
	for index: int in range(13):
		var a: float=PI*.18+float(index)*PI*1.64/13.
		var b: float=PI*.18+float(index+1)*PI*1.64/13.
		var one:=Vector3(at.x+1.80*cos(a),0.,at.z+1.80*sin(a))
		var two:=Vector3(at.x+1.80*cos(b),0.,at.z+1.80*sin(b))
		one.y=_deck_height_at(one.z)+.34
		two.y=_deck_height_at(two.z)+.34
		var mid: Vector3=(one+two)*.5
		screen.append({"center":mid,"size":Vector3(.13,.68,one.distance_to(two)+.024),"rotation":Vector3(0.,atan2(two.x-one.x,two.z-one.z),0.)})
	GEOMETRY.add_box_batch(hull_root,"ForecastleOpenTub_"+id,screen,palette.deck_detail)

func _attach_display_mount(record: Dictionary, station: Marker3D, phase_index: int) -> void:
	if station == null: return
	station.set_meta("display_only", true)
	var mount: IowaWeaponMount = _new_modular_mount(record, station, phase_index)
	mount.moving = false
	mount.automatic_demo = false

func _new_main_mount(record: Dictionary, phase_index: int) -> IowaWeaponMount:
	var marker: Marker3D = _create_deck_station_marker(record, "main_16in")
	var foundation: IowaMountFoundation = FOUNDATION_SCRIPT.new() as IowaMountFoundation
	foundation.configure(record, palette)
	mount_foundations_root.add_child(foundation)
	foundation.global_transform = marker.global_transform
	var mount: IowaWeaponMount = MAIN_TURRET_SCENE.instantiate() as IowaWeaponMount
	foundation.weapon_seat.add_child(mount)
	mount.configure(record, palette, float(phase_index) * 1.618, marker)
	mount.foundation_base_node = foundation
	main_mounts[str(record.id)] = mount
	_register_mount(mount)
	return mount

func _new_modular_mount(record: Dictionary, marker: Marker3D, phase_index: int) -> IowaWeaponMount:
	if marker == null:
		return null
	var mount_type: String = str(record.get("type", "oerlikon_20mm"))
	var weapon_scene: PackedScene = _weapon_scene_for_type(mount_type)
	if weapon_scene == null:
		push_error("No reusable weapon scene for mount type %s" % mount_type)
		return null
	var foundation_record: Dictionary = record.duplicate(true)
	var foundation_interfaces: Dictionary = configuration.get("foundation_interfaces", {})
	var interface_record: Dictionary = foundation_interfaces.get(mount_type, {})
	for key: Variant in interface_record.keys():
		foundation_record[str(key)] = interface_record[key]
	var foundation: IowaMountFoundation = FOUNDATION_SCRIPT.new() as IowaMountFoundation
	foundation.configure(foundation_record, palette)
	marker.add_child(foundation)
	if foundation.weapon_seat == null:
		push_error("Foundation for station %s has no WeaponSeat" % str(record.get("id", "unknown_station")))
		foundation.queue_free()
		return null
	var mount: IowaWeaponMount = weapon_scene.instantiate() as IowaWeaponMount
	foundation.weapon_seat.add_child(mount)
	mount.configure(record, palette, float(phase_index) * 1.618, marker)
	mount.foundation_base_node = foundation
	_register_mount(mount)
	return mount

func _weapon_scene_for_type(mount_type: String) -> PackedScene:
	match mount_type:
		"secondary_5in": return SECONDARY_TWIN_SCENE
		"bofors_40mm": return BOFORS_QUAD_SCENE
		"oerlikon_20mm": return OERLIKON_SINGLE_SCENE
		_: return null

func _register_mount(mount: IowaWeaponMount) -> void:
	weapon_mounts.append(mount)
	mount_index[str(mount.mount_id)] = mount

func _create_deck_station_marker(record: Dictionary, mount_type: String) -> Marker3D:
	var surface_name: String = str(record.get("surface", "weather_deck"))
	var side_name: String = "port" if float(record.get("x", 0.0)) < 0.0 else "starboard"
	var host: Node3D = hull_root
	var local_position: Vector3 = Vector3(float(record.get("x", 0.0)), _deck_height_at(float(record.get("z", 0.0))) + 0.015, float(record.get("z", 0.0)))
	match surface_name:
		"battery_deck":
			host = battery_deck_root
			local_position.y = 10.5
		"bridge_battery_sponson":
			host = platform_hosts.get("bridge_battery_sponson_" + side_name) as Node3D
			if host != null:
				local_position = Vector3(float(record.x) - host.position.x, 0.265, float(record.z) - host.position.z)
		"forward_bridge_wing":
			host = platform_hosts.get("forward_bridge_wing_" + side_name) as Node3D
			if host != null:
				local_position = Vector3(float(record.x) - host.position.x, 0.31, float(record.z) - host.position.z)
		"after_director_wing":
			host = platform_hosts.get("after_director_wing_" + side_name) as Node3D
			if host != null:
				local_position = Vector3(float(record.x) - host.position.x, 0.28, float(record.z) - host.position.z)
	if host == null:
		push_error("No host module for station %s on surface %s" % [str(record.get("id", "unknown")), surface_name])
		return null
	return _create_station_marker(record, mount_type, host, local_position)

func _create_turret_roof_station_marker(record: Dictionary, mount_type: String) -> Marker3D:
	var turret_id: String = str(record.get("turret_id", ""))
	var turret: IowaWeaponMount = main_mounts.get(turret_id) as IowaWeaponMount
	if turret == null or turret.station_marker == null:
		push_error("No turret host for roof station %s" % str(record.get("id", "unknown")))
		return null
	var host: Node3D = turret.get_node("TrainPivot/HousingAndControls/StationMountPoints") as Node3D
	var local_position: Vector3 = Vector3(float(record.get("x", 0.0)), 0.0, float(record.get("roof_z", float(record.get("z", 0.0)) - turret.station_marker.position.z)))
	return _create_station_marker(record, mount_type, host, local_position)

func _create_station_marker(record: Dictionary, mount_type: String, host: Node3D, local_position: Vector3) -> Marker3D:
	var marker: Marker3D = Marker3D.new()
	var station_id: String = str(record.get("station_id", record.get("id", "unknown_station")))
	marker.name = "Station_%s" % station_id
	marker.position = local_position
	var interface_data: Dictionary = _weapon_interface(mount_type)
	marker.set_meta("station_id", station_id)
	marker.set_meta("host_module", str(host.get_path()))
	marker.set_meta("host_module_name", str(host.name))
	marker.set_meta("local_position_m", local_position)
	marker.set_meta("compatible_interface", str(interface_data.get("name", "unknown")))
	marker.set_meta("interface_size_m", float(interface_data.get("diameter_m", 0.0)))
	marker.set_meta("source_status", str(record.get("placement_status", "game_aa_supported_station")))
	marker.set_meta("confidence", "low")
	host.add_child(marker)
	return marker

func _weapon_interface(mount_type: String) -> Dictionary:
	match mount_type:
		"main_16in": return {"name":"main_16in_turret_seat", "diameter_m":14.0}
		"secondary_5in": return {"name":"secondary_5in_twin_seat", "diameter_m":4.0}
		"bofors_40mm": return {"name":"bofors_40mm_quad_seat", "diameter_m":2.1}
		_: return {"name":"oerlikon_20mm_single_seat", "diameter_m":0.76}

func get_weapon_mounts() -> Array[IowaWeaponMount]:
	return weapon_mounts

func get_mount_by_id(mount_id: String) -> IowaWeaponMount:
	return mount_index.get(mount_id) as IowaWeaponMount

func expected_mount_support_height(mount: IowaWeaponMount) -> float:
	if not is_instance_valid(mount.station_marker):
		return NAN
	return mount.station_marker.global_position.y

func get_mount_audit_records() -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	for mount: IowaWeaponMount in weapon_mounts:
		records.append(mount.get_audit_record())
	return records

func get_weapon_counts() -> Dictionary:
	var result: Dictionary = {"main_16in":0,"secondary_5in":0,"bofors_40mm":0,"oerlikon_20mm":0}
	for mount: IowaWeaponMount in weapon_mounts:
		if mount.station_marker.get_meta("historical_hidden",false): continue
		var mount_type: String = str(mount.mount_type)
		result[mount_type] = int(result.get(mount_type, 0)) + 1
	return result


func _build_battery_deck() -> void:
	battery_deck_root = _add_module(platforms_root, "ContinuousBatteryDeck")
	# Long continuous original deckhouse with the three inner upper 5-inch stations.
	# The two outer pairs remain on the weather deck; no generic per-station supports.
	var outline: PackedVector2Array = PackedVector2Array([
		Vector2(-4.5, -26.5), Vector2(4.5, -26.5), Vector2(9.6, -15.0),
		Vector2(10.6, -6.0), Vector2(9.2, 1.0), Vector2(10.6, 12.5),
		Vector2(10.2, 19.0), Vector2(8.9, 29.7), Vector2(10.6, 39.6),
		Vector2(9.5, 46.0), Vector2(4.0, 54.0), Vector2(-4.0, 54.0),
		Vector2(-9.5, 46.0), Vector2(-10.6, 39.6), Vector2(-8.9, 29.7),
		Vector2(-10.2, 19.0), Vector2(-10.6, 12.5), Vector2(-9.2, 1.0),
		Vector2(-10.6, -6.0), Vector2(-9.6, -15.0)
	])
	_add_supported_deckhouse(battery_deck_root, "BatteryDeckHouse", outline, 5.20, 10.5, palette.superstructure)

func _add_supported_deckhouse(parent: Node3D, part_name: String, outline: PackedVector2Array, bottom_y: float, top_y: float, mat: Material) -> void:
	# Correct triangulation preserves the indented battery-deck perimeter.
	var triangles: PackedInt32Array = Geometry2D.triangulate_polygon(outline)
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index: int in range(0, triangles.size(), 3):
		for offset: int in [0, 2, 1]:
			var point: Vector2 = outline[triangles[index + offset]]
			surface.add_vertex(Vector3(point.x, top_y, point.y))
	for index: int in range(outline.size()):
		var first: Vector2 = outline[index]
		var second: Vector2 = outline[(index + 1) % outline.size()]
		for vertex: Vector3 in [Vector3(first.x,bottom_y,first.y), Vector3(second.x,bottom_y,second.y), Vector3(first.x,top_y,first.y), Vector3(second.x,bottom_y,second.y), Vector3(second.x,top_y,second.y), Vector3(first.x,top_y,first.y)]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var part: MeshInstance3D = MeshInstance3D.new()
	part.name = part_name
	part.mesh = surface.commit()
	part.material_override = mat
	parent.add_child(part)

func _batch_static_tree(module: Node3D) -> void:
	# Merge only immediate static siblings. Pivots, sockets and module ownership survive.
	for child: Node in module.get_children():
		if child is Node3D and not child is MeshInstance3D:
			_batch_static_tree(child as Node3D)
	var groups: Dictionary = {}
	for child: Node in module.get_children():
		if not child is MeshInstance3D:
			continue
		var part: MeshInstance3D = child as MeshInstance3D
		if part.mesh == null or part.mesh.get_surface_count() != 1:
			continue
		var mat: Material = part.material_override if part.material_override != null else part.mesh.surface_get_material(0)
		if mat == null:
			continue
		var key: int = mat.get_instance_id()
		if not groups.has(key):
			groups[key] = {"material":mat, "parts":[]}
		groups[key].parts.append(part)
	for key: int in groups:
		var record: Dictionary = groups[key]
		if record.parts.size() < 2:
			continue
		var surface: SurfaceTool = SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in record.parts:
			var expanded: SurfaceTool = SurfaceTool.new()
			expanded.create_from(part.mesh, 0)
			expanded.deindex()
			surface.append_from(expanded.commit(), 0, part.transform)
		var batch: MeshInstance3D = MeshInstance3D.new()
		batch.name = "StaticBatch_%d" % key
		batch.mesh = surface.commit()
		batch.material_override = record.material
		module.add_child(batch)
		for part: MeshInstance3D in record.parts:
			module.remove_child(part)
			part.free()

func _rounded_outline(width: float, length: float, center_z: float) -> PackedVector2Array:
	var outline: PackedVector2Array = PackedVector2Array()
	for index: int in range(24):
		var angle: float = TAU*float(index)/24.0
		outline.append(Vector2(cos(angle)*width*0.5,center_z+sin(angle)*length*0.5))
	return outline

func _add_rounded_house(part_name: String, center_z: float, bottom_size: Vector2, top_size: Vector2, bottom_y: float, top_y: float, _bottom_chamfer: float, _top_chamfer: float, mat: Material, top_shift_z: float = 0.0) -> void:
	GEOMETRY.add_tapered_prism(geometry_parent,part_name,_rounded_outline(bottom_size.x,bottom_size.y,center_z),_rounded_outline(top_size.x,top_size.y,center_z+top_shift_z),bottom_y,top_y,mat)

func _add_rounded_deck(part_name: String, center_z: float, width: float, length: float, bottom_y: float, top_y: float, mat: Material) -> void:
	GEOMETRY.add_prism(geometry_parent,part_name,_rounded_outline(width,length,center_z),bottom_y,top_y,mat)
