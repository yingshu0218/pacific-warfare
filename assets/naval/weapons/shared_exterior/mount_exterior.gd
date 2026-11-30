@tool
extends Node3D
## Standalone nonfunctional exterior, authored facing local -Z. Its origin is
## the rotating pedestal at the deck seat. A ship owns the fixed platform,
## placement, cosmetics and state; each instance owns its visual joints.
const PROFILES := {
	"jp_type96_25mm_single_open": [1, 0., .94, .13, 1.27, .058],
	"jp_type96_25mm_twin_open": [2, .34, .86, .19, 1.26, .061],
	"jp_type93_13mm_twin_open": [2, .29, .75, .14, .99, .049],
	"jp_type96_25mm_triple_faceted": [3, .38, .90, .77, 1.09, .080],
	"jp_type94_46cm_triple": [3, 3.46625, 2.225, 4.234, 17.082, 0.708],
	"jp_type3_155mm_triple": [3, 1.70845, 1.50, 2.0648, 6.052, 0.34896],
	"jp_type89_127mm_twin_shielded": [2, 0.76, 1.25, 0.65, 3.80, 0.152],
	"jp_type89_127mm_twin_open": [2, 0.76, 1.25, 0.65, 3.80, 0.152],
	"jp_type96_25mm_triple_hooded": [3, 0.38, 0.90, 0.77, 1.09, 0.080],
	"jp_type96_25mm_triple_open": [3, 0.38, 0.78, 0.16, 1.42, 0.080],
}
@export var variant: String
var steel: StandardMaterial3D = material(Color("596169"))
var _steel_light: StandardMaterial3D = material(Color("646f75"))
var dark: StandardMaterial3D = material(Color("222a30"))
var train_axis: Node3D
var elevation_axis: Node3D
var visible_tips: Array[Marker3D] = []

func _ready() -> void:
	if train_axis == null:
		build_exterior()

func build_exterior() -> void:
	if train_axis != null:
		return
	if not PROFILES.has(variant):
		push_error("Unknown shared exterior: " + variant)
		return
	set_meta("weapon_exterior_id",variant)
	var spec: Array = PROFILES[variant]
	match variant:
		"jp_type94_46cm_triple":
			_main_housing()
		"jp_type3_155mm_triple":
			_secondary_housing()
		"jp_type89_127mm_twin_shielded":
			_enclosed_twin_shape()
		"jp_type89_127mm_twin_open":
			_open_twin_shape()
		"jp_type96_25mm_triple_hooded":
			_triple_round_hood()
		"jp_type96_25mm_triple_faceted":
			_light_housing(true)
		"jp_type96_25mm_single_open":
			_single_type96()
		"jp_type96_25mm_twin_open":
			_open_light_twin(false)
		"jp_type93_13mm_twin_open":
			_open_light_twin(true)
		"jp_type96_25mm_triple_open":
			_light_housing(false)
	var body: Array[Node] = get_children()
	train_axis = Node3D.new()
	train_axis.name = "Traverse"
	add_child(train_axis)
	for piece: Node in body:
		piece.reparent(train_axis,false)
	elevation_axis = Node3D.new()
	elevation_axis.name = "Elevation"
	train_axis.add_child(elevation_axis)
	elevation_axis.position = Vector3(0,float(spec[2]),-float(spec[3]))
	for i: int in range(int(spec[0])):
		var start := Vector3((i-(int(spec[0])-1)*0.5)*float(spec[1]),0,0)
		var length_: float = float(spec[4])
		var radius: float = float(spec[5])
		var mid := start + Vector3.FORWARD * length_ * 0.38
		var tip := start + Vector3.FORWARD * length_
		var first: int = get_child_count()
		if variant in ["jp_type96_25mm_single_open", "jp_type96_25mm_twin_open", "jp_type96_25mm_triple_open", "jp_type93_13mm_twin_open"]:
			_light_receiver(start, variant == "jp_type93_13mm_twin_open")
		tapered_rod(start,mid,radius,radius*0.6875)
		tapered_rod(mid,tip,radius*0.6875,radius*0.3625)
		rod(tip+Vector3.FORWARD*0.002,tip+Vector3.FORWARD*0.014,radius*0.29,dark)
		for piece: Node in get_children().slice(first):
			piece.reparent(elevation_axis,false)
		var endpoint := Marker3D.new()
		endpoint.name = "VisualTip%02d" % (i+1)
		endpoint.position = tip
		elevation_axis.add_child(endpoint)
		visible_tips.append(endpoint)

func material(color: Color) -> StandardMaterial3D:
	var result: StandardMaterial3D = StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.78
	return result

func mesh_part(mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.material_override = mat
	add_child(part)
	return part

func box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	return mesh_part(mesh, pos, mat)

func cylinder(pos: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.rings = 0
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	return mesh_part(mesh, pos, mat)

func rod(a: Vector3, b: Vector3, radius: float, mat: Material) -> void:
	var part: MeshInstance3D = cylinder((a+b)/2, radius, a.distance_to(b), mat)
	part.quaternion = Quaternion(Vector3.UP, (b-a).normalized())

func tapered_rod(a: Vector3, b: Vector3, base_radius: float, tip_radius: float) -> void:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.rings = 0
	mesh.bottom_radius = base_radius
	mesh.top_radius = tip_radius
	mesh.height = a.distance_to(b)
	mesh.radial_segments = 16
	var part: MeshInstance3D = mesh_part(mesh,(a+b)/2,steel)
	part.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func outward_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, center: Vector3) -> void:
	var normal: Vector3 = (c-a).cross(b-a).normalized()
	var reverse: bool = normal.dot((a+b+c)/3-center) < 0
	if reverse: normal = -normal
	for vertex: Vector3 in ([a,c,b] if reverse else [a,b,c]):
		surface.set_normal(normal)
		surface.add_vertex(vertex)

func section_loft(sections: Array[Array], center: Vector3) -> MeshInstance3D:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level: int in range(sections.size()-1):
		for index: int in range(sections[level].size()):
			var next: int = (index+1)%sections[level].size()
			outward_triangle(surface,sections[level][index],sections[level][next],sections[level+1][index],center)
			outward_triangle(surface,sections[level][next],sections[level+1][next],sections[level+1][index],center)
	for level: int in [0,sections.size()-1]:
		for index: int in range(1,sections[level].size()-1):
			outward_triangle(surface,sections[level][0],sections[level][index],sections[level][index+1],center)
	return mesh_part(surface.commit(),Vector3.ZERO,steel)

func _secondary_housing() -> void:
	var levels: Array[Array] = []
	# Authored game-art contours: narrower stepped shoulders and a shallow roof.
	var shapes: Array = [
		[0.65, 3.55, -3.27, 3.25, 0.64],
		[2.05, 3.38, -3.27, 3.18, 0.68],
		[3.14, 2.83, -2.74, 2.64, 0.72],
	]
	for row: Array in shapes:
		var y := float(row[0])
		var w := float(row[1])
		var front := float(row[2])
		var aft := float(row[3])
		var break_: float = w * float(row[4])
		levels.append([
			Vector3(-break_, y, front), Vector3(break_, y, front),
			Vector3(w, y, front + 0.74), Vector3(w, y, aft - 0.85),
			Vector3(break_, y, aft), Vector3(-break_, y, aft),
			Vector3(-w, y, aft - 0.85), Vector3(-w, y, front + 0.74)
		])
	section_loft(levels, Vector3(0, 1.8, 0))
	cylinder(Vector3(0, 0.37, 0), 3.20, 0.75, steel)
	for sign_: float in [-1.0, 1.0]:
		box(Vector3(sign_ * 3.30, 2.13, 1.48), Vector3(1.16, 0.81, 1.25), steel)
		box(Vector3(sign_ * 3.90, 2.20, 1.48), Vector3(0.037, 0.26, 0.47), dark)
		for rung: int in range(4):
			rod(Vector3(sign_ * 2.30, 1.20 + float(rung) * 0.35, 3.16 - float(rung) * 0.12), Vector3(sign_ * 1.89, 1.20 + float(rung) * 0.35, 3.16 - float(rung) * 0.12), 0.045, _steel_light)
	for lane: float in [-1.52, 0.0, 1.52]:
		box(Vector3(lane, 1.77, -3.284), Vector3(0.87, 0.76, 0.043), dark)
		box(Vector3(lane, 2.20, -3.284), Vector3(0.98, 0.12, 0.13), _steel_light)
	# Low gallery and thin transverse ledge distinguish the aft shoulders.
	for sign_: float in [-1.0, 1.0]:
		box(Vector3(sign_ * 2.32, 2.54, 2.38), Vector3(1.04, 0.10, 1.23), _steel_light)
		rod(Vector3(sign_ * 2.77, 2.68, 1.77), Vector3(sign_ * 2.77, 2.68, 2.92), 0.043, dark)
		rod(Vector3(sign_ * 2.77, 2.52, 2.63), Vector3(sign_ * 2.77, 2.70, 2.63), 0.043, dark)
	box(Vector3(0, 3.17, 0.91), Vector3(1.05, 0.13, 0.85), _steel_light)
	rod(Vector3(-1.67,3.17,-0.68),Vector3(1.67,3.17,-0.68),0.045,steel)

func _open_twin_shape() -> void:
	var floor_plate: MeshInstance3D = cylinder(Vector3(0, 0.12, 0.04), 1.53, 0.25, steel)
	(floor_plate.mesh as CylinderMesh).radial_segments = 10
	for sign_: float in [-1.0, 1.0]:
		var rim: MeshInstance3D = box(Vector3(sign_ * 1.30, 0.66, 0.52), Vector3(0.14, 0.94, 1.54), _steel_light)
		rim.rotation.y = sign_ * 0.25
		rod(Vector3(sign_ * 1.13, 1.15, -0.28), Vector3(sign_ * 1.51, 1.15, 1.22), 0.064, steel)
		box(Vector3(sign_ * 0.91, 0.74, -0.50), Vector3(0.33, 1.10, 0.82), steel)
		box(Vector3(sign_ * 0.94, 0.40, 0.72), Vector3(0.56, 0.12, 0.55), dark)
		rod(Vector3(sign_ * 0.94, 0.39, 0.72), Vector3(sign_ * 0.94, 0.14, 0.72), 0.08, steel)
	box(Vector3(0, 0.61, 1.31), Vector3(2.48, 0.53, 0.15), steel)
	box(Vector3(0, 0.51, -0.40), Vector3(1.73, 0.64, 1.32), steel)

func _enclosed_twin_shape() -> void:
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shape := PackedVector2Array([
		Vector2(-1.01, -1.61), Vector2(1.01, -1.61), Vector2(1.52, -1.33), Vector2(1.79, -0.74),
		Vector2(1.82, 0.48), Vector2(1.52, 1.31), Vector2(0.79, 1.66), Vector2(-0.79, 1.66),
		Vector2(-1.52, 1.31), Vector2(-1.82, 0.48), Vector2(-1.79, -0.74), Vector2(-1.52, -1.33)
	])
	var contours: Array[PackedVector3Array] = []
	var shape_rows: Array[Vector3] = [Vector3(0.09, 1.0, 0.0), Vector3(0.75, 1.03, 0.0),
		Vector3(1.57, 0.97, 0.06), Vector3(2.12, 0.74, 0.19), Vector3(2.27, 0.56, 0.24)]
	for row: Vector3 in shape_rows:
		var contour := PackedVector3Array()
		for point: Vector2 in shape:
			contour.append(Vector3(point.x * row.y * 0.70, row.x, point.y * row.y + row.z))
		contours.append(contour)
	var core := Vector3(0, 1.09, 0.1)
	for row: int in range(contours.size() - 1):
		for j: int in range(shape.size()):
			var k: int = (j + 1) % shape.size()
			# Keep two narrow front slots visually separate.
			if j == 0 and row in [1, 2]:
				for seam: Vector2 in [Vector2(0.0, 0.21), Vector2(0.41, 0.59), Vector2(0.79, 1.0)]:
					var a: Vector3 = contours[row][j].lerp(contours[row][k], seam.x)
					var b: Vector3 = contours[row][j].lerp(contours[row][k], seam.y)
					var c: Vector3 = contours[row + 1][j].lerp(contours[row + 1][k], seam.x)
					var d: Vector3 = contours[row + 1][j].lerp(contours[row + 1][k], seam.y)
					outward_triangle(shell, a, b, c, core)
					outward_triangle(shell, b, d, c, core)
				continue
			outward_triangle(shell, contours[row][j], contours[row][k], contours[row + 1][j], core)
			outward_triangle(shell, contours[row][k], contours[row + 1][k], contours[row + 1][j], core)
	var last: PackedVector3Array = contours.back()
	for j: int in range(last.size()):
		outward_triangle(shell, Vector3(0, 2.27, 0.24), last[j], last[(j + 1) % last.size()], core)
	mesh_part(shell.commit(), Vector3.ZERO, steel)
	var plinth: MeshInstance3D = cylinder(Vector3(0,0.12,0.03),1.85,0.24,steel)
	(plinth.mesh as CylinderMesh).radial_segments = 22
	# The rounded side cheeks are separate exterior masses, not a single dome.
	_twin_cheek(-1.0)
	_twin_cheek(1.0)
	box(Vector3(0, 1.27, -0.82), Vector3(1.30, 1.0, 0.18), dark)
	for sign_: float in [-1.0, 1.0]:
		rod(Vector3(sign_ * 0.57, 1.65, -1.38), Vector3(sign_ * 0.45, 2.14, -0.87), 0.046, _steel_light)
		var panel: MeshInstance3D = box(Vector3(sign_ * 1.74, 1.07, 0.39), Vector3(0.097, 0.63, 0.77), _steel_light)
		panel.rotation.z = sign_ * 0.16

func _twin_cheek(side: float) -> void:
	var local_shape := PackedVector2Array([Vector2(-1.43,0.16),Vector2(-1.24,0.72),
		Vector2(-0.96,1.19),Vector2(-0.47,1.53),Vector2(0.17,1.64),Vector2(0.73,1.54),
		Vector2(1.22,1.29),Vector2(1.46,0.83),Vector2(1.54,0.16)])
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(side*1.39,0.71,0.10)
	for j: int in range(local_shape.size()):
		var here: Vector2 = local_shape[j]
		var there: Vector2 = local_shape[(j+1)%local_shape.size()]
		var a := Vector3(side*0.94,here.y,here.x)
		var b := Vector3(side*0.94,there.y,there.x)
		var c := Vector3(side*1.72,here.y*0.92,here.x*0.91)
		var d := Vector3(side*1.72,there.y*0.92,there.x*0.91)
		outward_triangle(shell,a,b,c,center)
		outward_triangle(shell,b,d,c,center)
		outward_triangle(shell,Vector3(side*1.72,0.69,0.10),c,d,center)
	mesh_part(shell.commit(),Vector3.ZERO,steel)
	for i: int in range(1,6):
		var p: Vector2 = local_shape[i]
		var q: Vector2 = local_shape[i+1]
		rod(Vector3(side*1.36,p.y*0.96+0.03,p.x*0.96),Vector3(side*1.36,q.y*0.96+0.03,q.x*0.96),0.036,_steel_light)

func _light_housing(covered: bool) -> void:
	var turntable := cylinder(Vector3(0, 0.145, 0), 0.53, 0.29, steel)
	turntable.name = "RotatingBase"
	if covered:
		# Compact wraparound shield with a raised roof and three relieved dark channels.
		var footprint := PackedVector2Array([Vector2(-0.98,-0.72),Vector2(-0.18,-0.91),
			Vector2(0.68,-0.69),Vector2(0.95,-0.46),Vector2(0.95,0.46),Vector2(0.68,0.69),
			Vector2(-0.18,0.91),Vector2(-0.98,0.72)])
		var shell_rows: Array[Array] = []
		for ring: Vector3 in [Vector3(0.29,1.0,0.0), Vector3(0.85,1.0,-0.04),
				Vector3(1.19,0.82,-0.11), Vector3(1.41,0.63,-0.21)]:
			var shell: Array[Vector3] = []
			for point: Vector2 in footprint:
				shell.append(Vector3(point.y * ring.y,ring.x,-(point.x * ring.y + ring.z)))
			shell_rows.append(shell)
		var hood: MeshInstance3D = section_loft(shell_rows, Vector3(0,0.84,0.2))
		hood.name = "WraparoundLightShield"
		for lane: float in [-0.38, 0.0, 0.38]:
			var channel: MeshInstance3D = box(Vector3(lane, 0.90, -0.94), Vector3(0.22, 0.44, 0.08), dark)
			channel.rotation.x = -0.16
		for sign_: float in [-1.0, 1.0]:
			rod(Vector3(sign_ * 0.33, 1.38, 0.55), Vector3(sign_ * 0.34, 1.41, -0.28), 0.035, _steel_light)
			rod(Vector3(sign_ * 0.43, 0.56, 0.91), Vector3(sign_ * 0.43, 0.82, 0.91), 0.032, _steel_light)
	else:
		var pedestal: MeshInstance3D = cylinder(Vector3(0, 0.45, 0), 0.51, 0.40, steel)
		(pedestal.mesh as CylinderMesh).radial_segments = 10
		box(Vector3(0, 0.72, 0), Vector3(1.24, 0.27, 1.05), steel)
		for sign_: float in [-1.0, 1.0]:
			box(Vector3(sign_ * 0.76, 0.47, 0.47), Vector3(0.35, 0.13, 0.43), _steel_light)
			rod(Vector3(sign_ * 0.75, 0.53, 0.58), Vector3(sign_ * 0.57, 0.86, 0.72), 0.046, steel)

func _main_housing() -> void:
	const WIDTH := 14.75
	const LENGTH := 14.6
	const HEIGHT := 4.45
	const CENTER := Vector3(0, HEIGHT * 0.5, 0)
	const FRONT := Vector3.FORWARD
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	body.set_smooth_group(-1)
	var s := Vector3.LEFT
	var low := PackedVector2Array([Vector2(-.40,-.51),Vector2(.40,-.51),Vector2(.5,-.40),Vector2(.5,.33),
		Vector2(.39,.51),Vector2(-.39,.51),Vector2(-.5,.33),Vector2(-.5,-.40)])
	var high := PackedVector2Array([Vector2(-.37,-.46),Vector2(.37,-.46),Vector2(.45,-.36),Vector2(.45,.11),
		Vector2(.33,.25),Vector2(-.33,.25),Vector2(-.45,.11),Vector2(-.45,-.36)])
	for i: int in range(low.size()):
		var j: int = (i+1)%low.size()
		var a: Vector3 = CENTER+s*low[i].x*WIDTH+FRONT*low[i].y*LENGTH-Vector3.UP*HEIGHT*.50
		var b: Vector3 = CENTER+s*low[j].x*WIDTH+FRONT*low[j].y*LENGTH-Vector3.UP*HEIGHT*.50
		var d: Vector3 = CENTER+s*high[i].x*WIDTH+FRONT*high[i].y*LENGTH+Vector3.UP*HEIGHT*.50
		var e: Vector3 = CENTER+s*high[j].x*WIDTH+FRONT*high[j].y*LENGTH+Vector3.UP*HEIGHT*.50
		outward_triangle(body,a,b,d,CENTER)
		outward_triangle(body,b,e,d,CENTER)
		outward_triangle(body,CENTER+Vector3.UP*HEIGHT*.5,d,e,CENTER)
		outward_triangle(body,CENTER-Vector3.UP*HEIGHT*.5,a,b,CENTER)
	var armor := mesh_part(body.commit(),Vector3.ZERO,steel)
	armor.name = "Type94Armor"
	for side: float in [-1.0,1.0]:
		var hood := box(Vector3(side * WIDTH * 0.45, HEIGHT * 0.64, LENGTH * 0.20),
			Vector3(WIDTH * 0.15, HEIGHT * 0.36, LENGTH * 0.19), steel)
		hood.name = "RangefinderHood"
		box(Vector3(side * WIDTH * 0.526, HEIGHT * 0.65, LENGTH * 0.18),
			Vector3(0.035, HEIGHT * 0.12, LENGTH * 0.057), dark)
		rod(Vector3(side * WIDTH * 0.37, HEIGHT * 0.93, LENGTH * 0.16),
			Vector3(side * WIDTH * 0.37, HEIGHT * 0.93, LENGTH * 0.29),0.05,_steel_light)

func _single_type96() -> void:
	# Fine Molds WZ5 silhouette: round foot, tapered stand, and a shallow fork.
	cylinder(Vector3(0,.065,0),.32,.13,steel)
	var upright := CylinderMesh.new()
	upright.radial_segments = 12
	upright.bottom_radius = .223
	upright.top_radius = .108
	upright.height = .60
	mesh_part(upright,Vector3(0,.43,0),steel)
	cylinder(Vector3(0,.76,0.05),.155,.14,_steel_light)
	for sign_: float in [-1.,1.]:
		rod(Vector3(sign_*.12,.75,.02),Vector3(sign_*.135,.95,-.12),.043,steel)
		box(Vector3(sign_*.16,.94,-.13),Vector3(.103,.117,.12),dark)

func _open_light_twin(bridge_mount: bool) -> void:
	# These small exposed mounts are visually differentiated by their cradles,
	# not made by scaling the 12.7 cm twin or the covered mounts.
	var width: float = .65 if bridge_mount else .86
	var axis_y: float = .75 if bridge_mount else .86
	cylinder(Vector3(0,.078,0),width*.57,.156,_steel_light)
	cylinder(Vector3(0,.28,.03),width*.38,.27,steel)
	box(Vector3(0,axis_y-.27,.055),Vector3(width*.74,.34,.48),steel)
	for sign_: float in [-1.,1.]:
		rod(Vector3(sign_*width*.47,axis_y-.33,.05),Vector3(sign_*width*.43,axis_y,.0),.048,steel)
		box(Vector3(sign_*width*.54,axis_y+.01,-.10),Vector3(.13,.16,.19),steel)
		var seat := cylinder(Vector3(sign_*width*.54,axis_y-.44,.34),.15,.077,steel)
		(seat.mesh as CylinderMesh).radial_segments = 10
		rod(Vector3(sign_*width*.29,axis_y-.58,.16),Vector3(sign_*width*.54,axis_y-.47,.34),.042,steel)
		rod(Vector3(sign_*width*.42,axis_y-.18,.29),Vector3(sign_*width*.58,axis_y-.05,.58),.04,steel)

func _light_receiver(at: Vector3, bridge_mount: bool) -> void:
	var receiver := box(at+Vector3(0,.00,.27),Vector3(.123,.15,.57),dark)
	receiver.name = "ExteriorReceiver"
	var top := box(at+Vector3(0,.125,.26),Vector3(.088,.19,.18),_steel_light)
	top.rotation.x = .15
	for sign_: float in [-1.,1.]:
		rod(at+Vector3(sign_*.061,-.031,.52),at+Vector3(sign_*.10,.096,.625),.015 if bridge_mount else .019,steel)

func _triple_round_hood() -> void:
	# Curved rear and the raised cheek on each side of a recessed front.
	var deck_plate := cylinder(Vector3(0,.08,0),.94,.16,steel)
	(deck_plate.mesh as CylinderMesh).radial_segments = 24
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pivot := Vector3(0,.65,.16)
	var run: Array[Vector2] = []
	for i: int in range(13):
		var t: float = lerpf(-.38, PI+.38, float(i)/12.0)
		run.append(Vector2(.87*cos(t),.12+.76*sin(t)))
	var cap := Vector3(0,1.22,.23)
	for i: int in range(run.size()-1):
		var a := Vector3(run[i].x,.13,run[i].y)
		var b := Vector3(run[i+1].x,.13,run[i+1].y)
		var c := Vector3(a.x*.86,1.18,a.z*.86+.037)
		var d := Vector3(b.x*.86,1.18,b.z*.86+.037)
		outward_triangle(shell,a,b,c,pivot)
		outward_triangle(shell,b,d,c,pivot)
		outward_triangle(shell,c,d,cap,pivot)
	var back := mesh_part(shell.commit(),Vector3.ZERO,steel)
	back.name = "RoundedBlastCover"
	box(Vector3(0,.68,-.22),Vector3(1.38,.91,.22),dark)
	for sign_: float in [-1.,1.]:
		var cheek := box(Vector3(sign_*.70,.54,-.43),Vector3(.23,.74,.75),steel)
		cheek.rotation.x = -.10
	for x: float in [-.56,-.185,.185,.56]:
		# Exterior ribs lead into the curved cover rather than standing as flat posts.
		var points: PackedVector3Array = [Vector3(x,.40,-.80),Vector3(x,.68,-.72),
			Vector3(x,.91,-.61),Vector3(x,1.08,-.47),Vector3(x,1.18,-.29),Vector3(x,1.19,-.18)]
		for j: int in range(points.size()-1):
			rod(points[j],points[j+1],.043,_steel_light)
