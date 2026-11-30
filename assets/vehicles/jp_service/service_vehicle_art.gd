@tool
extends Node3D
## Fictional period-style logistics props. Visual shells only: no drive,
## collisions, weapons, unit controls, or real vehicle engineering data.

@export_enum("truck", "liaison", "sidecar") var variant: String = "truck"
var exterior: Node3D
var palette: Dictionary = {}
const OLIVE := Color("5f6144")
const DARK_OLIVE := Color("484d37")
const CANVAS := Color("817458")
const RUBBER := Color("282d2a")
const GLASS := Color("657977")
const STEEL := Color("424942")
const WOOD := Color("615640")


func _ready() -> void:
	if has_node("Exterior"):
		return
	set_meta("scenery_art_only", true)
	exterior = Node3D.new()
	exterior.name = "Exterior"
	add_child(exterior)
	match variant:
		"truck":
			_truck()
		"liaison":
			_liaison()
		"sidecar":
			_sidecar()


func _truck() -> void:
	_box("Frame", Vector3(0., .55, .03), Vector3(1.72,.21,5.95), STEEL)
	for z: float in [-1.88, 1.77]:
		for side: float in [-1.,1.]:
			_wheel(Vector3(side * 1.04,.47,z),.47,.31)
			_fender(Vector3(side * 1.04,.46,z),.54,.31)
	_box("CabLower", Vector3(0., .961, -1.11), Vector3(1.71,.63,1.27), OLIVE)
	_box("CabGlazing", Vector3(0., 1.56, -1.11), Vector3(1.66,.60,1.23), GLASS)
	_beveled("CabRoof", Vector3(0., 1.905, -1.12), Vector3(1.85,.19,1.45), .12, OLIVE)
	_box("CabRear", Vector3(0.,1.55,-.51), Vector3(1.68,.61,.13), DARK_OLIVE)
	_box("WindscreenCenter", Vector3(0., 1.56, -1.75), Vector3(.085,.61,.08), OLIVE)
	for side: float in [-1.,1.]:
		_box("CabPillar",Vector3(side*.79,1.56,-1.70),Vector3(.095,.61,.13),OLIVE)
		_box("CabPillar",Vector3(side*.79,1.56,-.55),Vector3(.095,.61,.10),OLIVE)
		_box("RunningBoard",Vector3(side*.97,.65,-.99),Vector3(.26,.095,.81),STEEL)
	_nose(1.24,.91,-2.06,1.52)
	_box("TruckBed",Vector3(0.,.86,1.37),Vector3(2.08,.23,3.49),WOOD)
	_box("TailBoard",Vector3(0.,1.16,3.01),Vector3(2.04,.41,.13),OLIVE)
	for side: float in [-1.,1.]:
		_box("SideBoard",Vector3(side*1.0,1.16,1.35),Vector3(.12,.41,3.30),OLIVE)
		for z: float in [.08,1.34,2.70]:
			_box("BedTrim",Vector3(side*1.064,1.17,z),Vector3(.06,.40,.12),DARK_OLIVE)
	_tarp()


func _liaison() -> void:
	_box("LowChassis",Vector3(0.,.47,0.),Vector3(1.43,.20,3.72),STEEL)
	for z: float in [-1.26,1.23]:
		for side: float in [-1.,1.]:
			_wheel(Vector3(side*.765,.35,z),.35,.245)
			_fender(Vector3(side*.765,.35,z),.40,.25)
	_beveled("BodyTub",Vector3(0.,.70,.43),Vector3(1.47,.53,2.64),.15,OLIVE)
	_nose(.95,.73,-1.14,1.31)
	_box("Windscreen",Vector3(0.,1.31,-.464),Vector3(1.30,.56,.068),GLASS)
	for side: float in [-1.,1.]:
		_box("ScreenEdge",Vector3(side*.66,1.31,-.466),Vector3(.065,.60,.09),DARK_OLIVE)
		_box("RoofStrut",Vector3(side*.64,1.25,1.49),Vector3(.075,.62,.081),DARK_OLIVE)
	_box("WindscreenCrown",Vector3(0.,1.60,-.467),Vector3(1.38,.064,.09),DARK_OLIVE)
	_beveled("FabricTop",Vector3(0.,1.67,.56),Vector3(1.54,.14,2.29),.17,CANVAS)
	_box("BenchSilhouette",Vector3(0.,.98,.55),Vector3(1.04,.22,.27),WOOD)
	_box("RearCover",Vector3(0.,1.30,1.67),Vector3(1.31,.61,.08),CANVAS)
	_box("RearWindow",Vector3(0.,1.34,1.725),Vector3(.62,.19,.04),GLASS)


func _sidecar() -> void:
	for z: float in [-1.05,.97]:
		_wheel(Vector3(-.44,.36,z),.36,.14)
		_fender(Vector3(-.44,.37,z),.415,.16)
	_wheel(Vector3(.92,.32,.52),.32,.16)
	_fender(Vector3(.92,.32,.52),.39,.18)
	_beveled("CompactBody",Vector3(-.44,.72,.21),Vector3(.34,.37,1.19),.10,DARK_OLIVE)
	_beveled("TankSilhouette",Vector3(-.44,1.01,-.22),Vector3(.34,.21,.58),.12,OLIVE)
	_beveled("Saddle",Vector3(-.44,1.03,.55),Vector3(.36,.13,.46),.10,WOOD)
	_line("FrontProfile",Vector3(-.44,.37,-1.05),Vector3(-.44,1.12,-.75),.062,STEEL)
	_line("Handlebar",Vector3(-.82,1.25,-.66),Vector3(-.06,1.25,-.66),.034,STEEL)
	_line("HandlebarPost",Vector3(-.44,1.03,-.67),Vector3(-.44,1.25,-.66),.049,STEEL)
	_round("SingleHeadlamp",Vector3(-.44,1.025,-.91),.126,.10,Color("a99c79"),Vector3.RIGHT * PI*.5)
	_box("SidecarDeck",Vector3(.25,.57,.34),Vector3(1.06,.12,1.45),STEEL)
	_beveled("SidecarShell",Vector3(.55,.66,.26),Vector3(.67,.29,1.70),.18,OLIVE)
	_box("SidecarSeat",Vector3(.55,.86,.56),Vector3(.43,.14,.35),WOOD)
	_beveled("SidecarCowl",Vector3(.55,.81,-.28),Vector3(.63,.19,.64),.16,DARK_OLIVE)
	for x: float in [.258,.848]:
		_box("SidecarRim",Vector3(x,.811,.45),Vector3(.082,.105,.88),OLIVE)
	_box("SidecarBack",Vector3(.555,.81,1.057),Vector3(.55,.13,.08),DARK_OLIVE)


func _nose(width: float, y: float, z: float, length: float) -> void:
	_beveled("Hood",Vector3(0.,y,z),Vector3(width,.58,length),.10,OLIVE)
	var front: float = z - length * .5
	_box("FrontGrille",Vector3(0.,y,front-.032),Vector3(width*.69,.38,.082),STEEL)
	for i: int in range(5):
		_box("GrilleAccent",Vector3((i-2)*width*.104,y,front-.079),Vector3(.029,.32,.018),DARK_OLIVE)
	for side: float in [-1.,1.]:
		_round("Headlamp",Vector3(side*width*.55,y+.07,front+.04),.105,.096,
			Color("a99c79"),Vector3.RIGHT * PI*.5)
	_box("FrontBumper",Vector3(0.,y-.32,front-.035),Vector3(width*1.38,.10,.15),STEEL)


func _wheel(at: Vector3, radius: float, width: float) -> void:
	var tire := _round("Tire",at,radius,width,RUBBER,Vector3.FORWARD * PI*.5)
	tire.set_meta("wheel_tread",true)
	for side: float in [-1.,1.]:
		_round("Hub",at+Vector3.RIGHT*side*(width*.48),radius*.52,.040,
			DARK_OLIVE,Vector3.FORWARD * PI*.5)


func _fender(at: Vector3, radius: float, width: float) -> void:
	for i: int in range(9):
		var a: float = lerpf(.10,PI-.10,float(i)/8.)
		var part := _box("CurvedFender",at+Vector3(0.,sin(a)*radius,cos(a)*radius),
			Vector3(width+.03,.047,radius*.383),DARK_OLIVE)
		part.rotation.x = PI*.5-a


func _tarp() -> void:
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEGMENTS := 18
	const Z0 := -.26
	const Z1 := 2.98
	for i: int in range(SEGMENTS):
		var a: float = PI * i / SEGMENTS
		var b: float = PI * (i + 1) / SEGMENTS
		for v: Vector2 in [Vector2(a,Z0), Vector2(b,Z0), Vector2(a,Z1),
				Vector2(b,Z0),Vector2(b,Z1),Vector2(a,Z1)]:
			cloth.set_normal(Vector3(cos(v.x) * .78,sin(v.x),0.).normalized())
			cloth.add_vertex(_tarp_point(v.x,v.y))
		for z: float in [Z0,Z1]:
			cloth.set_normal(Vector3.FORWARD if z < 0. else Vector3.BACK)
			for pos: Vector3 in [Vector3(0.,1.38,z),_tarp_point(a,z),_tarp_point(b,z)]:
				cloth.add_vertex(pos)
	var shell := _mesh("CanvasShell",cloth.commit(),Vector3.ZERO,CANVAS)
	var mat := shell.material_override.duplicate() as StandardMaterial3D
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	shell.material_override = mat
	for z: float in [Z0 + .025, Z1 - .025]:
		for side: float in [-1., 1.]:
			_box("CanvasEdge",Vector3(side*.97,1.44,z),Vector3(.065,.16,.094),DARK_OLIVE)


func _tarp_point(angle: float, at_z: float) -> Vector3:
	return Vector3(cos(angle)*.985,1.38+sin(angle)*.76,at_z)


func _line(tag: String, a: Vector3, b: Vector3, radius: float, tint: Color) -> void:
	var part := _round(tag,(a+b)*.5,radius,a.distance_to(b),tint,Vector3.ZERO)
	part.quaternion = Quaternion(Vector3.UP,(b-a).normalized())


func _round(tag: String, at: Vector3, radius: float, depth: float, color: Color,
		turn: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 18
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = depth
	var part := _mesh(tag,mesh,at,color)
	part.rotation = turn
	return part


func _box(tag: String, at: Vector3, dims: Vector3, tint: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dims
	return _mesh(tag,mesh,at,tint)


func _beveled(tag: String, at: Vector3, dims: Vector3, cut: float, tint: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: float = dims.x * .5
	var hy: float = dims.y * .5
	var hz: float = dims.z * .5
	var c: float = minf(cut,minf(hx,hz)*.85)
	var points := PackedVector2Array([Vector2(-hx+c,-hz),Vector2(hx-c,-hz),
		Vector2(hx,-hz+c),Vector2(hx,hz-c),Vector2(hx-c,hz),
		Vector2(-hx+c,hz),Vector2(-hx,hz-c),Vector2(-hx,-hz+c)])
	for i: int in range(points.size()):
		var j: int = (i+1)%points.size()
		var a := Vector3(points[i].x,-hy,points[i].y)
		var b := Vector3(points[j].x,-hy,points[j].y)
		var c0 := Vector3(points[i].x*.91,hy,points[i].y*.92)
		var d := Vector3(points[j].x*.91,hy,points[j].y*.92)
		_tri(st,a,b,c0)
		_tri(st,b,d,c0)
		_tri(st,Vector3.UP*hy,c0,d)
		_tri(st,Vector3.DOWN*hy,b,a)
	_mesh(tag,st.commit(),at,tint)


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal: Vector3 = (c-a).cross(b-a)
	var outside: bool = normal.dot(a+b+c) > 0.
	for v: Vector3 in ([a,b,c] if outside else [a,c,b]):
		st.set_normal((normal if outside else -normal).normalized())
		st.add_vertex(v)


func _mesh(tag: String, shape: Mesh, at: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = tag
	part.mesh = shape
	part.position = at
	if not palette.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = .86
		palette[tint] = mat
	part.material_override = palette[tint]
	exterior.add_child(part,true)
	return part
