extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Stylized cruiser deck prop. Closed art mesh, with no simulation or interior.

func _ready() -> void:
	_group = self
	var hull_gray := _paint("#61727b")
	var roof_gray := _paint("#77868d")
	var dark_gray := _paint("#414b51")
	_pipe("Static base ring",Vector3(0.,.07,0.),.28,3.43,3.42,1.,dark_gray)
	_octagon("Beveled deck housing",Vector3(0.,1.24,.15),8.50,2.38,7.44,1.10,hull_gray,.87)
	_octagon("Roof bevel silhouette",Vector3(0.,2.47,.35),7.4,.31,6.34,1.04,roof_gray,.94)
	for x: float in [-1.57,1.57]:
		var shoulder := _pipe("Shallow front collar",Vector3(x,1.33,-3.50),.67,.43,.49,1.,dark_gray)
		shoulder.rotation.x = PI * .5
		var art := _pipe("Closed silhouette rod",Vector3(x,1.35,-5.7),4.47,.21,.33,1.,hull_gray)
		art.rotation.x = PI * .5
