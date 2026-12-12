extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Closed museum exterior. Not a game weapon or an engineering design.

func _ready() -> void:
	_group=self
	var casing := _paint("#61727b")
	var shade := _paint("#47565e")
	_pipe("Static foot",Vector3(0.,.04,0.),.16,1.10,1.04,1.,shade)
	_octagon("Closed bow shield",Vector3(0.,.83,.13),2.52,1.59,2.22,.39,casing,.82)
	_octagon("Rounded shoulder cap",Vector3(0.,1.62,.12),2.11,.22,1.86,.34,casing,.87)
	var form := _pipe("Solid exterior detail",Vector3(0.,.93,-1.7),2.03,.15,.22,1.,casing)
	form.rotation.x=PI*.5
