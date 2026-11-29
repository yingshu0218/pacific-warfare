extends "res://scripts/qingjia/qj03_props/coastland_exterior.gd"
## Graphic-only grouping of existing model exteriors; no collider, muzzle or rig.
var finish_style := "field"
var shoe_depth := 0.65
var connected := true
var weapon_art_id := ""
var single_display_meshes: Array[Dictionary] = []
var figure_height := .23
var display_count := 2

func _centers() -> Array[Vector3]:
	match display_count:
		3: return [Vector3(-4.7,0,0),Vector3(4.45,0,-2.8),Vector3(4.7,0,2.8)]
		4: return [Vector3(-4.65,0,-2.75),Vector3(4.65,0,-2.75),Vector3(-4.65,0,2.75),Vector3(4.65,0,2.75)]
	return [Vector3(-4.6,0,.86),Vector3(4.6,0,-.86)]

func _ready() -> void:
	super._ready()
	set_meta("scenic_asset_id",weapon_art_id)
	set_meta("scenic_bag_style","connected" if connected else "individual")
	set_meta("scenic_piece_count",_centers().size())
	set_meta("scenic_hub_propped",connected and display_count>=3)
	for center: Vector3 in _centers():
		for entry: Dictionary in single_display_meshes:
			var item := MeshInstance3D.new()
			item.mesh = entry.mesh
			item.material_override = entry.material
			item.transform = Transform3D(Basis.IDENTITY,center+Vector3.UP*figure_height)*entry.pose
			add_child(item)

func _open_plinth() -> void:
	var quay := finish_style == "quay"
	figure_height = .12 if quay else .23
	var floor_color := "dark_cement" if quay else ("linen" if connected else "grass")
	if quay:
		_box(Vector3(0.0, .04-shoe_depth*.5, 0.0), Vector3(18.8,.16+shoe_depth,12.6),floor_color)
	elif display_count >= 3:
		for side: float in [-1.,1.]:
			var depth := 5.4 if display_count==4 or side>0 else 4.1
			_box(Vector3(side*4.5,.07-shoe_depth*.5,0),Vector3(8.15,.25+shoe_depth,depth*2),floor_color)
	else:
		for center: Vector3 in _centers():
			_cylinder(center+Vector3.UP*(.10-shoe_depth*.5), 3.65,3.99,.25+shoe_depth,floor_color,18)
	if connected:
		if not quay:
			_box(Vector3(0,.05-shoe_depth*.5,0),Vector3(10.4,.14+shoe_depth,2.3),floor_color)
		_connected_sandbags()
		var tone := "dark_cement" if quay else "linen"
		_box(Vector3(.05,.13-shoe_depth*.5,3.5),Vector3(2.6,.26+shoe_depth,1.65),tone)
		_crate(Vector3(-.54,.27,3.26),.15)
		_crate(Vector3(.43,.27,3.61),-.1)
		if display_count>=3: _shared_scenic_hub()
	else:
		for center: Vector3 in _centers(): _single_sandbags(center)

func _shared_scenic_hub() -> void:
	# Pure stage dressing. Low silhouettes leave the original models readable.
	var deck := .13 if finish_style=="quay" else .22
	_box(Vector3(0,deck,.25),Vector3(3.6,.12,4.8),"dark_cement")
	for i: int in 4:
		var p := Vector3(-.86+.3*(i%2),deck+.06,-1.42+.88*float(i/2))
		_crate(p,-.17)
		if i in [0,3]: _crate(p+Vector3(.01,.46,0),-.1)
	_box(Vector3(.78,deck+.46,.81),Vector3(1.35,.80,1.68),"wood")
	_box(Vector3(.78,deck+.91,.81),Vector3(1.46,.20,1.78),"linen_lite",Vector3(0,.07,-.06))
	_box(Vector3(.78,deck+1.05,.81),Vector3(.12,.07,1.81),"wood")
	_box(Vector3(.99,deck+.31,-1.14),Vector3(1.25,.49,.56),"metal_lite")

func _connected_sandbags() -> void:
	# A continuous double-lobe exterior outline with one opening in the middle.
	var outline := PackedVector2Array([
		Vector2(-1.23,4.12), Vector2(-3.18,5.15), Vector2(-5.65,5.32), Vector2(-7.74,4.12),
		Vector2(-8.75,2.18), Vector2(-8.55,-.37), Vector2(-7.13,-2.60), Vector2(-4.82,-3.23),
		Vector2(-2.42,-2.79), Vector2(-.67,-2.62), Vector2(1.01,-3.26), Vector2(3.1,-4.60),
		Vector2(5.62,-4.75), Vector2(7.96,-3.30), Vector2(8.52,-.91), Vector2(8.02,1.54),
		Vector2(6.30,3.16), Vector2(4.21,3.94), Vector2(1.29,4.03),
	])
	if display_count>=3:
		outline = PackedVector2Array([
			Vector2(-1.16,5.46),Vector2(-3.47,5.84),Vector2(-6.1,5.77),Vector2(-8.05,4.38),
			Vector2(-8.68,2.25),Vector2(-8.66,-2.38),Vector2(-7.95,-4.34),Vector2(-5.85,-5.83),
			Vector2(-3.3,-5.94),Vector2(-.13,-5.30),Vector2(3.4,-5.96),Vector2(6.28,-5.87),
			Vector2(8.16,-4.33),Vector2(8.70,-2.30),Vector2(8.72,2.40),Vector2(7.96,4.65),
			Vector2(5.86,5.84),Vector2(3.35,5.86),Vector2(1.22,5.44),
		])
	var curve := Curve2D.new()
	for p: Vector2 in outline:
		curve.add_point(p)
	var length := curve.get_baked_length()
	var slots := ceili(length/.7)
	for row: int in range(2):
		for slot: int in range(slots):
			var t := (float(slot)+.4*row)*length/slots
			var p := curve.sample_baked(t)
			var next := curve.sample_baked(minf(t+.28,length))
			var yaw := -(next-p).angle()
			_bag(Vector3(p.x,.40+.26*row,p.y),yaw,slot+row)

func _single_sandbags(center: Vector3) -> void:
	for row: int in range(2):
		for slot: int in range(24):
			var a := (float(slot)+.5*row)*TAU/24.0
			var b := Vector3(cos(a)*(3.24-.12*row),.41+.25*row,sin(a)*(3.24-.12*row))
			_bag(center+b,-a+PI*.5,slot+row)
