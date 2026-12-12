extends "res://assets/naval/weapons/shared_exterior/de/centerline_twin_display.gd"
## Display-only generic open shield silhouette. Not a dated mount identification.

func _ready() -> void:
	var casing := _paint("#5d727f")
	var edge := _paint("#788b95")
	var shade := _paint("#344751")
	_shell("Low stand", 0.0, 0.24, 1.90, 1.85, 0.35, 1.0, shade, true)
	_shell("Central solid plinth", 0.22, 0.93, 1.20, 1.34, 0.28, 0.82, casing, true)
	var front := _slab("Front shield", Vector3(0, 0.99, -0.56), Vector3(1.56, 0.87, 0.16), edge)
	front.rotation.x = deg_to_rad(-12.0)
	for side: float in [-1.0, 1.0]:
		var wing := _slab("Short side return", Vector3(side * 0.70, 0.85, -0.32), Vector3(0.13, 0.66, 0.61), casing)
		wing.rotation.y = side * deg_to_rad(13.0)
		wing.rotation.z = side * deg_to_rad(9.0)
		_rod("Solid silhouette detail", Vector3(side * 0.27, 1.25, -0.48),
			Vector3(side * 0.27, 1.60, -1.92), 0.10, 0.065, casing)

func _slab(label: String, p: Vector3, dimensions: Vector3, paint: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.position = p
	part.material_override = paint
	add_child(part)
	return part
