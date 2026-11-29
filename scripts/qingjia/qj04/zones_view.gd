extends Node3D
## Static art districts for the fictional QJ04 island. No attack, targeting or traffic behavior.
const LAYOUT := "res://data/maps/qj04_zones.json"
var layout: Dictionary
var chart: Dictionary
var colors: Dictionary = {}
var group: Node3D
var statistics: Dictionary = {}

func build(terrain: Dictionary) -> void:
	chart = terrain
	layout = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))
	group = _named("CivilianHamlets")
	for row: Dictionary in layout.hamlets:
		_hamlet(row)
	group = _named("SeparateCampScenery")
	_camp()
	group = _named("RidgeLandmarks")
	_ridge()
	group = _named("HarborBreakwater")
	_breakwater()
	statistics = {"hamlets": layout.hamlets.size(), "cottages": 9, "ridge_sites": 3, "camp_supplements": 2, "navigation_landmarks": 2}

func _named(label: String) -> Node3D:
	var n := Node3D.new()
	n.name = label
	add_child(n)
	return n

func _v(at: Array) -> Vector2:
	return Vector2(at[0],at[1])

func _land(at: Vector2) -> Vector3:
	var p := Vector3(at.x,0,at.y)
	p.y = TerrainQueries.height_data(chart,p)
	return p

func _material(hex: String) -> StandardMaterial3D:
	if not colors.has(hex):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(hex)
		m.roughness = .88
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		colors[hex] = m
	return colors[hex]

func _mesh(parent: Node3D, shape: Mesh, p: Vector3, mat: String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = shape
	n.material_override = _material(mat)
	n.position = p
	parent.add_child(n)
	return n

func _box(parent: Node3D,p: Vector3,size: Vector3,mat: String) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mesh(parent,m,p,mat)

func _cone(parent: Node3D,p: Vector3,height: float,r0: float,r1: float,mat: String,sides := 12) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.height = height
	m.bottom_radius = r0
	m.top_radius = r1
	m.radial_segments = sides
	m.rings = 1
	return _mesh(parent,m,p,mat)

func _rod(parent: Node3D,a: Vector3,b: Vector3,r: float,mat: String) -> void:
	var n := _cone(parent,(a+b)*.5,a.distance_to(b),r,r,mat,6)
	var up := (b-a).normalized()
	var right := up.cross(Vector3.FORWARD)
	if right.length_squared()<.001:
		right = up.cross(Vector3.RIGHT)
	right = right.normalized()
	n.basis = Basis(right,up,right.cross(up).normalized())

func _roof(parent: Node3D,w: float,l: float,eave: float,ridge: float,mat: String) -> void:
	var a := Vector3(-w*.5,eave,-l*.5)
	var b := Vector3(w*.5,eave,-l*.5)
	var c := Vector3(0,ridge,-l*.5)
	var d := Vector3(-w*.5,eave,l*.5)
	var e := Vector3(w*.5,eave,l*.5)
	var f := Vector3(0,ridge,l*.5)
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [a,d,f,a,f,c,c,f,e,c,e,b,a,c,b,d,e,f]:
		s.add_vertex(v)
	s.generate_normals()
	_mesh(parent,s.commit(),Vector3.ZERO,mat)

func _path(points: Array,width: float,mat: String) -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in points.size()-1:
		var a := _v(points[i])
		var b := _v(points[i+1])
		var sideways := (b-a).orthogonal().normalized()*width*.5
		var count := maxi(1,ceili(a.distance_to(b)/4.0))
		for k: int in count:
			var l := a.lerp(b,float(k)/count)
			var r := a.lerp(b,float(k+1)/count)
			var p := _land(l+sideways)+Vector3.UP*.15
			var q := _land(l-sideways)+Vector3.UP*.15
			var z := _land(r+sideways)+Vector3.UP*.15
			var w := _land(r-sideways)+Vector3.UP*.15
			for v: Vector3 in [p,q,z,q,w,z]:
				s.add_vertex(v)
	s.generate_normals()
	var surface := _mesh(group,s.commit(),Vector3.ZERO,mat)
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _cottage(at: Vector2,yaw: float,style: int) -> void:
	var n := Node3D.new()
	group.add_child(n)
	var p := _land(at)
	var bottom := p.y
	for corner: Vector2 in [Vector2(-4,-5),Vector2(4,-5),Vector2(-4,5),Vector2(4,5)]:
		var h := _land(at+corner.rotated(-yaw)).y
		p.y = maxf(p.y,h)
		bottom = minf(bottom,h)
	n.position = p
	n.rotation.y = yaw
	var siding: String = ["a28a67","b5a183","a59b7e"][style]
	var roof: String = ["585d57","74614c","4b5c61"][style]
	_box(n,Vector3(0,(bottom-p.y)*.5-.18,0),Vector3(7.2,p.y-bottom+.45,9.1),"827d6c")
	_box(n,Vector3(0,1.9,0),Vector3(7.,3.8,9.),siding)
	_roof(n,8.5,10.2,3.62,5.7,roof)
	_box(n,Vector3(0,5.66,0),Vector3(.16,.21,10.35),roof)
	_box(n,Vector3(.8,1.01,4.55),Vector3(1.03,2.02,.18),"554a3a")
	for x: float in [-2.,2.22]:
		_box(n,Vector3(x,1.9,4.57),Vector3(1.22,1.05,.17),"625a4d")
		_box(n,Vector3(x,1.9,4.67),Vector3(.97,.79,.045),"455b5a")
	_box(n,Vector3(0,2.91,5.11),Vector3(5.7,.26,1.42),roof)
	_box(n,Vector3(0,.16,5.17),Vector3(6.,.32,1.28),"8e8065")

func _hamlet(row: Dictionary) -> void:
	var at := _v(row.origin_xz)
	_path(row.trail,3.6,"9a8d71")
	for v: Array in row.cottages:
		_cottage(at+Vector2(v[0],v[1]),float(v[2]),int(v[3]))
	if row.orchard:
		for i: int in 3:
			for j: int in 4:
				var p := _land(at+Vector2(41+i*10.,-57+j*8.0))
				_cone(group,p+Vector3.UP*1.35,2.7,.21,.17,"665a42",6)
				var m := SphereMesh.new()
				m.radius = 2.6
				m.height = 3.9
				m.radial_segments = 7
				m.rings = 4
				_mesh(group,m,p+Vector3.UP*3.7,["4e643c","5c7041","63794b"][(i+j)%3])
	else:
		for i: int in 3:
			var p := _land(at+Vector2(11+i*5.,49+i*3.))
			_box(group,p+Vector3.UP*.55,Vector3(3.,1.1,2.1),"9a8160")

func _camp() -> void:
	_path(layout.camp.access,4.3,"8f8669")
	for v: Array in layout.camp.stores:
		var at := _v(v)
		var n := Node3D.new()
		group.add_child(n)
		n.position = _land(at)
		n.rotation.y = v[2]
		_box(n,Vector3(0,1.83,0),Vector3(9.5,3.66,6.),"777d63")
		_roof(n,10.4,6.8,3.56,4.9,"616651")
		_box(n,Vector3(0,1.2,3.08),Vector3(2.2,2.4,.2),"494d3f")
		_box(n,Vector3(0,.16,3.67),Vector3(5.,.32,1.25),"93836a")
	var center := _land(_v(layout.camp.center_xz))
	_rod(group,center,center+Vector3.UP*7.4,.13,"60594a")
	_box(group,center+Vector3(.86,6.66,0),Vector3(1.72,1.13,.075),"9b826b")

func _ridge() -> void:
	_path(layout.uplands.trail,2.6,"948365")
	_path(layout.uplands.shelter_trail,2.5,"8c7b63")
	var foot := _land(_v(layout.uplands.lookout_xz))
	for x: float in [-2.4,2.4]:
		for z: float in [-2.4,2.4]:
			var top := foot+Vector3(x*.70,10.3,z*.70)
			var ground := _land(Vector2(foot.x+x,foot.z+z))
			_box(group,ground+Vector3.UP*.23,Vector3(.83,.58,.83),"88816b")
			_rod(group,ground+Vector3.UP*.31,top,.18,"5f5140")
		for sign_value: float in [-1.,1.]:
			_rod(group,foot+Vector3(x*.89,3.0,sign_value*2.0),foot+Vector3(x*.71,9.8,-sign_value*1.76),.105,"74624b")
	var lookout := Node3D.new()
	group.add_child(lookout)
	lookout.position = foot+Vector3.UP*10.25
	_box(lookout,Vector3.ZERO,Vector3(5.7,.40,5.7),"746853")
	_box(lookout,Vector3(0,1.5,0),Vector3(3.95,2.86,3.95),"b0a083")
	_roof(lookout,4.65,4.63,2.93,3.91,"52605b")
	for dx: float in [-1.98,1.98]:
		_box(lookout,Vector3(dx,1.92,0),Vector3(.12,1.03,2.78),"515b56")
	for dz: float in [-1.98,1.98]:
		_box(lookout,Vector3(0,1.92,dz),Vector3(2.79,1.03,.12),"515b56")
	for dx: float in [-2.68,2.68]:
		_box(lookout,Vector3(dx,.91,0),Vector3(.16,.16,5.4),"6e5d45")
		_box(lookout,Vector3(0,.91,dx),Vector3(5.4,.16,.16),"6e5d45")
	var weather := _land(_v(layout.uplands.weather_xz))
	_rod(group,weather,weather+Vector3.UP*9.,.135,"5b605a")
	_rod(group,weather+Vector3(-1.3,8.65,0),weather+Vector3(1.3,8.65,0),.08,"7c7765")
	_rod(group,weather+Vector3(0,8.65,-1.3),weather+Vector3(0,8.65,1.3),.08,"7c7765")
	for p: Vector3 in [Vector3(-1.3,8.69,0),Vector3(1.3,8.69,0),Vector3(0,8.69,-1.3),Vector3(0,8.69,1.3)]:
		_cone(group,weather+p,.26,.23,.10,"716454",8)
	var white_box := _land(Vector2(weather.x+5,weather.z+2))
	for x: float in [-.58,.58]:
		for z: float in [-.5,.5]:
			_box(group,white_box+Vector3(x,.60,z),Vector3(.13,1.25,.13),"656960")
	_box(group,white_box+Vector3.UP*1.44,Vector3(1.44,.63,1.27),"d0cec0")
	for i: int in 4:
		_box(group,white_box+Vector3(0,1.18+i*.12,.66),Vector3(1.38,.035,.045),"bab9a8")
	_box(group,white_box+Vector3.UP*1.80,Vector3(1.55,.15,1.35),"e1d9c3")
	# Inert hilltop installation: a filled scenic plinth and non-moving shelter.
	var shelter := _land(_v(layout.uplands.shelter_xz))
	_cone(group,shelter+Vector3.UP*.40,.85,4.15,3.96,"7d7c70",12)
	_box(group,shelter+Vector3(0,1.16,.83),Vector3(4.6,1.55,3.15),"a19b86")
	_box(group,shelter+Vector3(0,2.09,.83),Vector3(4.9,.52,3.49),"88897e")
	_box(group,shelter+Vector3(0,1.21,2.42),Vector3(1.65,.49,.10),"5c615b")

func _breakwater() -> void:
	var points: Array = layout.breakwater.centerline_xz
	var rail_y := 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 23914
	for i: int in points.size()-1:
		var a := _v(points[i])
		var b := _v(points[i+1])
		var delta := b-a
		var side := delta.orthogonal().normalized()
		var div := maxi(1,ceili(delta.length()/5.5))
		for k: int in div:
			var c := a.lerp(b,(float(k)+.5)/div)
			var pos := Vector3(c.x,rail_y,c.y)
			var slab := _box(group,pos,Vector3(6.25,.59,delta.length()/div+.88),"9b9985")
			slab.rotation.y = atan2(delta.x,delta.y)
			var core := _box(group,pos-Vector3.UP*1.47,Vector3(8.09,2.6,delta.length()/div+1.02),"6e7771")
			core.rotation.y = slab.rotation.y
			for sg: float in [-1.,1.]:
				for band: int in 2:
					var foot := c+side*sg*(5.1+float(band)*2.85)+delta.normalized()*rng.randf_range(-1.5,1.5)
					var pos2 := Vector3(foot.x,.59-float(band)*.72,foot.y)
					var boulder := _cone(group,pos2,rng.randf_range(1.8,2.85),rng.randf_range(2.2,2.9),rng.randf_range(1.15,1.9),["77796c","7e8177","6c776d"][(k+band+i)%3],5)
					boulder.rotation = Vector3(rng.randf_range(-.15,.15),rng.randf_range(-PI,PI),rng.randf_range(-.20,.20))
	var beacon := _v(layout.breakwater.beacon_xz)
	var p := Vector3(beacon.x,rail_y+.29,beacon.y)
	var lighthouse := Node3D.new()
	lighthouse.name = "SouthHarborLighthouse"
	group.add_child(lighthouse)
	lighthouse.position = p
	_cone(lighthouse,Vector3.UP*.34,.67,4.6,4.3,"a19b86",16)
	_cone(lighthouse,Vector3.UP*6.68,12.65,2.88,2.15,"d2ccba",16)
	_cone(lighthouse,Vector3.UP*3.54,.25,2.78,2.79,"beb7a6",16)
	_cone(lighthouse,Vector3.UP*10.94,1.36,2.32,2.27,"8c6355",16)
	_cone(lighthouse,Vector3.UP*13.08,.58,2.48,2.53,"687074",16)
	_cone(lighthouse,Vector3.UP*14.60,2.52,1.91,1.91,"516d75",12)
	_cone(lighthouse,Vector3.UP*16.38,1.12,2.33,.37,"525c5a",12)
	_rod(lighthouse,Vector3.UP*16.5,Vector3.UP*18.16,.085,"505b59")
	for i: int in 8:
		var u := TAU*float(i)/8.
		var d := Vector3(cos(u),0,sin(u))
		_rod(lighthouse,d*1.96+Vector3.UP*13.27,d*1.96+Vector3.UP*15.93,.10,"5b6461")
	for step: int in 4:
		_box(lighthouse,Vector3(0,.19+float(step)*.105,3.75-float(step)*.28),Vector3(1.85,.15,.35),"928b77")
	_box(lighthouse,Vector3(0,1.62,2.84),Vector3(1.08,1.95,.16),"56635d")
