@tool
extends Node3D
## Newly authored, simplified fleet-archive props. The coordinates describe
## artistic mesh placement only. No gameplay or functional internals.
@export var variant: String
var train_axis: Node3D
var elevation_axis: Node3D
var visible_tips: Array[Marker3D] = []
var light := StandardMaterial3D.new()
var steel := StandardMaterial3D.new()
var dark := StandardMaterial3D.new()

func _ready() -> void:
	light.albedo_color = Color("697782")
	steel.albedo_color = Color("505d66")
	dark.albedo_color = Color("313b42")
	set_meta("weapon_exterior_id",variant)
	train_axis = _group(self, "Traverse")
	elevation_axis = _group(train_axis, "Elevation")
	if variant == "us_40mm_bofors_twin_mk1":
		_bofors_twin()
	elif variant == "jp_type98_100mm_twin_enclosed":
		_type98_twin()

func _group(parent: Node3D, tag: String) -> Node3D:
	var result := Node3D.new()
	result.name = tag
	parent.add_child(result)
	return result

func _part(parent: Node3D, mesh: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = at
	piece.material_override = surface
	parent.add_child(piece)
	return piece

func _box(parent: Node3D, at: Vector3, dims: Vector3, surface: Material) -> void:
	var shape := BoxMesh.new()
	shape.size = dims
	_part(parent,shape,at,surface)

func _round(parent: Node3D, at: Vector3, radius: float, height: float, surface: Material, taper: float = 1.) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.radial_segments = 16
	shape.height = height
	shape.bottom_radius = radius
	shape.top_radius = radius*taper
	return _part(parent,shape,at,surface)

func _rod(parent: Node3D, a: Vector3, b: Vector3, radius: float, surface: Material, taper: float = 1.0) -> void:
	var piece := _round(parent,(a+b)*.5,radius,a.distance_to(b),surface,taper)
	piece.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func _tip(at: Vector3) -> void:
	var marker := Marker3D.new()
	elevation_axis.add_child(marker)
	marker.position = at
	visible_tips.append(marker)

func _bofors_twin() -> void:
	# Scaled match to the model maker's visible base, deck rail and two silhouettes.
	_round(self,Vector3(0,.06,0),1.10,.12,steel)
	_round(train_axis,Vector3(0,.30,.10),1.04,.39,light)
	_round(train_axis,Vector3(0,.55,.25),1.11,.14,steel)
	_box(train_axis,Vector3(0,.78,-.23),Vector3(.93,.58,.63),light)
	var rail_base: Array[Vector3] = [
		Vector3(-1.02,.62,-.10),Vector3(-.99,.62,.81),Vector3(-.58,.62,1.10),
		Vector3(.58,.62,1.10),Vector3(.99,.62,.81),Vector3(1.02,.62,-.10)]
	for i: int in range(rail_base.size()):
		_rod(train_axis,rail_base[i],rail_base[i]+Vector3.UP*.52,.030,light)
		if i>0:
			_rod(train_axis,rail_base[i-1]+Vector3.UP*.52,rail_base[i]+Vector3.UP*.52,.031,light)
	for sign_: float in [-1.,1.]:
		_box(train_axis,Vector3(sign_*.74,.77,.42),Vector3(.40,.13,.40),dark)
		_rod(train_axis,Vector3(sign_*.74,.62,.43),Vector3(sign_*.74,.75,.43),.063,steel)
	elevation_axis.position = Vector3(0,1.02,-.06)
	for x: float in [-.27,.27]:
		_box(elevation_axis,Vector3(x,.024,.36),Vector3(.27,.29,.75),steel)
		_rod(elevation_axis,Vector3(x,0,0),Vector3(x,0,-.66),.113,light,.8)
		_rod(elevation_axis,Vector3(x,0,-.66),Vector3(x,0,-2.12),.082,steel,.57)
		_tip(Vector3(x,0,-2.12))

func _type98_twin() -> void:
	# Exterior game silhouette from Harutsuki's published side photo and
	# comparison with the Akizuki class deck photographs.
	_round(self,Vector3(0,.10,0),1.83,.20,steel)
	var low := PackedVector2Array([Vector2(-1.55,-2.0),Vector2(1.55,-2.0),
		Vector2(1.82,-1.55),Vector2(1.82,1.56),Vector2(1.44,1.89),
		Vector2(-1.44,1.89),Vector2(-1.82,1.56),Vector2(-1.82,-1.55)])
	var mid := PackedVector2Array([Vector2(-1.44,-1.69),Vector2(1.44,-1.69),
		Vector2(1.75,-1.40),Vector2(1.75,1.53),Vector2(1.39,1.84),
		Vector2(-1.39,1.84),Vector2(-1.75,1.53),Vector2(-1.75,-1.40)])
	var high := PackedVector2Array([Vector2(-.86,-.31),Vector2(.86,-.31),
		Vector2(1.18,-.15),Vector2(1.18,.86),Vector2(.87,1.06),
		Vector2(-.87,1.06),Vector2(-1.18,.86),Vector2(-1.18,-.15)])
	var rings: Array[PackedVector2Array] = [low,mid,high]
	var heights: Array[float] = [.18,1.60,2.30]
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j: int in range(rings.size()-1):
		for i: int in range(low.size()):
			var a := _point(rings[j][i],heights[j])
			var b := _point(rings[j][(i+1)%low.size()],heights[j])
			var c := _point(rings[j+1][i],heights[j+1])
			var d := _point(rings[j+1][(i+1)%low.size()],heights[j+1])
			_triangle(skin,a,b,c,Vector3(0,1.05,0))
			_triangle(skin,b,d,c,Vector3(0,1.05,0))
	for i: int in range(high.size()):
		_triangle(skin,Vector3(0,2.30,.30),_point(high[i],2.30),_point(high[(i+1)%high.size()],2.30),Vector3(0,1.05,0))
	_part(train_axis,skin.commit(),Vector3.ZERO,light)
	for side: float in [-1.,1.]:
		for z: float in [-1.02,.08,1.20]:
			var port := _round(train_axis,Vector3(side*1.786,1.31,z),.109,.04,dark)
			port.rotation.z = PI*.5
		_box(train_axis,Vector3(side*1.64,1.72,1.10),Vector3(.26,.33,.21),steel)
	elevation_axis.position = Vector3(0,1.32,-1.62)
	for x: float in [-.43,.43]:
		_box(train_axis,Vector3(x,1.37,-1.75),Vector3(.33,.54,.11),dark)
		_rod(elevation_axis,Vector3(x,0,0),Vector3(x,0,-.62),.123,steel,.81)
		_rod(elevation_axis,Vector3(x,0,-.62),Vector3(x,0,-4.18),.099,light,.63)
		_tip(Vector3(x,0,-4.18))

func _point(at: Vector2, y: float) -> Vector3:
	return Vector3(at.x,y,at.y)

func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, center: Vector3) -> void:
	var normal := (c-a).cross(b-a).normalized()
	var reverse: bool = normal.dot((a+b+c)/3.0-center)<0.0
	for point: Vector3 in ([a,c,b] if reverse else [a,b,c]):
		surface.set_normal(-normal if reverse else normal)
		surface.add_vertex(point)
