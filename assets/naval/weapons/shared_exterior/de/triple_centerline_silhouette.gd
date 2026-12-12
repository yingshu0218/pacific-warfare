extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Solid, stylized display meshes only. No moving or functional parts.

func _ready() -> void:
	_group = self
	var steel := _paint("#647680")
	var top := _paint("#7e8e94")
	var trim := _paint("#424f55")
	_pipe("Display plinth", Vector3(0, .11, 0), .34, 4.15, 4.18, 1., trim)
	_octagon("Beveled housing", Vector3(0, 1.68, 0), 10.4, 2.85, 8.55, 1.36, steel, .86)
	_octagon("Roof plate", Vector3(0, 3.09, .15), 8.9, .22, 7.38, 1.12, top)
	for x: float in [-2.36, 0., 2.36]:
		var collar := _pipe("Solid silhouette root", Vector3(x, 1.72, -3.82), 1.2, .61, .52, 1.0, trim)
		collar.rotation.x = PI * .5
		var profile := _pipe("Solid silhouette extension", Vector3(x, 1.72, -7.26), 6.1, .245, .40, 1.0, steel)
		profile.rotation.x = PI * .5
