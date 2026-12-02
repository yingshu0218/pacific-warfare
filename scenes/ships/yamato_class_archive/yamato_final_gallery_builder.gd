extends "res://scenes/ships/yamato_class_archive/yamato_gallery_builder.gd"
## 1945 visual fit. These additions are display geometry, not weapon sockets.
## Modelkasten fig. 5 gives groups; the actual surfaces come from this gallery mesh.

const MOUNTS := preload("res://assets/naval/weapons/shared_exterior/mount_catalog.gd")
const FINAL_HULL := preload("res://scenes/ships/yamato_class_archive/final_outline.gd")
const RIM_ROWS: Array[float] = [4.5, 10.7, 16.9, 23.1, 29.3]
const ROOF_TURRETS: Array[String] = ["main_02", "main_03"]
var _steel_light: StandardMaterial3D
var _floor: StandardMaterial3D

func _init() -> void:
	exterior.free()
	exterior = FINAL_HULL.new()

func _uses_reviewed_exterior() -> bool:
	return true

func _fore_main_display_positions() -> Dictionary:
	# Register the two forward silhouettes to their relative positions in the
	# April profile rather than inheriting the shifted 1944 sister-study art.
	return {"main_01":-49.6, "main_02":-28.9}

func mount_layout_data() -> Dictionary:
	var layout: Dictionary = super.mount_layout_data()
	# The reduced 1944 display's aft singles are not 1945 geometry.
	var remaining: Array = []
	for item: Dictionary in layout.mounts:
		if item.profile == "single_aa":
			continue
		if item.id == "secondary_02":
			# Move the complete afterdeck assembly, including its seat and pivot.
			item.position[2] = 47.4
			item.placement_status = "April profile-proportioned gallery seat; not a measured shipyard offset"
		if item.id in ["light_aa_09", "light_aa_10", "light_aa_25", "light_aa_26"]:
			var pos: Array = item.position
			pos[0] = signf(float(pos[0])) * (hull_width(float(pos[2])) - 1.45)
		remaining.append(item)
	layout.mounts = remaining
	return layout

func mount(pos: Vector3, heading: float, small: bool, count: int, secondary: bool = false,
		shield_variant: String = "enclosed", profile_override: String = "", host_deck_y: float = -1.0,
		station_id: String = "", follows_hull_deck: bool = false) -> void:
	super.mount(pos,heading,small,count,secondary,shield_variant,profile_override,
		host_deck_y,station_id,follows_hull_deck)
	var pivot: Node3D = weapons.back().pivot
	pivot.set_meta("art_shield_variant",shield_variant)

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
		var outline_pivot: Node3D = entry.pivot
		_bind_weapon_exterior(outline_pivot, str(entry.station_id))
		if ROOF_TURRETS.has(str(entry.station_id)):
			var turret: Node3D = entry.pivot
			var roof := _detail_root("FinalRoofFittings", turret)
			for side: float in [-1.0, 1.0]:
				var piece: Node3D = _detail_root("RoofCupPort" if side < 0.0 else "RoofCupStarboard", roof)
				piece.position = Vector3(side * 3.55, 4.43, 3.15)
				_tub(piece, 1.54, false, side, 0.88)
	return ship

func _build_deck_fittings(hull_node: Node3D) -> void:
	for side: float in [-1.0, 1.0]:
		var rim := _detail_root("FinalDeckCupsPort" if side < 0.0 else "FinalDeckCupsStarboard", hull_node)
		for i: int in range(RIM_ROWS.size()):
			var z: float = RIM_ROWS[i]
			var fitting := _detail_root("RimCup%02d" % (i + 1), rim)
			fitting.position = Vector3(side * (hull_width(z) - 1.55), deck_surface_height(z), z)
			_tub(fitting, 1.86, true, side)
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
		var low_lip: bool = covered and i in [3,4,5]
		var wall_center: float = (0.44 if low_lip else 0.66) * scale_
		var v := Vector3(side * cos(a) * radius, wall_center, sin(a) * radius)
		var w := Vector3(side * cos(b) * radius, wall_center, sin(b) * radius)
		var panel: MeshInstance3D = box((v + w) * 0.5, Vector3(0.115, (0.34 if low_lip else 0.78) * scale_, v.distance_to(w) + 0.035), _steel_light)
		panel.rotation.y = atan2(w.x - v.x, w.z - v.z)
	_take_geometry(first, target)
	# Platform geometry is ship-owned; the separate weapon scene supplies the art.
	# The final-fit outer addition uses the angular hood, not the early round casting.
	var scene: PackedScene = MOUNTS.LIGHT_FACETED if covered else MOUNTS.LIGHT_OPEN
	var art: Node3D = scene.instantiate()
	art.name = "ShieldedTripleExterior" if covered else "OpenTripleExterior"
	art.position.y = 0.27
	art.rotation.y = -side * PI * 0.5
	target.add_child(art)
	art.build_exterior()
	for tip: Marker3D in art.visible_tips:
		tip.free()
	art.visible_tips.clear()

func _bind_weapon_exterior(pivot: Node3D, station_id: String) -> void:
	var scene: PackedScene
	var label: String
	match str(pivot.get_meta("profile", "")):
		"main":
			scene = MOUNTS.MAIN
			label = "HousingAndControls"
		"secondary":
			scene = MOUNTS.SECONDARY
			label = "FinalSecondaryHousing"
		"heavy_aa":
			var lower: bool = station_id.get_slice("_", 2).to_int() in [1, 2, 3, 7, 8, 9]
			scene = MOUNTS.TWIN_SHIELDED if lower else MOUNTS.TWIN_OPEN
			label = "EnclosedTwinRelief" if lower else "OpenTwinRelief"
		"light_aa":
			var covered: bool = pivot.get_meta("art_shield_variant") == "enclosed"
			scene = MOUNTS.LIGHT_HOODED if covered else MOUNTS.LIGHT_OPEN
			label = "StationLightExterior"
		"bridge_mg":
			scene = MOUNTS.BRIDGE_TWIN
			label = "BridgeTwinExterior"
		_:
			return
	var axis: Node3D = pivot.elevation_axis
	for child: Node in pivot.get_children():
		if child is MeshInstance3D or child.name == "HousingAndControls":
			child.free()
	for child: Node in axis.get_children():
		if child is MeshInstance3D:
			child.free()
	# Keep the existing marker identities, but anchor them to the shared appearance.
	var art: Node3D = MOUNTS.bind(scene, label, pivot, axis)
	var spec: Array = art.PROFILES[art.variant]
	for child: Node in axis.get_children():
		if child is Marker3D:
			var i: int = int(child.get_meta("barrel_index"))
			child.position = Vector3((i-(int(spec[0])-1)*0.5)*float(spec[1]),0,-float(spec[4]))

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
