extends Node3D
## Static gallery mesh. No physics, simulation, or behavior.

func _ready() -> void:
	var casing := _paint("#5d727f")
	var top := _paint("#788b95")
	var shade := _paint("#344751")
	_shell("Low eight-sided plinth", 0.0, 0.60, 12.5, 12.5, 1.65, 1.0, casing)
	_shell("Faceted tower housing", 0.48, 3.60, 13.2, 13.5, 2.0, 0.92, casing)
	_shell("Shoulder bevel", 3.59, 4.30, 12.17, 12.42, 1.84, 0.84, top)
	for x: float in [-2.32, 2.32]:
		_rod("Dark front collar", Vector3(x, 2.78, -5.55), Vector3(x, 2.89, -7.43), 0.85, 0.72, shade)
		_rod("Solid silhouette extension", Vector3(x, 2.83, -6.68), Vector3(x, 3.19, -15.36), 0.67, 0.39, casing)

func _paint(hex: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(hex)
	material.roughness = 0.78
	return material

func _shell(label: String, bottom: float, top: float, width: float, depth: float, cut: float,
		taper: float, material: StandardMaterial3D, flat_faces: bool = false) -> void:
	var a := width * 0.5
	var b := depth * 0.5
	var section := PackedVector2Array([
		Vector2(-a + cut, -b), Vector2(a - cut, -b), Vector2(a, -b + cut),
		Vector2(a, b - cut), Vector2(a - cut, b), Vector2(-a + cut, b),
		Vector2(-a, b - cut), Vector2(-a, -b + cut)])
	var lo := PackedVector3Array()
	var hi := PackedVector3Array()
	for p: Vector2 in section:
		lo.append(Vector3(p.x, bottom, p.y))
		hi.append(Vector3(p.x * taper, top, p.y * taper))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if flat_faces:
		surface.set_smooth_group(-1)
	for i: int in range(lo.size()):
		var j := (i + 1) % lo.size()
		for p: Vector3 in [lo[i], lo[j], hi[j], lo[i], hi[j], hi[i],
				Vector3(0, top, 0), hi[i], hi[j], Vector3(0, bottom, 0), lo[j], lo[i]]:
			surface.add_vertex(p)
	surface.generate_normals()
	var piece := MeshInstance3D.new()
	piece.name = label
	piece.mesh = surface.commit()
	piece.material_override = material
	add_child(piece)

func _rod(label: String, start: Vector3, end: Vector3, base: float, tip: float,
		material: StandardMaterial3D) -> void:
	var shape := CylinderMesh.new()
	shape.bottom_radius = base
	shape.top_radius = tip
	shape.radial_segments = 12
	shape.height = start.distance_to(end)
	var piece := MeshInstance3D.new()
	piece.name = label
	piece.mesh = shape
	piece.material_override = material
	piece.position = (start + end) * 0.5
	piece.quaternion = Quaternion(Vector3.UP, (end - start).normalized())
	add_child(piece)
