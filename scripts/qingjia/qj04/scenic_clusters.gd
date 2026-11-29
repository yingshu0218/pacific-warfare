extends Node3D
const EXTERIOR := preload("res://scripts/qingjia/qj04_props/scenic_aa_tableau.gd")
const ARMY_ART := preload("res://scenes/ground/jp_army_airfield_aa.tscn")
const NAVAL_ART := preload("res://scenes/ground/jp_harbor_triple_aa.tscn")

func build(chart: Dictionary, records: Array) -> void:
	if records.is_empty():
		return
	var sources := {
		"army_98": _freeze_exterior(ARMY_ART),
		"navy_96": _freeze_exterior(NAVAL_ART),
	}
	for row: Dictionary in records:
		var p := SimData.vec3(row.position_m)
		var basis := Basis(Vector3.UP, float(row.yaw_rad))
		var range_y := height_range(chart, p, basis)
		var art := EXTERIOR.new()
		art.name = str(row.id)
		art.finish_style = str(row.finish)
		art.connected = str(row.bag_style) == "connected"
		art.weapon_art_id = str(row.art_model)
		art.display_count = int(row.display_count)
		art.single_display_meshes = sources[row.art_model]
		art.shoe_depth = range_y.y-range_y.x+.27
		art.position = Vector3(p.x, range_y.y + .035, p.z)
		art.rotation.y = float(row.yaw_rad)
		add_child(art)

# Preserve the shipped game exterior but never keep an adapter, socket or rig
# in this scenic map. Copy only the final visible mesh transforms and surfaces.
func _freeze_exterior(scene: PackedScene) -> Array[Dictionary]:
	var source := scene.instantiate() as GroundUnitModel
	source.hide()
	add_child(source)
	(source.parts.elevation as Node3D).rotation.x = deg_to_rad(29.0)
	var rows: Array[Dictionary] = []
	_copy_meshes(source, Transform3D.IDENTITY, rows)
	remove_child(source)
	source.free()
	return rows

static func _copy_meshes(node: Node3D, pose: Transform3D, out: Array[Dictionary]) -> void:
	for child: Node in node.get_children():
		if not child is Node3D or child is Marker3D or not child.visible:
			continue
		if child.name in [&"SandbagRing", &"ArmyAirfieldSign"]:
			continue
		var child_pose: Transform3D = pose*child.transform
		if child is MeshInstance3D and child.mesh != null:
			out.append({"mesh":child.mesh,"material":child.material_override,"pose":child_pose})
		_copy_meshes(child,child_pose,out)

static func height_range(chart: Dictionary, point: Vector3, basis: Basis) -> Vector2:
	var lo := INF
	var hi := -INF
	for x: float in [-9.4, 0., 9.4]:
		for z: float in [-6.3, 0., 6.3]:
			var y := TerrainQueries.height_data(chart, point+basis*Vector3(x,0.,z))
			lo = minf(lo,y)
			hi = maxf(hi,y)
	return Vector2(lo,hi)
