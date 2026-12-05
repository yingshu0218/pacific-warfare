extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Solid, inert museum-style exterior geometry. No operating parts.

func _ready() -> void:
	_group = self
	var metal := _paint("#617582")
	var trim := _paint("#70858e")
	var shadow := _paint("#394b54")
	_pipe("Low round foot", Vector3(0.0, 0.12, 0.0), 0.30, 0.91, 0.94, 1.05, shadow)
	_octagon("Chamfered outside shield", Vector3(0.0, 0.65, 0.17),
		2.03, 0.89, 1.54, 0.33, metal, 0.80)
	_octagon("Short rear cover", Vector3(0.0, 0.92, 0.35),
		1.60, 0.42, 1.10, 0.24, trim, 0.88)
	for side: float in [-1.0, 1.0]:
		_spar("Closed visual projection", Vector3(side * 0.41, 0.78, -0.45),
			Vector3(side * 0.41, 1.16, -1.98), 0.18, metal)
	set_meta("display_only", true)
