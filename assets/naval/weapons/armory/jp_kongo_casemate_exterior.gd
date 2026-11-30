@tool
extends "res://assets/naval/weapons/armory/stylized_mount.gd"
## Stylized standalone display only. Model photographs inform the outer
## silhouette; all proportions here are artistic, not construction data.


func _ready() -> void:
	super._ready()
	_drum(self, "LowDisplayFoot", .061, .63, .122, steel, .93)
	_drum(train_axis, "LowerSkirt", .184, .62, .166, light, .93)
	_drum(train_axis, "RoundedUpperShield", .477, .59, .449, light, .93)
	_box(train_axis, Vector3(0., .487, -.565), Vector3(.49, .285, .09), dark)
	for side: float in [-1., 1.]:
		_box(train_axis, Vector3(side * .281, .479, -.494), Vector3(.062, .22, .12), steel)
	elevation_axis.position = Vector3(0., .486, -.53)
	_canvas()
	_rod(elevation_axis, Vector3(0., 0., -.36), Vector3(0., 0., -1.98), .113, light, .66)
	_tip(Vector3(0., 0., -1.98))


func _drum(host: Node3D, tag: String, y: float, radius: float, thick: float,
		mat: Material, taper: float) -> void:
	var piece: MeshInstance3D = _round(host, Vector3(0., y, 0.), radius, thick, mat, taper)
	(piece.mesh as CylinderMesh).radial_segments = 48
	piece.scale.z = 1.05
	piece.name = tag


func _canvas() -> void:
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color("a2a296")
	cloth.roughness = 1.
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profiles: Array[Vector3] = [
		Vector3(.064, .231, .205), Vector3(-.04, .257, .219),
		Vector3(-.12, .229, .193), Vector3(-.195, .243, .193),
		Vector3(-.279, .174, .161), Vector3(-.315, .181, .166),
		Vector3(-.409, .131, .119), Vector3(-.44, .092, .082)]
	const SLICES := 36
	for r: int in range(profiles.size() - 1):
		for i: int in range(SLICES):
			var a: float = TAU * float(i) / SLICES
			var b: float = TAU * float(i + 1) / SLICES
			_canvas_vertex(skin, profiles[r], a, r)
			_canvas_vertex(skin, profiles[r], b, r)
			_canvas_vertex(skin, profiles[r + 1], a, r + 1)
			_canvas_vertex(skin, profiles[r], b, r)
			_canvas_vertex(skin, profiles[r + 1], b, r + 1)
			_canvas_vertex(skin, profiles[r + 1], a, r + 1)
	skin.generate_normals()
	_part(elevation_axis, skin.commit(), Vector3.ZERO, cloth).name = "CanvasOuterSilhouette"


func _canvas_vertex(mesh: SurfaceTool, profile: Vector3, angle: float, ring: int) -> void:
	var x: float = cos(angle)
	var y: float = sin(angle)
	var fold: float = 1. + .048 * cos(5. * angle + .61 * float(ring))
	mesh.add_vertex(Vector3(x * profile.y * fold, y * profile.z * fold, profile.x))
