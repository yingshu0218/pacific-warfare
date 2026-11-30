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
		var role: String = str(outline_pivot.get_meta("profile", ""))
		if role == "secondary":
			_secondary_outline(outline_pivot)
		elif role == "heavy_aa":
			_high_angle_outline(outline_pivot, str(entry.station_id))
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
	var art_first: int = get_child_count()
	var nose: float = side
	if covered:
		# Compact wraparound shield with a raised roof and three relieved dark channels.
		var footprint := PackedVector2Array([Vector2(-0.98,-0.72),Vector2(-0.18,-0.91),
			Vector2(0.68,-0.69),Vector2(0.95,-0.46),Vector2(0.95,0.46),Vector2(0.68,0.69),
			Vector2(-0.18,0.91),Vector2(-0.98,0.72)])
		var shell_rows: Array[Array] = []
		for ring: Vector3 in [Vector3(0.29,1.0,0.0), Vector3(0.85,1.0,-0.04),
				Vector3(1.19,0.82,-0.11), Vector3(1.41,0.63,-0.21)]:
			var shell: Array[Vector3] = []
			for point: Vector2 in footprint:
				shell.append(Vector3(nose * (point.x * ring.y + ring.z),ring.x,point.y * ring.y) * scale_)
			shell_rows.append(shell)
		var hood: MeshInstance3D = section_loft(shell_rows, Vector3(-nose * 0.2,0.84,0) * scale_)
		hood.name = "WraparoundLightShield"
		for lane: float in [-0.38, 0.0, 0.38]:
			var channel: MeshInstance3D = box(Vector3(nose * 0.94, 0.90, lane) * scale_, Vector3(0.08, 0.44, 0.22) * scale_, dark)
			channel.rotation.z = -nose * 0.16
		for sign_: float in [-1.0, 1.0]:
			rod(Vector3(-nose * 0.55, 1.38, sign_ * 0.33) * scale_, Vector3(nose * 0.28, 1.41, sign_ * 0.34) * scale_, 0.035, _steel_light)
			rod(Vector3(-nose * 0.91, 0.56, sign_ * 0.43) * scale_, Vector3(-nose * 0.91, 0.82, sign_ * 0.43) * scale_, 0.032, _steel_light)
	else:
		var pedestal: MeshInstance3D = cylinder(Vector3(0, 0.45, 0), 0.51 * scale_, 0.40 * scale_, steel)
		(pedestal.mesh as CylinderMesh).radial_segments = 10
		box(Vector3(0, 0.72, 0), Vector3(1.05, 0.27, 1.24) * scale_, steel)
		for sign_: float in [-1.0, 1.0]:
			box(Vector3(-nose * 0.47, 0.47, sign_ * 0.76) * scale_, Vector3(0.43, 0.13, 0.35) * scale_, _steel_light)
			rod(Vector3(-nose * 0.58, 0.53, sign_ * 0.75) * scale_, Vector3(-nose * 0.72, 0.86, sign_ * 0.57) * scale_, 0.046, steel)
	for lane: float in [-0.38, 0.0, 0.38]:
		var barrel_y: float = 0.90 if covered else 0.78
		if not covered:
			box(Vector3(-nose * 0.16, 0.77, lane) * scale_, Vector3(0.86, 0.22, 0.19) * scale_, dark)
			box(Vector3(-nose * 0.33, 0.98, lane) * scale_, Vector3(0.23, 0.39, 0.15) * scale_, steel)
		var start := Vector3(nose * (0.72 if covered else 0.18), barrel_y, lane) * scale_
		var joint := Vector3(nose * 1.03, barrel_y + 0.10, lane) * scale_
		var tip := Vector3(nose * 1.88, barrel_y + 0.24, lane) * scale_
		rod(start, joint, 0.080 * scale_, steel)
		rod(joint, tip, 0.052 * scale_, _steel_light)
	# The new assemblies live on the already anchored platform; no runtime sockets.
	var cannon: Node3D = _detail_root("ShieldedTripleExterior" if covered else "OpenTripleExterior", target)
	_take_geometry(art_first, cannon)

func _secondary_outline(pivot: Node3D) -> void:
	var legacy: Node = pivot.get_node_or_null("HousingAndControls")
	if legacy != null:
		legacy.free()
	var revised := _detail_root("FinalSecondaryHousing", pivot)
	var first: int = get_child_count()
	var levels: Array[Array] = []
	# Authored game-art contours: narrower stepped shoulders and a shallow roof.
	var shapes: Array = [
		[0.65, 3.55, -3.27, 3.25, 0.64],
		[2.05, 3.38, -3.27, 3.18, 0.68],
		[3.14, 2.83, -2.74, 2.64, 0.72],
	]
	for row: Array in shapes:
		var y := float(row[0])
		var w := float(row[1])
		var front := float(row[2])
		var aft := float(row[3])
		var break_: float = w * float(row[4])
		levels.append([
			Vector3(-break_, y, front), Vector3(break_, y, front),
			Vector3(w, y, front + 0.74), Vector3(w, y, aft - 0.85),
			Vector3(break_, y, aft), Vector3(-break_, y, aft),
			Vector3(-w, y, aft - 0.85), Vector3(-w, y, front + 0.74)
		])
	section_loft(levels, Vector3(0, 1.8, 0))
	cylinder(Vector3(0, 0.37, 0), 3.20, 0.75, steel)
	for sign_: float in [-1.0, 1.0]:
		box(Vector3(sign_ * 3.30, 2.13, 1.48), Vector3(1.16, 0.81, 1.25), steel)
		box(Vector3(sign_ * 3.90, 2.20, 1.48), Vector3(0.037, 0.26, 0.47), dark)
		for rung: int in range(4):
			rod(Vector3(sign_ * 2.30, 1.20 + float(rung) * 0.35, 3.16 - float(rung) * 0.12), Vector3(sign_ * 1.89, 1.20 + float(rung) * 0.35, 3.16 - float(rung) * 0.12), 0.045, _steel_light)
	for lane: float in [-1.52, 0.0, 1.52]:
		box(Vector3(lane, 1.77, -3.284), Vector3(0.87, 0.76, 0.043), dark)
		box(Vector3(lane, 2.20, -3.284), Vector3(0.98, 0.12, 0.13), _steel_light)
	# Low gallery and thin transverse ledge distinguish the aft shoulders.
	for sign_: float in [-1.0, 1.0]:
		box(Vector3(sign_ * 2.32, 2.54, 2.38), Vector3(1.04, 0.10, 1.23), _steel_light)
		rod(Vector3(sign_ * 2.77, 2.68, 1.77), Vector3(sign_ * 2.77, 2.68, 2.92), 0.043, dark)
		rod(Vector3(sign_ * 2.77, 2.52, 2.63), Vector3(sign_ * 2.77, 2.70, 2.63), 0.043, dark)
	box(Vector3(0, 3.17, 0.91), Vector3(1.05, 0.13, 0.85), _steel_light)
	rod(Vector3(-1.67,3.17,-0.68),Vector3(1.67,3.17,-0.68),0.045,steel)
	_take_geometry(first, revised)

func _high_angle_outline(pivot: Node3D, station_id: String) -> void:
	var tier_id: int = station_id.get_slice("_", 2).to_int()
	var lower: bool = tier_id in [1, 2, 3, 7, 8, 9]
	# Replace the old static blocks only. Keep the inherited visual animation pivot.
	for prior: Node in pivot.get_children():
		if prior is MeshInstance3D:
			prior.free()
	var silhouette := _detail_root("EnclosedTwinRelief" if lower else "OpenTwinRelief", pivot)
	var first: int = get_child_count()
	if lower:
		_enclosed_twin_shape()
	else:
		var floor_plate: MeshInstance3D = cylinder(Vector3(0, 0.12, 0.04), 1.53, 0.25, steel)
		(floor_plate.mesh as CylinderMesh).radial_segments = 10
		for sign_: float in [-1.0, 1.0]:
			var rim: MeshInstance3D = box(Vector3(sign_ * 1.30, 0.66, 0.52), Vector3(0.14, 0.94, 1.54), _steel_light)
			rim.rotation.y = sign_ * 0.25
			rod(Vector3(sign_ * 1.13, 1.15, -0.28), Vector3(sign_ * 1.51, 1.15, 1.22), 0.064, steel)
			box(Vector3(sign_ * 0.91, 0.74, -0.50), Vector3(0.33, 1.10, 0.82), steel)
			box(Vector3(sign_ * 0.94, 0.40, 0.72), Vector3(0.56, 0.12, 0.55), dark)
			rod(Vector3(sign_ * 0.94, 0.39, 0.72), Vector3(sign_ * 0.94, 0.14, 0.72), 0.08, steel)
		box(Vector3(0, 0.61, 1.31), Vector3(2.48, 0.53, 0.15), steel)
		box(Vector3(0, 0.51, -0.40), Vector3(1.73, 0.64, 1.32), steel)
	_take_geometry(first, silhouette)

func _enclosed_twin_shape() -> void:
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shape := PackedVector2Array([
		Vector2(-1.01, -1.61), Vector2(1.01, -1.61), Vector2(1.52, -1.33), Vector2(1.79, -0.74),
		Vector2(1.82, 0.48), Vector2(1.52, 1.31), Vector2(0.79, 1.66), Vector2(-0.79, 1.66),
		Vector2(-1.52, 1.31), Vector2(-1.82, 0.48), Vector2(-1.79, -0.74), Vector2(-1.52, -1.33)
	])
	var contours: Array[PackedVector3Array] = []
	var shape_rows: Array[Vector3] = [Vector3(0.09, 1.0, 0.0), Vector3(0.75, 1.03, 0.0),
		Vector3(1.57, 0.97, 0.06), Vector3(2.12, 0.74, 0.19), Vector3(2.27, 0.56, 0.24)]
	for row: Vector3 in shape_rows:
		var contour := PackedVector3Array()
		for point: Vector2 in shape:
			contour.append(Vector3(point.x * row.y * 0.70, row.x, point.y * row.y + row.z))
		contours.append(contour)
	var core := Vector3(0, 1.09, 0.1)
	for row: int in range(contours.size() - 1):
		for j: int in range(shape.size()):
			var k: int = (j + 1) % shape.size()
			# Keep two narrow front slots visually separate.
			if j == 0 and row in [1, 2]:
				for seam: Vector2 in [Vector2(0.0, 0.21), Vector2(0.41, 0.59), Vector2(0.79, 1.0)]:
					var a: Vector3 = contours[row][j].lerp(contours[row][k], seam.x)
					var b: Vector3 = contours[row][j].lerp(contours[row][k], seam.y)
					var c: Vector3 = contours[row + 1][j].lerp(contours[row + 1][k], seam.x)
					var d: Vector3 = contours[row + 1][j].lerp(contours[row + 1][k], seam.y)
					outward_triangle(shell, a, b, c, core)
					outward_triangle(shell, b, d, c, core)
				continue
			outward_triangle(shell, contours[row][j], contours[row][k], contours[row + 1][j], core)
			outward_triangle(shell, contours[row][k], contours[row + 1][k], contours[row + 1][j], core)
	var last: PackedVector3Array = contours.back()
	for j: int in range(last.size()):
		outward_triangle(shell, Vector3(0, 2.27, 0.24), last[j], last[(j + 1) % last.size()], core)
	mesh_part(shell.commit(), Vector3.ZERO, steel)
	var plinth: MeshInstance3D = cylinder(Vector3(0,0.12,0.03),1.85,0.24,steel)
	(plinth.mesh as CylinderMesh).radial_segments = 22
	# The rounded side cheeks are separate exterior masses, not a single dome.
	_twin_cheek(-1.0)
	_twin_cheek(1.0)
	box(Vector3(0, 1.27, -0.82), Vector3(1.30, 1.0, 0.18), dark)
	for sign_: float in [-1.0, 1.0]:
		rod(Vector3(sign_ * 0.57, 1.65, -1.38), Vector3(sign_ * 0.45, 2.14, -0.87), 0.046, _steel_light)
		var panel: MeshInstance3D = box(Vector3(sign_ * 1.74, 1.07, 0.39), Vector3(0.097, 0.63, 0.77), _steel_light)
		panel.rotation.z = sign_ * 0.16

func _twin_cheek(side: float) -> void:
	var local_shape := PackedVector2Array([Vector2(-1.43,0.16),Vector2(-1.24,0.72),
		Vector2(-0.96,1.19),Vector2(-0.47,1.53),Vector2(0.17,1.64),Vector2(0.73,1.54),
		Vector2(1.22,1.29),Vector2(1.46,0.83),Vector2(1.54,0.16)])
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(side*1.39,0.71,0.10)
	for j: int in range(local_shape.size()):
		var here: Vector2 = local_shape[j]
		var there: Vector2 = local_shape[(j+1)%local_shape.size()]
		var a := Vector3(side*0.94,here.y,here.x)
		var b := Vector3(side*0.94,there.y,there.x)
		var c := Vector3(side*1.72,here.y*0.92,here.x*0.91)
		var d := Vector3(side*1.72,there.y*0.92,there.x*0.91)
		outward_triangle(shell,a,b,c,center)
		outward_triangle(shell,b,d,c,center)
		outward_triangle(shell,Vector3(side*1.72,0.69,0.10),c,d,center)
	mesh_part(shell.commit(),Vector3.ZERO,steel)
	for i: int in range(1,6):
		var p: Vector2 = local_shape[i]
		var q: Vector2 = local_shape[i+1]
		rod(Vector3(side*1.36,p.y*0.96+0.03,p.x*0.96),Vector3(side*1.36,q.y*0.96+0.03,q.x*0.96),0.036,_steel_light)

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
