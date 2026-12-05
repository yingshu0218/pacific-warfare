extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Closed, nonfunctional exterior silhouette, for gallery use only.

func _ready() -> void:
	_group = self
	var sides := _paint("#5b6f7b")
	var roof := _paint("#748793")
	var shadow := _paint("#3f505b")
	_pipe("Display foot", Vector3(0.0, 0.13, 0.0), 0.40, 1.64, 1.59, 1.06, shadow)
	_octagon("Beveled solid housing", Vector3(0.0, 1.21, 0.0), 4.24, 1.83, 4.72, 0.76, sides, 0.81)
	_octagon("Sloped roof cap", Vector3(0.0, 2.15, 0.16), 3.43, 0.42, 3.92, 0.47, roof, 0.85)
	set_meta("display_only", true)
