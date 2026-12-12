extends "res://aircraft/visual_study/airframe_geometry.gd"
const PALETTE := preload("res://scripts/presentation/models/national_paint.gd")
## B6N2 Model 12 exterior for the game model viewer, -Z forward.

const DETAIL: Script = preload("res://aircraft/d4y2/geometry.gd")
const HALF_SPAN_M: float = 7.45
const HALF_LENGTH_M: float = 5.4325

var _skin: StandardMaterial3D
var _trim: StandardMaterial3D
var _glass: StandardMaterial3D
var _dark: StandardMaterial3D


func _ready() -> void:
	_skin = _paint(Color.WHITE, true)
	_skin.roughness = .76
	_skin.metallic = .10
	_trim = _paint(PALETTE.JP.frame)
	_glass = _paint(Color("435962"))
	_glass.roughness = 0.28
	_dark = _paint(Color("272f2d"))
	_build_fuselage()
	_build_wings()
	_build_tail()
	_build_canopy()
	_build_nose()
	_build_exterior_details()


func _build_fuselage() -> void:
	# Exterior visual contours sampled coarsely from the silhouette, not airframe stations.
	var outline: Array[Vector4] = [
		Vector4(-4.39, 0.02, 0.768, 0.73), Vector4(-3.74, 0.02, 0.77, 0.75),
		Vector4(-2.94, 0.03, 0.77, 0.79), Vector4(-1.98, 0.02, 0.77, 0.81),
		Vector4(-0.72, 0.03, 0.75, 0.80), Vector4(0.48, 0.05, 0.70, 0.77),
		Vector4(1.40, 0.12, 0.60, 0.69), Vector4(2.47, 0.18, 0.49, 0.58),
		Vector4(3.47, 0.26, 0.36, 0.47), Vector4(4.23, 0.30, 0.26, 0.35),
		Vector4(5.03, 0.32, 0.15, 0.25), Vector4(5.39, 0.32, 0.045, 0.12),
	]
	_loft("Fuselage", _body_rings(outline), _skin)


func _build_wings() -> void:
	var plan: Array[Vector4] = [
		Vector4(0.40, -2.93, 0.59, 0.235), Vector4(0.78, -2.90, 0.51, 0.22),
		Vector4(2.0, -2.81, 0.28, 0.19), Vector4(3.57, -2.71, 0.27, 0.166),
		Vector4(5.10, -2.52, -0.21, 0.127), Vector4(6.26, -2.40, -0.57, 0.092),
		Vector4(7.00, -2.34, -0.98, 0.060), Vector4(7.27, -2.20, -1.23, 0.041),
		Vector4(7.40, -2.02, -1.48, 0.027), Vector4(HALF_SPAN_M, -1.83, -1.71, 0.012),
	]
	for side: float in [-1.0, 1.0]:
		_loft("Wing L" if side < 0.0 else "Wing R", _span_rings(plan, side, -0.38, 0.102), _skin)


func _build_tail() -> void:
	var plan: Array[Vector4] = [
		Vector4(0.07, 3.78, 5.38, 0.085), Vector4(0.60, 3.82, 5.36, 0.075),
		Vector4(1.73, 4.10, 5.21, 0.061), Vector4(2.49, 4.28, 5.08, 0.040),
		Vector4(2.76, 4.43, 4.95, 0.025), Vector4(2.85, 4.58, 4.76, 0.010),
	]
	for side: float in [-1.0, 1.0]:
		_loft("Stabilizer L" if side < 0.0 else "Stabilizer R", _span_rings(plan, side, 0.42, 0.015), _skin)
	# Rounded top and visibly forward-raked trailing profile.
	var fin: Array[Vector4] = [
		Vector4(0.33, 3.23, HALF_LENGTH_M, 0.115), Vector4(0.66, 3.72, 5.39, 0.108),
		Vector4(1.00, 3.91, 5.31, 0.09), Vector4(1.59, 4.13, 5.17, 0.071),
		Vector4(1.94, 4.31, 5.00, 0.049), Vector4(2.10, 4.52, 4.78, 0.022),
	]
	var rings: Array[PackedVector3Array] = []
	for row: Vector4 in fin:
		var rim := PackedVector3Array()
		for step: int in range(SECTION_POINTS):
			var a: float = TAU * float(step) / SECTION_POINTS
			rim.append(Vector3(row.w * sin(a), row.x, lerpf(row.y, row.z, (1.0 + cos(a)) * 0.5)))
		rings.append(rim)
	_loft("Vertical fin", rings, _skin)


func _build_canopy() -> void:
	# One continuous low canopy with no aft spherical blister.
	var glass: Array[Vector4] = [
		Vector4(-2.73, 0.77, 0.28, 0.10), Vector4(-2.21, 0.86, 0.425, 0.32),
		Vector4(-1.89, 0.86, 0.45, 0.35), Vector4(-1.11, 0.83, 0.45, 0.35),
		Vector4(-0.29, 0.82, 0.423, 0.31), Vector4(0.41, 0.81, 0.414, 0.305),
		Vector4(0.96, 0.79, 0.38, 0.30), Vector4(1.24, 0.76, 0.33, 0.24),
		Vector4(1.49, 0.73, 0.25, 0.14), Vector4(1.66, 0.71, 0.065, 0.037),
	]
	_loft("Canopy glazing", _body_rings(glass), _glass)
	for index: int in [1, 2, 3, 4, 5, 6, 7]:
		var s: Vector4 = glass[index]
		var ribs: Array[Vector4] = [
			Vector4(s.x - 0.020, s.y, s.z + 0.012, s.w + 0.015),
			Vector4(s.x + 0.020, s.y, s.z + 0.012, s.w + 0.015),
		]
		_loft("Canopy bow %d" % index, _body_rings(ribs), _trim, false)


func _build_nose() -> void:
	var cowling: Array[Vector4] = [
		Vector4(-4.92, 0.02, 0.63, 0.61), Vector4(-4.87, 0.02, 0.67, 0.64),
		Vector4(-4.77, 0.02, 0.70, 0.65), Vector4(-4.60, 0.02, 0.75, 0.71),
		Vector4(-4.39, 0.02, 0.768, 0.73),
	]
	_loft("Dark cowling", _body_rings(cowling), _dark)
	var spinner: Array[Vector4] = [
		Vector4(-HALF_LENGTH_M, 0.02, 0.018, 0.018), Vector4(-5.35, 0.02, 0.095, 0.095),
		Vector4(-5.22, 0.02, 0.17, 0.17), Vector4(-5.04, 0.02, 0.225, 0.225),
		Vector4(-4.88, 0.02, 0.243, 0.243),
	]
	_loft("Spinner", _body_rings(spinner), _trim)
	for index: int in range(4):
		var pivot := Node3D.new()
		pivot.position = Vector3(0, 0.02, -5.06)
		pivot.rotation.z = 0.32 + float(index) * TAU / 4.0
		add_child(pivot)
		var shape: Array[Vector4] = [
			Vector4(0.15, -0.03, 0.05, 0.03), Vector4(0.51, -0.105, 0.09, 0.031),
			Vector4(1.24, -0.13, 0.11, 0.023), Vector4(1.54, -0.085, 0.085, 0.017),
			Vector4(1.68, -0.032, 0.044, 0.009),
		]
		var rings: Array[PackedVector3Array] = []
		for blade: Vector4 in shape:
			var rim := PackedVector3Array()
			for step: int in range(SECTION_POINTS):
				var a: float = TAU * float(step) / SECTION_POINTS
				rim.append(Vector3(lerpf(blade.y, blade.z, (1.0 + cos(a)) * 0.5), blade.x, blade.w * sin(a)))
			rings.append(rim)
		var piece := _loft("Propeller blade", rings, _dark)
		piece.reparent(pivot, false)


func _vertex(surface: SurfaceTool, point: Vector3) -> void:
	var u: float = smoothstep(-0.58, -0.22, point.y)
	surface.set_color(PALETTE.JP.underside.lerp(PALETTE.JP.top, u))
	surface.add_vertex(point)

func _build_exterior_details() -> void:
	var lamps: StandardMaterial3D = _paint(Color("8b3330"))
	var band: Material = _paint(PALETTE.JP.frame)
	DETAIL.rod(self, "Radio mast", Vector3(0,1.11,-.62), Vector3(0,1.54,-.49), .018, band, .012)
	for side: float in [-1.0, 1.0]:
		DETAIL.rod(self, "Canopy longitudinal frame", Vector3(side*.370,1.032,-2.01), Vector3(side*.337,.995,.90), .014, _trim)
		DETAIL.rod(self, "Short exhaust outlet", Vector3(side*.737,-.14,-4.00), Vector3(side*.763,-.166,-3.70), .039, _dark, .029)
		# Cambered wing insignia follows a sampled surface, not a flat billboard.
		var disc := SurfaceTool.new()
		disc.begin(Mesh.PRIMITIVE_TRIANGLES)
		var centre: Vector3 = _outer_wing_mark(Vector2(side*5.47,-1.34))
		for index: int in 32:
			var a: float = TAU * index / 32.
			var b: float = TAU * (index+1) / 32.
			var p: Vector2 = Vector2(side*5.47,-1.34)
			var q: Vector2 = p + Vector2(cos(a), sin(a)) * .56
			var r: Vector2 = p + Vector2(cos(b), sin(b)) * .56
			DETAIL.triangle(disc, centre, _outer_wing_mark(q), _outer_wing_mark(r), Vector3.UP)
		_mesh("Wing national marking", DETAIL.finish(disc), lamps)

func _outer_wing_mark(p: Vector2) -> Vector3:
	var x: float = absf(p.x)
	var mix: float = clampf((x-5.10)/(6.26-5.10),0.,1.)
	var a: float = lerpf(-2.52,-2.40,mix)
	var b: float = lerpf(-.21,-.57,mix)
	var fraction: float = clampf((p.y-a)/(b-a),0.,1.)
	var thickness: float = lerpf(.127,.092,mix)
	var surface: float = -.38 + .102*x + thickness * sqrt(maxf(0.,1. - pow(2.*fraction-1.,2.))) * (1.05-.30*fraction)
	return Vector3(p.x, surface + .016, p.y)
