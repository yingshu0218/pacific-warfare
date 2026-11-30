extends "res://scenes/ships/yamato_class_archive/yamato_gallery_builder.gd"
## 1945 visual fit. These additions are display geometry, not weapon sockets.
## Modelkasten fig. 5 gives groups; the actual surfaces come from this gallery mesh.

const FINAL_HULL := preload("res://scenes/ships/yamato_class_archive/final_outline.gd")
const RIM_ROWS: Array[float] = [4.5, 10.7, 16.9, 23.1, 29.3]
const ROOF_TURRETS: Array[String] = ["main_02", "main_03"]
var _steel_light: StandardMaterial3D
var _floor: StandardMaterial3D

func _init() -> void:
	exterior.free()
	exterior = FINAL_HULL.new()

func mount_layout_data() -> Dictionary:
	var layout: Dictionary = super.mount_layout_data()
	# The reduced 1944 display's aft singles are not 1945 geometry.
	var remaining: Array = []
	for item: Dictionary in layout.mounts:
		if item.profile == "single_aa":
			continue
		if item.id in ["light_aa_09", "light_aa_10", "light_aa_25", "light_aa_26"]:
			var pos: Array = item.position
			pos[0] = signf(float(pos[0])) * (hull_width(float(pos[2])) - 1.45)
		remaining.append(item)
	layout.mounts = remaining
	return layout

func build_ship() -> Node3D:
	deck.albedo_color = Color("a49776")
	var ship: Node3D = super.build_ship()
	ship.name = "Yamato1945Exterior"
	ship.set_meta("configuration_date", "1945-04")
	_steel_light = material(Color("646f75"))
	_floor = material(Color("465158"))
	_build_deck_fittings(ship.get_node("Hull") as Node3D)
	_build_extra_aerials(ship.get_node("Bridge") as Node3D, ship.get_node("AftBridge") as Node3D)
	for entry: Dictionary in weapons:
		if ROOF_TURRETS.has(str(entry.station_id)):
			var turret: Node3D = entry.pivot
			var roof := _detail_root("FinalRoofFittings", turret)
			for side: float in [-1.0, 1.0]:
				var piece: Node3D = _detail_root("RoofCupPort" if side < 0.0 else "RoofCupStarboard", roof)
				piece.position = Vector3(side * 3.55, 5.96, 3.15)
				_tub(piece, 1.54, false, side, 0.88)
	return ship

func _build_deck_fittings(hull_node: Node3D) -> void:
	for side: float in [-1.0, 1.0]:
		var rim := _detail_root("FinalDeckCupsPort" if side < 0.0 else "FinalDeckCupsStarboard", hull_node)
		for i: int in range(RIM_ROWS.size()):
			var z: float = RIM_ROWS[i]
			var fitting := _detail_root("RimCup%02d" % (i + 1), rim)
			fitting.position = Vector3(side * (hull_width(z) - 1.55), deck_surface_height(z), z)
			_tub(fitting, 1.86, i % 2 == 0, side)
		for z: float in [-21.6, -8.0, 43.0, 49.0, 71.2, 126.6]:
			var fitting := _detail_root("DeckCup", rim)
			var x: float = minf(hull_width(z) - 1.50, 12.45 if z < 80.0 else 2.25)
			fitting.position = Vector3(side * x, deck_surface_height(z), z)
			_tub(fitting, 1.42, false, side, 0.83)

	# The stem crest is a small relief, not the old freestanding sphere.
	var first: int = get_child_count()
	var crest: MeshInstance3D = cylinder(Vector3(0.0, 10.47, -131.42), 0.64, 0.1, material(Color("988355")))
	crest.rotation.x = PI / 2.0
	_take_geometry(first, _detail_root("StemCrest", hull_node))

func _build_extra_aerials(bridge: Node3D, aft_bridge: Node3D) -> void:
	var cluster := _detail_root("FinalBridgeAerialDetails", bridge)
	var first: int = get_child_count()
	for side: float in [-1.0, 1.0]:
		# A slightly fuller silhouette for the lower horn, beneath the upper horn.
		var flare: MeshInstance3D = cylinder(Vector3(side * 4.8, 28.45, 3.04), 0.39, 0.19, _steel_light)
		flare.rotation.x = PI / 2.0
		var throat: MeshInstance3D = cylinder(Vector3(side * 4.8, 28.45, 2.93), 0.24, 0.054, dark)
		throat.rotation.x = PI / 2.0
	_take_geometry(first, cluster)
	var aerial := _detail_root("FinalAftLattice", aft_bridge)
	first = get_child_count()
	rod(Vector3(-2.2, 23.5, 39.1), Vector3(-2.2, 31.0, 39.1), 0.12, steel)
	for z: float in [38.55, 39.65]:
		rod(Vector3(-2.2, 27.0, z), Vector3(-2.2, 30.7, z), 0.071, steel)
	for y: float in [27.1, 28.0, 28.9, 29.8, 30.7]:
		rod(Vector3(-2.2, y, 38.45), Vector3(-2.2, y, 39.75), 0.063, steel)
	_take_geometry(first, aerial)

func _tub(target: Node3D, radius: float, covered: bool, side: float, scale_: float = 1.0) -> void:
	var first: int = get_child_count()
	var base: MeshInstance3D = cylinder(Vector3(0, 0.11, 0), radius * 0.97, 0.29, steel)
	(base.mesh as CylinderMesh).radial_segments = 12
	var walking: MeshInstance3D = cylinder(Vector3(0, 0.255, 0), radius * 0.94, 0.083, _floor)
	(walking.mesh as CylinderMesh).radial_segments = 12
	for i: int in range(9):
		var a: float = lerpf(-2.14, 2.14, float(i) / 9.0)
		var b: float = lerpf(-2.14, 2.14, float(i + 1) / 9.0)
		var v := Vector3(side * cos(a) * radius, 0.66 * scale_, sin(a) * radius)
		var w := Vector3(side * cos(b) * radius, 0.66 * scale_, sin(b) * radius)
		var panel: MeshInstance3D = box((v + w) * 0.5, Vector3(0.115, 0.78 * scale_, v.distance_to(w) + 0.035), _steel_light)
		panel.rotation.y = atan2(w.x - v.x, w.z - v.z)
	if covered:
		var canopy: MeshInstance3D = cylinder(Vector3(side * 0.08, 0.94, 0.03), radius * 0.62, 1.22, steel)
		var shape := canopy.mesh as CylinderMesh
		shape.radial_segments = 8
		shape.top_radius *= 0.76
		canopy.scale.z = 0.84
	else:
		box(Vector3(0, 0.44, 0.07), Vector3(1.29, 0.34, 1.09) * scale_, steel)
		for lane: float in [-0.38, 0.0, 0.38]:
			rod(Vector3(-side * 0.25, 0.76, lane) * scale_, Vector3(side * 1.52, 1.03, lane) * scale_, 0.07, steel)
	_take_geometry(first, target)

func _detail_root(label: String, target: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.set_meta("display_only", true)
	target.add_child(node, true)
	return node

func _take_geometry(first: int, target: Node3D) -> void:
	for piece: Node in get_children().slice(first):
		piece.reparent(target, false)
	batch_static_geometry(target)
