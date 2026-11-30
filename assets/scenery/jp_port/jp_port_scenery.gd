@tool
extends Node3D
## Art-only, independently instanced coastal scenery. A fictional harbor kit.
## x/z deck edges are modular at whole coordinates; y=0 is the base datum.

@export_enum("straight", "corner", "pier", "cargo", "breakwater", "beacon") var variant: String = "straight"

var _batches: Dictionary = {}
const STONE := Color("68716c")
const JOINT := Color("535951")
const CAP := Color("a3a49a")
const GRANITE := Color("8d8e80")
const TIMBER := Color("695641")
const ENDGRAIN := Color("82705a")
const IRON := Color("343d39")
const CRATE := Color("987652")
const WOOD_TRIM := Color("b28c5d")
const CANVAS := Color("777957")
const BOX_FACES: Array[Vector3i] = [
	Vector3i(0, 3, 2), Vector3i(0, 2, 1), Vector3i(4, 5, 6), Vector3i(4, 6, 7),
	Vector3i(0, 4, 7), Vector3i(0, 7, 3), Vector3i(1, 2, 6), Vector3i(1, 6, 5),
	Vector3i(3, 7, 6), Vector3i(3, 6, 2), Vector3i(0, 1, 5), Vector3i(0, 5, 4)
]

func _ready() -> void:
	if has_node("Scenery"):
		return
	set_meta("scenery_art_only", true)
	match variant:
		"straight":
			_quay(false)
		"corner":
			_quay(true)
		"pier":
			_pier()
		"cargo":
			_cargo()
		"breakwater":
			_breakwater()
		"beacon":
			_beacon()
	var body := Node3D.new()
	body.name = "Scenery"
	add_child(body)
	for group: String in _batches:
		var surface: SurfaceTool = _batches[group]
		var finish := StandardMaterial3D.new()
		finish.vertex_color_use_as_albedo = true
		finish.roughness = 0.9
		surface.set_material(finish)
		var part := MeshInstance3D.new()
		part.name = group
		part.mesh = surface.commit()
		body.add_child(part)

func _quay(corner: bool) -> void:
	var width := 8.0 if corner else 12.0
	var half := width * 0.5
	_box("Foundation", Vector3(0, 0.67, 0), Vector3(width, 1.34, 6), JOINT)
	_box("Deck", Vector3(0, 1.47, 0), Vector3(width, 0.26, 6), CAP.darkened(0.16))
	for i: int in range(int(width)):
		for j: int in range(5):
			var x := -half + i + 0.5
			var z := -2.48 + j * 1.08
			var c := CAP.lightened(0.018 * sin(i * 2.9 + j * 1.5))
			_box("Paving", Vector3(x, 1.612, z), Vector3(0.981, 0.023, 1.053), c)
	for i: int in range(int(width * 2.0)):
		_box("Coping", Vector3(-half + 0.25 + 0.5 * i, 1.665, -2.75), Vector3(0.487, 0.135, 0.50),
			GRANITE.lightened(0.022 * cos(i * 2.36)))
	_facing(width, false)
	if corner:
		_facing(6.0, true)
		for i: int in range(11):
			_box("Coping", Vector3(half - 0.25, 1.665, -2.25 + 0.5 * i),
				Vector3(0.50, 0.135, 0.487), GRANITE.lightened(0.02 * cos(i * 2.36)))
		for z: float in [-0.25, 1.65]:
			_bollard(Vector3(half - 0.57, 1.625, z))
	for x: float in [-half + 1.25, half - 1.02]:
		_bollard(Vector3(x, 1.625, -2.33))
		_fender(Vector3(x, 0.84, -3.035))
	if not corner:
		_fender(Vector3(0, 0.84, -3.035))

func _facing(span: float, transverse: bool) -> void:
	var face_offset := 4.0 if transverse else -3.0
	for row: int in range(4):
		var x := -span * 0.5
		var slot := 0
		while x < span * 0.5 - 0.001:
			var stride := 0.45 if slot == 0 and row % 2 == 1 else 0.88
			var end := minf(span * 0.5, x + stride)
			var run := end - x
			var y := 0.161 + 0.347 * row
			var mid := (x + end) * 0.5
			var stain := 0.08 * sin(slot * 2.365 + row * 0.33) + 0.025 * row - 0.06
			var color := STONE.lightened(stain) if stain > 0.0 else STONE.darkened(-stain)
			var rise := 0.315 + 0.006 * cos(slot * 2.15)
			var dims := Vector3(maxf(0.04, run - 0.026), rise, 0.14)
			if transverse:
				_box("Masonry", Vector3(face_offset, y, mid), Vector3(dims.z, dims.y, dims.x), color)
			else:
				_box("Masonry", Vector3(mid, y, face_offset), dims, color)
			x = end
			slot += 1

func _bollard(at: Vector3) -> void:
	_cylinder("DockFittings", at + Vector3.UP * 0.06, 0.19, 0.12, IRON.lightened(0.08))
	_cylinder("DockFittings", at + Vector3.UP * 0.26, 0.105, 0.34, IRON)
	_cylinder("DockFittings", at + Vector3.UP * 0.434, 0.153, 0.092, IRON.lightened(0.10))

func _fender(at: Vector3) -> void:
	_box("TimberFenders", at, Vector3(0.24, 1.32, 0.21), TIMBER.darkened(0.21))
	for y: float in [-0.4, 0.43]:
		_box("DockFittings", at + Vector3(0, y, -0.11), Vector3(0.247, 0.073, 0.02), IRON)

func _pier() -> void:
	for z: float in [-3.65, -1.3, 1.35, 3.65]:
		for x: float in [-1.52, 1.52]:
			_box("Piles", Vector3(x, 0.77, z), Vector3(0.28, 1.54, 0.30), TIMBER.darkened(0.15))
			_box("EndCaps", Vector3(x, 1.82, z), Vector3(0.32, 0.55, 0.33), ENDGRAIN.darkened(0.09))
			_box("Bands", Vector3(x, 1.93, z), Vector3(0.329, 0.105, 0.339), IRON)
		_box("CrossBeams", Vector3(0, 1.31, z), Vector3(3.73, 0.25, 0.33), TIMBER)
		_box("CrossBeams", Vector3(0, 0.37, z), Vector3(3.37, 0.15, 0.21), TIMBER.darkened(0.15))
		for side: float in [-1.0, 1.0]:
			_box("CrossBeams", Vector3(side * 1.29, 0.80, z - 0.045), Vector3(0.15, 1.0, 0.14),
				TIMBER.darkened(0.05), Basis(Vector3.BACK, -side * 0.48))
	for x: float in [-0.98, 0.0, 0.98]:
		_box("Joists", Vector3(x, 1.444, 0), Vector3(0.23, 0.23, 8.26), TIMBER.darkened(0.17))
	for i: int in range(32):
		var z := -4.003 + float(i) * 0.258
		var stain := 0.09 + 0.065 * sin(i * 2.62)
		_box("DeckBoards", Vector3(0, 1.577, z), Vector3(3.14 + 0.032 * sin(i * 2.01), 0.10, 0.247),
			ENDGRAIN.darkened(stain))
	for x: float in [-1.635, 1.635]:
		_box("Kerbs", Vector3(x, 1.63, 0), Vector3(0.125, 0.12, 8.23), TIMBER)
	for x: float in [-1.24, 1.24]:
		_bollard(Vector3(x, 1.626, -3.22))

func _cargo() -> void:
	_crate(Vector3(-0.95, 0.0, 0.12), Vector3(1.20, 0.91, 1.01), -0.09, CRATE)
	_crate(Vector3(-0.85, 0.91, 0.1), Vector3(0.89, 0.68, 0.82), 0.12, CRATE.darkened(0.08))
	_crate(Vector3(0.35, 0.0, 0.52), Vector3(0.82, 0.65, 0.77), 0.21, CRATE.lightened(0.06))
	_tarp(Vector3(0.78, 0.0, -0.61))

func _crate(origin: Vector3, dims: Vector3, yaw: float, wood: Color) -> void:
	var view := Basis(Vector3.UP, yaw)
	var at := origin + Vector3.UP * dims.y * 0.5
	_box("CrateBodies", at, dims, wood, view)
	for j: float in [-1.0, 1.0]:
		var u := Vector3(j * (dims.x * 0.5 - 0.067), 0, 0)
		for k: float in [-1.0, 1.0]:
			_box("CrateBattens", at + view * (u + Vector3(0, 0, k * dims.z * 0.502)),
				Vector3(0.115, dims.y, 0.055), WOOD_TRIM, view)
		_box("CrateBattens", at + view * (u + Vector3.UP * dims.y * 0.51),
			Vector3(0.115, 0.035, dims.z + 0.035), WOOD_TRIM, view)
	for y: float in [-0.21, 0.16]:
		for j: float in [-1.0, 1.0]:
			_box("BoardSeams", at + view * Vector3(j * dims.x * 0.501, y * dims.y, 0),
				Vector3(0.007, 0.013, dims.z), wood.darkened(0.17), view)
			_box("BoardSeams", at + view * Vector3(0, y * dims.y, j * dims.z * 0.503),
				Vector3(dims.x - 0.21, 0.014, 0.008), wood.darkened(0.2), view)

func _tarp(at: Vector3) -> void:
	_box("WrappedLoad", at + Vector3(0, 0.088, 0), Vector3(1.13, 0.176, 0.77), TIMBER)
	var base := [Vector3(-0.635, 0.13, -0.44), Vector3(0.61, 0.16, -0.46),
		Vector3(0.62, 0.15, 0.44), Vector3(-0.62, 0.12, 0.45)]
	var crown := [Vector3(-0.43, 0.57, -0.29), Vector3(0.38, 0.61, -0.27),
		Vector3(0.41, 0.525, 0.28), Vector3(-0.40, 0.55, 0.28)]
	for i: int in range(4):
		var j := (i + 1) % 4
		var wick := CANVAS.lightened(0.036 * i)
		_triangle("Canvas", at + base[i], at + base[j], at + crown[i], wick)
		_triangle("Canvas", at + base[j], at + crown[j], at + crown[i], wick.lightened(0.045))
	_triangle("Canvas", at + crown[0], at + crown[2], at + crown[3], CANVAS.lightened(0.15))
	_triangle("Canvas", at + crown[0], at + crown[1], at + crown[2], CANVAS.lightened(0.13))
	for x: float in [-0.27, 0.24]:
		_box("Ties", at + Vector3(x, 0.583, 0), Vector3(0.025, 0.027, 0.535),
			Color("9c876b"), Basis(Vector3.RIGHT, -0.09))

func _breakwater() -> void:
	_box("Footing", Vector3(0., .16, 0.), Vector3(8.8, .32, 3.5), JOINT.darkened(.13))
	_box("StoneCore", Vector3(0., .73, 0.), Vector3(8.5, 1.28, 1.72), STONE)
	for side: float in [-1., 1.]:
		for level: int in range(3):
			for i: int in range(11):
				var wobble: float = sin(4.21 * i + 1.83 * level + side)
				var at := Vector3(-4.05 + i * .81 + .07 * wobble,
					.35 + level * .34, side * (1.44 - level * .265) + .12 * wobble)
				_box("OuterStone", at, Vector3(.78, .43 + .06 * wobble, .72),
					STONE.lerp(GRANITE, .20 + .17 * wobble), Basis(Vector3.UP, .29 * wobble))
	for i: int in range(11):
		_box("Walkway", Vector3(-4.05 + i * .81, 1.42, 0.), Vector3(.786, .155, 1.36),
			CAP.darkened(.14 + .024 * sin(i * 3.14)))
		for side: float in [-1., 1.]:
			_box("CopingEdge", Vector3(-4.05 + i * .81, 1.46, side * .70),
				Vector3(.79, .235, .27), GRANITE.darkened(.09))


func _beacon() -> void:
	var cream := Color("c7c0ab")
	var copper := Color("5d7067")
	var frame := Color("3d4744")
	_cylinder("MasonryPlinth", Vector3(0., .12, 0.), 1.47, .24, GRANITE)
	_cylinder("MasonryPlinth", Vector3(0., .29, 0.), 1.26, .14, GRANITE.darkened(.14))
	_cylinder("PaintedTower", Vector3(0., 2.01, 0.), 1.06, 3.32, cream, .69)
	_cylinder("PaintedTower", Vector3(0., 3.69, 0.), .75, .20, cream.darkened(.07))
	_cylinder("Balcony", Vector3(0., 3.85, 0.), 1.00, .16, copper)
	_cylinder("LanternGlass", Vector3(0., 4.31, 0.), .57, .77, Color("819995"))
	_cylinder("Roof", Vector3(0., 4.83, 0.), .72, .32, copper, .44)
	_cylinder("Roof", Vector3(0., 5.05, 0.), .30, .16, copper.darkened(.13), .30)
	for i: int in range(12):
		var a: float = TAU * float(i) / 12.
		var turn := Basis(Vector3.UP, -a)
		var outward := Vector3(cos(a), 0., sin(a))
		_box("LanternTrim", outward * .56 + Vector3.UP * 4.29,
			Vector3(.065, .79, .065), frame, turn)
		_box("BalconyRail", outward * .91 + Vector3.UP * 4.08,
			Vector3(.048, .41, .055), frame, turn)
		_box("BalconyRail", outward * .88 + Vector3.UP * 4.263,
			Vector3(.052, .049, .47), frame, turn)
	_box("Door", Vector3(0., .81, -.997), Vector3(.47, .89, .10), frame)
	_box("Door", Vector3(0., .80, -1.057), Vector3(.35, .72, .032), Color("876d52"))
	_box("Steps", Vector3(0., .095, -1.48), Vector3(.65, .19, .48), GRANITE)


func _batch(group: String) -> SurfaceTool:
	if not _batches.has(group):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_batches[group] = surface
	return _batches[group]

func _box(group: String, at: Vector3, size: Vector3, tint: Color, turn := Basis.IDENTITY) -> void:
	var a := size * 0.5
	var points: Array[Vector3] = [
		Vector3(-a.x, -a.y, -a.z), Vector3(a.x, -a.y, -a.z),
		Vector3(a.x, a.y, -a.z), Vector3(-a.x, a.y, -a.z),
		Vector3(-a.x, -a.y, a.z), Vector3(a.x, -a.y, a.z),
		Vector3(a.x, a.y, a.z), Vector3(-a.x, a.y, a.z)
	]
	for f: Vector3i in BOX_FACES:
		_triangle(group, at + turn * points[f.z], at + turn * points[f.y],
			at + turn * points[f.x], tint)

func _cylinder(group: String, at: Vector3, radius: float, height: float, color: Color, top_ratio: float = 1.0) -> void:
	const SIDES := 12
	for i: int in range(SIDES):
		var a := TAU * i / SIDES
		var b := TAU * (i + 1) / SIDES
		var x := Vector3(cos(a) * radius, 0, sin(a) * radius)
		var z := Vector3(cos(b) * radius, 0, sin(b) * radius)
		var up := Vector3.UP * height * 0.5
		_triangle(group, at + x - up, at + z - up, at + x * top_ratio + up, color)
		_triangle(group, at + z - up, at + z * top_ratio + up, at + x * top_ratio + up, color)
		_triangle(group, at + x * top_ratio + up, at + z * top_ratio + up, at + up, color.lightened(0.04))
		_triangle(group, at + z - up, at + x - up, at - up, color)

func _triangle(group: String, a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	var surface := _batch(group)
	var normal := (c - a).cross(b - a).normalized()
	for point: Vector3 in [a, b, c]:
		surface.set_color(tint)
		surface.set_normal(normal)
		surface.add_vertex(point)
