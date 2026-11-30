@tool
extends Node3D
## Newly authored, simplified fleet-archive props. The coordinates describe
## artistic mesh placement only. No gameplay or functional internals.
@export var variant: String
var train_axis: Node3D
var elevation_axis: Node3D
var visible_tips: Array[Marker3D] = []
var light := StandardMaterial3D.new()
var steel := StandardMaterial3D.new()
var dark := StandardMaterial3D.new()

func _ready() -> void:
	light.albedo_color = Color("697782")
	steel.albedo_color = Color("505d66")
	dark.albedo_color = Color("313b42")
	set_meta("weapon_exterior_id",variant)
	train_axis = _group(self, "Traverse")
	elevation_axis = _group(train_axis, "Elevation")
	if variant == "us_40mm_bofors_twin_mk1":
		_bofors_twin()
	elif variant == "jp_type98_100mm_twin_enclosed":
		_type98_twin()
	elif variant == "jp_type10_carrier_twin_open":
		_carrier_type10(false)
	elif variant == "jp_type10_carrier_twin_hood":
		_carrier_type10(true)
	elif variant == "us_carrier_5in38_pedestal":
		_us_carrier_pedestal(false)
	elif variant == "us_carrier_5in25_pedestal":
		_us_carrier_pedestal(true)
	elif variant == "jp_carrier_203mm_canvas_casemate":
		_carrier_canvas_insert()
	elif variant == "jp_kaga_203mm_rebuilt":
		_kaga_casemate_exterior()
	elif variant == "jp_nagato_410mm_rebuilt":
		_nagato_twin_exterior()
	elif variant == "jp_nagato_140mm_rebuilt":
		_nagato_waist_exterior()

func _group(parent: Node3D, tag: String) -> Node3D:
	var result := Node3D.new()
	result.name = tag
	parent.add_child(result)
	return result

func _part(parent: Node3D, mesh: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = at
	piece.material_override = surface
	parent.add_child(piece)
	return piece

func _box(parent: Node3D, at: Vector3, dims: Vector3, surface: Material) -> void:
	var shape := BoxMesh.new()
	shape.size = dims
	_part(parent,shape,at,surface)

func _round(parent: Node3D, at: Vector3, radius: float, height: float, surface: Material, taper: float = 1.) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.radial_segments = 16
	shape.height = height
	shape.bottom_radius = radius
	shape.top_radius = radius*taper
	return _part(parent,shape,at,surface)

func _rod(parent: Node3D, a: Vector3, b: Vector3, radius: float, surface: Material, taper: float = 1.0) -> void:
	var piece := _round(parent,(a+b)*.5,radius,a.distance_to(b),surface,taper)
	piece.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func _tip(at: Vector3) -> void:
	var marker := Marker3D.new()
	elevation_axis.add_child(marker)
	marker.position = at
	visible_tips.append(marker)

func _bofors_twin() -> void:
	# Scaled match to the model maker's visible base, deck rail and two silhouettes.
	_round(self,Vector3(0,.06,0),1.10,.12,steel)
	_round(train_axis,Vector3(0,.30,.10),1.04,.39,light)
	_round(train_axis,Vector3(0,.55,.25),1.11,.14,steel)
	_box(train_axis,Vector3(0,.78,-.23),Vector3(.93,.58,.63),light)
	var rail_base: Array[Vector3] = [
		Vector3(-1.02,.62,-.10),Vector3(-.99,.62,.81),Vector3(-.58,.62,1.10),
		Vector3(.58,.62,1.10),Vector3(.99,.62,.81),Vector3(1.02,.62,-.10)]
	for i: int in range(rail_base.size()):
		_rod(train_axis,rail_base[i],rail_base[i]+Vector3.UP*.52,.030,light)
		if i>0:
			_rod(train_axis,rail_base[i-1]+Vector3.UP*.52,rail_base[i]+Vector3.UP*.52,.031,light)
	for sign_: float in [-1.,1.]:
		_box(train_axis,Vector3(sign_*.74,.77,.42),Vector3(.40,.13,.40),dark)
		_rod(train_axis,Vector3(sign_*.74,.62,.43),Vector3(sign_*.74,.75,.43),.063,steel)
	elevation_axis.position = Vector3(0,1.02,-.06)
	for x: float in [-.27,.27]:
		_box(elevation_axis,Vector3(x,.024,.36),Vector3(.27,.29,.75),steel)
		_rod(elevation_axis,Vector3(x,0,0),Vector3(x,0,-.66),.113,light,.8)
		_rod(elevation_axis,Vector3(x,0,-.66),Vector3(x,0,-2.12),.082,steel,.57)
		_tip(Vector3(x,0,-2.12))

func _type98_twin() -> void:
	# Exterior game silhouette from Harutsuki's published side photo and
	# comparison with the Akizuki class deck photographs.
	_round(self,Vector3(0,.10,0),1.83,.20,steel)
	var low := PackedVector2Array([Vector2(-1.55,-2.0),Vector2(1.55,-2.0),
		Vector2(1.82,-1.55),Vector2(1.82,1.56),Vector2(1.44,1.89),
		Vector2(-1.44,1.89),Vector2(-1.82,1.56),Vector2(-1.82,-1.55)])
	var mid := PackedVector2Array([Vector2(-1.44,-1.69),Vector2(1.44,-1.69),
		Vector2(1.75,-1.40),Vector2(1.75,1.53),Vector2(1.39,1.84),
		Vector2(-1.39,1.84),Vector2(-1.75,1.53),Vector2(-1.75,-1.40)])
	var high := PackedVector2Array([Vector2(-.86,-.31),Vector2(.86,-.31),
		Vector2(1.18,-.15),Vector2(1.18,.86),Vector2(.87,1.06),
		Vector2(-.87,1.06),Vector2(-1.18,.86),Vector2(-1.18,-.15)])
	var rings: Array[PackedVector2Array] = [low,mid,high]
	var heights: Array[float] = [.18,1.60,2.30]
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j: int in range(rings.size()-1):
		for i: int in range(low.size()):
			var a := _point(rings[j][i],heights[j])
			var b := _point(rings[j][(i+1)%low.size()],heights[j])
			var c := _point(rings[j+1][i],heights[j+1])
			var d := _point(rings[j+1][(i+1)%low.size()],heights[j+1])
			_triangle(skin,a,b,c,Vector3(0,1.05,0))
			_triangle(skin,b,d,c,Vector3(0,1.05,0))
	for i: int in range(high.size()):
		_triangle(skin,Vector3(0,2.30,.30),_point(high[i],2.30),_point(high[(i+1)%high.size()],2.30),Vector3(0,1.05,0))
	_part(train_axis,skin.commit(),Vector3.ZERO,light)
	for side: float in [-1.,1.]:
		for z: float in [-1.02,.08,1.20]:
			var port := _round(train_axis,Vector3(side*1.786,1.31,z),.109,.04,dark)
			port.rotation.z = PI*.5
		_box(train_axis,Vector3(side*1.64,1.72,1.10),Vector3(.26,.33,.21),steel)
	elevation_axis.position = Vector3(0,1.32,-1.62)
	for x: float in [-.43,.43]:
		_box(train_axis,Vector3(x,1.37,-1.75),Vector3(.33,.54,.11),dark)
		_rod(elevation_axis,Vector3(x,0,0),Vector3(x,0,-.62),.123,steel,.81)
		_rod(elevation_axis,Vector3(x,0,-.62),Vector3(x,0,-4.18),.099,light,.63)
		_tip(Vector3(x,0,-4.18))

func _point(at: Vector2, y: float) -> Vector3:
	return Vector3(at.x,y,at.y)

func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, center: Vector3) -> void:
	var normal := (c-a).cross(b-a).normalized()
	var reverse: bool = normal.dot((a+b+c)/3.0-center)<0.0
	for point: Vector3 in ([a,c,b] if reverse else [a,b,c]):
		surface.set_normal(-normal if reverse else normal)
		surface.add_vertex(point)

func _carrier_type10(shrouded: bool) -> void:
	# Readable external envelope from the scale model; no ship platform.
	_round(self,Vector3(0,.07,0),.96,.14,steel)
	_round(train_axis,Vector3(0,.23,0),1.12,.19,light)
	if shrouded:
		_smoke_hood()
		for side: float in [-1.,1.]:
			_box(train_axis,Vector3(side*.86,.89,.34),Vector3(.07,.27,.40),steel)
	else:
		_round(train_axis,Vector3(0,.55,.18),.59,.48,steel,.73)
		for side: float in [-1.,1.]:
			_rod(train_axis,Vector3(side*.68,.30,.37),Vector3(side*.35,1.04,.18),.115,light)
			_box(train_axis,Vector3(side*.57,.46,.45),Vector3(.29,.29,.62),steel)
	elevation_axis.position = Vector3(0,1.06,-.21)
	for x: float in [-.29,.29]:
		_box(elevation_axis,Vector3(x,0,.25),Vector3(.34,.32,.75),light)
		_rod(elevation_axis,Vector3(x,0,.01),Vector3(x,0,-.52),.152,steel,.84)
		_rod(elevation_axis,Vector3(x,0,-.52),Vector3(x,0,-2.43),.117,light,.63)
		_tip(Vector3(x,0,-2.43))

func _smoke_hood() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Stepped, open-front shell: the silhouette has a round back and low lip.
	var previous: Array[Vector3] = []
	for i: int in range(19):
		var angle: float = lerpf(.78,TAU-.78,float(i)/18.)
		var x: float = sin(angle)
		var z: float = -cos(angle)
		var ring: Array[Vector3] = [Vector3(x*1.12,.34,z*1.12),Vector3(x*1.09,.89,z*1.09),
			Vector3(x*.80,1.24,z*.83),Vector3(x*.69,1.21,z*.73),
			Vector3(x*.98,.76,z*.98),Vector3(x*1.02,.34,z*1.02)]
		if not previous.is_empty():
			for j: int in range(ring.size()-1):
				# Model both sides of the curved ribbon for close inspection.
				var a: Vector3 = previous[j]
				var b: Vector3 = ring[j]
				var c: Vector3 = ring[j+1]
				var d: Vector3 = previous[j+1]
				var normal: Vector3 = (c-a).cross(b-a).normalized()
				for point: Vector3 in [a,b,c,a,c,d]:
					surface.set_normal(normal)
					surface.add_vertex(point)
		previous = ring
	var mat := light.duplicate() as StandardMaterial3D
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_part(train_axis,surface.commit(),Vector3.ZERO,mat)
	_box(train_axis,Vector3(0,1.15,.44),Vector3(1.26,.17,.64),light)

func _us_carrier_pedestal(short_tube: bool) -> void:
	# Distinguish early open carrier pieces from squared, enclosed deck mounts.
	_round(self,Vector3(0,.065,0),.75,.13,steel)
	_round(train_axis,Vector3(0,.44,.08),.49,.67,light,.66)
	_round(train_axis,Vector3(0,.81,.08),.37,.20,steel)
	for side: float in [-1.,1.]:
		_box(train_axis,Vector3(side*.51,.82,.10),Vector3(.20,.53,.64),light)
		_rod(train_axis,Vector3(side*.53,.31,.48),Vector3(side*.54,.71,.39),.07,steel)
		if not short_tube:
			_box(train_axis,Vector3(side*.53,1.10,-.15),Vector3(.24,.37,.13),steel)
			_box(train_axis,Vector3(side*.44,.74,.68),Vector3(.35,.20,.37),dark)
	elevation_axis.position = Vector3(0,1.04,-.20)
	_box(elevation_axis,Vector3(0,0,.54),Vector3(.51,.43,1.04),light)
	_rod(elevation_axis,Vector3(0,0,.15),Vector3(0,0,-.56),.179,steel,.82)
	if not short_tube:
		_round(train_axis,Vector3(0,.23,.53),1.06,.21,steel).scale.z = 1.45
		_box(train_axis,Vector3(.43,.69,.73),Vector3(.18,.70,.66),light)
		for z: float in [.50,.73,.96]:
			var panel := _round(train_axis,Vector3(.54,.75,z),.085,.036,dark)
			panel.rotation.z = PI*.5
		for z: float in [-.64,-.35]:
			_rod(train_axis,Vector3(-.72,.35,z),Vector3(-.72,.95,z),.038,light)
		_rod(train_axis,Vector3(-.72,.95,-.68),Vector3(-.72,.95,-.23),.038,light)
		_box(elevation_axis,Vector3(0,.14,.76),Vector3(.58,.31,.76),steel)
	var length: float = -1.89 if short_tube else -2.82
	_rod(elevation_axis,Vector3(0,0,-.56),Vector3(0,0,length),.126,light,.60)
	_tip(Vector3(0,0,length))

func _carrier_canvas_insert() -> void:
	# The hull and external embrasure remain part of the host ship art.
	_round(self,Vector3(0,.058,0),.69,.116,steel)
	_round(train_axis,Vector3(0,.55,0),.65,.94,light)
	_round(train_axis,Vector3(0,1.045,0),.66,.09,steel)
	for side: float in [-1.,1.]:
		_box(train_axis,Vector3(side*.46,.57,-.40),Vector3(.13,.49,.12),dark)
	elevation_axis.position = Vector3(0,.58,-.46)
	var canvas := _round(elevation_axis,Vector3(0,0,-.28),.35,.58,steel,.47)
	canvas.rotation.x = -PI*.5
	canvas.scale.x = .91
	_rod(elevation_axis,Vector3(0,0,-.52),Vector3(0,0,-2.74),.104,light,.77)
	_tip(Vector3(0,0,-2.74))

func _kaga_casemate_exterior() -> void:
	# Stylized display insert from the Fujimi finished model's stern quarter.
	# Only visible silhouettes: domed cover, its narrow opening and the short
	# transition into the silhouette. None of these meshes are hull structure.
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[Vector3] = [
		Vector3(.00, .41, .34), Vector3(.085, .50, .38), Vector3(.16, .50, .39),
		Vector3(.62, .48, .38), Vector3(.72, .445, .35), Vector3(.84, .36, .29),
		Vector3(.92, .24, .20), Vector3(.976, .11, .095), Vector3(.99, .001, .001)]
	const SLICES: int = 60
	for row: int in range(rings.size() - 1):
		var lo: Vector3 = rings[row]
		var hi: Vector3 = rings[row + 1]
		for i: int in range(SLICES):
			# The narrow slot at the front does not cut through the roof or sill.
			if row == 2 and (i < 4 or i >= SLICES - 4):
				continue
			var a: float = TAU * float(i) / SLICES
			var b: float = TAU * float(i + 1) / SLICES
			_kaga_skin_point(skin, lo, a, row)
			_kaga_skin_point(skin, lo, b, row)
			_kaga_skin_point(skin, hi, a, row + 1)
			_kaga_skin_point(skin, hi, a, row + 1)
			_kaga_skin_point(skin, lo, b, row)
			_kaga_skin_point(skin, hi, b, row + 1)
	var fascia := light.duplicate() as StandardMaterial3D
	fascia.cull_mode = BaseMaterial3D.CULL_DISABLED
	_part(self, skin.commit(), Vector3.ZERO, fascia).name = "RecessedFascia"
	_round(self, Vector3(0, .015, .02), .42, .03, steel).scale.z = .83
	# A shaded solid backdrop reads as an exterior recess at exhibition scale.
	var backing := _round(self, Vector3(0, .395, .02), .36, .51, dark)
	backing.scale.z = .76
	backing.name = "DarkRecess"
	elevation_axis.position = Vector3(0, .405, -.33)
	var cuff := _round(elevation_axis, Vector3(0, 0, -.105), .132, .25, steel, .69)
	cuff.rotation.x = -PI * .5
	cuff.name = "ExteriorCollar"
	_rod(elevation_axis, Vector3(0, 0, -.13), Vector3(0, 0, -1.68), .095, light, .62)
	_tip(Vector3(0, 0, -1.68))

func _kaga_skin_point(surface: SurfaceTool, ring: Vector3, angle: float, row: int) -> void:
	var rise: float = clampf(float(row - 3) * .34, -.32, 1.7)
	surface.set_normal(Vector3(sin(angle), rise, -cos(angle)).normalized())
	surface.add_vertex(Vector3(sin(angle) * ring.y, ring.x, .015 - cos(angle) * ring.z))

func _nagato_twin_exterior() -> void:
	# Late Nagato display envelope: broad shoulder, sloped brow and clipped
	# after corners. Proportions are visual, not a mechanical reconstruction.
	var foot := PackedVector2Array([
		Vector2(-1.21,-1.39), Vector2(1.21,-1.39), Vector2(1.55,-.99),
		Vector2(1.64,-.32), Vector2(1.60,1.04), Vector2(1.22,1.39),
		Vector2(-1.22,1.39), Vector2(-1.60,1.04), Vector2(-1.64,-.32), Vector2(-1.55,-.99)])
	var shoulder := PackedVector2Array([
		Vector2(-1.12,-1.43), Vector2(1.12,-1.43), Vector2(1.48,-1.01),
		Vector2(1.54,-.28), Vector2(1.51,1.04), Vector2(1.18,1.35),
		Vector2(-1.18,1.35), Vector2(-1.51,1.04), Vector2(-1.54,-.28), Vector2(-1.48,-1.01)])
	var roof := PackedVector2Array([
		Vector2(-.99,-.79), Vector2(.99,-.79), Vector2(1.29,-.60),
		Vector2(1.42,-.22), Vector2(1.39,.99), Vector2(1.12,1.22),
		Vector2(-1.12,1.22), Vector2(-1.39,.99), Vector2(-1.42,-.22), Vector2(-1.29,-.60)])
	_round(self,Vector3(0,.082,0),1.42,.164,steel)
	_round(train_axis,Vector3(0,.191,0),1.33,.07,light)
	_nagato_shell(train_axis, [foot, shoulder, roof], [.21,.77,1.22], "SlopedTurretShell")
	# Rear roof plate and understated exterior panelling are an art treatment.
	_box(train_axis, Vector3(0,1.255,.76), Vector3(1.91,.07,.65), steel)
	for side: float in [-1.0, 1.0]:
		_box(train_axis, Vector3(side*1.555,.57,.35), Vector3(.085,.35,.57), steel)
		_box(train_axis, Vector3(side*.80,.58,1.379), Vector3(.44,.37,.052), steel)
	elevation_axis.position = Vector3(0,.76,-1.28)
	_nagato_tubes([-.48,.48], .25, .117, -3.88)

func _nagato_waist_exterior() -> void:
	# Low, broad insert under the deck edge, intentionally unlike Kaga's
	# tall domed cover. Surrounding hull remains owned by the eventual host.
	_round(self,Vector3(0,.029,.035),.48,.058,steel).scale.z = .82
	var hood := _round(train_axis,Vector3(0,.182,.032),.48,.270,light,.95)
	hood.name = "WaistShell"
	hood.scale.z = .82
	_round(train_axis,Vector3(0,.363,.032),.456,.114,light,.85).scale.z = .82
	_round(train_axis,Vector3(0,.435,.032),.3876,.03,light,.97).scale.z = .82
	_box(train_axis,Vector3(0,.238,-.333),Vector3(.35,.195,.043),dark)
	elevation_axis.position = Vector3(0,.24,-.34)
	_nagato_tubes([0.0], .108, .053, -1.34)

func _nagato_shell(parent: Node3D, outlines: Array[PackedVector2Array], heights: Array[float], tag: String) -> void:
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides: int = outlines[0].size()
	var inside := Vector3(0, (heights[0]+heights[-1])*.5, 0)
	for level: int in range(outlines.size()-1):
		for i: int in range(sides):
			var k := (i+1)%sides
			var a := _point(outlines[level][i],heights[level])
			var b := _point(outlines[level][k],heights[level])
			var c := _point(outlines[level+1][i],heights[level+1])
			var d := _point(outlines[level+1][k],heights[level+1])
			var n := (c-a).cross(b-a) + (c-b).cross(d-b)
			var reverse: bool = n.dot((a+b+c+d)*.25-inside) < 0.0
			n = (-n if reverse else n).normalized()
			for v: Vector3 in ([a,c,b,b,c,d] if reverse else [a,b,c,b,d,c]):
				skin.set_normal(n)
				skin.add_vertex(v)
	for i: int in range(sides):
		var k := (i+1)%sides
		for level: int in [0,outlines.size()-1]:
			_triangle(skin,Vector3(0,heights[level],0),_point(outlines[level][i],heights[level]),
				_point(outlines[level][k],heights[level]),inside)
	_part(parent,skin.commit(),Vector3.ZERO,light).name = tag

func _nagato_tubes(offsets: Array[float], fabric: float, tube: float, end: float) -> void:
	var canvas := light.duplicate() as StandardMaterial3D
	canvas.albedo_color = Color("9d9d97")
	for x: float in offsets:
		var cover := SphereMesh.new()
		cover.radius = fabric
		cover.height = fabric*2.
		var hood := _part(elevation_axis,cover,Vector3(x,0,-fabric*.58),canvas)
		hood.scale = Vector3(.87,.82,1.36)
		_rod(elevation_axis,Vector3(x,0,-fabric*.8),Vector3(x,0,end*.35),tube*1.34,steel,.78)
		_rod(elevation_axis,Vector3(x,0,end*.35),Vector3(x,0,end),tube,light,.68)
		_tip(Vector3(x,0,end))
