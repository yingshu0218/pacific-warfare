@tool
extends "res://assets/naval/weapons/armory/stylized_mount.gd"
## Original, nonfunctional cruiser gallery art. All proportions are stylized.

func _ready() -> void:
	super._ready()
	match variant:
		"jp_takao_203mm_rebuilt":
			_heavy_shell(false)
		"jp_tone_203mm_rebuilt":
			_heavy_shell(true)
		"jp_agano_152mm_rebuilt":
			_light_shell()
		"jp_agano_type98_80mm_twin":
			_agano_compact_hood()

func _heavy_shell(tone: bool) -> void:
	var base := PackedVector2Array([
		Vector2(-.84,-1.00),Vector2(.84,-1.00),Vector2(1.14,-.70),Vector2(1.18,.93),
		Vector2(.91,1.14),Vector2(-.91,1.14),Vector2(-1.18,.93),Vector2(-1.14,-.70)])
	var brow := PackedVector2Array([
		Vector2(-.82,-.98),Vector2(.82,-.98),Vector2(1.12,-.69),Vector2(1.16,.92),
		Vector2(.90,1.10),Vector2(-.90,1.10),Vector2(-1.16,.92),Vector2(-1.12,-.69)])
	var roof := PackedVector2Array([
		Vector2(-.75,-.52),Vector2(.75,-.52),Vector2(1.00,-.29),Vector2(1.06,.87),
		Vector2(.85,1.03),Vector2(-.85,1.03),Vector2(-1.06,.87),Vector2(-1.00,-.29)])
	# Tone folio reads as a lower, flatter hood; use independent outer art
	# pending physical evidence of interchangeability.
	var top: float = .82 if tone else .95
	var joint: float = .56 if tone else .64
	_plinth(1.045,.12)
	_outer_panel([base,brow,roof],[.105,joint,top])
	for side: float in [-1.,1.]:
		_box(train_axis,Vector3(side*1.151,.39,.45),Vector3(.035,.19,.33),steel)
		if tone:
			_box(train_axis,Vector3(side*.72,top+.026,.72),Vector3(.21,.052,.26),steel)
		else:
			_box(train_axis,Vector3(side*.64,top+.024,.64),Vector3(.16,.048,.31),steel)
	_box(train_axis,Vector3(0,.40,1.112),Vector3(.36,.26,.04),steel)
	elevation_axis.position = Vector3(0,joint-.02,-.87)
	_twin_profiles(.36,.13,.070,-2.84 if tone else -2.95)

func _light_shell() -> void:
	var base := PackedVector2Array([
		Vector2(-.72,-.83),Vector2(.72,-.83),Vector2(.94,-.66),Vector2(.94,.67),
		Vector2(.73,.85),Vector2(-.73,.85),Vector2(-.94,.67),Vector2(-.94,-.66)])
	var brow := PackedVector2Array([
		Vector2(-.72,-.80),Vector2(.72,-.80),Vector2(.91,-.63),Vector2(.91,.59),
		Vector2(.71,.77),Vector2(-.71,.77),Vector2(-.91,.59),Vector2(-.91,-.63)])
	var roof := PackedVector2Array([
		Vector2(-.70,-.55),Vector2(.70,-.55),Vector2(.84,-.39),Vector2(.84,.48),
		Vector2(.68,.64),Vector2(-.68,.64),Vector2(-.84,.48),Vector2(-.84,-.39)])
	_plinth(.80,.105)
	_outer_panel([base,brow,roof],[.09,.64,.83])
	for side: float in [-1.,1.]:
		for z: float in [-.25,.03,.31]:
			var patch := _round(train_axis,Vector3(side*.922,.43,z),.044,.024,dark)
			patch.rotation.z = PI*.5
		_box(train_axis,Vector3(side*.57,.847,.47),Vector3(.25,.034,.18),steel)
	_box(train_axis,Vector3(.0,.36,.811),Vector3(.41,.25,.048),steel)
	elevation_axis.position = Vector3(0,.54,-.76)
	_twin_profiles(.30,.098,.052,-2.29)

func _plinth(radius: float, height: float) -> void:
	var seat := _round(self,Vector3(0,height*.50,0),radius,height,steel,.95)
	seat.scale.z = .88

func _outer_panel(loops: Array[PackedVector2Array], y: Array[float]) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(0,(y[0]+y[-1])*.5,0)
	var edge_count: int = loops[0].size()
	for level: int in range(loops.size()-1):
		for i: int in range(edge_count):
			var ni: int = (i+1)%edge_count
			var a := _point(loops[level][i],y[level])
			var b := _point(loops[level][ni],y[level])
			var c := _point(loops[level+1][i],y[level+1])
			var d := _point(loops[level+1][ni],y[level+1])
			var normal := ((c-a).cross(b-a)+(c-b).cross(d-b)).normalized()
			var reverse: bool = normal.dot((a+b+c+d)*.25-center)<0.0
			for vertex: Vector3 in ([a,c,b,b,c,d] if reverse else [a,b,c,b,d,c]):
				mesh.set_normal(-normal if reverse else normal)
				mesh.add_vertex(vertex)
	for level: int in [0,loops.size()-1]:
		for i: int in range(edge_count):
			var next: int = (i+1)%edge_count
			_triangle(mesh,Vector3(0,y[level],0),_point(loops[level][i],y[level]),
				_point(loops[level][next],y[level]),center)
	_part(train_axis,mesh.commit(),Vector3.ZERO,light).name = "ExteriorHood"

func _twin_profiles(spread: float, boot_size: float, diameter_art: float, far: float) -> void:
	var canvas := light.duplicate() as StandardMaterial3D
	canvas.albedo_color = Color("8a8981")
	for x: float in [-spread,spread]:
		var soft := SphereMesh.new()
		soft.radius = boot_size
		soft.height = boot_size*2.
		var boot := _part(elevation_axis,soft,Vector3(x,0,-.095),canvas)
		boot.scale = Vector3(1.0,.91,1.38)
		_rod(elevation_axis,Vector3(x,0,-.12),Vector3(x,0,far*.27),diameter_art*1.20,steel,.84)
		_rod(elevation_axis,Vector3(x,0,far*.265),Vector3(x,0,far),diameter_art,light,.76)
		_tip(Vector3(x,0,far))

func _agano_compact_hood() -> void:
	# Readable miniature silhouette: a compact curved lower front and an aft
	# hood with a higher back. No dimensions or internals of the real mount.
	_plinth(.58,.09)
	var low := PackedVector2Array([
		Vector2(-.33,-.63),Vector2(.33,-.63),Vector2(.54,-.48),Vector2(.64,-.08),
		Vector2(.64,.51),Vector2(.50,.66),Vector2(-.50,.66),Vector2(-.64,.51),
		Vector2(-.64,-.08),Vector2(-.54,-.48)])
	var shoulder := PackedVector2Array([
		Vector2(-.32,-.53),Vector2(.32,-.53),Vector2(.54,-.41),Vector2(.61,-.055),
		Vector2(.61,.49),Vector2(.49,.63),Vector2(-.49,.63),Vector2(-.61,.49),
		Vector2(-.61,-.055),Vector2(-.54,-.41)])
	var roof := PackedVector2Array([
		Vector2(-.34,.02),Vector2(.34,.02),Vector2(.47,.11),Vector2(.50,.20),
		Vector2(.50,.46),Vector2(.42,.55),Vector2(-.42,.55),Vector2(-.50,.46),
		Vector2(-.50,.20),Vector2(-.47,.11)])
	_outer_panel([low,shoulder,roof],[.075,.365,.73])
	for side: float in [-1.,1.]:
		var brow := _part(train_axis,SphereMesh.new(),Vector3(side*.186,.40,-.386),steel)
		brow.scale = Vector3(.40,.39,.43)
		var x: float = side*.565
		_box(train_axis,Vector3(x*.991,.41,.39),Vector3(.041,.16,.22),steel)
	elevation_axis.position = Vector3(0,.418,-.45)
	for x: float in [-.18,.18]:
		_rod(elevation_axis,Vector3(x,0,.04),Vector3(x,0,-.31),.076,steel,.73)
		_rod(elevation_axis,Vector3(x,0,-.30),Vector3(x,0,-1.51),.057,light,.65)
		_tip(Vector3(x,0,-1.51))
