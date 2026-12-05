extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Closed static art only, matching the rounded shoulder silhouette in archive photography.

func _ready() -> void:
	_group = self
	var casing := _paint("#61727b")
	var roof := _paint("#77868d")
	var shadow := _paint("#37434a")
	_pipe("Static display rim",Vector3(0.,.04,0.),.18,2.52,2.47,1.,shadow)
	_octagon("Shouldered external casing",Vector3(0.,.94,.04),5.58,1.86,5.25,.84,casing,.85)
	_octagon("Plain roof",Vector3(0.,1.88,.18),4.77,.25,4.52,.71,roof,.94)
	for x: float in [-1.23,0.,1.23]:
		var form := _pipe("Solid exterior detail",Vector3(x,1.12,-3.74),3.51,.19,.28,1.,casing)
		form.rotation.x=PI*.5
