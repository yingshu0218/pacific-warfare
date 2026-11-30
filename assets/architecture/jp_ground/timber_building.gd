@tool
extends Node3D
## Original, exterior-only scenery. Meters are game units, not surveyed dimensions.

@export_enum("lodging", "workshop", "storehouse") var variant: int = 0

var timber := _paint("49372c", 0.88)
var faded := _paint("735541", 0.91)
var stone := _paint("676761", 0.95)
var plaster := _paint("b1a083", 0.93)
var tile_upper := _paint("495359", 0.85)
var tile_shadow := _paint("3c464d", 0.86)
var ridge_mat := _paint("596267", 0.85)
var glass := _paint("546568", 0.52)
var recess := _paint("262727", 0.92)

func _ready() -> void:
	var outer := Node3D.new()
	outer.name = "Exterior"
	add_child(outer)
	match variant:
		0: _lodging(outer)
		1: _workshop(outer)
		2: _storehouse(outer)


func _paint(hex: String, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(hex)
	material.roughness = roughness
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


func _block(host: Node3D, label: String, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var form := BoxMesh.new()
	form.size = size
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = form
	instance.material_override = mat
	instance.position = at
	host.add_child(instance)
	return instance


func _plank(host: Node3D, label: String, a: Vector3, b: Vector3, width: float, mat: Material) -> void:
	var direction: Vector3 = b - a
	var mesh := _block(host, label, (a + b) * 0.5, Vector3(width, direction.length(), width), mat)
	mesh.quaternion = Quaternion(Vector3.UP, direction.normalized())


func _triangle(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	mesh.add_vertex(a)
	mesh.add_vertex(b)
	mesh.add_vertex(c)


func _quad(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_triangle(mesh, a, b, c)
	_triangle(mesh, a, c, d)


func _surface(host: Node3D, label: String, source: SurfaceTool, mat: Material) -> void:
	source.generate_normals()
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = source.commit()
	instance.material_override = mat
	host.add_child(instance)


func _roof(host: Node3D, name_: String, cx: float, cz: float, eave: float,
		w: float, d: float, rise: float, hip: float, pitch_mark: float) -> void:
	var roof := Node3D.new()
	roof.name = name_
	host.add_child(roof)
	roof.position = Vector3(cx, 0, cz)
	var ridge_a := Vector3(-w + hip, eave + rise, 0)
	var ridge_b := Vector3(w - hip, eave + rise, 0)
	_block(roof, "EaveThickness", Vector3(0, eave - .055, 0), Vector3(w * 2, .12, d * 2), tile_shadow)
	for side: float in [-1., 1.]:
		var a := Vector3(-w, eave, side * d)
		var b := Vector3(w, eave, side * d)
		var slope := SurfaceTool.new()
		slope.begin(Mesh.PRIMITIVE_TRIANGLES)
		if side < 0:
			_quad(slope, a, b, ridge_b, ridge_a)
		else:
			_quad(slope, b, a, ridge_a, ridge_b)
		_surface(roof, "FrontRoof" if side < 0 else "RearRoof", slope, tile_upper if side < 0 else tile_shadow)
		_plank(roof, "EaveEdge", a, b, .10, ridge_mat)
		for i: int in range(1, int(ceil(w * 2 / pitch_mark))):
			var t: float = i / ceil(w * 2 / pitch_mark)
			_plank(roof, "RoofStandingSeam_%d_%d" % [int(side), i],
				a.lerp(b, t) + Vector3.UP * .03, ridge_a.lerp(ridge_b, t) + Vector3.UP * .033, .05, ridge_mat)
	for side: float in [-1., 1.]:
		var end_a := Vector3(side * w, eave, -d)
		var end_b := Vector3(side * w, eave, d)
		var ridge_end := ridge_a if side < 0 else ridge_b
		var end := SurfaceTool.new()
		end.begin(Mesh.PRIMITIVE_TRIANGLES)
		if side < 0:
			_triangle(end, end_a, ridge_end, end_b)
		else:
			_triangle(end, end_b, ridge_end, end_a)
		_surface(roof, "EndRoof" if side < 0 else "OppositeEndRoof", end, tile_shadow)
		_plank(roof, "EndEdge", end_a, end_b, .11, ridge_mat)
		if hip > .04:
			_plank(roof, "FrontRake", end_a, ridge_end, .10, ridge_mat)
			_plank(roof, "RearRake", end_b, ridge_end, .10, ridge_mat)
	_plank(roof, "RidgeCap", ridge_a, ridge_b, .19, ridge_mat)


func _window(host: Node3D, id: String, at: Vector3, w: float, h: float, side: float = -1.) -> void:
	_block(host, id + "Surround", at, Vector3(w + .14, h + .15, .085), timber)
	_block(host, id + "Inset", at + Vector3(0, 0, side * .05), Vector3(w, h, .06), glass)
	_block(host, id + "Mullion", at + Vector3(0, 0, side * .084), Vector3(.055, h + .02, .034), faded)
	_block(host, id + "Transom", at + Vector3(0, 0, side * .084), Vector3(w, .053, .034), faded)
	_block(host, id + "Sill", at + Vector3(0, -h / 2 - .05, side * .055), Vector3(w + .19, .08, .22), timber)


func _boarding(host: Node3D, facade: Vector3, width: float, height: float, side: float) -> void:
	var count: int = int(width / .39)
	for i: int in count:
		var x: float = (float(i) + .5) * width / float(count) - width * .5
		_block(host, "CladdingJoint_%d_%d" % [int(side), i], facade + Vector3(x, 0, side * .026), Vector3(.035, height, .053), timber)


func _lodging(host: Node3D) -> void:
	_block(host, "StoneFooting", Vector3(0, .19, 0), Vector3(11.3, .38, 6.35), stone)
	_block(host, "LowerTimberStorey", Vector3(0, 1.54, 0), Vector3(11, 2.34, 6.1), faded)
	_block(host, "UpperTimberStorey", Vector3(0, 3.79, .12), Vector3(10.5, 2.19, 5.6), faded)
	_block(host, "StoreyBelt", Vector3(0, 2.72, 0), Vector3(11.17, .23, 6.27), timber)
	_block(host, "UpperPlasterFrieze", Vector3(0, 4.52, -2.70), Vector3(10.37, .44, .13), plaster)
	_block(host, "DeepPorchDeck", Vector3(0, .27, -3.53), Vector3(10.7, .28, 1.32), faded)
	_block(host, "PorchFooting", Vector3(0, .07, -3.57), Vector3(10.5, .14, 1.17), stone)
	for x: float in [-5.0, -2.5, 2.5, 5.0]:
		_block(host, "VerandaPost", Vector3(x, 1.49, -4.12), Vector3(.16, 2.16, .16), timber)
		_window(host, "UpperFront", Vector3(x * .81, 3.71, -2.72), 1.43, 1.30)
		_window(host, "Rear", Vector3(x * .81, 3.69, 2.95), 1.37, 1.22, 1.)
	for x: float in [-3.72, -1.87, 1.87, 3.72]:
		_window(host, "LowerFront", Vector3(x, 1.51, -3.08), 1.46, 1.32)
	_block(host, "FrontSlidingDoor", Vector3(0, 1.38, -3.12), Vector3(1.69, 2.06, .12), timber)
	_block(host, "PorchStep", Vector3(0, .12, -4.28), Vector3(2.0, .24, .75), stone)
	_block(host, "PorchBeam", Vector3(0, 2.58, -4.12), Vector3(10.7, .17, .15), timber)
	_block(host, "UpperBalconyRail", Vector3(0, 3.25, -2.90), Vector3(10.3, .09, .08), timber)
	_roof(host, "MainHippedTileRoof", 0., .12, 4.85, 5.83, 3.20, 1.30, 1.05, .64)
	_roof(host, "VerandaAwning", 0., -3.48, 2.65, 5.65, .91, .35, .55, .69)


func _workshop(host: Node3D) -> void:
	_block(host, "WorkshopGroundSill", Vector3(0, .14, 0), Vector3(8.56, .28, 6.15), stone)
	_block(host, "ShallowUtilityWall", Vector3(0, 1.47, 0), Vector3(8.3, 2.40, 5.9), faded)
	_block(host, "PlasterFrontPanel", Vector3(0, 1.55, -2.98), Vector3(8.08, 2.15, .11), plaster)
	_block(host, "BroadWorkbenchDoor", Vector3(-1.16, 1.22, -3.06), Vector3(4.33, 1.95, .16), recess)
	for x: float in [-3.18, -2.79, -2.40, -2.01, -1.62, -1.23, -.84, -.45]:
		_block(host, "WorkshopLattice", Vector3(x, 1.36, -3.17), Vector3(.10, 1.78, .05), timber)
	_block(host, "DoorTrack", Vector3(-1.16, 2.18, -3.19), Vector3(4.54, .17, .12), timber)
	_block(host, "WorkshopThreshold", Vector3(-1.16, .13, -3.30), Vector3(4.55, .26, .63), stone)
	_window(host, "FrontClerestory", Vector3(2.63, 1.55, -3.04), 1.60, 1.10)
	_window(host, "RearUtility", Vector3(-2.05, 1.65, 2.99), 1.82, .90, 1.)
	_window(host, "RearUtilitySecond", Vector3(1.85, 1.65, 2.99), 1.82, .90, 1.)
	_boarding(host, Vector3(0, 1.08, 2.97), 8.22, 1.58, 1.)
	_roof(host, "WorkshopGabledTileRoof", 0., 0., 2.65, 4.59, 3.30, 1.03, .38, .56)
	_roof(host, "LoadingAwning", -1.06, -3.32, 2.24, 2.92, .78, .31, .35, .59)
	for x: float in [-3.87, 1.58]:
		_block(host, "LoadingAwningBracket", Vector3(x, 1.99, -3.32), Vector3(.13, .55, .71), timber)
	_block(host, "SideServiceAnnex", Vector3(4.80, .94, 1.13), Vector3(1.58, 1.88, 2.7), faded)
	_roof(host, "ServiceAnnexRoof", 4.80, 1.13, 1.86, .93, 1.49, .38, .31, .45)


func _storehouse(host: Node3D) -> void:
	for x: float in [-2.02, 2.02]:
		for z: float in [-1.32, 1.32]:
			_block(host, "GranaryStonePad", Vector3(x, .13, z), Vector3(.81, .26, .81), stone)
			_block(host, "RaisedTimberPost", Vector3(x, .64, z), Vector3(.29, .85, .29), timber)
	_block(host, "RaisedSill", Vector3(0., 1.07, 0.), Vector3(5.29, .23, 3.81), timber)
	_block(host, "StorehouseCladBody", Vector3(0., 2.07, 0.), Vector3(5.1, 1.88, 3.65), faded)
	_boarding(host, Vector3(0., 2.06, -1.842), 5.04, 1.75, -1.)
	_boarding(host, Vector3(0., 2.06, 1.842), 5.04, 1.75, 1.)
	_block(host, "SolidPlankDoor", Vector3(.23, 2.04, -1.95), Vector3(1.53, 1.70, .14), timber)
	_block(host, "Crossbar", Vector3(.23, 1.93, -2.04), Vector3(1.34, .13, .07), faded)
	_block(host, "TopVentInset", Vector3(-1.55, 2.58, -1.89), Vector3(.75, .45, .08), recess)
	for x: float in [-1.80, -1.62, -1.44, -1.26]:
		_block(host, "VentVertical", Vector3(x, 2.58, -1.96), Vector3(.058, .40, .046), timber)
	for i: int in 4:
		_block(host, "DisplayStoop", Vector3(.23, .12 + i * .126, -2.97 + i * .222), Vector3(1.44, .24 + i * .251, .41), faded)
	_roof(host, "DeepHippedStoreRoof", 0., 0., 2.99, 3.09, 2.32, 1.18, 1.65, .53)
