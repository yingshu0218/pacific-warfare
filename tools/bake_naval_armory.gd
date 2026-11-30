extends SceneTree
## Offline conversion of the project's published game visuals into self-contained
## art scenes. This never writes back to hulls or copies gameplay nodes.
const ART := preload("res://assets/naval/weapons/armory/articulation.gd")
const CATALOG := "res://data/naval/armory_catalog.json"
var neutral := StandardMaterial3D.new()
var dark := StandardMaterial3D.new()
var failures: int = 0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	neutral.albedo_color = Color("666e74")
	dark.albedo_color = Color("414951")
	var entries: Array = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	for row: Dictionary in entries:
		if row.mode == "native" or (not OS.get_cmdline_user_args().is_empty()
			and row.id not in OS.get_cmdline_user_args()):
			continue
		if not bake(row):
			failures += 1
			push_error("Failed to bake " + row.id)
	quit(1 if failures else 0)

func bake(row: Dictionary) -> bool:
	var packed: PackedScene = load(row.source) as PackedScene
	if packed == null:
		return false
	var ship: Node3D = packed.instantiate() as Node3D
	root.add_child(ship)
	var source: Node3D
	var source_train: Node3D
	var axes: Array = []
	var tips: Array = []
	match row.mode:
		"rig","rig_grouped":
			source = ship.get_node("ArchiveGunPivots").get_node(NodePath(row.station))
			source_train = source.train
			axes = [source.pitch]
			tips = source.preview_tips
			if row.mode == "rig_grouped":
				tips = _far_tip_by_lane(source_train, tips)
		"socket":
			var mount: Dictionary = ship.mount_visuals.get(row.station,{})
			if mount.has("train_axis"):
				source_train = mount.train_axis
				axes = mount.elevation_axes
				tips = mount.muzzles
				source = source_train.get_parent()
			elif mount.has("train"):
				source = mount.weapon
				source_train = mount.train
				axes = mount.axes
				tips = mount.muzzles
			elif mount.has("weapon"):
				source = mount.weapon
				source_train = source.train_axis
				axes = source.elevation_axes
				tips = source.muzzle_markers
		"static_prop","rotating_prop":
			source = ship.find_child(row.station,true,false) as Node3D
			if source != null and row.mode == "rotating_prop":
				source_train = source.get_node_or_null("LauncherTrain") as Node3D
	if source == null or tips.size() != int(row.tips):
		print("Source or count mismatch: ",row.id," ",tips.size()," / ",row.tips)
		ship.free()
		return false

	var art := Node3D.new()
	art.name = row.id
	art.set_script(ART)
	art.set_meta("weapon_exterior_id",row.id)
	art.set_meta("visual_status",row.status)
	var orientation: Basis = source_train.global_basis.orthonormalized() if source_train != null else source.global_basis.orthonormalized()
	var seat := Transform3D(orientation,source.global_position)
	var train: Node3D = _group(art,art,"Traverse") if source_train != null else null
	var destinations: Array[Node3D] = []
	for i: int in range(axes.size()):
		var group := _group(train,art,"Elevation%02d" % (i+1))
		var from: Node3D = axes[i]
		group.position = seat.affine_inverse() * from.global_position
		destinations.append(group)
	var count: int = 0
	var min_y := INF
	for node: Node in source.find_children("*","MeshInstance3D",true,false):
		var original := node as MeshInstance3D
		if original.mesh == null or not original.is_visible_in_tree():
			continue
		var local: Transform3D = seat.affine_inverse() * original.global_transform
		if not local.is_finite():
			continue
		var parent: Node3D = train if source_train != null and source_train.is_ancestor_of(original) else art
		for i: int in range(axes.size()):
			if (axes[i] as Node).is_ancestor_of(original):
				parent = destinations[i]
				break
		var piece := MeshInstance3D.new()
		piece.name = original.name if not str(original.name).begins_with("@") else "Exterior%03d" % count
		piece.mesh = original.mesh
		piece.material_override = original.material_override
		if original.material_override is ShaderMaterial:
			# Drop ship/world-dependent camouflage; never bake hull-space patterns.
			piece.material_override = neutral
		for surface: int in range(original.mesh.get_surface_count()):
			var mat: Material = original.get_surface_override_material(surface)
			if mat != null:
				piece.set_surface_override_material(surface,neutral if mat is ShaderMaterial else mat)
		parent.add_child(piece,true)
		piece.owner = art
		piece.transform = Transform3D(local.basis,local.origin-parent.position)
		# Matching inside-liners in older mounts used the same outside faces.
		# Inset them in the new asset so both faces cannot shimmer at a distance.
		if str(original.name).ends_with("Liner"):
			piece.scale *= Vector3.ONE*.982
		min_y = minf(min_y,(local * piece.mesh.get_aabb()).position.y)
		count += 1
	if row.id == "us_11in_aa_quad":
		# The older display's small lateral seats were unconnected to the
		# extracted carriage. Add their simple visible game-art support.
		for side: float in [-1.,1.]:
			var start := Vector3(side*.69,.66,.43)
			var end := Vector3(side*1.26,.62,.65)
			var brace := MeshInstance3D.new()
			brace.name = "SeatSupport"
			var rod := CylinderMesh.new()
			rod.radial_segments = 10
			rod.top_radius = .055
			rod.bottom_radius = .066
			rod.height = start.distance_to(end)
			brace.mesh = rod
			brace.material_override = neutral
			train.add_child(brace,true)
			brace.owner = art
			brace.position = (start+end)*.5
			brace.quaternion = Quaternion(Vector3.UP,(end-start).normalized())
	for tip: Marker3D in tips:
		var parent: Node3D = train
		for i: int in range(axes.size()):
			if (axes[i] as Node).is_ancestor_of(tip):
				parent = destinations[i]
				break
		var point := Marker3D.new()
		point.name = "VisualTip"
		parent.add_child(point,true)
		point.owner = art
		point.position = seat.affine_inverse() * tip.global_position - parent.position
	# Some embedded exhibits have a ship-owned fixed collar. Do not duplicate
	# it: set the new asset's baseline at its own visible mounting face.
	if is_finite(min_y) and absf(min_y) > .001:
		for child: Node3D in art.get_children():
			if child == train:
				for moving: Node3D in train.get_children():
					moving.position.y -= min_y
			else:
				child.position.y -= min_y
	var result := PackedScene.new()
	var ok: bool = count > 0 and result.pack(art) == OK and ResourceSaver.save(result,row.scene,ResourceSaver.FLAG_COMPRESS) == OK
	print("ARMORY ",row.id," meshes=",count," joints=",axes.size()," tips=",tips.size()," ok=",ok)
	art.free()
	ship.free()
	return ok

func _group(parent: Node3D, owner_node: Node3D, label: String) -> Node3D:
	var result := Node3D.new()
	result.name = label
	parent.add_child(result)
	result.owner = owner_node
	return result

func _far_tip_by_lane(train: Node3D, points: Array) -> Array:
	# A few older art rigs index the collar, jacket and shaft separately.
	# A scene recipe opts in only after identifying the tube lanes in its art.
	var by_lane: Array[Vector3] = []
	var keep: Array[Marker3D] = []
	for tip: Marker3D in points:
		var local: Vector3 = train.to_local(tip.global_position)
		var index: int = -1
		for i: int in range(by_lane.size()):
			if absf(by_lane[i].x-local.x) < .07:
				index = i
				break
		if index < 0:
			by_lane.append(local)
			keep.append(tip)
		elif local.z < by_lane[index].z:
			by_lane[index] = local
			keep[index] = tip
	return keep
