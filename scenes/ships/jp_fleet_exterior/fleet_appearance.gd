extends "res://scenes/ships/visual_study/archival_cruiser_art.gd"
## Shared geometry for nonfunctional exterior studies. Coordinates express the game silhouette.

var length: float
var beam: float
var hull_depth: float
var freeboard: float
var glass: StandardMaterial3D
var trim: StandardMaterial3D
var line: StandardMaterial3D
var roof: StandardMaterial3D
var plank: StandardMaterial3D
var hull_rows: Array[Vector4] = []

func _paint_exterior(hull_color: String, deck_color: String) -> void:
	_hull_side = _paint(hull_color)
	_steel = _paint("727d84")
	_upper = _paint("829096")
	_deck = _paint(deck_color)
	_underbody = _paint("684348")
	_dark = _paint("3b4649")
	glass = _paint("29393e")
	trim = _paint("58676d")
	line = _paint("c6c9ba")
	roof = _paint("5d686a")
	plank = _paint("877c6a")


func _half_length() -> float:
	return length * 0.5


func _draft() -> float:
	return hull_depth


func _stations() -> Array[Vector4]:
	return hull_rows


func _section(row: Vector4, side: float) -> PackedVector3Array:
	return _draw_section(row, side, length * 0.038, length * 0.027)


func _draw_hull(guide: Array, aft_step: float = 0.0) -> void:
	hull_rows.clear()
	for sample: Array in guide:
		var z: float = float(sample[0])
		var half_width: float = beam * float(sample[1]) * 0.5
		var height: float = freeboard * float(sample[2])
		if aft_step > 0.0:
			height -= aft_step * smoothstep(0.47, 0.50, z)
		hull_rows.append(Vector4(z*_half_length(), half_width, height, half_width*float(sample[3])))
	_group = _layer("Hull and weather deck")
	_hull()


func _deck_width(z: float) -> float:
	for i: int in range(hull_rows.size() - 1):
		var a: Vector4 = hull_rows[i]
		var b: Vector4 = hull_rows[i + 1]
		if z <= b.x:
			return lerpf(a.y,b.y,clampf(inverse_lerp(a.x,b.x,z),0.0,1.0))
	return hull_rows[-1].y


func _walk_guard(label: String, a: Vector3, b: Vector3, height: float, color: Material) -> void:
	var c: Vector3 = a + Vector3.UP * height
	var d: Vector3 = b + Vector3.UP * height
	_spar(label,c,d,0.075,color)
	_spar(label,a.lerp(c,.55),b.lerp(d,.55),0.052,color)
	var sections: int = maxi(1, ceili(a.distance_to(b) / 4.1))
	for index: int in range(sections):
		var p: Vector3 = a.lerp(b, float(index) / sections)
		_spar("Guardrail upright",p-Vector3.UP*.035,p+Vector3.UP*height,.066,color)


func _bridge_roof(label: String, x: float, y: float, z: float, w: float, l: float) -> void:
	_octagon(label,Vector3(x,y-.05,z),w,.26,l,minf(w,l)*.19,_upper,.98)


func _stack(label: String, p: Vector3, h: float, w: float, l: float, lean: float, side_lean: float = 0.0) -> void:
	var outer := SurfaceTool.new()
	var lip := SurfaceTool.new()
	var shaded := SurfaceTool.new()
	for buffer: SurfaceTool in [outer,lip,shaded]:
		buffer.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top: Vector3 = p+Vector3(side_lean,h,lean)
	for i: int in range(24):
		var first: float = TAU*float(i)/24.0
		var second: float = TAU*float(i+1)/24.0
		var a := Vector3(cos(first)*w*.5,0.,sin(first)*l*.5)
		var b := Vector3(cos(second)*w*.5,0.,sin(second)*l*.5)
		_quad(outer,p+a,p+b,top+b*.92-Vector3.UP*.28,top+a*.92-Vector3.UP*.28,a+b)
		_quad(lip,top+a*.92-Vector3.UP*.28,top+b*.92-Vector3.UP*.28,top+b*.95,top+a*.95,a+b)
		_quad(lip,top+a*.95,top+b*.95,top+b*.77,top+a*.77,Vector3.UP)
		var well: Vector3 = top-Vector3.UP*.39
		_quad(shaded,top+a*.77,top+b*.77,well+b*.77,well+a*.77,-a-b)
		_tri(shaded,well,well+a*.77,well+b*.77,Vector3.UP)
	_commit(label,outer,_steel)
	_commit("Thin stack crown",lip,roof)
	_commit("Shaded cap surface",shaded,_dark)


func _mast(label: String, x: float, y: float, z: float, rise: float, spread: float) -> void:
	var base := Vector3(x,y-.08,z)
	var top := base+Vector3(0.,rise,.45)
	_spar(label,base,top,.18,trim)
	for side: float in [-1.,1.]:
		var foot := base+Vector3(side*spread*.34,0.,.68)
		_spar("Sloping mast leg",foot,base.lerp(top,.68),.10,_steel)
	_spar("Cross yard",base.lerp(top,.72)-Vector3.RIGHT*spread,base.lerp(top,.72)+Vector3.RIGHT*spread,.106,trim)
	_spar("Upper yard",base.lerp(top,.89)-Vector3.RIGHT*spread*.54,base.lerp(top,.89)+Vector3.RIGHT*spread*.54,.075,trim)
