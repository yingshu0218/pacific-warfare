extends Node3D
## Static exhibition meshes. Dimensions are visual envelopes in the game's metre space.
## Geometry is assembled into named layers. No gameplay, interaction or physics nodes.

var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _surface: StandardMaterial3D
var _layer_name: String
var _host: Node3D
var _root: Node3D

func group(label: String) -> void:
	flush()
	_host = Node3D.new()
	_host.name = label
	_root.add_child(_host)

func layer(label: String) -> void:
	flush()
	_layer_name = label

func flush() -> void:
	if _vertices.is_empty(): return
	if _surface == null:
		_surface = StandardMaterial3D.new()
		_surface.vertex_color_use_as_albedo = true
		_surface.vertex_color_is_srgb = true
		_surface.roughness = 0.81
		_surface.metallic = 0.11
		_surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	var buffers: Array = []
	buffers.resize(Mesh.ARRAY_MAX)
	buffers[Mesh.ARRAY_VERTEX] = _vertices
	buffers[Mesh.ARRAY_NORMAL] = _normals
	buffers[Mesh.ARRAY_COLOR] = _colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, buffers)
	mesh.surface_set_material(0, _surface)
	var item := MeshInstance3D.new()
	item.name = _layer_name
	item.mesh = mesh
	_host.add_child(item)
	_vertices = PackedVector3Array()
	_normals = PackedVector3Array()
	_colors = PackedColorArray()

func point(v: Vector3, n: Vector3, tint: Color) -> void:
	_vertices.append(v)
	_normals.append(n)
	_colors.append(tint)

func face(a: Vector3, b: Vector3, c: Vector3, outside: Vector3, tint: Color) -> void:
	var n: Vector3 = (c-a).cross(b-a)
	if n.length_squared() < 1e-14: return
	n = n.normalized()
	if n.dot(outside) < 0:
		point(a,-n,tint)
		point(c,-n,tint)
		point(b,-n,tint)
	else:
		point(a,n,tint)
		point(b,n,tint)
		point(c,n,tint)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, outside: Vector3, tint: Color) -> void:
	face(a,b,c,outside,tint)
	face(a,c,d,outside,tint)

func prism(outline: PackedVector3Array, rise: Vector3, scale_top: float, tint: Color, cover: Color) -> void:
	var center := Vector3.ZERO
	for v: Vector3 in outline: center += v
	center /= outline.size()
	for i: int in outline.size():
		var a: Vector3 = outline[i-1]
		var b: Vector3 = outline[i]
		var c: Vector3 = center.lerp(b,scale_top)+rise
		var d: Vector3 = center.lerp(a,scale_top)+rise
		quad(a,b,c,d,(a+b)*0.5-center,tint)
		face(center,a,b,Vector3.DOWN,tint.darkened(.21))
		face(center+rise,c,d,Vector3.UP,cover)

## Bottom centre, full extents, corner chamfer. The optional upper offset allows raked shapes.
func block(o: Vector3, w: float, h: float, length: float, tint: Color, cut: float=0, taper: float=1, shift: float=0) -> void:
	var x := w*.5
	var z := length*.5
	cut = minf(cut,minf(x,z)*.92)
	var shape := PackedVector3Array()
	for sign_z: float in [-1.,1.]:
		for s: float in [-1.,1.]:
			var p := o + Vector3(sign_z*s*x,0,sign_z*z)
			if cut > .001:
				var p1 := p-Vector3(sign_z*s*cut,0,0)
				var p2 := p-Vector3(0,0,sign_z*cut)
				shape.append(p2 if s<0 else p1)
				shape.append(p1 if s<0 else p2)
			else: shape.append(p)
	prism(shape,Vector3(0,h,shift),taper,tint,tint.lightened(.065))

func oval(o: Vector3, w: float, h: float, d: float, tint: Color, taper: float=1., shift: float=0., sides: int=16) -> void:
	var shape := PackedVector3Array()
	for i: int in sides:
		var angle := TAU*i/sides
		shape.append(o+Vector3(w*.5*cos(angle),0,d*.5*sin(angle)))
	prism(shape,Vector3(0,h,shift),taper,tint,tint.lightened(.05))

func rod(a: Vector3, b: Vector3, r: float, tint: Color, tip: float=1, sides: int=6) -> void:
	var axis := (b-a).normalized()
	if axis.length_squared()<.5: return
	var u := axis.cross(Vector3.UP if absf(axis.y)<.96 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var prev := u*r
	for i: int in range(1,sides+1):
		var rad := (u*cos(TAU*i/sides)+v*sin(TAU*i/sides))*r
		quad(a+prev,a+rad,b+rad*tip,b+prev*tip,rad+prev,tint)
		face(a,a+prev,a+rad,-axis,tint)
		face(b,b+prev*tip,b+rad*tip,axis,tint)
		prev = rad

func stripe(a: Vector3, b: Vector3, breadth: float, tint: Color) -> void:
	var across := (b-a).cross(Vector3.UP).normalized()*(breadth*.5)
	quad(a+across,b+across,b-across,a-across,Vector3.UP,tint)

func line_rails(a: Vector3, b: Vector3, tint: Color, h: float=.9, gap: float=2.7) -> void:
	var count := maxi(1,ceili(a.distance_to(b)/gap))
	for factor: float in [.50,1.0]:
		var up := Vector3.UP*h*factor
		rod(a+up,b+up,.032,tint,1.,4)
	for idx: int in count:
		var p := a.lerp(b,float(idx)/count)
		rod(p,p+Vector3.UP*h,.042,tint,1.,4)
