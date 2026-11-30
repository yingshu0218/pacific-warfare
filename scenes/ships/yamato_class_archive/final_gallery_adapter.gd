extends CapitalShipAdapter
## Rendered geometry safeguard for this exhibit only. Not a firing/aiming rule.

const SECONDARY_IDS := ["secondary_01", "secondary_02"]
const NEIGHBOR_IDS := ["main_02", "main_03"]
const FALLBACK_ELEVATION: float = 25.0 * PI / 180.0
const BARREL_SURFACE_OFFSETS: Array[Vector2] = [
	Vector2.ZERO, Vector2(0.24, 0), Vector2(-0.24, 0), Vector2(0, 0.24), Vector2(0, -0.24)
]

var _exhibit_obstacles: Dictionary = {}

func apply_weapon_state(station_id: String, state: Dictionary) -> bool:
	if not station_id in SECONDARY_IDS and not station_id in NEIGHBOR_IDS:
		return super.apply_weapon_state(station_id, state)
	if not mount_visuals.has(station_id):
		return false
	var record: Dictionary = mount_visuals[station_id]
	var pivot: Node3D = record.train_axis
	var axis: Node3D = record.elevation_axes[0]
	var previous_yaw: float = pivot.rotation.y
	var previous_pitch: float = axis.rotation.x
	if not super.apply_weapon_state(station_id, state):
		pivot.rotation.y = previous_yaw
		axis.rotation.x = previous_pitch
		return false
	var related: String = station_id if station_id in SECONDARY_IDS else SECONDARY_IDS[NEIGHBOR_IDS.find(station_id)]
	if not mount_visuals.has(related) or secondary_exterior_clear(related):
		return true
	pivot.rotation.y = previous_yaw
	axis.rotation.x = previous_pitch
	if not station_id in SECONDARY_IDS or secondary_exterior_clear(related):
		return false
	# At first load, an earlier unvalidated default can already overlap.
	# Keep the original fixture location and select a clear exhibit pose.
	var corrected: bool = super.apply_weapon_state(station_id, {"train_rad":0.0, "elevation_rad":FALLBACK_ELEVATION})
	if corrected and secondary_exterior_clear(related):
		return true
	pivot.rotation.y = previous_yaw
	axis.rotation.x = previous_pitch
	return false

func secondary_exterior_clear(station_id: String) -> bool:
	if not mount_visuals.has(station_id):
		return false
	var record: Dictionary = mount_visuals[station_id]
	var pivot: Node3D = record.train_axis
	var own_assembly: Node = pivot.get_parent().get_parent()
	if not _exhibit_obstacles.has(station_id):
		var nearby: Array[MeshInstance3D] = []
		var area := AABB(pivot.global_position - Vector3(33,26,33), Vector3(66,52,66))
		for piece: MeshInstance3D in model_root.find_children("*", "MeshInstance3D", true, false):
			if own_assembly.is_ancestor_of(piece) or piece.mesh == null:
				continue
			if area.intersects(piece.global_transform * piece.mesh.get_aabb()):
				nearby.append(piece)
		_exhibit_obstacles[station_id] = nearby
	var parts: Array[MeshInstance3D] = _exhibit_obstacles[station_id]
	for marker: Marker3D in record.muzzles:
		var axis: Node3D = marker.get_parent()
		for offset: Vector2 in BARREL_SURFACE_OFFSETS:
			var line_start: Vector3 = axis.to_global(Vector3(marker.position.x + offset.x, offset.y, 0))
			var line_end: Vector3 = axis.to_global(marker.position + Vector3(offset.x, offset.y, 0) * 0.54)
			for piece: MeshInstance3D in parts:
				if not piece.is_visible_in_tree():
					continue
				var inverse: Transform3D = piece.global_transform.affine_inverse()
				var a: Vector3 = inverse * line_start
				var b: Vector3 = inverse * line_end
				if not piece.mesh.get_aabb().intersects_segment(a, b):
					continue
				if not piece.has_meta("exhibit_clearance_faces"):
					piece.set_meta("exhibit_clearance_faces", piece.mesh.get_faces())
				var faces: PackedVector3Array = piece.get_meta("exhibit_clearance_faces")
				for i: int in range(0, faces.size(), 3):
					if Geometry3D.segment_intersects_triangle(a, b, faces[i], faces[i+1], faces[i+2]) != null:
						return false
	return true
