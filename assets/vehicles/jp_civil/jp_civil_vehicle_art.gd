@tool
extends Node3D
## Original, period-inspired civilian vehicles for visual scenery only.
## No brand emblems, borrowed geometry, vehicle controls or behavior.

@export_enum("flatbed", "service", "ambulance", "fire") var variant: String = "flatbed"

const RUBBER := Color("27292a")
const STEEL := Color("414344")
const IRON := Color("555552")
const TRIM := Color("b4aba0")
const GLASS := Color("344a4f")
const LIGHT := Color("d1b991")
const WOOD := Color("796249")
const REAR := Color("8e3534")
var _art: Node3D
var _materials: Dictionary = {}

func _ready() -> void:
	if has_node("VehicleArt"):
		return
	set_meta("scenery_art_only", true)
	_art = Node3D.new()
	_art.name = "VehicleArt"
	add_child(_art)
	match variant:
		"flatbed":
			_flatbed()
		"service":
			_service()
		"ambulance":
			_ambulance()
		"fire":
			_fire()

func _flatbed() -> void:
	var paint := Color("52694e")
	_chassis(2.12, 3.0, 2.78, -1.64, 1.48, 0.48, paint)
	_nose(2.10, 1.02, 1.01, 2.76, 1.06, 2.31, -1.63, paint)
	_box(Vector3(0.0, 1.04, 1.36), Vector3(2.08, 0.16, 2.91), WOOD.darkened(0.20))
	for i: int in range(8):
		var x := (float(i) - 3.5) * 0.258
		_box(Vector3(x, 1.137, 1.36), Vector3(0.248, 0.045, 2.86),
			WOOD.lightened(0.05 + 0.012 * sin(i * 2.4)))
	for side: float in [-1.0, 1.0]:
		for y: float in [1.20, 1.43]:
			_box(Vector3(side * 1.01, y, 1.36), Vector3(0.077, 0.145, 2.89), WOOD)
		for z: float in [0.07, 1.36, 2.66]:
			_box(Vector3(side * 1.053, 1.28, z), Vector3(0.075, 0.54, 0.085), WOOD.darkened(0.18))
	_box(Vector3(0, 1.31, 2.78), Vector3(2.0, 0.30, 0.085), WOOD)
	_box(Vector3(0, 0.894, 2.78), Vector3(2.085, 0.16, 0.12), IRON)
	_tail(0.90, 0.89, 2.867)

func _service() -> void:
	var paint := Color("536b74")
	_chassis(1.70, 2.33, 1.94, -1.35, 1.22, 0.37, paint)
	_nose(1.78, 0.86, 0.84, 2.09, 0.85, 1.93, -1.29, paint)
	_rounded_block(Vector3(0, 0.79, 0.61), 1.62, 1.12, 2.54, 0.18, 0.19, paint)
	_rounded_block(Vector3(0, 1.89, 0.61), 1.69, 0.10, 2.57, 0.19, 0.052, paint.lightened(0.17))
	for side: float in [-1.0, 1.0]:
		_box(Vector3(side * 0.815, 1.462, 0.34), Vector3(0.021, 0.40, 0.39), GLASS)
		_box(Vector3(side * 0.827, 1.23, 0.70), Vector3(0.029, 0.034, 0.12), TRIM)
	_box(Vector3(0, 1.65, 1.89), Vector3(0.50, 0.30, 0.025), GLASS)
	_box(Vector3(0, 1.20, 1.903), Vector3(0.022, 0.72, 0.025), paint.darkened(0.40))
	_box(Vector3(0, 0.729, 1.91), Vector3(1.60, 0.13, 0.18), IRON)
	_tail(0.67, 0.74, 2.017)

func _ambulance() -> void:
	var paint := Color("bcb8a5")
	var stripe := Color("64785e")
	_chassis(1.93, 2.74, 2.12, -1.56, 1.47, 0.43, stripe)
	_nose(1.98, 0.97, 0.99, 2.29, 1.01, 2.21, -1.46, paint)
	_rounded_block(Vector3(0, 0.91, 1.11), 1.94, 1.42, 2.83, 0.13, 0.20, paint)
	_rounded_block(Vector3(0, 2.29, 1.08), 2.00, 0.15, 2.83, 0.205, 0.071, paint.lightened(0.135))
	for side: float in [-1.0, 1.0]:
		_box(Vector3(side * 0.973, 1.29, 1.08), Vector3(0.017, 0.16, 2.63), stripe)
		for z: float in [0.44, 1.52]:
			_box(Vector3(side * 0.976, 1.85, z), Vector3(0.019, 0.35, 0.66), stripe.darkened(0.21))
			_box(Vector3(side * 0.990, 1.85, z), Vector3(0.011, 0.265, 0.57), GLASS)
	_box(Vector3(0, 1.29, 2.526), Vector3(1.66, 0.16, 0.024), stripe)
	for x: float in [-0.435, 0.435]:
		_box(Vector3(x, 1.82, 2.535), Vector3(0.49, 0.32, 0.024), GLASS)
		_box(Vector3(x * 0.28, 1.46, 2.54), Vector3(0.11, 0.038, 0.048), TRIM)
	_box(Vector3(0, 1.54, 2.544), Vector3(0.018, 0.90, 0.025), stripe.darkened(0.28))
	_box(Vector3(0, 0.79, 2.34), Vector3(1.44, 0.25, 0.63), IRON.darkened(0.12))
	_box(Vector3(0, 0.745, 2.63), Vector3(1.69, 0.10, 0.29), IRON)
	_tail(0.85, 0.97, 2.57)

func _fire() -> void:
	var paint := Color("943e35")
	_chassis(2.13, 3.14, 2.84, -1.73, 1.67, 0.49, paint)
	_nose(2.08, 1.02, 1.02, 2.87, 1.08, 2.32, -1.72, paint)
	_box(Vector3(0, 1.06, 1.30), Vector3(2.05, 0.21, 3.10), paint.darkened(0.12))
	_rounded_block(Vector3(0, 1.15, 1.02), 1.91, 0.63, 2.02, 0.081, 0.075, paint)
	for side: float in [-1.0, 1.0]:
		_box(Vector3(side * 0.958, 1.43, 1.10), Vector3(0.025, 0.40, 0.53), paint.darkened(0.38))
		_box(Vector3(side * 0.978, 1.43, 1.10), Vector3(0.026, 0.31, 0.43), paint.lightened(0.065))
		_box(Vector3(side * 0.997, 1.41, 1.10), Vector3(0.026, 0.041, 0.13), TRIM)
		_box(Vector3(side * 0.82, 1.30, 2.29), Vector3(0.13, 0.47, 0.98), paint)
	_cyl(Vector3(0, 1.52, 2.18), 0.31, 0.46, Color("af9773"), Vector3.RIGHT, 16)
	for x: float in [-0.255, 0.255]:
		_cyl(Vector3(x, 1.52, 2.18), 0.352, 0.070, IRON, Vector3.RIGHT)
	for x: float in [-0.76, 0.76]:
		_box(Vector3(x, 2.30, 1.13), Vector3(0.064, 0.077, 2.91), WOOD.lightened(0.20))
		_box(Vector3(x, 2.30, 1.43), Vector3(0.064, 0.077, 2.35), WOOD.darkened(0.07))
	for j: int in range(8):
		_box(Vector3(0, 2.305, 0.025 + j * 0.342), Vector3(1.48, 0.046, 0.064), WOOD.lightened(0.13))
	for z: float in [0.08, 1.82, 2.26]:
		for x: float in [-0.77, 0.77]:
			_box(Vector3(x, 1.984 if z < 2 else 1.88, z), Vector3(0.058, 0.60 if z < 2 else 0.82, 0.066), IRON)
	_cyl(Vector3(0, 2.405, -0.73), 0.087, 0.105, Color("ad996a"), Vector3.UP)
	_box(Vector3(0, 0.948, 2.835), Vector3(1.96, 0.14, 0.15), IRON)
	_tail(0.87, 0.95, 2.929)

func _chassis(wide: float, front: float, back: float, front_axle: float, back_axle: float,
		radius: float, paint: Color) -> void:
	var frame_width := wide * 0.65
	_box(Vector3(0, 0.62, (back - front) * 0.5), Vector3(frame_width, 0.29, front + back), STEEL)
	for x: float in [-frame_width * 0.5, frame_width * 0.5]:
		_box(Vector3(x, 0.46, (back - front) * 0.5), Vector3(0.105, 0.15, front + back - 0.2), IRON)
	_box(Vector3(0, 0.66, -front), Vector3(wide * 0.93, 0.126, 0.135), IRON.lightened(0.15))
	for z: float in [front_axle, back_axle]:
		_cyl(Vector3(0, radius, z), 0.079, wide * 0.85, IRON, Vector3.RIGHT)
		for side: float in [-1.0, 1.0]:
			var x := side * (wide * 0.5 - 0.13)
			_wheel(Vector3(x, radius, z), side, radius)
			_fender(x, radius, z, radius, paint, z < 0)
	for side: float in [-1.0, 1.0]:
		_box(Vector3(side * wide * 0.45, 0.72, -0.45), Vector3(wide * 0.23, 0.09, 0.76), IRON)

func _wheel(at: Vector3, side: float, radius: float) -> void:
	var tread := minf(radius * 0.62, 0.29)
	var tire := _cyl(at, radius, tread, RUBBER, Vector3.RIGHT, 28)
	tire.name = "WheelTire"
	tire.set_meta("wheel_tread", true)
	_cyl(at + Vector3.RIGHT * side * (tread * 0.5 - 0.008), radius * 0.95, 0.056,
		RUBBER.lightened(0.08), Vector3.RIGHT, 24)
	_cyl(at + Vector3.RIGHT * side * (0.028 + tread * 0.5), radius * 0.69, 0.035, IRON, Vector3.RIGHT, 20)
	_cyl(at + Vector3.RIGHT * side * (0.052 + tread * 0.5), radius * 0.43, 0.023,
		STEEL.lightened(0.16), Vector3.RIGHT, 16)
	_cyl(at + Vector3.RIGHT * side * (0.068 + tread * 0.5), radius * 0.215, 0.036, TRIM.darkened(0.15), Vector3.RIGHT)

func _fender(x: float, y: float, z: float, radius: float, paint: Color, front: bool) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var outer := radius + 0.12
	var inner := outer - 0.075
	var half_width := 0.26 if front else 0.23
	for i: int in range(16):
		var a := lerpf(-0.21, PI + 0.21, float(i) / 16)
		var b := lerpf(-0.21, PI + 0.21, float(i + 1) / 16)
		var p := Vector3(0, sin(a), cos(a))
		var q := Vector3(0, sin(b), cos(b))
		_quad(mesh, p * outer - Vector3.RIGHT * half_width, q * outer - Vector3.RIGHT * half_width,
			q * outer + Vector3.RIGHT * half_width, p * outer + Vector3.RIGHT * half_width)
		_quad(mesh, p * inner + Vector3.RIGHT * half_width, q * inner + Vector3.RIGHT * half_width,
			q * inner - Vector3.RIGHT * half_width, p * inner - Vector3.RIGHT * half_width)
		for side: float in [-1.0, 1.0]:
			var t := Vector3.RIGHT * side * half_width
			if side > 0:
				_quad(mesh, p * inner + t, p * outer + t, q * outer + t, q * inner + t)
			else:
				_quad(mesh, p * inner + t, q * inner + t, q * outer + t, p * outer + t)
	var mat := _mat(paint.darkened(0.20 if front else 0.24))
	_mesh(mesh.commit(), Vector3(x, y, z), mat)

func _nose(wide: float, hood_w: float, hood_height: float, front: float, hood_back: float,
		roof: float, axle_z: float, paint: Color) -> void:
	var hood_top := 0.76 + hood_height
	var hood_length := front - hood_back
	var cab_width := wide * 0.81
	_rounded_block(Vector3(0, 0.763, -(front + hood_back) * 0.5), hood_w, hood_height, hood_length, 0.10, 0.16, paint)
	var face_z := -front - 0.016
	_rounded_block(Vector3(0, 0.92, face_z), hood_w * 0.90, hood_height * 0.73, 0.095, 0.075, 0.086, TRIM.darkened(0.20))
	_rounded_block(Vector3(0, 0.99, face_z - 0.056), hood_w * 0.735, hood_height * 0.596, 0.022, 0.008, 0.05, STEEL)
	for i: int in range(9):
		var gx := (float(i) - 4) * (hood_w * 0.076)
		_box(Vector3(gx, 1.283, face_z - 0.075), Vector3(0.024, 0.47 * hood_height, 0.015), IRON.lightened(0.24))
	for side: float in [-1.0, 1.0]:
		var hx := side * (wide * 0.5 - 0.245)
		var hz := minf(axle_z - 0.38, face_z + 0.20)
		_cyl(Vector3(hx, hood_top - 0.38, hz), 0.142, 0.20, paint.darkened(0.21), Vector3.BACK, 20)
		_cyl(Vector3(hx, hood_top - 0.38, hz - 0.105), 0.121, 0.025, LIGHT, Vector3.BACK, 20)
		if hood_length > 0.8:
			for i: int in range(6):
				_box(Vector3(side * (hood_w * 0.5 + 0.008), hood_top - 0.32, -hood_back - 0.16 - i * 0.07),
					Vector3(0.016, 0.19, 0.019), paint.darkened(0.35))
	_rounded_block(Vector3(0, 0.76, -hood_back * 0.56), cab_width, roof - 0.78,
		hood_back * 1.12 + 0.17, 0.16, 0.19, paint)
	var semi := cab_width * 0.228
	var front_glass := -hood_back * 1.12 - 0.089
	var glass_y := lerpf(hood_top, roof, 0.37)
	for side: float in [-1.0, 1.0]:
		_box(Vector3(side * semi, glass_y, front_glass), Vector3(cab_width * 0.40, 0.36, 0.034), TRIM.darkened(0.19))
		_box(Vector3(side * semi, glass_y, front_glass - 0.022), Vector3(cab_width * 0.354, 0.299, 0.019), GLASS)
		_box(Vector3(side * (cab_width * 0.5 + 0.003), glass_y - 0.016, -hood_back * 0.65),
			Vector3(0.025, 0.32, hood_back * 0.57), GLASS)
		_box(Vector3(side * (cab_width * 0.5 + 0.02), glass_y - 0.28, -hood_back * 0.42),
			Vector3(0.034, 0.04, 0.15), TRIM)
	_rounded_block(Vector3(0, roof - 0.055, -hood_back * 0.56), cab_width * 1.035, 0.10,
		hood_back * 1.14 + 0.21, 0.17, 0.045, paint.darkened(0.15))

func _tail(x: float, y: float, z: float) -> void:
	for side: float in [-1.0, 1.0]:
		_cyl(Vector3(side * x, y, z), 0.061, 0.08, IRON, Vector3.BACK)
		_cyl(Vector3(side * x, y, z + 0.048), 0.046, 0.027, REAR, Vector3.BACK)

func _rounded_block(at: Vector3, width: float, h: float, length: float,
		cut: float, top: float, color: Color) -> void:
	var w := width * 0.5
	var z := length * 0.5
	var c := minf(cut, minf(w, z) * 0.62)
	var outline: Array[Vector2] = [
		Vector2(-w+c, -z), Vector2(w-c, -z), Vector2(w,-z+c), Vector2(w,z-c),
		Vector2(w-c,z), Vector2(-w+c,z), Vector2(-w,z-c), Vector2(-w,-z+c)
	]
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(8):
		var j := (i + 1) % 8
		var a := Vector3(outline[i].x, 0, outline[i].y)
		var b := Vector3(outline[j].x, 0, outline[j].y)
		var a1 := a + Vector3.UP * (h - top)
		var b1 := b + Vector3.UP * (h - top)
		var a2 := Vector3(a.x * (1 - top / width), h, a.z * (1 - top / length))
		var b2 := Vector3(b.x * (1 - top / width), h, b.z * (1 - top / length))
		_quad(mesh, a, b, b1, a1)
		_quad(mesh, a1, b1, b2, a2)
		_tri(mesh, Vector3.UP * h, a2, b2)
		_tri(mesh, Vector3.ZERO, b, a)
	_mesh(mesh.commit(), at, _mat(color))

func _quad(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(mesh, a, b, c)
	_tri(mesh, a, c, d)

func _tri(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var n := (c-a).cross(b-a).normalized()
	for p: Vector3 in [a, b, c]:
		mesh.set_normal(n)
		mesh.add_vertex(p)

func _mat(tint: Color) -> StandardMaterial3D:
	if not _materials.has(tint):
		var m := StandardMaterial3D.new()
		m.albedo_color = tint
		m.roughness = 0.86
		_materials[tint] = m
	return _materials[tint]

func _mesh(shape: Mesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.material_override = mat
	node.position = at
	_art.add_child(node)
	return node

func _box(at: Vector3, size: Vector3, color: Color) -> void:
	var shape := BoxMesh.new()
	shape.size = size
	_mesh(shape, at, _mat(color))

func _cyl(at: Vector3, radius: float, h: float, color: Color,
		direction: Vector3, sides: int = 12) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = h
	shape.radial_segments = sides
	shape.rings = 0
	var part := _mesh(shape, at, _mat(color))
	part.quaternion = Quaternion(Vector3.UP, direction)
	return part
