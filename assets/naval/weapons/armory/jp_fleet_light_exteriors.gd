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
	# Artwork: break broad rectangles into distinct readable bands rather than
	# adding real hardware detail. Shared by the open and open-plate displays.
	var foot := _round(self, Vector3(0., .044, 0.), .45, .088, steel)
	(foot.mesh as CylinderMesh).radial_segments = 48
	var skirt := _round(train_axis, Vector3(0., .111, .017), .423, .058, light, .97)
	(skirt.mesh as CylinderMesh).radial_segments = 48
	var upper := _round(train_axis, Vector3(0., .235, .029), .35, .217, light, .74)
	(upper.mesh as CylinderMesh).radial_segments = 40
	_chamfer_box(train_axis, "BridgeOfDisplay", Vector3(0., .375, .10),
		Vector3(.66, .18, .42), .067, steel)
	elevation_axis.position = Vector3(0., .50, .022)
	_chamfer_box(elevation_axis, "TwinSilhouetteSaddle", Vector3(0., .014, .092),
		Vector3(.43, .155, .40), .040, steel)
	for side: float in [-1., 1.]:
		var x: float = side * .156
		_chamfer_box(elevation_axis, "PortUpperProfile" if side < 0. else "StarboardUpperProfile",
			Vector3(x, .085, .125), Vector3(.135, .174, .40), .038, light)
		_rod(elevation_axis, Vector3(x, .061, -.051), Vector3(x, .061, -.255), .050, steel, .81)
		_rod(elevation_axis, Vector3(x, .061, -.245), Vector3(x, .061, -.89), .040, light, .59)
		_tip(Vector3(x, .061, -.89))
		var cap := _round(train_axis, Vector3(side * .311, .402, .104), .071, .027, dark)
		(cap.mesh as CylinderMesh).radial_segments = 32
		cap.rotation.z = PI * .5


func _chamfer_box(host: Node3D, tag: String, at: Vector3, dimensions: Vector3,
		chamfer: float, material: Material) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: float = dimensions.x * .5
	var hz: float = dimensions.z * .5
	var hy: float = dimensions.y * .5
	var points := PackedVector2Array([
		Vector2(-hx + chamfer,-hz), Vector2(hx - chamfer,-hz),
		Vector2(hx,-hz + chamfer), Vector2(hx,hz - chamfer),
		Vector2(hx - chamfer,hz), Vector2(-hx + chamfer,hz),
		Vector2(-hx,hz - chamfer), Vector2(-hx,-hz + chamfer)])
	for i: int in range(points.size()):
		var j: int = (i + 1) % points.size()
		var a := Vector3(points[i].x, -hy, points[i].y)
		var b := Vector3(points[j].x, -hy, points[j].y)
		var c := Vector3(points[i].x * .87, hy, points[i].y * .93)
		var d := Vector3(points[j].x * .87, hy, points[j].y * .93)
		_triangle(mesh,a,b,c,Vector3.ZERO)
		_triangle(mesh,b,d,c,Vector3.ZERO)
		_triangle(mesh,Vector3.UP * hy,c,d,Vector3.ZERO)
		_triangle(mesh,Vector3.DOWN * hy,b,a,Vector3.ZERO)
	_part(host,mesh.commit(),at,material).name = tag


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
