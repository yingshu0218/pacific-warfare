extends Node3D
## Museum-scene exterior only. Nothing on this prop is functional.
@export var display_width := 3.15
@export var display_length := 10.5

func _ready() -> void:
	var w := display_width
	var l := display_length
	var wood := _paint("#645848")
	var topsides := _paint("#9b9589")
	var trim := _paint("#665e53")
	var canvas := _paint("#87816e")
	var stand := _paint("#627784")
	# Longitudinal hull silhouette: pinched bow, round bilges, broad stern.
	var stations := PackedVector3Array([
		Vector3(-.50,.04,.18), Vector3(-.43,.52,.10), Vector3(-.29,.82,.02),
		Vector3(-.10,.98,0), Vector3(.12,1.0,0), Vector3(.31,.91,.01),
		Vector3(.43,.75,.04), Vector3(.50,.53,.11)])
	_strip("Curved lower hull", stations, 0.0, .68, wood)
	_strip("Light upper hull band", stations, .68, .95, topsides)
	_strip("Sheer rail", stations, .95, 1.0, trim)
	var cover := SurfaceTool.new()
	cover.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(stations.size()-1):
		var a := stations[i]
		var b := stations[i+1]
		var left_a := _section(a, 1.0, -1.0)
		var left_b := _section(b, 1.0, -1.0)
		var right_a := _section(a, 1.0, 1.0)
		var right_b := _section(b, 1.0, 1.0)
		var crest_a := Vector3(0,left_a.y + w*.075*a.y,left_a.z)
		var crest_b := Vector3(0,left_b.y + w*.075*b.y,left_b.z)
		_face(cover, left_a, crest_a, crest_b, left_b)
		_face(cover, crest_a, right_a, right_b, crest_b)
	_finish("Low weather cover", cover, canvas)
	for z: float in [-l*.23, l*.23]:
		_box("Cradle foot", Vector3(0,w*.034,z), Vector3(w*.79,w*.068,w*.23), stand)
		for side: float in [-1, 1]:
			var foot := Vector3(side*w*.35,w*.060,z)
			var pad := Vector3(side*w*.255,w*.195,z)
			_strut("Diagonal cradle", foot, pad, w*.065, stand)
			_box("Rest pad", pad, Vector3(w*.13,w*.07,w*.20), trim)

func _section(row: Vector3, t: float, side: float) -> Vector3:
	var half := display_width*.5*row.y
	var x := half*sqrt(maxf(0.0,1.0-pow(1.0-t,2.3)))*side
	return Vector3(x,display_width*(.10 + row.z*.72 + t*.42),row.x*display_length)

func _strip(label: String, rows: PackedVector3Array, lower: float, upper: float, material: StandardMaterial3D) -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0,1.0]:
		for j in range(4):
			var y0 := lerpf(lower,upper,float(j)*.25)
			var y1 := lerpf(lower,upper,float(j+1)*.25)
			for i in range(rows.size()-1):
				var a := _section(rows[i],y0,side)
				var b := _section(rows[i],y1,side)
				var c := _section(rows[i+1],y1,side)
				var d := _section(rows[i+1],y0,side)
				if side > 0.0:
					_face(s, a, b, c, d)
				else:
					_face(s, d, c, b, a)
	for i in [0, rows.size()-1]:
		var a := _section(rows[i],lower,-1)
		var b := _section(rows[i],upper,-1)
		var c := _section(rows[i],upper,1)
		var d := _section(rows[i],lower,1)
		if i == 0:
			_face(s, d, c, b, a)
		else:
			_face(s, a, b, c, d)
	_finish(label, s, material)

func _face(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for t in [[a,b,c],[a,c,d]]:
		if (t[1]-t[0]).cross(t[2]-t[0]).length_squared() < 0.0000001:
			continue
		for p: Vector3 in t:
			s.add_vertex(p)

func _finish(label: String, s: SurfaceTool, material: StandardMaterial3D) -> void:
	s.generate_normals()
	_part(label,s.commit(),Vector3.ZERO,material)

func _paint(hex: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = .86
	# The small row-based hull skin is also visible at shallow angles.
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _part(label: String, mesh: Mesh, point: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = point
	node.material_override = material
	add_child(node)
	return node

func _box(label: String, point: Vector3, size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _part(label, mesh, point, material)

func _strut(label: String, start: Vector3, end: Vector3, width: float, material: StandardMaterial3D) -> void:
	var node := _box(label, (start+end)*.5, Vector3(width,start.distance_to(end),width), material)
	node.quaternion = Quaternion(Vector3.UP,(end-start).normalized())
