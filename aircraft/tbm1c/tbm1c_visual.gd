extends "res://aircraft/visual_study/airframe_geometry.gd"
const PALETTE := preload("res://scripts/presentation/models/national_paint.gd")
## Static game silhouette, 1944 reference class. Meters; nose toward -Z.
## No combat registration, payloads, flight behavior or engineering geometry.

const BODY_LENGTH_M: float = 12.50
const HALF_SPAN_M: float = 8.255

var _blue: StandardMaterial3D
var _navy: StandardMaterial3D
var _canopy: StandardMaterial3D
var _prop: StandardMaterial3D
var _aft_glazing: StandardMaterial3D


func _ready() -> void:
	_blue = _paint(Color.WHITE, true)
	_navy = _paint(PALETTE.US.frame)
	_canopy = _paint(Color("263944"))
	_canopy.roughness = 0.30
	_aft_glazing = _paint(Color("526973"))
	_aft_glazing.roughness = .29
	_prop = _paint(Color("222a30"))
	_body()
	_wing()
	_tail()
	_cockpit()
	_nose()


func _vertex(surface: SurfaceTool, point: Vector3) -> void:
	var u: float = smoothstep(-.72, .23, point.y)
	surface.set_color(PALETTE.US.underside.lerp(PALETTE.US.top, u))
	surface.add_vertex(point)

func _body() -> void:
	# z, vertical center, horizontal radius, vertical radius; visual estimates
	# from July 1943 arrangement and 1944 photographs, not structure stations.
	var outline: Array[Vector4] = [
		Vector4(-5.92, 0.15, 0.71, 0.74), Vector4(-5.76, 0.15, 0.85, 0.85),
		Vector4(-5.38, 0.14, 0.89, 0.91), Vector4(-4.76, 0.10, 0.92, 0.98),
		Vector4(-3.90, 0.06, 0.97, 1.13), Vector4(-2.95, -0.03, 0.995, 1.23),
		Vector4(-1.80, -0.09, 1.01, 1.33), Vector4(-0.65, -0.09, 0.995, 1.32),
		Vector4(0.65, -0.04, 0.90, 1.22), Vector4(1.75, 0.09, 0.77, 1.005),
		Vector4(3.00, 0.13, 0.60, 0.79), Vector4(4.22, 0.25, 0.40, 0.55),
		Vector4(5.37, 0.39, 0.25, 0.37), Vector4(6.08, 0.48, 0.12, 0.19),
	]
	_loft("Fuselage", _body_rings(outline), _blue)


func _cockpit() -> void:
	# Long stepped framed canopy; the aft glazed dome is a distinct exterior silhouette.
	var glass: Array[Vector4] = [
		Vector4(-3.66, 0.97, 0.32, 0.12), Vector4(-3.43, 1.07, 0.50, 0.40),
		Vector4(-3.10, 1.10, 0.57, 0.63), Vector4(-2.62, 1.10, 0.61, 0.68),
		Vector4(-1.65, 1.10, 0.61, 0.66), Vector4(-0.62, 1.08, 0.59, 0.65),
		Vector4(-0.13, 1.05, 0.55, 0.52), Vector4(0.06, 1.02, 0.47, 0.36),
	]
	var rings: Array[PackedVector3Array] = _body_rings(glass)
	_loft("Canopy glazing", rings, _canopy)
	for index: int in [1, 2, 3, 4, 5, 6]:
		var station: Vector4 = glass[index]
		var a := Vector4(station.x - 0.023, station.y, station.z + 0.014, station.w + 0.018)
		var b := Vector4(station.x + 0.023, station.y, station.z + 0.014, station.w + 0.018)
		var strip: Array[Vector4] = [a, b]
		_loft("Canopy bow %d" % index, _body_rings(strip), _navy, false)
	var blister := SphereMesh.new()
	blister.radial_segments = 24
	blister.rings = 12
	blister.radius = 0.56
	blister.height = 1.12
	var bubble := _mesh("Rear glazed blister", blister, _aft_glazing)
	bubble.position = Vector3(0.0, 1.37, 0.63)
	bubble.scale = Vector3(1.02, 0.96, 0.96)
	# Collar dresses the glazing break; no gameplay turret or armament changes.
	var surround := CylinderMesh.new()
	surround.top_radius = .57
	surround.bottom_radius = .61
	surround.height = .13
	surround.radial_segments = 18
	var surround_node := _mesh("Aft glazing shoulder",surround,_navy)
	surround_node.position = Vector3(0.,1.22,.63)
	surround_node.scale.z = 1.16


func _wing() -> void:
	# x, leading z, trailing z, half thickness; broad inboard panels and tapered outer wings.
	var outline: Array[Vector4] = [
		Vector4(0.48, -3.38, 0.56, 0.24), Vector4(1.28, -3.38, 0.56, 0.26),
		Vector4(2.34, -3.32, 0.53, 0.23), Vector4(4.75, -2.98, -0.04, 0.16),
		Vector4(7.42, -2.55, -0.34, 0.095), Vector4(7.88, -2.43, -0.53, 0.073),
		Vector4(8.12, -2.25, -0.73, 0.056), Vector4(HALF_SPAN_M, -1.99, -1.12, 0.030),
	]
	for side: float in [-1.0, 1.0]:
		_loft("Wing L" if side < 0.0 else "Wing R", _span_rings(outline, side, -0.29, 0.085), _blue)
		_paint_wing_mark(outline,side)

func _paint_wing_mark(profile: Array[Vector4],side: float) -> void:
	# Late-war standard insignia interpreted as two thin surface decals.
	# Port upper / starboard lower, not a texture baked into the silhouette.
	var upper: bool = side < 0.
	var mat := _paint(Color.WHITE,true)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var navy: Color = Color("25384e")
	var white: Color = Color("d9ddd6")
	for j:int in 24:
		var a:float=TAU*j/24.
		var b:float=TAU*(j+1)/24.
		_mark_tri(st,profile,side,upper,Vector2.ZERO,Vector2(cos(a),sin(a))*.49,Vector2(cos(b),sin(b))*.49,navy,0.)
	for flip:float in [-1.,1.]:
		for layer:int in 2:
			var inner:float=.32
			var outer:float=.86 if layer==0 else .81
			var depth:float=.172 if layer==0 else .116
			var a:=Vector2(flip*inner,-depth)
			var b:=Vector2(flip*outer,-depth)
			var c:=Vector2(flip*outer,depth)
			var d:=Vector2(flip*inner,depth)
			if layer==1:
				a.x=flip*.44
				d.x=flip*.44
			_mark_tri(st,profile,side,upper,a,b,c,navy if layer==0 else white,.002+layer*.002)
			_mark_tri(st,profile,side,upper,a,c,d,navy if layer==0 else white,.002+layer*.002)
	for j:int in 10:
		var a:float=-PI/2.+TAU*j/10.
		var b:float=-PI/2.+TAU*(j+1)/10.
		_mark_tri(st,profile,side,upper,Vector2.ZERO,Vector2(cos(a),sin(a))*(.395 if j%2==0 else .160),
			Vector2(cos(b),sin(b))*(.160 if j%2==0 else .395),white,.005)
	st.generate_normals()
	_mesh("Upper port insignia" if upper else "Lower starboard insignia",st.commit(),mat)

func _mark_tri(st:SurfaceTool,profile:Array[Vector4],side:float,upper:bool,a:Vector2,b:Vector2,c:Vector2,tint:Color,lift:float) -> void:
	var pts:Array[Vector3]=[]
	for p:Vector2 in [a,b,c]:
		var x:float=5.80+p.x
		var z:float=-1.48+p.y
		var row:=profile.back() as Vector4
		for i:int in range(1,profile.size()):
			if x<=profile[i].x:
				var lo:Vector4=profile[i-1]
				var hi:Vector4=profile[i]
				row=lo.lerp(hi,(x-lo.x)/(hi.x-lo.x))
				break
		var chord:float=clampf((z-row.y)/(row.z-row.y),0.,1.)
		var section_y:float=sqrt(maxf(0.,1.-pow(2.*chord-1.,2.)))*row.w*(1.05-.3*chord)
		pts.append(Vector3(side*x,-.29+.085*x+(section_y+.018+lift)*(1. if upper else -1.),z))
	var normal:Vector3=Vector3.UP if upper else Vector3.DOWN
	var order:Array=[0,2,1] if (pts[1]-pts[0]).cross(pts[2]-pts[0]).dot(normal)>0. else [0,1,2]
	for index:int in order:
		st.set_color(tint)
		st.add_vertex(pts[index])



func _tail() -> void:
	var outline: Array[Vector4] = [
		Vector4(0.11, 4.15, 5.94, 0.107), Vector4(1.53, 4.43, 5.83, 0.081),
		Vector4(2.63, 4.63, 5.65, 0.060), Vector4(3.10, 4.88, 5.44, 0.030),
		Vector4(3.17, 5.00, 5.31, 0.018),
	]
	for side: float in [-1.0, 1.0]:
		_loft("Stabilizer L" if side < 0.0 else "Stabilizer R", _span_rings(outline, side, 0.61, 0.045), _blue)
	var fin: Array[Vector4] = [
		Vector4(0.57, 3.63, BODY_LENGTH_M - 6.25, 0.168), Vector4(1.11, 4.18, 6.23, 0.145),
		Vector4(1.67, 4.55, 6.11, 0.105), Vector4(2.21, 4.82, 5.95, 0.080),
		Vector4(2.54, 5.03, 5.78, 0.048), Vector4(2.62, 5.18, 5.59, 0.023),
	]
	var rings: Array[PackedVector3Array] = []
	for station: Vector4 in fin:
		var rim := PackedVector3Array()
		for index: int in range(SECTION_POINTS):
			var a: float = TAU * float(index) / SECTION_POINTS
			rim.append(Vector3(station.w * sin(a), station.x, lerpf(station.y, station.z, (1.0 + cos(a)) * 0.5)))
		rings.append(rim)
	_loft("Vertical fin", rings, _blue)


func _nose() -> void:
	var dark_face := CylinderMesh.new()
	dark_face.top_radius = 0.68
	dark_face.bottom_radius = 0.70
	dark_face.height = 0.09
	dark_face.radial_segments = 36
	var cover := _mesh("Dark cowling face", dark_face, _prop)
	cover.rotation.x = PI * 0.5
	cover.position = Vector3(0.0, 0.15, -5.92)
	var cap := SphereMesh.new()
	cap.radius = 0.18
	cap.height = 0.36
	cap.radial_segments = 24
	cap.rings = 12
	var hub := _mesh("Propeller hub", cap, _navy)
	hub.position = Vector3(0.0, 0.15, -6.07)
	for index: int in range(3):
		var pivot := Node3D.new()
		pivot.position = Vector3(0.0, 0.15, -6.03)
		pivot.rotation.z = TAU * float(index) / 3.0 + 0.36
		add_child(pivot)
		var blades: Array[Vector4] = [
			Vector4(0.12, -0.038, 0.040, 0.034),
			Vector4(0.52, -0.128, 0.117, 0.043),
			Vector4(1.54, -0.166, 0.131, 0.028),
			Vector4(1.99, -0.041, 0.042, 0.013),
		]
		var rings: Array[PackedVector3Array] = []
		for blade: Vector4 in blades:
			var rim := PackedVector3Array()
			for step: int in range(SECTION_POINTS):
				var angle: float = TAU * float(step) / SECTION_POINTS
				rim.append(Vector3(lerpf(blade.y, blade.z, (1.0 + cos(angle)) * 0.5), blade.x, blade.w * sin(angle)))
			rings.append(rim)
		var blade_mesh := _loft("Propeller blade", rings, _prop)
		blade_mesh.reparent(pivot, false)
