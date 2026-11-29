extends "res://scripts/qingjia/qj03_props/coastland_exterior.gd"
## Visual footbridge and shoreline dressing. Uses the existing terrain datum;
## nothing alters navigation, agent routing, or maritime simulation.
var chart: Dictionary
var displayed_crossings: int = 0
var shore_detail: int = 0

func _ready() -> void:
	# Build is invoked explicitly once the compiled QJ04 chart is available.
	pass

func build(data: Dictionary) -> void:
	chart = data
	for row: Dictionary in chart.source.get("island_crossings",[]):
		_bridge(row)
		_path(row.main_path, 2.7)
		_path(row.island_path, 2.7)
		_rest_area(_xz(row.plaza))
		displayed_crossings += 1
	for island: Dictionary in chart.islands:
		if str(island.id) != "qingjia_main": _shore_dressing(island)
	_emit_meshes()

func _emit_meshes() -> void:
	for key: String in _surfaces:
		var mesh := MeshInstance3D.new()
		mesh.name = "Islet_" + key
		mesh.mesh = _surfaces[key].commit()
		var tint := StandardMaterial3D.new()
		tint.albedo_color = PALETTE[key]
		tint.roughness = .95
		mesh.material_override = tint
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mesh)
	_surfaces.clear()

static func _xz(p: Array) -> Vector3:
	return Vector3(p[0],0.,p[1])

func _height(p: Vector3) -> float:
	return TerrainQueries.height_data(chart, p)

func deck_point(row: Dictionary, t: float) -> Vector3:
	var a := _xz(row.ends_xz[0])
	var b := _xz(row.ends_xz[1])
	var p := a.lerp(b,t)
	var regular := float(row.deck_m)
	var edge := 1.0-smoothstep(0.0,.135,minf(t,1.-t))
	p.y = lerpf(regular, _height(a if t<.5 else b)+.06,edge)
	return p

func _beam(a: Vector3, b: Vector3, width: float, depth: float, key: String) -> void:
	var v := b-a
	if v.length_squared()<.0001: return
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width,depth,v.length())
	_add(mesh, Transform3D(Basis.looking_at(v.normalized(),Vector3.UP),a.lerp(b,.5)),key)

func _bridge(row: Dictionary) -> void:
	var a := _xz(row.ends_xz[0])
	var b := _xz(row.ends_xz[1])
	var direction := (b-a).normalized()
	var right := Vector3(direction.z,0.,-direction.x)
	var yaw := atan2(direction.x,direction.z)
	var plank_count := ceili(a.distance_to(b)/1.16)
	for i: int in plank_count:
		var p := deck_point(row,(i+.5)/plank_count)
		var swell := .03*sin(i*1.71)
		_box(p+Vector3.UP*swell,Vector3(4.72,.23,a.distance_to(b)/plank_count-.033),"wood" if i%8<6 else "linen",Vector3(0,yaw,0))
	var bays := ceili(a.distance_to(b)/8.5)
	for i: int in range(bays+1):
		var p := deck_point(row,float(i)/bays)
		for side: float in [-1.,1.]:
			var post := p+right*2.11*side
			var bottom := minf(-2.4,_height(post)-.28)
			if TerrainQueries.land_data(chart,post): bottom = _height(post)-.24
			_box(Vector3(post.x,(p.y+1.16+bottom)*.5,post.z),Vector3(.29,maxf(.13,p.y+1.16-bottom),.29),"wood",Vector3(0,yaw,0))
			if i<bays:
				var q := deck_point(row,float(i+1)/bays)+right*2.11*side
				_beam(post+Vector3.UP*1.02,q+Vector3.UP*1.02,.19,.17,"wood")
				_beam(post+Vector3.UP*.54,q+Vector3.UP*.54,.085,.092,"linen")
		if i%2==0:
			_box(p-Vector3.UP*.31, Vector3(5.12,.32,.35),"wood",Vector3(0,yaw,0))
		if i in [0,bays]:
			for side: float in [-1.,1.]:
				_box(p+right*2.5*side-Vector3.UP*.48,Vector3(.76,1.07,2.4),"dark_cement",Vector3(0,yaw,0))

func _path(points: Array, width: float) -> void:
	for i: int in range(1,points.size()):
		var from := _xz(points[i-1])
		var to := _xz(points[i])
		var count := ceili(from.distance_to(to)/3.)
		for j: int in count:
			var a := from.lerp(to,float(j)/count)
			var b := from.lerp(to,float(j+1)/count)
			a.y = _height(a)+.06
			b.y = _height(b)+.06
			# The bridge end is already its own terrain-matched deck.
			_beam(a,b,width,.12,"linen")

func _rest_area(p: Vector3) -> void:
	p.y = _height(p)
	_cylinder(p+Vector3.UP*.07,3.4,3.9,.24,"cement",13)
	for x: float in [-1.75,1.75]:
		for z: float in [-1.25,1.25]:
			_box(p+Vector3(x,1.28,z),Vector3(.19,2.55,.19),"wood")
	_box(p+Vector3(0,2.58,0),Vector3(4.15,.19,3.14),"linen",Vector3(0,0,.083))
	_box(p+Vector3(0,.51,.84),Vector3(2.45,.19,.53),"wood")
	_box(p+Vector3(.87,.25,.84),Vector3(.16,.5,.54),"wood")
	_box(p+Vector3(-.87,.25,.84),Vector3(.16,.5,.54),"wood")

func _shore_dressing(island: Dictionary) -> void:
	var coastline: Array = island.outline
	var c: Vector3 = island.vertices[0]
	for i: int in range(0,coastline.size(),2):
		var p: Vector3 = coastline[i].lerp(c,.084+.04*(.5+.5*sin(float(i)*1.7)))
		if _near_any_path(p): continue
		p.y = _height(p)
		var size := .95+1.15*(.5+.5*sin(float(i)*2.37))
		_rock(p,Vector3(size*2.7,size*.88,size*2.4),float(i)*.72,"rock_lite" if i%6==0 else "rock")
		shore_detail+=1
	for i: int in 24:
		var angle := float(i)*2.399963
		var radius := 32.+sqrt(float(i))*15.
		var p := c+Vector3(cos(angle)*radius,0.,sin(angle)*radius)
		if _near_any_path(p) or not TerrainQueries.land_data(chart,p): continue
		p.y = _height(p)
		if p.y < 3.4: continue
		var size := 2.3+4.0*(.5+.5*sin(i*3.13))
		_cylinder(p+Vector3.UP*size*.27,.14,.23,size*.54,"wood",5)
		_rock(p+Vector3.UP*size*.53,Vector3(size*.78,size*.50,size*.82),angle,"grass")
		_rock(p+Vector3.UP*size*.75,Vector3(size*.53,size*.49,size*.56),angle+.6,"grass")
		shore_detail+=1

func _near_any_path(p: Vector3) -> bool:
	for row: Dictionary in chart.source.island_crossings:
		if p.distance_squared_to(_xz(row.plaza)) < 16.*16.: return true
		for route: Array in [row.main_path,row.island_path,row.ends_xz]:
			for i: int in range(1,route.size()):
				var flat := Vector3(p.x,0.,p.z)
				var closest := Geometry3D.get_closest_point_to_segment(flat, _xz(route[i-1]), _xz(route[i]))
				if flat.distance_squared_to(closest)<14.*14.: return true
	return false
