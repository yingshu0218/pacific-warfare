extends "res://scenes/ships/visual_study/ship_exterior_geometry.gd"
## Dated static game exhibit, not a technical scan. Bow -Z and design waterline y=0.
const FIT := preload("res://scripts/presentation/models/fitted_archive_exterior.gd")
const MAIN_ART := preload("res://assets/naval/weapons/armory/jp_takao_203mm_rebuilt.tscn")

const HALF_LENGTH: float = 101.88
const HALF_BEAM: float = 10.365
const DRAFT: float = 6.32
const AFT_HOUSE_ROOF: float = 9.44
const CENTER_HOUSE_ROOF: float = 10.24
const CONTOUR: Array[Vector4] = [
	Vector4(-HALF_LENGTH,0.02,9.45,0.02),Vector4(-100,1.23,9.26,0.36),
	Vector4(-97,2.46,8.99,1.26),Vector4(-92,3.94,8.50,2.70),
	Vector4(-85,5.34,7.95,4.09),Vector4(-75,7.20,7.44,6.23),
	Vector4(-63,8.50,7.11,7.82),Vector4(-50,9.45,6.96,8.98),
	Vector4(-36,10.13,6.89,9.92),Vector4(-19,HALF_BEAM,6.86,10.16),
	Vector4(0,HALF_BEAM,6.79,10.18),Vector4(18,10.29,6.68,10.01),
	Vector4(34,9.96,6.47,9.61),Vector4(48,9.40,6.18,8.84),
	Vector4(60,8.58,5.87,7.85),Vector4(73,7.28,5.35,6.35),
	Vector4(84,5.92,5.02,4.90),Vector4(93,4.35,4.92,3.38),
	Vector4(98,2.90,4.93,1.75),Vector4(100.5,1.57,4.96,0.85),
	Vector4(HALF_LENGTH,0.25,4.98,0.14),
]


func _stations() -> Array[Vector4]:
	return CONTOUR


func _half_length() -> float:
	return HALF_LENGTH


func _draft() -> float:
	return DRAFT


func _section(row: Vector4, side: float) -> PackedVector3Array:
	var section: PackedVector3Array = super._section(row,side)
	var forward_rake: float = 5.4*smoothstep(0.0,1.0,(-row.x-80.0)/(HALF_LENGTH-80.0))
	var tuck: float = 2.5*smoothstep(0.0,1.0,(row.x-91.0)/(HALF_LENGTH-91.0))
	for index: int in range(section.size() - 1):
		var p: Vector3 = section[index]
		p.z += (forward_rake-tuck)*(1.0-float(index)/5.0)
		section[index] = p
	return section


func _ready() -> void:
	_steel = _paint("6e7a80")
	_deck = _paint("666964")
	_upper = _paint("849094")
	_dark = _paint("2e373b")
	_hull_side = _paint("67747a")
	_underbody = _paint("764748")
	_group = _layer("Hull and deck")
	_hull()
	_group = _layer("Bridge and deckhouses")
	_bridge()
	_group = _layer("Funnels and masts")
	_funnels()
	_group = _layer("Static exterior silhouettes")
	_silhouettes()
	_group = _layer("Deck furniture and railings")
	_deck_details()
	_group = _layer("Underwater fittings")
	_underwater()


func _bridge() -> void:
	# Layered deckhouse silhouette; dark inserts are exterior glass, not openings.
	_octagon("Bridge lower deckhouse",Vector3(0,9.0,-24.6),15.2,4.6,23.6,2.4,_steel,0.9)
	_octagon("Bridge root ledge",Vector3(0,11.25,-25.5),14.25,.36,21.3,2.2,_upper,.98)
	_takao_loft("TakaoBridgeTower",[
		Vector4(11.16,6.73,9.85,-26.69),
		Vector4(14.05,6.19,8.51,-27.04),
		Vector4(17.53,5.37,7.11,-27.91),
		Vector4(20.26,4.36,4.33,-29.59)],1.6,_steel)
	_octagon("Bridge wraparound platform",Vector3(0,17.57,-28.32),12.2,.61,13.4,1.6,_upper,.98)
	_octagon("Bridge middle enclosure",Vector3(0,18.08,-29.10),8.9,4.10,8.8,1.25,_steel,.99)
	_takao_window_gallery("TakaoMainWindows",20.1,-29.92,5.33,4.51,1.22)
	_octagon("TakaoBridgeRoof",Vector3(0,21.79,-29.92),11.04,.51,9.36,1.35,_upper,.89)
	_octagon("Lookout roof step",Vector3(0,22.08,-29.04),7.4,.20,7.05,1.17,_steel)
	_takao_window_gallery("TakaoUpperWindows",22.15,-29.63,2.88,2.89,.62)
	_octagon("Bridge crown",Vector3(0,23.91,-29.63),6.07,.48,6.08,.74,_upper,.87)
	_octagon("Upper lookout base",Vector3(0,24.55,-28.56),3.9,1.05,3.58,.66,_steel,.97)
	_pipe("Top lookout silhouette",Vector3(0,25.76,-28.56),1.4,1.46,1.35,1.03,_steel)
	for side: float in [-1.,1.]:
		_octagon("TakaoBridgeWing",Vector3(side*5.95,17.58,-28.72),3.75,.68,6.22,.70,_steel)
		_spar("Bridge wing knee",Vector3(side*4.48,15.85,-28.63),Vector3(side*7.05,17.29,-28.63),.31,_steel)
		_takao_rail(Vector3(side*7.70,17.89,-30.70),Vector3(side*7.70,17.89,-26.70),3)
		_octagon("Low forward side ledge",Vector3(side*5.85,13.89,-31.92),3.65,.43,5.06,.62,_steel)
		_spar("Low side ledge knee",Vector3(side*4.7,12.55,-31.80),Vector3(side*6.08,13.77,-31.80),.27,_steel)
		_takao_rail(Vector3(side*7.50,14.10,-33.6),Vector3(side*7.50,14.10,-30.22),3)
		_box("Bridge access door",Vector3(side*5.96,14.9,-25.98),Vector3(.19,1.65,.78),_dark)
		_box("Bridge access door face",Vector3(side*6.07,14.9,-25.98),Vector3(.075,1.46,.57),_upper)
	_octagon("Long center deckhouse",Vector3(0,8.49,3.9),16.25,3.5,35,1.8,_steel,0.94)
	_octagon("After deckhouse",Vector3(0,7.79,25.5),14.3,3.3,24,2.3,_steel)
	_octagon("After overlook",Vector3(0,10.61,24.5),8.4,2.39,8.55,1.1,_steel,.88)
	_takao_window_gallery("TakaoAftWindows",11.73,24.17,3.49,3.53,.74)
	_octagon("After overlook roof",Vector3(0,13.41,24.17),7.32,.43,7.35,.90,_upper,.96)
	for side: float in [-1.0,1.0]:
		_takao_rail(Vector3(side*3.37,13.62,22.1),Vector3(side*3.37,13.62,26.25),3)


func _takao_outline(x: float, z: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-x+cut,-z),Vector2(x-cut,-z),Vector2(x,-z+cut),Vector2(x,z-cut),
		Vector2(x-cut,z),Vector2(-x+cut,z),Vector2(-x,z-cut),Vector2(-x,-z+cut)])


func _takao_loft(label: String, tiers: Array[Vector4], cut: float, material: Material) -> void:
	# tier = height, half width, half length, center along the deck
	var rings: Array[PackedVector3Array] = []
	for tier: Vector4 in tiers:
		var ring := PackedVector3Array()
		for p: Vector2 in _takao_outline(tier.y,tier.z,cut):
			ring.append(Vector3(p.x,tier.x,p.y+tier.w))
		rings.append(ring)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for floor_index: int in range(rings.size()-1):
		for i: int in range(8):
			var j: int = (i+1)%8
			var a: Vector3 = rings[floor_index][i]
			var b: Vector3 = rings[floor_index][j]
			var ab: Vector3 = b-a
			_quad(surface,a,b,rings[floor_index+1][j],rings[floor_index+1][i],Vector3(ab.z,0,-ab.x))
	for i: int in range(8):
		var j: int = (i+1)%8
		_tri(surface,Vector3(0,tiers[0].x,tiers[0].w),rings[0][i],rings[0][j],Vector3.DOWN)
		_tri(surface,Vector3(0,tiers[-1].x,tiers[-1].w),rings[-1][i],rings[-1][j],Vector3.UP)
	_commit(label,surface,material)


func _takao_window_gallery(label: String, base: float, z: float, x: float, depth: float, cut: float) -> void:
	_octagon(label+" Enclosure",Vector3(0,base+.76,z),x*2,1.52,depth*2,cut,_steel)
	var path: PackedVector2Array = _takao_outline(x,depth,cut)
	for face: int in [0,1,2,6,7]:
		var a: Vector2 = path[face]
		var b: Vector2 = path[face+1] if face < 7 else path[0]
		var edge: Vector2 = b-a
		var n: Vector2 = Vector2(edge.y,-edge.x).normalized()
		var panes: int = maxi(1,roundi(edge.length()/1.03))
		var pane_width: float = edge.length()/panes-.12
		for i: int in range(panes):
			var p: Vector2 = a.lerp(b,(i+.5)/panes)+n*.018
			var pane := _box(label+" Pane",Vector3(p.x,base+.81,z+p.y),Vector3(pane_width,.73,.047),_dark)
			pane.rotation.y = -edge.angle()
		var rail_start := Vector3(a.x+n.x*.03,base+.39,z+a.y+n.y*.03)
		var rail_end := Vector3(b.x+n.x*.03,base+.39,z+b.y+n.y*.03)
		_spar(label+" Sill",rail_start,rail_end,.085,_upper)


func _takao_rail(a: Vector3, b: Vector3, count: int) -> void:
	for i: int in range(count+1):
		var p: Vector3 = a.lerp(b,float(i)/count)
		_spar("Upperworks stanchion",p-Vector3.UP*.04,p+Vector3.UP*.65,.085,_steel)
	_spar("Upperworks rail",a+Vector3.UP*.62,b+Vector3.UP*.62,.085,_upper)


func _funnels() -> void:
	# Swept front stack, not a uniformly tilted cylinder. Funnels are visual meshes.
	_takao_stack("TakaoForwardStack",[
		Vector4(9.95,-10.4,3.26,4.52), Vector4(11.1,-10.36,3.53,4.59),
		Vector4(14.7,-10.02,3.38,4.32), Vector4(17.5,-9.18,3.21,4.06),
		Vector4(19.4,-8.18,3.04,3.82), Vector4(20.62,-7.52,2.98,3.72)])
	_takao_stack("TakaoAfterStack",[
		Vector4(10.19,4.57,2.66,3.18), Vector4(11.21,4.59,2.70,3.18),
		Vector4(15.6,4.68,2.48,2.93), Vector4(18.54,4.77,2.34,2.80),
		Vector4(19.49,4.78,2.31,2.77)])
	for side: float in [-1.,1.]:
		_takao_funnel_relief(side,-10.4,3.43,17.85)
		_takao_funnel_relief(side,4.59,2.58,16.67)
		for z: float in [-4.4,9.8,13.7]:
			_octagon("Vent trunk",Vector3(side*3.86,11.06,z),1.25,1.69,1.3,.16,_steel)
			_octagon("Vent hood",Vector3(side*3.86,11.97,z),1.41,.46,1.55,.23,_upper,.80)
			for j: int in range(3):
				_box("Vent relief",Vector3(side*3.86,11.06+j*.17,z+.652),Vector3(.75,.065,.044),_dark)
	_mast(-16.85,10.1,35.5,2.05,1.0)
	_octagon("After mast deck seat",Vector3(0,7.36,40.5),9.1,2.1,5.8,.74,_steel)
	_mast(40.0,8.21,33.5,3.36,-1.0)


func _takao_stack(label: String, sections: Array[Vector4]) -> void:
	# section = height, aft offset, transverse and longitudinal radius
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_smooth_group(0)
	for k: int in range(sections.size()-1):
		for i: int in range(14):
			var a: float = TAU*i/14.
			var b: float = TAU*(i+1)/14.
			_quad(s,_takao_stack_point(sections[k],a),_takao_stack_point(sections[k],b),
				_takao_stack_point(sections[k+1],b),_takao_stack_point(sections[k+1],a),
				Vector3(cos((a+b)*.5),0,sin((a+b)*.5)))
	_commit(label,s,_steel)
	var top: Vector4 = sections[-1]
	_pipe(label+" Collar",Vector3(0,top.x+.035,top.y),.38,top.z+.11,top.z+.12,top.w/top.z,_upper)
	# Thick dark outer rim and recessed shadow well, for a legible top view only.
	var cap := SurfaceTool.new()
	cap.begin(Mesh.PRIMITIVE_TRIANGLES)
	cap.set_smooth_group(-1)
	var lower := Vector4(top.x+.22,top.y+.05,top.z+.115,top.w+.115)
	var outer := Vector4(top.x+.77,top.y+.05,top.z+.08,top.w+.08)
	var inner := Vector4(outer.x,outer.y,outer.z-.23,outer.w-.23)
	var well := Vector4(top.x+.28,inner.y,inner.z-.05,inner.w-.05)
	for i: int in range(14):
		var a: float = TAU*i/14.
		var b: float = TAU*(i+1)/14.
		var out := Vector3(cos((a+b)*.5),0,sin((a+b)*.5))
		_quad(cap,_takao_stack_point(lower,a),_takao_stack_point(lower,b),
			_takao_stack_point(outer,b),_takao_stack_point(outer,a),out)
		_quad(cap,_takao_stack_point(outer,a),_takao_stack_point(outer,b),
			_takao_stack_point(inner,b),_takao_stack_point(inner,a),Vector3.UP)
		_quad(cap,_takao_stack_point(inner,a),_takao_stack_point(inner,b),
			_takao_stack_point(well,b),_takao_stack_point(well,a),-out)
		_tri(cap,Vector3(0,well.x,well.y),_takao_stack_point(well,a),_takao_stack_point(well,b),Vector3.UP)
	_commit(label+" Charcoal rim",cap,_dark)


func _takao_stack_point(s: Vector4, angle: float) -> Vector3:
	return Vector3(cos(angle)*s.z,s.x,s.y+sin(angle)*s.w)


func _takao_funnel_relief(side: float, z: float, x: float, top: float) -> void:
	for offset: float in [-.36,.29]:
		var base := Vector3(side*x,10.19,z+offset)
		var knee := base+Vector3(0,3.0,0)
		var tip := Vector3(side*(x-.24),top,z+offset+.49)
		_spar("Stack exterior relief",base,knee,.16,_upper)
		_spar("Stack exterior relief",knee,tip,.16,_upper)
		_spar("Stack relief return",tip,tip-Vector3(side*.23,0,0),.16,_upper)


func _mast(z: float, start: float, tip: float, root_spread: float, sign_yard: float) -> void:
	var shoulder := Vector3(0,tip-7.75,z+.9)
	_spar("Mast lower trunk",Vector3(0,start,z),shoulder,.49,_steel)
	_spar("Mast upper pole",shoulder,Vector3(0,tip,z+1.28),.23,_steel)
	var deck_y: float = shoulder.y-.90
	for side: float in [-1.0,1.0]:
		_spar("Mast raked tripod leg",Vector3(side*root_spread,start,z+2.02),shoulder-Vector3.UP*.78,.31,_steel)
	_spar("Mast long yard",Vector3(-4.45*sign_yard,tip-5.25,z+1.04),Vector3(2.67*sign_yard,tip-5.55,z+1.04),.13,_dark)
	_spar("Mast short yard",Vector3(-1.75,tip-1.67,z+1.19),Vector3(1.63,tip-1.67,z+1.19),.10,_steel)
	_octagon("TakaoMastPlatform",Vector3(0,deck_y,z+.88),3.06,.35,3.31,.62,_steel)
	for side: float in [-1.,1.]:
		_takao_rail(Vector3(side*1.44,deck_y+.17,z-.05),Vector3(side*1.44,deck_y+.17,z+1.97),2)


func _silhouettes() -> void:
	for index: int in range(5):
		var z: float = [-62.0,-52.8,-44.9,47.0,58.1][index]
		var rise: float = [0.71,3.64,0.82,3.36,0.69][index]
		var y: float = _deck_height(z)
		_pipe("Main visual seat",Vector3(0,y+rise*0.5-0.09,z),rise,3.05,2.82,1.0,_steel)
		var facing: float = -1.0 if index < 2 else 1.0
		FIT.put(self,"main_%02d" % (index+1),Vector3(0,y+rise-.07,z),Vector3(0,0,facing),
			MAIN_ART,Vector3(2.70,2.61,3.10),.34 if index == 2 else .52)
	for side: float in [-1.0,1.0]:
		for z: float in [-11,12]:
			var p := Vector3(side*7.38,9.46,z)
			_pipe("Outboard silhouette platform",p-Vector3.UP*1.28,2.8,1.79,1.58,1.06,_steel)
			_octagon("Small exterior cover",p,3.5,1.55,4.4,0.62,_upper)
	_takao_aircraft_area()

func _takao_aircraft_area() -> void:
	# Static exhibit trim on the existing roof; no inferred handling mechanism.
	var top: float = AFT_HOUSE_ROOF + .13
	var pos := Vector3(0,AFT_HOUSE_ROOF+.055,33.15)
	_octagon("TakaoAviationFloor",pos,11.95,.15,8.22,.83,_deck,.98)
	for side: float in [-1.0,1.0]:
		_box("TakaoInsetStrip", Vector3(side*2.85,top+.034,33.08),Vector3(.13,.082,6.66),_upper)
		_box("TakaoOuterTrim", Vector3(side*5.25,top+.031,33.15),Vector3(.10,.072,6.42),_steel)
		for z: float in [30.05,36.05]:
			_octagon("TiedownRelief", Vector3(side*4.25,top+.06,z),.46,.12,.50,.12,_dark)
	_spar("After mast handling boom",Vector3(0,16.0,40.7),Vector3(-4.99,13.4,22.7),0.35,_dark)


func _deck_details() -> void:
	for side: float in [-1.0,1.0]:
		for index: int in range(2,CONTOUR.size()-2):
			var a: Vector4 = CONTOUR[index]
			var b: Vector4 = CONTOUR[index+1]
			var start := Vector3(side*(a.y-0.22),a.z,a.x)
			var finish := Vector3(side*(b.y-0.22),b.z,b.x)
			_spar("Top deck rail",start+Vector3.UP*0.99,finish+Vector3.UP*0.99,0.10,_upper)
			_spar("Lower deck rail",start+Vector3.UP*0.48,finish+Vector3.UP*0.48,0.07,_steel)
			var count: int = ceili(start.distance_to(finish)/3.32)
			for i: int in range(count):
				var v: Vector3 = start.lerp(finish,float(i)/count)
				_spar("Deck stanchion",v,v+Vector3.UP,0.10,_steel)
		for z: float in [-1.6,7.2]:
			_takao_boat(side, z, 1.0 if z < 0 else .91)
		_spar("Foredeck chain silhouette",Vector3(side*0.81,_deck_height(-87)+0.08,-87),Vector3(side*1.03,_deck_height(-97)+0.08,-97),0.16,_dark)
		for z: float in [-87.0,-81.0,87.0,93.0]:
			var p := Vector3(side*2.25,_deck_height(z)+0.30,z)
			_pipe("Deck bollard",p,0.70,0.25,0.23,1.0,_dark)
	_octagon("Foredeck windlass cover",Vector3(0,_deck_height(-87)+0.40,-87),3.25,0.84,2.65,0.46,_steel)
	_spar("Stern staff",Vector3(0,4.95,98.7),Vector3(0,8.85,98.7),0.12,_steel)
	_spar("Bow staff",Vector3(0,9.23,-94.1),Vector3(0,12.4,-94.1),0.095,_steel)


func _takao_boat(side: float, z: float, proportion: float) -> void:
	var x: float = side*6.03
	var support_top: float = CENTER_HOUSE_ROOF+.19
	for offset: float in [-1.43,1.43]:
		_box("TakaoBoatCradle",Vector3(x,CENTER_HOUSE_ROOF+.09,z+offset),Vector3(1.42,.20,.48),_dark)
	var design: PackedVector2Array = PackedVector2Array([
		Vector2(0,-1), Vector2(.68,-.70), Vector2(.99,-.21), Vector2(.93,.48),
		Vector2(.57,.86), Vector2(0,.91), Vector2(-.57,.86), Vector2(-.93,.48),
		Vector2(-.99,-.21), Vector2(-.68,-.70)])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for j: int in range(design.size()):
		var a: Vector2 = design[j]*Vector2(.98,3.46*proportion)
		var b: Vector2 = design[(j+1)%design.size()]*Vector2(.98,3.46*proportion)
		var low_a := Vector3(a.x*.54,0,a.y*.85)
		var low_b := Vector3(b.x*.54,0,b.y*.85)
		var up_a := Vector3(a.x,.76,a.y)
		var up_b := Vector3(b.x,.76,b.y)
		var inside_a := Vector3(a.x*.85,.71,a.y*.86)
		var inside_b := Vector3(b.x*.85,.71,b.y*.86)
		var outward := Vector3(a.x+b.x,0,a.y+b.y)
		_quad(st,low_a,low_b,up_b,up_a,outward)
		_quad(st,up_a,up_b,inside_b,inside_a,Vector3.UP)
		var floor_a := Vector3(a.x*.64,.40,a.y*.76)
		var floor_b := Vector3(b.x*.64,.40,b.y*.76)
		_quad(st,inside_a,inside_b,floor_b,floor_a,-outward)
		_tri(st,Vector3(0,.40,0),floor_a,floor_b,Vector3.UP)
		_tri(st,Vector3.ZERO,low_a,low_b,Vector3.DOWN)
	_commit("TakaoBoatShell",st,_upper)
	(_group.get_child(-1) as Node3D).position = Vector3(x,support_top,z)
	for offset: float in [-1.16,.05,1.08]:
		_box("BoatBench",Vector3(x,support_top+.56,z+offset*proportion),Vector3(1.18,.13,.18),_deck)


func _underwater() -> void:
	# Simplified attached display details, not surveyed mechanical parts.
	_octagon("Stern rudder silhouette",Vector3(0,-2.17,94.2),0.61,4.25,4.65,0.24,_underbody)
	for x: float in [-3.55,-1.79,1.79,3.55]:
		var z: float = 83.7 if absf(x) > 3.0 else 88.5
		var p := Vector3(x,-2.63,z)
		_spar("Underbody fitting support",Vector3(x*0.72,-1.3,z-8.8),p,0.32,_underbody)
		var hub: MeshInstance3D = _pipe("Underbody silhouette hub",p,0.9,0.31,0.28,1.0,_underbody)
		hub.rotation.x = PI/2
		for i: int in range(3):
			var a: float = TAU*float(i)/3.0
			var dir := Vector3(cos(a),sin(a),0)
			_spar("Underbody blade silhouette",p+dir*0.14,p+dir*1.15+Vector3.BACK*0.12,0.27,_underbody)
