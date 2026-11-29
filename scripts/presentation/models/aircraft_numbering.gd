extends RefCounted
## Presentation-only markings, independent of paint, display names, and simulation.
## Allocation belongs to one battle view; a retired identity keeps its reservation.

const DIGITS := [
	"111101101101111", "010110010010111", "111001111100111", "111001111001111",
	"101101111001001", "111100111001111", "111100111101111", "111001010010010",
	"111101111101111", "111101111001111"
]
# First entry is the skin name (or a stable longest-skin fallback for batched bodies).
# Coordinates are skin-local centres of the stencilled panel; metres, not texture UVs.
const PANELS := {
	"tbm1c": ["Fuselage", -4.2, .38, .38, false],
	"b6n2": ["Fuselage", 3.95, .26, .30, false],
	"a6m2": ["Fuselage", 2.55, 1.79, .27, true],
	"b24d": ["Fuselage", -6.14, .21, .47, false],
	"ki21": ["Fuselage", 4.2, .19, .39, false],
	"p38j": ["NoseAndPod", -2.25, .16, .30, false],
	"jpnew_ki43_ii": ["ClosedFuselageLoft", 2.58, .315, .21, false],
	"jpnew_ki61_i": ["ClosedFuselageLoft", 2.43, .33, .26, false],
	"jpnew_d3a1": ["AirframeSkin", 3.36, .26, .27, false],
	"jpnew_b5n2": ["AirframeSkin", 4.06, .26, .28, false],
	"jpnew_ki84_ia": ["DeepHeavyweightRadialBody", 2.43, .35, .29, false],
	"fm2": ["FuselageSkin", -2.28, .32, .32, false],
	"p51d": ["TaperedMetalShell", -2.52, .18, .32, true],
	"b29": ["AluminumShell", -8.2, .51, .54, true],
	"pby5a": ["SteppedBoatSkin", -5.8, .06, .47, false],
	"f4u1a": ["MetalSkin", 0.035, .34, .46, false],
	"us_f6f5_1944": ["Wide Grumman fuselage", -2.55, 2.53, .37, false],
	"jp_a6m5a_1944": ["Fuselage", 2.65, 1.76, .27, false],
	"jp_d4y2_model12_1944_10": ["ContinuousSkin", 1.95, -.035, .30, false],
	"jp_g4m1_1942_07": ["", -7.00, .37, .56, false],
	"us_b25j_1944_07": ["", -5.0, .03, .46, true],
	"us_sb2c4_1944": ["Curtiss semi-monocoque fuselage with bomb-bay aperture", -3.42, 2.40, .35, false],
}

var reservations: Dictionary = {}
var _next: int = 1

func allocate(identity: String) -> String:
	assert(not identity.is_empty())
	if not reservations.has(identity):
		reservations[identity] = "%02d" % _next
		_next += 1
	return reservations[identity]

static func apply(model: Node3D, definition_id: String, number: String) -> bool:
	if str(model.get_meta("airframe_number", "")) == number and model.has_meta("airframe_number"):
		return true
	for old: Node in model.find_children("DynamicAirframeNumber*", "MeshInstance3D", true, false):
		old.free()
	model.remove_meta("airframe_number")
	if number.is_empty(): return true
	if not number.is_valid_int() or number.begins_with("-") or number.begins_with("+") or not PANELS.has(definition_id):
		return false
	var panel: Array = PANELS[definition_id]
	var skin: MeshInstance3D
	var best: float = 0.
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if part.mesh == null: continue
		var box: AABB = part.get_aabb()
		if not str(panel[0]).is_empty() and str(part.name) != panel[0]: continue
		if box.position.z > float(panel[1]) or box.end.z < float(panel[1]): continue
		if box.position.x >= -.15 or box.end.x <= .15 or box.size.z <= best or box.size.x > 3.6: continue
		skin = part
		best = box.size.z
	if skin == null: return false

	var height: float = float(panel[3])
	# Three-plus-digit numbers shrink to stay in the same painted panel.
	var cell: float = height * minf(1.0, 2.0/number.length()) / 5.0
	var half_width: float = (4.0*number.length()-1.0)*cell*.5
	var center := Vector2(float(panel[1]), float(panel[2]))
	var vertices: PackedVector3Array = skin.mesh.get_faces()
	var triangles := PackedVector3Array()
	for i: int in range(0, vertices.size()-2, 3):
		var a: Vector3 = vertices[i]
		var b: Vector3 = vertices[i+1]
		var c: Vector3 = vertices[i+2]
		if minf(a.z,minf(b.z,c.z)) > center.x+half_width or maxf(a.z,maxf(b.z,c.z)) < center.x-half_width: continue
		if minf(a.y,minf(b.y,c.y)) > center.y+height*.5 or maxf(a.y,maxf(b.y,c.y)) < center.y-height*.5: continue
		triangles.append(a); triangles.append(b); triangles.append(c)
	if triangles.is_empty(): return false

	var material := StandardMaterial3D.new()
	material.albedo_color = Color("293039") if panel[4] else Color("e9e6d8")
	material.roughness = .90
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var layers: Array[ArrayMesh] = []
	for side: float in [-1.,1.]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cache: Dictionary = {}
		for j: int in number.length():
			var grid: String = DIGITS[int(number[j])]
			for v: int in 5:
				for u: int in 3:
					if grid[v*3+u] != "1": continue
					var x: int = (j*4+u)*3
					var y: int = v*3
					# Tessellate over the loft so letters do not bridge the curved skin.
					for dx: int in 3:
						for dy: int in 3:
							var key := Vector2i(x+dx,y+dy)
							var points := PackedVector3Array()
							for d: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
								var k: Vector2i = key+d
								if not cache.has(k):
									var at := center+Vector2(-side*(float(k.x)*cell/3.0-half_width), (2.5-float(k.y)/3.0)*cell)
									cache[k] = _surface_point(triangles,at,side)
								var p: Variant = cache[k]
								if p == null: return false
								points.append(p)
							for index: int in [0,1,2,0,2,3]:
								st.set_normal(Vector3(side,0,0))
								st.add_vertex(points[index])
		layers.append(st.commit())
	for i: int in layers.size():
		var imprint := MeshInstance3D.new()
		imprint.name = "DynamicAirframeNumber" + ("Port" if i == 0 else "Starboard")
		imprint.set_meta("airframe_number", number)
		imprint.mesh = layers[i]
		imprint.material_override = material
		imprint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		skin.add_child(imprint)
	model.set_meta("airframe_number", number)
	return true

static func _surface_point(triangles: PackedVector3Array, at: Vector2, side: float) -> Variant:
	var hit: Variant = null
	var best: float = -INF
	for i: int in range(0,triangles.size(),3):
		var a: Vector3 = triangles[i]
		var b: Vector3 = triangles[i+1]
		var c: Vector3 = triangles[i+2]
		if a.x*side < 0. and b.x*side < 0. and c.x*side < 0.: continue
		var found: Variant = Geometry3D.ray_intersects_triangle(Vector3(side*4.0,at.y,at.x),Vector3(-side,0,0),a,b,c)
		if found != null and found.x*side > best:
			best = found.x*side
			hit = found+Vector3(side*.018,0,0)
	return hit
