extends "res://assets/naval/weapons/shared_exterior/de/centerline_twin_display.gd"
## Closed solid silhouette for the game gallery; no runtime behavior or real mechanism.

func _ready() -> void:
	var casing := _paint("#5d727f")
	var top := _paint("#788b95")
	var shade := _paint("#344751")
	_shell("Low round-profile base", -0.07, 0.28, 3.73, 3.78, 0.83, 0.96, shade, true)
	_casing(casing, top)
	for x: float in [-0.62, 0.62]:
		_rod("Dark collar", Vector3(x, 1.16, -1.98), Vector3(x, 1.20, -2.55), 0.25, 0.20, shade)
		_rod("Solid twin-profile detail", Vector3(x, 1.18, -2.46), Vector3(x, 1.33, -5.14), 0.17, 0.10, casing)

func _casing(side_paint: Material, roof_paint: Material) -> void:
	# A closed stylized case with connected shoulders and a single roof.
	var rings: Array[PackedVector3Array] = [
		_outline(0.26, 2.03, -2.22, 2.20, .58, .69),
		_outline(1.48, 1.95, -2.04, 2.12, .57, .70),
		_outline(2.02, 1.61, -1.55, 1.69, .48, .54),
	]
	var mesh := ArrayMesh.new()
	for layer: int in range(2):
		var face := SurfaceTool.new()
		face.begin(Mesh.PRIMITIVE_TRIANGLES)
		face.set_smooth_group(-1)
		for index: int in range(8):
			var next := (index + 1) % 8
			var lower := rings[layer]
			var upper := rings[layer + 1]
			var vertices: Array[Vector3] = [lower[index], lower[next], upper[next],
				lower[index], upper[next], upper[index]]
			if layer == 0:
				vertices.append_array([Vector3(0, .26, 0), lower[next], lower[index]])
			else:
				vertices.append_array([Vector3(0, 2.02, 0), upper[index], upper[next]])
			for vertex: Vector3 in vertices:
				face.add_vertex(vertex)
		face.generate_normals()
		face.set_material(side_paint if layer == 0 else roof_paint)
		face.commit(mesh)
	var part := MeshInstance3D.new()
	part.name = "Continuous chamfered casing"
	part.mesh = mesh
	add_child(part)

func _outline(y: float, beam: float, front: float, rear: float,
		front_cut: float, rear_cut: float) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(-beam + front_cut, y, front), Vector3(beam - front_cut, y, front),
		Vector3(beam, y, front + front_cut), Vector3(beam, y, rear - rear_cut),
		Vector3(beam - rear_cut, y, rear), Vector3(-beam + rear_cut, y, rear),
		Vector3(-beam, y, rear - rear_cut), Vector3(-beam, y, front + front_cut)])
