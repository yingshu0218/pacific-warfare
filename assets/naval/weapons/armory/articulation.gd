@tool
extends Node3D
## Game appearance only. No ship, simulation nodes or gameplay behavior.
@onready var train_axis: Node3D = get_node_or_null("Traverse") as Node3D
var elevation_axes: Array[Node3D] = []
var visible_tips: Array[Marker3D] = []

func _ready() -> void:
	if train_axis != null:
		for node: Node in train_axis.get_children():
			if node is Node3D and str(node.name).begins_with("Elevation"):
				elevation_axes.append(node as Node3D)
		for node: Node in train_axis.find_children("VisualTip*", "Marker3D", true, false):
			visible_tips.append(node as Marker3D)

func preview_pose(yaw_rad: float, pitch_rad: float) -> bool:
	if train_axis == null or not is_finite(yaw_rad) or not is_finite(pitch_rad):
		return false
	train_axis.rotation.y = clampf(yaw_rad, -0.5, 0.5)
	for axis: Node3D in elevation_axes:
		axis.rotation.x = clampf(pitch_rad, -0.06, 0.36)
	return true
