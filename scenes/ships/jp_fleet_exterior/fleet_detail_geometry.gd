extends "res://scenes/ships/jp_fleet_exterior/fleet_appearance.gd"
## Reusable exterior fittings and fitted edges for selected static art revisions.


var detail_seats: Dictionary = {}


func _detail_finish() -> void:
	set_meta("jp_v02_detail",true)
	set_meta("jp_v02_seats",detail_seats)


func _detail_deck_seat(label: String, point: Vector3) -> void:
	detail_seats[label] = maxf(float(detail_seats.get(label,0.0)),absf(point.y-_deck_height(point.z)))


func _detail_surface_seat(label: String, point: float, host: float) -> void:
	detail_seats[label] = maxf(float(detail_seats.get(label,0.0)),absf(point-host))


func _loft_detail(label: String, rings: Array[PackedVector3Array], material: Material) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_smooth_group(-1)
	var n: int = rings[0].size()
	for index: int in range(rings.size()-1):
		var a: PackedVector3Array = rings[index]
		var b: PackedVector3Array = rings[index+1]
		var center: Vector3 = (_ring_center(a)+_ring_center(b))*.5
		for edge: int in range(n):
			var next: int = (edge+1)%n
			var face: Vector3 = (a[edge]+a[next]+b[next]+b[edge])*.25
			_quad(mesh,a[edge],a[next],b[next],b[edge],face-center)
	var first: PackedVector3Array = rings[0]
	var last: PackedVector3Array = rings[-1]
	var start: Vector3 = _ring_center(first)
	var end: Vector3 = _ring_center(last)
	for index: int in range(n):
		var next: int = (index+1)%n
		_tri(mesh,start,first[index],first[next],start-end)
		_tri(mesh,end,last[index],last[next],end-start)
	_commit(label,mesh,material)


func _ring_center(ring: PackedVector3Array) -> Vector3:
	var center := Vector3.ZERO
	for point: Vector3 in ring:
		center += point
	return center/float(ring.size())


func _detail_tube(mesh: SurfaceTool, a: Vector3, b: Vector3, radius: float, sides: int = 8) -> void:
	var axis: Vector3 = (b-a).normalized()
	var u: Vector3 = axis.cross(Vector3.UP).normalized()
	if u.length_squared() < .1:
		u = Vector3.RIGHT
	var v: Vector3 = axis.cross(u).normalized()
	for side: int in range(sides):
		var angle: float = TAU*float(side)/float(sides)
		var next: float = TAU*float(side+1)/float(sides)
		var p: Vector3 = radius*(u*cos(angle)+v*sin(angle))
		var q: Vector3 = radius*(u*cos(next)+v*sin(next))
		_quad(mesh,a+p,a+q,b+q,b+p,p+q)
		_tri(mesh,a,a+q,a+p,-axis)
		_tri(mesh,b,b+p,b+q,axis)


func _detail_rail(label: String, path: PackedVector3Array, height: float, pitch: float, radius: float) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for run: int in range(path.size()-1):
		var a: Vector3 = path[run]
		var b: Vector3 = path[run+1]
		for level: float in [.49,1.0]:
			_detail_tube(mesh,a+Vector3.UP*height*level,b+Vector3.UP*height*level,radius)
		var stops: int = maxi(1,ceili(a.distance_to(b)/pitch))
		for index: int in range(stops):
			var p: Vector3 = a.lerp(b,float(index)/float(stops))
			_detail_tube(mesh,p-Vector3.UP*.021,p+Vector3.UP*(height+.019),radius*1.21)
	var last: Vector3 = path[-1]
	_detail_tube(mesh,last-Vector3.UP*.021,last+Vector3.UP*(height+.019),radius*1.21)
	_commit(label,mesh,trim)


func _deck_margin_detail(label: String, start: float = -.985, finish: float = .986) -> void:
	var samples: Array[float] = [start*_half_length()]
	for row: Vector4 in hull_rows:
		if row.x > start*_half_length() and row.x < finish*_half_length():
			samples.append(row.x)
	samples.append(finish*_half_length())
	for side: float in [-1.,1.]:
		var rings: Array[PackedVector3Array] = []
		for z: float in samples:
			var w: float = _deck_width(z)
			var y: float = _deck_height(z)
			var inner: float = maxf(.05,w-.225)
			rings.append(PackedVector3Array([
				Vector3(side*inner,y+.036,z),Vector3(side*(w+.038),y+.036,z),
				Vector3(side*(w+.042),y-.135,z),Vector3(side*(w-.072),y-.144,z),
			]))
			_detail_deck_seat(label,Vector3(side*inner,y,z))
		_loft_detail(label,rings,_upper)


func _deck_rail_detail(label: String, first: float, last: float, height: float, pitch: float) -> void:
	var z0: float = first*_half_length()
	var z1: float = last*_half_length()
	var samples: Array[float] = [z0]
	for row: Vector4 in hull_rows:
		if row.x > z0 and row.x < z1:
			samples.append(row.x)
	samples.append(z1)
	for side: float in [-1.,1.]:
		var path := PackedVector3Array()
		for z: float in samples:
			var x: float = side*maxf(.04,_deck_width(z)-.33)
			var p := Vector3(x,_deck_height(z),z)
			_detail_deck_seat(label,p)
			path.append(p)
		_detail_rail(label,path,height,pitch,.037)


func _windowed_deckhouse(label: String, center: Vector3, size: Vector3, window_sides: PackedInt32Array) -> void:
	var outline := PackedVector2Array([Vector2(-.31,-.50),Vector2(.31,-.50),Vector2(.49,-.34),
		Vector2(.49,.27),Vector2(.34,.50),Vector2(-.34,.50),Vector2(-.49,.27),Vector2(-.49,-.34)])
	var steel := SurfaceTool.new()
	var windows := SurfaceTool.new()
	for surface: SurfaceTool in [steel,windows]:
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)
	for i: int in range(outline.size()):
		var s: Vector2 = outline[i]
		var t: Vector2 = outline[(i+1)%outline.size()]
		var a := center+Vector3(s.x*size.x,0.,s.y*size.z)
		var b := center+Vector3(t.x*size.x,0.,t.y*size.z)
		var wall: Vector3 = ((a+b)*.5-center).normalized()
		var c: Vector3 = b+Vector3.UP*size.y
		var d: Vector3 = a+Vector3.UP*size.y
		_tri(steel,center+Vector3.UP*size.y,d,c,Vector3.UP)
		if not window_sides.has(i):
			_quad(steel,a,b,c,d,wall)
			continue
		var sill_a: Vector3 = a.lerp(d,.52)
		var sill_b: Vector3 = b.lerp(c,.52)
		var head_a: Vector3 = a.lerp(d,.81)
		var head_b: Vector3 = b.lerp(c,.81)
		_quad(steel,a,b,sill_b,sill_a,wall)
		_quad(steel,head_a,head_b,c,d,wall)
		var number: int = clampi(int(a.distance_to(b)*1.55),1,10)
		var inset: Vector3 = -wall*.047
		_quad(steel,sill_a,sill_b,sill_b+inset,sill_a+inset,Vector3.UP)
		_quad(steel,head_a,head_b,head_b+inset,head_a+inset,Vector3.DOWN)
		for index: int in range(number):
			var left: float = float(index)/number
			var rail: float = (float(index)+.18)/number
			var right: float = float(index+1)/number
			_quad(steel,sill_a.lerp(sill_b,left),sill_a.lerp(sill_b,rail),
				head_a.lerp(head_b,rail),head_a.lerp(head_b,left),wall)
			_quad(windows,sill_a.lerp(sill_b,rail)+inset,sill_a.lerp(sill_b,right)+inset,
				head_a.lerp(head_b,right)+inset,head_a.lerp(head_b,rail)+inset,wall)
	_commit(label,steel,_steel)
	_commit("Recessed bridge panes",windows,glass)


func _seated_launch(label: String, center: Vector3, w: float, span: float) -> void:
	var rings: Array[PackedVector3Array] = []
	for row: Vector2 in [Vector2(-.5,.25),Vector2(-.36,.67),Vector2(-.11,1.),
			Vector2(.21,.94),Vector2(.43,.65),Vector2(.50,.45)]:
		var z: float = row.x*span
		var x: float = w*.5*row.y
		var keel: float = .30+.16*(1.-row.y)
		rings.append(PackedVector3Array([
			center+Vector3(-x,.76,z),center+Vector3(-x*.67,.55,z),center+Vector3(0.,keel,z),
			center+Vector3(x*.67,.55,z),center+Vector3(x,.76,z),
		]))
	_loft_detail(label,rings,_upper)
	_gallery("Seated boat cover",center+Vector3.UP*.775,w*.87,.115,span*.76,roof)
	for offset: float in [-.23,.23]:
		var z: float = center.z+offset*span
		_spar("Transverse cradle sole",Vector3(center.x-w*.49,center.y+.049,z),
			Vector3(center.x+w*.49,center.y+.049,z),.13,_steel)
		for side: float in [-1.,1.]:
			var foot := Vector3(center.x+side*w*.40,center.y+.023,z)
			var cheek := Vector3(center.x+side*w*.27,center.y+.52,z)
			_spar("Shaped cradle cheek",foot,cheek,.17,trim)
	_spar("Seated boat retaining line",center+Vector3(-w*.40,.53,0.),
		center+Vector3(w*.40,.81,0.),.050,trim)


func _mooring_detail(from_fraction: float, to_fraction: float, scale: float) -> void:
	var from_z: float = from_fraction*_half_length()
	var to_z: float = to_fraction*_half_length()
	var link_mesh := TorusMesh.new()
	link_mesh.inner_radius = .057*scale
	link_mesh.outer_radius = .119*scale
	link_mesh.rings = 12
	link_mesh.ring_segments = 8
	for side: float in [-1.,1.]:
		var x0: float = side*_deck_width(from_z)*.22
		var x1: float = side*_deck_width(to_z)*.38
		var hawse := Vector3(x0,_deck_height(from_z),from_z)
		_detail_deck_seat("Mooring collars",hawse)
		var mouth := _pipe("Hawse collar",hawse+Vector3.UP*.043,.14,.38*scale,.38*scale,1.18,trim)
		mouth.rotation.y = side*.18
		_pipe("Shallow recessed chain aperture",hawse+Vector3.UP*.12,.034,.27*scale,.27*scale,1.07,glass)
		var links: int = maxi(5,ceili(absf(to_z-from_z)/(.29*scale)))
		for index: int in range(links):
			var f: float = (float(index)+.3)/links
			var z: float = lerpf(from_z,to_z,f)
			var upright: bool = index%2 == 1
			var y: float = _deck_height(z)+(.081 if upright else .044)*scale
			var part := _instance("Interlocking chain relief",link_mesh,_dark,Vector3(lerpf(x0,x1,f),y,z))
			part.scale = Vector3(.65,1.,1.42)
			if upright:
				part.rotation.z = PI*.50
		_pipe("Seated mooring head",Vector3(x1,_deck_height(to_z)+.12,to_z),.30*scale,.29*scale,.26*scale,1.,trim)


func _mooring_pair(point: Vector3, scale: float) -> void:
	_detail_deck_seat("Bollard bases",point)
	_octagon("Fitted double bollard pad",point+Vector3.UP*.036,1.12*scale,.126,.56*scale,.12*scale,trim)
	for x: float in [-.32,.32]:
		var p: Vector3 = point+Vector3(x*scale,.218,0.)
		_pipe("Rounded mooring post",p,.31,.13*scale,.17*scale,1.,_steel)
		_pipe("Mooring post cap",p+Vector3.UP*.165,.079,.21*scale,.20*scale,1.,_upper)
