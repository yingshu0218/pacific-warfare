extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Closed static art for a low shield on the Montevideo deck reference.

func _ready() -> void:
	_group = self
	var outer := _paint("#61727b")
	var shaded := _paint("#3e4a4f")
	_pipe("Static plinth",Vector3(0.,.09,0.),.27,.64,.59,1.04,shaded)
	_octagon("Closed angular shield",Vector3(0.,.75,.11),
		1.69,1.27,1.69,.25,outer,.83)
	_octagon("Shield roof",Vector3(0.,1.43,.17),1.42,.15,1.43,.23,outer,.92)
	var art := _pipe("Solid exterior rod",Vector3(0.,.79,-1.23),
		1.71,.135,.101,1.,outer)
	art.rotation.x = PI * .5
