@tool
extends "res://assets/naval/weapons/armory/stylized_mount.gd"
## Realtime display silhouettes. No actual construction or operating data.

func _ready() -> void:
	super._ready()
	match variant:
		"jp_type89_upper_canopy":
			_open_canopy()
		"jp_shokaku_type89_carrier_hood":
			_carrier_dome()
		"jp_type89_a1_kai1_tone_late":
			_cruiser_side_cover()
		"jp_type96_carrier_low_smoke_shield":
			_compact_smoke_shield()

func _open_canopy() -> void:
	_round(self,Vector3(0,.075,0),.85,.15,steel)
	_round(train_axis,Vector3(0,.27,.05),.54,.27,light,.84)
	_box(train_axis,Vector3(0,.62,.11),Vector3(.78,.58,.68),steel)
	var side_profile := PackedVector2Array([
		Vector2(-.33,.22),Vector2(.51,.22),Vector2(.49,.65),Vector2(.42,.80),
		Vector2(.29,.91),Vector2(.06,.94),Vector2(-.20,.86),Vector2(-.33,.68)])
	for side: float in [-1.,1.]:
		var x: float = side*.55
		_casing(train_axis,side_profile,x,.36,light)
		_box(train_axis,Vector3(x,.62,-.335),Vector3(.18,.29,.031),steel)
	var top_profile := PackedVector2Array([
		Vector2(-.38,.85),Vector2(.52,.85),Vector2(.51,.96),Vector2(.32,1.05),
		Vector2(.02,1.09),Vector2(-.22,1.05),Vector2(-.38,.99)])
	_casing(train_axis,top_profile,0,.77,light)

	elevation_axis.position = Vector3(0,.84,-.19)
	_visual_tubes([-.22,.22],.113,-2.21)

func _casing(parent: Node3D, outline: PackedVector2Array, x: float, width: float, mat: Material) -> void:
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inside := Vector3(x,(outline[0].y+outline[4].y)*.5,.07)
	var left: float = x-width*.5
	var right: float = x+width*.5
	for i: int in range(outline.size()):
		var j: int = (i+1)%outline.size()
		var a := Vector3(left,outline[i].y,outline[i].x)
		var b := Vector3(left,outline[j].y,outline[j].x)
		var c := Vector3(right,outline[i].y,outline[i].x)
		var d := Vector3(right,outline[j].y,outline[j].x)
		_triangle(skin,a,b,c,inside)
		_triangle(skin,b,d,c,inside)
		_triangle(skin,Vector3(left,inside.y,inside.z),a,b,inside)
		_triangle(skin,Vector3(right,inside.y,inside.z),c,d,inside)
	_part(parent,skin.commit(),Vector3.ZERO,mat)

func _carrier_dome() -> void:
	_round(self,Vector3(0,.065,0),.96,.13,steel)
	_round(train_axis,Vector3(0,.162,0),1.03,.096,light)
	var shape := SurfaceTool.new()
	shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	const CUTS: int = 56
	var spots: Array[Vector3] = [Vector3(.201,1.00,.97),Vector3(.43,1.0,1.),Vector3(.77,.91,.88),
		Vector3(.96,.78,.75),Vector3(1.07,.65,.63),Vector3(1.14,.53,.52),
		Vector3(1.185,.38,.38),Vector3(1.211,.22,.23),Vector3(1.225,.09,.096),Vector3(1.23,0.,0.)]
	for row: int in range(spots.size()-1):
		for i: int in range(CUTS):
			if row > 0 and row < 5 and (i < 6 or i >= CUTS-6):
				continue
			var t: float = TAU*float(i)/CUTS
			var next: float = TAU*float(i+1)/CUTS
			_surface_dome(shape,spots[row],t)
			_surface_dome(shape,spots[row],next)
			_surface_dome(shape,spots[row+1],t)
			if row < spots.size()-2:
				_surface_dome(shape,spots[row],next)
				_surface_dome(shape,spots[row+1],next)
				_surface_dome(shape,spots[row+1],t)
	var hull := light.duplicate() as StandardMaterial3D
	hull.cull_mode = BaseMaterial3D.CULL_DISABLED
	_part(train_axis,shape.commit(),Vector3.ZERO,hull).name = "ExternalRoundedCanopy"
	_box(train_axis,Vector3(0,.680,-.46),Vector3(.74,.51,.15),dark)
	elevation_axis.position = Vector3(0,.69,-.58)
	var face := _part(elevation_axis,SphereMesh.new(),Vector3(0,0,-.046),steel)
	face.scale = Vector3(1.07,.64,.43)
	_visual_tubes([-.24,.24],.111,-2.13)

func _surface_dome(surface: SurfaceTool, ring: Vector3, angle: float) -> void:
	var y := clampf((ring.x-.30)/.93,0.,1.)
	var r := sqrt(1.-y*y)
	surface.set_normal(Vector3(sin(angle)*r,y,-cos(angle)*r).normalized())
	surface.add_vertex(Vector3(sin(angle)*1.04*ring.y,ring.x,-cos(angle)*.99*ring.z))

func _visual_tubes(xs: Array[float], thick: float, reach: float) -> void:
	for x: float in xs:
		_rod(elevation_axis,Vector3(x,0,0),Vector3(x,0,reach*.31),thick,steel,.85)
		_rod(elevation_axis,Vector3(x,0,reach*.30),Vector3(x,0,reach),thick*.85,light,.65)
		_tip(Vector3(x,0,reach))

func _cruiser_side_cover() -> void:
	# Late Tone, Tamiya's assembled broad exterior model. Stylized shells
	# only: no internal shapes, construction measurements or mechanisms.
	_round(self,Vector3(0,.072,0),.81,.144,steel)
	_round(train_axis,Vector3(0,.238,.045),.56,.25,light,.86)
	_box(train_axis,Vector3(0,.48,.055),Vector3(.87,.40,.66),steel)
	var side := PackedVector2Array([
		Vector2(-.42,.249),Vector2(.50,.249),Vector2(.51,.70),
		Vector2(.44,.87),Vector2(.31,.995),Vector2(.078,1.03),
		Vector2(-.17,.96),Vector2(-.36,.80),Vector2(-.42,.62)])
	for sign_: float in [-1.,1.]:
		var x: float = sign_*.55
		_casing(train_axis,side,x,.38,light)
		_box(train_axis,Vector3(sign_*.745,.521,.095),Vector3(.030,.30,.27),steel)
		_box(train_axis,Vector3(x,.62,-.424),Vector3(.24,.19,.033),dark)
		var edge := PackedVector2Array([
			Vector2(-.35,.79),Vector2(-.18,.944),Vector2(.08,1.017),
			Vector2(.31,.98),Vector2(.30,1.009),Vector2(.07,1.042),
			Vector2(-.19,.973),Vector2(-.365,.817)])
		_casing(train_axis,edge,x+sign_*.11,.041,steel)
	elevation_axis.position = Vector3(0,.737,-.20)
	_visual_tubes([-.22,.22],.098,-2.04)

func _compact_smoke_shield() -> void:
	# Generic external game hood, not a Shokaku-specific reconstruction.
	var foot := _round(self, Vector3(0., .036, 0.), .61, .072, steel)
	(foot.mesh as CylinderMesh).radial_segments = 48
	foot.scale.z = .89
	_round(train_axis, Vector3(0., .11, 0.036), .54, .087, light).scale.z = .85
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var layers: Array[Vector3] = [Vector3(.083,.57,.49), Vector3(.14,.61,.53),
		Vector3(.30,.622,.546), Vector3(.423,.606,.534),
		Vector3(.49,.57,.505), Vector3(.534,.513,.454),
		Vector3(.558,.436,.39), Vector3(.573,.33,.296), Vector3(.58,.17,.16)]
	const SEGMENTS := 64
	const EDGE := .78
	for row: int in range(layers.size() - 1):
		for i: int in range(SEGMENTS):
			var a: float = lerpf(EDGE,TAU-EDGE,float(i)/SEGMENTS)
			var b: float = lerpf(EDGE,TAU-EDGE,float(i+1)/SEGMENTS)
			for point: Vector2 in [Vector2(a,row),Vector2(b,row),Vector2(a,row+1),
					Vector2(b,row),Vector2(b,row+1),Vector2(a,row+1)]:
				_shield_vertex(skin,layers,point.x,int(point.y))
		var lo: Vector3 = layers[row]
		var hi: Vector3 = layers[row+1]
		for edge: float in [EDGE,TAU-EDGE]:
			var a: Vector3 = _shield_profile(lo,edge)
			var b: Vector3 = _shield_profile(hi,edge)
			var inside_a := Vector3(a.x*.91,a.y,a.z+.052)
			var inside_b := Vector3(b.x*.91,b.y,b.z+.052)
			skin.set_normal(Vector3.FORWARD)
			for v: Vector3 in [a,b,inside_a,b,inside_b,inside_a]:
				skin.add_vertex(v)
	for i: int in range(SEGMENTS):
		var a: float = lerpf(EDGE,TAU-EDGE,float(i)/SEGMENTS)
		var b: float = lerpf(EDGE,TAU-EDGE,float(i+1)/SEGMENTS)
		var top: Vector3 = layers[-1]
		skin.set_normal(Vector3.UP)
		for v: Vector3 in [Vector3(0.,top.x,-.112),_shield_profile(top,a),_shield_profile(top,b)]:
			skin.add_vertex(v)
	var panel := light.duplicate() as StandardMaterial3D
	panel.cull_mode = BaseMaterial3D.CULL_DISABLED
	panel.roughness = .82
	_part(train_axis,skin.commit(),Vector3.ZERO,panel).name = "ContinuousRolledHood"
	_box(train_axis, Vector3(0., .311, -.115), Vector3(.65,.35,.23),dark)
	_box(train_axis, Vector3(0., .134, -.245), Vector3(.71,.094,.26),steel)
	for side: float in [-1.,1.]:
		_box(train_axis,Vector3(side*.609,.275,.039),Vector3(.030,.095,.24),steel)
	elevation_axis.position = Vector3(0,.355,-.258)
	_visual_tubes([-.154,0.,.154],.044,-1.07)


func _shield_profile(ring: Vector3, angle: float) -> Vector3:
	return Vector3(sin(angle)*ring.y,ring.x,-cos(angle)*ring.z)


func _shield_vertex(mesh: SurfaceTool, layers: Array[Vector3], angle: float, row: int) -> void:
	var point: Vector3 = _shield_profile(layers[row],angle)
	var tangent: Vector3 = _shield_profile(layers[row],angle+.006) - point
	var along: Vector3 = _shield_profile(layers[mini(row+1,layers.size()-1)],angle) 		- _shield_profile(layers[maxi(row-1,0)],angle)
	mesh.set_normal(along.cross(tangent).normalized())
	mesh.add_vertex(point)
