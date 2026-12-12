extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Closed, nonfunctional display shell. Exterior proportions are artistic.
func _ready() -> void:
	_group = self
	var body := _paint("#71838b")
	var top := _paint("#85969d")
	var shadow := _paint("#445760")
	_pipe("Static base", Vector3(0,0.07,0.1), 0.26, 2.22, 2.16, 1.0, shadow)
	_octagon("Wrapped deck housing", Vector3(0,1.02,0.25), 5.26, 1.76, 5.22, 0.63, body, 0.93)
	_octagon("Sloped upper shell", Vector3(0,2.00,0.42), 4.86, 0.55, 4.78, 0.69, top, 0.74)
	for x: float in [-0.77,0.77]:
		_box("Recess shade", Vector3(x,1.59,-2.20), Vector3(0.52,0.57,0.18), shadow)
		var outline := _pipe("Closed forward silhouette", Vector3(x,1.48,-4.00), 3.48, 0.12, 0.20, 1.0, body)
		outline.rotation.x = PI * 0.5
