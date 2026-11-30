extends RefCounted
## Attaches only existing, inert presentation parts. This has no path into
## the game simulation, unit data, or real weapon mechanics.
const RIG := preload("res://scripts/presentation/models/archive_gun_rig.gd")


static func put(ship: Node3D, id: String, seat: Vector3, forward: Vector3,
		packed: PackedScene, art_scale: Vector3, silhouette_trim: float, role: String = "main") -> Node3D:
	var rig: Node3D = RIG.attach(ship,id,role,seat,seat,forward,[],[],true)
	if rig == null:
		return null
	var art: Node3D = packed.instantiate() as Node3D
	art.name = "RebuiltExterior"
	art.scale = art_scale
	rig.train.add_child(art)
	var visual_axis: Node3D = art.elevation_axis
	visual_axis.scale.z = silhouette_trim
	rig.pitch.position = rig.train.to_local(visual_axis.global_position)
	rig.neutral_train_to_pitch = rig.pitch.position
	for part: Node in visual_axis.get_children():
		part.reparent(rig.pitch,true)
		if part is Marker3D:
			rig.preview_tips.append(part)
	visual_axis.free()
	rig.set_meta("rebuilt_exterior",art.scene_file_path)
	return rig
