extends Node3D
## Inert exterior mesh for the museum scene; +Z faces away from the plating.

func _ready() -> void:
	var rim := _paint("#596b73")
	var recess := _paint("#22292c")
	var iron := _paint("#323e43")
	var edge := _paint("#444f54")
	_disk("Hawse rim", Vector3(0,.42,0), 1.18, .83, .23, rim)
	_disk("Dark hawse recess", Vector3(0,.42,.08), .81, .54, .13, recess)
	_disk("Cast crown", Vector3(0,-.91,.30), .55, .48, .28, edge)
	_prism("Shank", PackedVector2Array([
		Vector2(-.19,.48),Vector2(.19,.48),Vector2(.22,.13),Vector2(.26,-.82),
		Vector2(.18,-1.09),Vector2(-.18,-1.09),Vector2(-.26,-.82),Vector2(-.22,.13)]), .09, .45, iron)
	for side: float in [-1.0, 1.0]:
		var outline := PackedVector2Array()
		for p: Vector2 in [Vector2(.06,-.90),Vector2(.48,-.80),Vector2(.75,-.44),
			Vector2(1.00,-.16),Vector2(.99,-.65),Vector2(.78,-1.0),
			Vector2(.47,-1.24),Vector2(.12,-1.26)]:
			outline.append(Vector2(p.x*side,p.y))
		_prism("Curved fluke",outline,.12,.44,iron)

func _paint(hex: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(hex)
	material.roughness = .86
	return material

func _disk(label: String, p: Vector3, w: float, h: float, depth: float, material: Material) -> void:
	var m := CylinderMesh.new()
	m.height = depth
	m.top_radius = .5
	m.bottom_radius = .5
	m.radial_segments = 20
	var child := _add(label,m,material)
	child.position = p
	child.rotation.x = PI*.5
	child.scale = Vector3(w,1,h)

func _prism(label: String, outline: PackedVector2Array, near: float, far: float, material: Material) -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_smooth_group(-1)
	var face := Geometry2D.triangulate_polygon(outline)
	for i in range(0,face.size(),3):
		var a := outline[face[i]]
		var b := outline[face[i+1]]
		var c := outline[face[i+2]]
		_tri(s,Vector3(a.x,a.y,far),Vector3(b.x,b.y,far),Vector3(c.x,c.y,far),Vector3.BACK)
		_tri(s,Vector3(a.x,a.y,near),Vector3(b.x,b.y,near),Vector3(c.x,c.y,near),Vector3.FORWARD)
	var cw := Geometry2D.is_polygon_clockwise(outline)
	for i in range(outline.size()):
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var normal := Vector3(b.y-a.y,a.x-b.x,0)
		if cw: normal *= -1.0
		var a0 := Vector3(a.x,a.y,near)
		var a1 := Vector3(a.x,a.y,far)
		var b0 := Vector3(b.x,b.y,near)
		var b1 := Vector3(b.x,b.y,far)
		_tri(s,a0,b0,b1,normal)
		_tri(s,a0,b1,a1,normal)
	s.generate_normals()
	_add(label,s.commit(),material)

func _tri(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, normal: Vector3) -> void:
	s.add_vertex(a)
	if (b-a).cross(c-a).dot(normal) > 0:
		s.add_vertex(c)
		s.add_vertex(b)
	else:
		s.add_vertex(b)
		s.add_vertex(c)

func _add(label: String, mesh: Mesh, material: Material) -> MeshInstance3D:
	var p := MeshInstance3D.new()
	p.name = label
	p.mesh = mesh
	p.material_override = material
	add_child(p,true)
	return p
