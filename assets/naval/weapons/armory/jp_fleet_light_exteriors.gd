@tool
extends "res://assets/naval/weapons/armory/stylized_mount.gd"
## Stylized, nonfunctional Godot gallery prop; coordinates are visual only.

func _ready() -> void:
	super._ready()
	if variant == "jp_type96_25mm_twin_rebuilt":
		_open_twin_silhouette()
	elif variant == "jp_type96_25mm_twin_plate":
		_open_twin_silhouette()
		_silhouette_plates(.43)
	elif variant == "jp_type96_25mm_triple_plate":
		_open_triple_silhouette()
		_silhouette_plates(.56)
	elif variant == "jp_type10_120mm_taiyo_open":
		_taiyo_single_silhouette()

func _open_twin_silhouette() -> void:
	_round(self, Vector3(0, .046, 0), .46, .092, steel)
	_round(train_axis, Vector3(0, .22, .05), .32, .27, light, .73)
	_box(train_axis, Vector3(0, .39, .08), Vector3(.64, .22, .34), steel)
	elevation_axis.position = Vector3(0, .52, .02)
	_box(elevation_axis, Vector3(0, .03, .08), Vector3(.40, .18, .37), steel)
	for side: float in [-1., 1.]:
		var x := side * .15
		_box(elevation_axis, Vector3(x, .105, .16), Vector3(.14, .20, .35), light)
		_rod(elevation_axis, Vector3(x, .085, -.015), Vector3(x, .085, -.29), .051, steel, .85)
		_rod(elevation_axis, Vector3(x, .085, -.28), Vector3(x, .085, -.88), .044, light, .50)
		_tip(Vector3(x, .085, -.88))
		var art_brace := _round(train_axis, Vector3(side * .30, .43, .13), .093, .045, dark)
		art_brace.rotation.z = PI * .5
		_box(train_axis, Vector3(side * .23, .33, .28), Vector3(.17, .095, .26), dark)

func _silhouette_plates(spread: float) -> void:
	# WA24/25 show two small open-backed shields; they are not smoke domes.
	for side: float in [-1., 1.]:
		var shape := BoxMesh.new()
		shape.size = Vector3(.28, .62, .055)
		var shield := _part(train_axis, shape, Vector3(side * spread, .54, -.28), light)
		shield.rotation.x = deg_to_rad(-18.)
		shield.rotation.y = side * deg_to_rad(-11.)
		_box(train_axis, Vector3(side * (spread - .085), .285, -.19), Vector3(.36, .11, .26), steel)

func _open_triple_silhouette() -> void:
	_round(self, Vector3(0, .043, 0), .56, .086, steel)
	_round(train_axis, Vector3(0, .235, .03), .40, .29, light, .70)
	_box(train_axis, Vector3(0, .41, .08), Vector3(.82, .19, .39), steel)
	elevation_axis.position = Vector3(0, .51, .035)
	for x: float in [-.243, 0., .243]:
		_box(elevation_axis, Vector3(x,.135,.17), Vector3(.14,.22,.43), light)
		_rod(elevation_axis, Vector3(x,.064,-.05), Vector3(x,.064,-.27), .052, steel,.83)
		_rod(elevation_axis, Vector3(x,.064,-.26), Vector3(x,.064,-1.01), .044, light,.53)
		_tip(Vector3(x,.064,-1.01))

func _taiyo_single_silhouette() -> void:
	# FineMolds WA45 open version: condensed external envelope only.
	_round(self, Vector3(0,.055,0), .59, .11, steel)
	_round(train_axis, Vector3(0,.345,.03), .43, .51, light,.77)
	_round(train_axis, Vector3(0,.626,.03), .385, .099, steel)
	_box(train_axis,Vector3(0,.835,.105),Vector3(.49,.39,.55),light)
	for side: float in [-1., 1.]:
		_box(train_axis,Vector3(side*.295,.827,.19),Vector3(.17,.29,.32),steel)
		_box(train_axis,Vector3(side*.31,.41,.26),Vector3(.30,.085,.38),dark)
	elevation_axis.position = Vector3(0,1.015,-.08)
	_box(elevation_axis,Vector3(0,.015,.23),Vector3(.31,.27,.64),steel)
	_rod(elevation_axis,Vector3(0,0,-.08),Vector3(0,0,-.56),.14,steel,.82)
	_rod(elevation_axis,Vector3(0,0,-.55),Vector3(0,0,-2.09),.11,light,.65)
	_tip(Vector3(0,0,-2.09))
