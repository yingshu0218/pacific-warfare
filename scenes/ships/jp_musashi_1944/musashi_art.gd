extends "res://scenes/ships/yamato_class_archive/shared_outline.gd"
## Interpretive, nonfunctional October 1944 gallery exterior. No simulation dependencies.
const AFT_STEEL_Z := 72.5
const MAIN_CENTERS: Array[float] = [-51.05, -30.2, 64.0]
const INNER_STATIONS: Array[Vector2] = [Vector2(12.2,15.9),Vector2(21.1,18.0),Vector2(30.4,15.9)]
const OUTER_STATIONS: Array[float] = [5.3,15.4,20.5,27.2]
const OUTER_DECK_Y := 13.18
const POSE := preload("res://scripts/presentation/models/archive_gun_rig.gd")

var rim: StandardMaterial3D
var glass: StandardMaterial3D
var seam: StandardMaterial3D
var canvas: StandardMaterial3D

func _ready() -> void:
	_hull_side = _paint("5d656b")
	_steel = _paint("697279")
	_upper = _paint("7f878a")
	_deck = _paint("454b4f")
	_dark = _paint("353d45")
	_underbody = _paint("633d40")
	rim = _paint("818788")
	glass = _paint("26343c")
	seam = _paint("363c41")
	canvas = _paint("7a7464")
	_group = _layer("Musashi continuous sheer")
	_hull()
	_aft_deck_finish()
	_group = _layer("Forecastle planking and fittings")
	_weather_rails(.84,4.0)
	_draw_planks()
	_bow_and_anchors()
	_build_bridge()
	_build_waist()
	_build_aft()
	_build_exhibits()
	set_meta("visual_reference","NHHC NH 63473; Alexpl October profile; Fujimi FH47 and WN4; Pit-Road W282")
	set_meta("configuration_date","1944-10")
	set_meta("art_only",true)

func _stations() -> Array[Vector4]:
	if not stations.is_empty():
		return stations
	var base: Array[Vector4] = super._stations().duplicate()
	stations.clear()
	for row: Vector4 in base:
		# Preserve the established class dimensions, but refine the top outline
		# and the run from the low waist into the forward rise for this exhibit.
		var shoulder: float = smoothstep(-131.5,-126.,row.x) * (1.0-smoothstep(-124.,-105.,row.x))
		var rise: float = smoothstep(-129.,-120.,row.x) * (1.0-smoothstep(-114.,-71.,row.x))
		stations.append(Vector4(row.x,row.y*(1.0+.16*shoulder),row.z+.24*rise,row.w))
	return stations

func _aft_deck_finish() -> void:
	var deck_art := SurfaceTool.new()
	deck_art.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[Vector4] = _stations()
	for i: int in range(rows.size()-1):
		var a: Vector4 = rows[i]
		var b: Vector4 = rows[i+1]
		if b.x <= AFT_STEEL_Z:
			continue
		if a.x < AFT_STEEL_Z:
			a = a.lerp(b,inverse_lerp(a.x,b.x,AFT_STEEL_Z))
		var wa: float = maxf(.01,a.y-.05)
		var wb: float = maxf(.01,b.y-.05)
		_quad(deck_art,Vector3(-wa,a.z+.035,a.x),Vector3(wa,a.z+.035,a.x),
			Vector3(wb,b.z+.035,b.x),Vector3(-wb,b.z+.035,b.x),Vector3.UP)
	_commit("Aft aircraft handling steel deck",deck_art,_paint("5e676c"))

func _draw_planks() -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := _stations()
	for i: int in range(rows.size()-1):
		var a: Vector4 = rows[i]
		var b: Vector4 = rows[i+1]
		if b.x <= FORE_STEEL_EDGE_Z or a.x >= AFT_STEEL_Z: continue
		if b.x > AFT_STEEL_Z:
			b = a.lerp(b,inverse_lerp(a.x,b.x,AFT_STEEL_Z))
		if a.x < FORE_STEEL_EDGE_Z:
			a = a.lerp(b,inverse_lerp(a.x,b.x,FORE_STEEL_EDGE_Z))
		for j: int in range(-24,25):
			var x: float = j*.76
			var w: float = absf(x)+.45
			if w>=maxf(a.y,b.y): continue
			var start: Vector4 = a
			var finish: Vector4 = b
			if w>minf(a.y,b.y):
				var cross: Vector4 = a.lerp(b,inverse_lerp(a.y,b.y,w))
				if a.y<b.y: start=cross
				else: finish=cross
			_quad(mesh,Vector3(x-.019,start.z+.019,start.x),Vector3(x+.019,start.z+.019,start.x),
				Vector3(x+.019,finish.z+.019,finish.x),Vector3(x-.019,finish.z+.019,finish.x),Vector3.UP)
	_commit("Inset longitudinal planking cues",mesh,seam)

func _bow_and_anchors() -> void:
	var rows:=_stations()
	for side: float in [-1.,1.]:
		for i: int in range(1,3):
			var a: Vector4 = rows[i]
			var b: Vector4 = rows[i+1]
			_deck_rail(Vector3(side*maxf(a.y-.21,.06),a.z,a.x),
				Vector3(side*maxf(b.y-.21,.06),b.z,b.x),1)
		_bow_hawse(side,-116.6)
		_bow_chain(side)
		for z: float in [-122.2,-113.4,-95.9]:
			var p := Vector3(side*minf(_beam_at(z)*.67,5.4),_deck_height(z)+.23,z)
			_octagon("Low mooring shoe",p-Vector3.UP*.10,1.20,.24,1.74,.32,_steel)
			for pz: float in [-.37,.37]:
				_pipe("Mooring head",p+Vector3(0,.20,pz),.46,.26,.24,1.,_steel)
		for z: float in [-90.,-81.,-42.,-32.,46.,56.,82.,101.]:
			var p := Vector3(side*_beam_at(z)*.72,_deck_height(z)+.22,z)
			_octagon("Folded hatch rim",p,1.76,.44,2.13,.29,_steel)
		var lean := Vector3(side*.68,_deck_height(-128.7)+.05,-128.7)
		_spar("Flagstaff foot stay",lean,Vector3(0,12.25,-130.0),.091,_steel)
	var at := Vector3(0,_deck_height(-130.15),-130.15)
	_pipe("Flagstaff mounting pad",at+Vector3.UP*.13,.28,.31,.22,1.,_steel)
	_spar("Jackstaff",at,at+Vector3.UP*4.55,.128,_dark)

func _bow_hawse(side: float,z: float) -> void:
	# Shaded shallow exterior relief, fitted to the visible swept hull face.
	var p: Vector3 = _bow_face_point(side,z,.31)
	var before: Vector3 = _bow_face_point(side,z-.4,.31)
	var after: Vector3 = _bow_face_point(side,z+.4,.31)
	var up: Vector3 = _bow_face_point(side,z,.51)-p
	var n: Vector3 = up.cross(after-before).normalized()*side
	var d: float = .125
	var rim_part := _pipe("Oval anchor recess rim",p+n*d,.21,1.13,1.06,.68,_steel)
	rim_part.quaternion=Quaternion(Vector3.UP,n)
	var dark_part := _pipe("Inset dark anchor recess",p+n*(d+.10),.048,.79,.78,.70,glass)
	dark_part.quaternion=rim_part.quaternion
	var below: Vector3 = p+n*.37-Vector3.UP*1.21
	_spar("Flat stowed anchor shank",p+n*.35+Vector3.UP*.30,below,.23,_dark)
	for t: float in [-1.,1.]:
		_spar("Flat anchor fluke",below,below+Vector3(0,.43,t*.59),.166,_steel)

func _bow_face_point(side: float,z: float,up: float) -> Vector3:
	var rows:=_stations()
	for i: int in range(1,rows.size()):
		if z<=rows[i].x:
			var a: PackedVector3Array = _section(rows[i-1],side)
			var b: PackedVector3Array = _section(rows[i],side)
			var f: float = inverse_lerp(rows[i-1].x,rows[i].x,z)
			return a[11].lerp(a[15],up).lerp(b[11].lerp(b[15],up),f)
	return Vector3.ZERO

func _bow_chain(side: float) -> void:
	var path := PackedVector2Array([Vector2(2.70,-122.7),Vector2(3.38,-119.4),Vector2(3.75,-114.8),
		Vector2(3.73,-108.0),Vector2(3.64,-100.1),Vector2(3.65,-95.9)])
	for i: int in range(path.size()-1):
		var a: Vector2=path[i]
		var b: Vector2=path[i+1]
		var parts: int=ceili(a.distance_to(b)/.45)
		for j: int in range(parts):
			var q: Vector2=a.lerp(b,float(j)/parts)
			var z: float=q.y
			var piece := _box("Deck chain link relief",Vector3(side*q.x,_deck_height(z)+.087,z),
				Vector3(.28 if j%2==0 else .15,.11,.42),_dark)
			piece.rotation.y=atan2(side*(b.x-a.x),b.y-a.y)
	var roller := Vector3(side*2.54,_deck_height(-123.0)+.16,-123.0)
	_octagon("Low chain guide rim",roller,1.18,.33,1.39,.26,_steel)
	_disc("Chain guide shadow",roller+Vector3.UP*.17,.43,.038,Vector3.UP,glass)
	var p := Vector3(side*3.65,_deck_height(-95.9)+.23,-95.9)
	_pipe("Paired chain capstan",p,.41,.72,.62,1.,_steel)
	_pipe("Chain capstan top lip",p+Vector3.UP*.23,.17,.75,.67,1.,rim)

func _build_bridge() -> void:
	_group = _layer("Tall armored bridge and observation galleries")
	_group.position.z = 31.0
	_octagon("Tall compact tower foot",Vector3(0,15.45,-22.7),15.48,7.55,17.7,3.65,_steel,.82)
	_octagon("Sloped enclosed command tower",Vector3(0,28.0,-25.8),12.1,22.0,15.8,3.0,_steel,.70)
	_gallery("Rounded armored forward bridge",Vector3(0,23.45,-27.5),11.45,7.6,12.2,_steel)
	_gallery("Sheltered navigation band",Vector3(0,30.43,-27.78),15.55,3.04,13.5,_steel)
	_gallery("Broad bridge roof rim",Vector3(0,32.16,-27.13),15.9,.48,13.25,_upper)
	_octagon("Upper observation office",Vector3(0,35.0,-26.4),10.7,5.06,11.7,2.09,_steel,.82)
	_octagon("Roof below viewing crosspiece",Vector3(0,38.18,-25.7),13.64,.80,11.84,2.31,_upper)
	_gallery("Upper rounded optical head",Vector3(0,40.69,-26.1),6.44,3.47,6.67,_steel)
	_gallery("Upper optical head cap",Vector3(0,42.58,-26.1),6.15,.42,6.61,_upper)
	_disc("Long bridge optical crosspiece",Vector3(0,40.21,-26.90),.63,15.9,Vector3.RIGHT,_steel)
	for side: float in [-1.,1.]:
		_disc("Stepped viewing arm cap",Vector3(side*7.68,40.21,-26.90),.75,1.13,Vector3.RIGHT,_steel)
		_disc("Dark end of decorative viewing arm",Vector3(side*8.27,40.21,-26.90),.40,.10,Vector3.RIGHT,glass)
	_spar("Upper receiver pedestal",Vector3(0,42.8,-24.94),Vector3(0,47.4,-24.94),.43,_steel)
	_lattice(Vector3(0,47.65,-24.97),5.53,2.63)
	# Place the front window band on the curved face, not buried under it.
	for i: int in range(9):
		var x: float = (i-4)*.86
		var front_z: float = -27.78-6.77*sqrt(1.-pow(x/7.775,2.))
		var pane := _box("Curved forward bridge window",Vector3(x,30.58,front_z-.070),Vector3(.69,.58,.118),glass)
		pane.rotation.y = atan2(-x*.115,1.)
	_windows_face(Vector3(0,36.24,-31.12),6,.79,.64,.39)
	for side: float in [-1.,1.]:
		_octagon("Lower terrace wing",Vector3(side*9.18,22.87,-24.8),6.30,.57,12.2,1.25,_steel)
		_gallery("Mid bridge side lookout",Vector3(side*6.83,27.44,-24.5),4.53,2.0,7.30,_steel)
		_gallery("Shaded lookout skirt",Vector3(side*6.83,28.56,-24.5),4.83,.22,7.53,_upper)
		for i: int in range(6):
			var z: float = -30.86+i*.84
			_box("Bridge wing glazing",Vector3(side*7.06,30.53,z),Vector3(.16,.55,.60),glass)
		for level: float in [22.8,27.6,32.25]:
			var x: float = side*(11.32 if level<25. else 8.08)
			_deck_rail(Vector3(x,level,-27.),Vector3(x,level,-21.6),3)
		_spar("Bridge diagonal stabilizer",Vector3(side*7.68,15.93,-17.),Vector3(side*4.6,32.7,-21.),.58,_steel)
		_spar("Signal board yard",Vector3(0,37.46,-24.08),Vector3(side*10.4,37.46,-23.18),.13,_dark)
		var radar_at := Vector3(side*6.42,34.03,-28.17)
		_spar("Raised Type 22 antenna bridge bracket",radar_at-Vector3(side*1.45,.46,0),radar_at,.14,_steel)
		for dy: float in [-.48,.48]:
			_disc("Type 22 exterior flare",radar_at+Vector3(0,dy,-.33),.49,.98,Vector3.FORWARD,_steel)
			_disc("Type 22 shaded face",radar_at+Vector3(0,dy,-.85),.30,.052,Vector3.FORWARD,glass)
		for z: float in [-32.,-18.]:
			var p := Vector3(side*7.76,15.56,z)
			_box("Sheltered deck door",p,Vector3(.16,1.45,1.0),glass)

func _build_waist() -> void:
	_group = _layer("Central weatherdeck casing")
	_octagon("Compact central superstructure plinth",Vector3(0,11.64,19.1),17.4,3.82,39.4,2.8,_steel,.95)
	_group = _layer("Open shoulder terraces and funnel")
	_octagon("Funnel base fairing",Vector3(0,16.15,21.4),13.2,5.1,18.3,2.7,_steel,.91)
	# The visible rear rake separates this silhouette from Nagato's upright stack.
	var base := Vector3(0,17.1,17.0)
	var top := Vector3(0,37.35,23.2)
	var axis: Vector3 = (top-base).normalized()
	var funnel := _pipe("Canted single funnel shell",base.lerp(top,.46),base.distance_to(top)*.95,5.18,4.25,1.38,_steel)
	funnel.quaternion=Quaternion(Vector3.UP,axis)
	var lip := _pipe("Dark flared funnel crown",top,1.58,4.83,4.59,1.32,_dark)
	lip.quaternion=funnel.quaternion
	var shade := _pipe("Dark oval funnel inset",top+axis*.79,.05,3.92,3.92,1.26,glass)
	shade.quaternion=funnel.quaternion
	for side: float in [-1.,1.]:
		_joined_outer_deck(side)
		for i: int in range(INNER_STATIONS.size()):
			var row: Vector2 = INNER_STATIONS[i]
			var deck_x: float = 10.0 if i == 1 else 10.75
			# The seats read as the rounded edge of a casing, not a platform on a mast.
			var casing_y: float = OUTER_DECK_Y-.17
			var root := Vector3(side*7.85,(casing_y+row.y)*.5,row.x)
			_octagon("Integrated inner casing return",root,6.34,row.y-casing_y,6.12,2.02,_steel,.76)
			_gallery("Rounded inboard high-angle seat",Vector3(side*deck_x,row.y-.20,row.x),
				5.34,.40,5.33,_hull_side)
		for z: float in [9.1,19.4,29.9]:
			var a := Vector3(side*4.1,18.8,z+2.)
			var b := Vector3(side*4.4,32.8,z+4.5)
			_spar("External ship service riser",a,b,.21,_dark)
		_gallery("Round upper lookout shelter",Vector3(side*5.57,20.92,17.7),3.85,2.18,4.04,_steel)
		_disc("Closed searchlight face",Vector3(side*6.58,22.59,17.7),.69,.82,Vector3(side,0,0),rim)
		_duty_boat(Vector3(side*9.37,15.32,36.9),side,.91)

func _build_aft() -> void:
	_group = _layer("Aft observation tower and handling deck")
	_octagon("Aft stepped operations house",Vector3(0,15.20,27.44),15.32,6.01,18.72,3.72,_steel,.83)
	_gallery("Rounded aft observation level",Vector3(0,20.27,30.9),10.89,3.74,10.46,_steel)
	_octagon("Aft lookout terrace",Vector3(0,22.62,30.9),13.65,.57,12.22,2.28,_upper)
	_gallery("Aft compact optical casing",Vector3(0,25.77,31.4),8.0,4.0,7.17,_steel)
	_mast_silhouette(36.,17.91,44.9,9.1,4.4)
	# October-specific aft mast silhouette, built as a decorative aerial.
	var aerial := Vector3(-1.22,38.0,38.0)
	for x: float in [-1.02,1.02]:
		_spar("Type 13 aft aerial upright",aerial+Vector3(x,-2.7,0),aerial+Vector3(x,2.4,0),.105,_steel)
	for y: float in [-2.3,-1.4,-.45,.5,1.45,2.32]:
		_spar("Type 13 visible crossbar",aerial+Vector3(-1.43,y,0),aerial+Vector3(1.43,y,0),.061,rim)
	var runway := SurfaceTool.new()
	runway.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(7):
		var z: float = 83.+float(i)*4.0
		var next: float = z+4.
		var wa: float = lerpf(3.02,7.80,float(i)/7.)
		var wb: float = lerpf(3.02,7.80,float(i+1)/7.)
		_quad(runway,Vector3(-wa,_deck_height(z)+.063,z),Vector3(wa,_deck_height(z)+.063,z),
			Vector3(wb,_deck_height(next)+.063,next),Vector3(-wb,_deck_height(next)+.063,next),Vector3.UP)
	_commit("Aft recessed handling platform",runway,_paint("596167"))
	for side: float in [-1.,1.]:
		for i: int in range(13):
			var z: float = 77.+float(i)*3.6
			var next: float = z+3.6
			for offset: float in [-.37,.37]:
				var ax: float = side*(lerpf(2.65,8.0,inverse_lerp(76.,126.,z))+offset)
				var bx: float = side*(lerpf(2.65,8.0,inverse_lerp(76.,126.,next))+offset)
				_spar("Splayed aircraft handling rail",Vector3(ax,_deck_height(z)+.11,z),
					Vector3(bx,_deck_height(next)+.11,next),.071,_dark)
			var center: float = side*lerpf(2.65,8.0,inverse_lerp(76.,126.,z))
			_spar("Flush handling rail tie",Vector3(center-.63,_deck_height(z)+.067,z),
				Vector3(center+.63,_deck_height(z)+.067,z),.067,rim)
		for z: float in [83.,101.,114.]:
			var q := Vector3(side*minf(10.2,_beam_at(z)*.73),_deck_height(z)+.16,z)
			_octagon("Recessed aft service cover",q,2.80,.39,3.0,.52,_upper)
		var launch := Vector3(side*8.0,_deck_height(116.)+.96,116.)
		_spar("Outboard aircraft handling beam",launch+Vector3(0,-.4,-4.9),launch+Vector3(side*.7,.2,7.1),.35,_steel)
		_spar("Handling beam support",launch-Vector3.UP*.98,launch,.23,_steel)
	for z: float in [88.5,104.8]:
		_pipe("Handling rail turntable",Vector3(0,_deck_height(z)+.10,z),.12,1.78,1.72,1.,rim)
	var anchor := Vector3(0,_deck_height(117.62),117.62)
	_pipe("Aft crane base",anchor+Vector3.UP*.35,.68,1.65,1.49,1.,_steel)
	var top := anchor+Vector3.UP*9.29
	_spar("Crane tower",anchor,top,.53,_steel)
	var tip := top+Vector3(3.2,3.8,-12.76)
	for x: float in [-.65,.65]:
		var offset := Vector3(x,0.,0.)
		_spar("Upper crane chord",top+offset,tip+offset*.16,.19,_steel)
		_spar("Lower crane chord",top+offset-Vector3.UP*.96,tip+offset*.16,.17,_steel)
		for i: int in range(6):
			var a: Vector3 = (top+offset).lerp(tip+offset*.16,float(i)/6.0)
			var b: Vector3 = (top+offset).lerp(tip+offset*.16,float(i+1)/6.0)
			_spar("Crane cross lace",a-Vector3.UP*.77,b,.102,_dark)
	_spar("Moored crane line",tip,tip-Vector3.UP*4.28,.058,_dark)
	var stern := Vector3(0,_deck_height(130.),130.)
	_spar("Stern staff",stern,stern+Vector3.UP*4.88,.129,_dark)

func _deck_rail(a: Vector3,b: Vector3,posts: int) -> void:
	_spar("Upper weather rail",a+Vector3.UP*.82,b+Vector3.UP*.82,.068,rim)
	_spar("Mid weather rail",a+Vector3.UP*.40,b+Vector3.UP*.40,.056,rim)
	for i: int in range(posts+1):
		var f: Vector3 = a.lerp(b,float(i)/posts)
		_spar("Weather rail post",f,f+Vector3.UP*.82,.067,_steel)

func _disc(label: String,p: Vector3,r: float,depth: float,axis: Vector3,mat: Material) -> void:
	var item := _pipe(label,p,depth,r,r,1.,mat)
	item.quaternion = Quaternion(Vector3.UP,axis.normalized())

func _build_exhibits() -> void:
	_group = _layer("Independent closed display silhouettes")
	for i: int in range(MAIN_CENTERS.size()):
		var z: float = MAIN_CENTERS[i]
		var y: float = _deck_height(z)
		_exhibit("Main%02d" % (i+1),"main",Vector3(0,y,z),
			Vector3(14.75,4.45,14.6),4.0 if i==1 else .85,Vector3.FORWARD if i<2 else Vector3.BACK,3,false)
	var forward_z: float = -11.4
	var deck_y: float = _deck_height(forward_z)
	var terrace: float = 3.10
	_octagon("Independent forward secondary terrace",Vector3(0,deck_y+terrace*.5,forward_z),
		8.72,terrace,8.75,1.44,_steel,.90)
	_exhibit("SecondaryForward","secondary",Vector3(0,deck_y+terrace,forward_z),
		Vector3(7.27,3.0,7.12),1.87,Vector3.FORWARD,3,false)
	var aft_z: float = 46.2
	var aft_y: float = _deck_height(aft_z)
	_octagon("Fixed aft secondary terrace",Vector3(0,aft_y+1.35,aft_z),8.8,2.7,8.85,1.44,_steel,.91)
	_exhibit("SecondaryAft","secondary",Vector3(0,aft_y+2.7,aft_z),Vector3(7.27,3.0,7.12),1.13,Vector3.BACK,3,false)
	for side: float in [-1.,1.]:
		var tag := "P" if side<0. else "S"
		var outward := Vector3(side,0,0)
		for i: int in range(INNER_STATIONS.size()):
			var row: Vector2 = INNER_STATIONS[i]
			var p := Vector3(side*(10.0 if i == 1 else 10.75),row.y,row.x)
			_exhibit("Twin%s%02d" % [tag,i+1],"dedicated_aa",p,
				Vector3(4.32,2.03,3.26),.17,outward,2,false)
		for i: int in range(OUTER_STATIONS.size()):
			var p := Vector3(side*14.13,OUTER_DECK_Y,OUTER_STATIONS[i])
			_provisional_rim(p,side)
			_exhibit("Provisional%s%02d" % [tag,i+1],"dedicated_aa",p,
				Vector3(1.48,.68,1.54),.12,outward,3,true)
		for i: int in range(4):
			var z: float = [-23.0,-13.2,39.3,53.5][i]
			var x: float = minf(_beam_at(z)-1.8,14.8 if i == 3 else 16.85)
			var p := Vector3(side*x,_deck_height(z)+.12,z)
			var deck_pad := p-Vector3.UP*.105
			_gallery("Low deck light emplacement ring",deck_pad,2.69,.25,2.76,_steel)
			_exhibit("DeckLight%s%02d" % [tag,i+1],"dedicated_aa",p,
				Vector3(1.48,.81,1.61),.18,outward,3,i not in [0,2])

func _joined_outer_deck(side: float) -> void:
	# A continuous lower gallery with four lobes on the outboard edge.
	# Extends inward into the existing base to eliminate the false open gap behind it.
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lo: float = OUTER_STATIONS.front()-3.0
	var hi: float = OUTER_STATIONS.back()+3.0
	for i: int in range(56):
		var za: float = lerpf(lo,hi,float(i)/56.)
		var zb: float = lerpf(lo,hi,float(i+1)/56.)
		var a := Vector3(side*_gallery_edge(za),OUTER_DECK_Y,za)
		var b := Vector3(side*_gallery_edge(zb),OUTER_DECK_Y,zb)
		var c := Vector3(side*6.25,OUTER_DECK_Y,za)
		var d := Vector3(side*6.25,OUTER_DECK_Y,zb)
		_quad(shell,a,b,d,c,Vector3.UP)
		_quad(shell,a,b,Vector3(b.x-side*.36,_deck_height(b.z)-.13,b.z),
			Vector3(a.x-side*.36,_deck_height(a.z)-.13,a.z),Vector3(side,0,0))
		if i == 0:
			_quad(shell,a,c,Vector3(c.x,_deck_height(za)-.13,za),
				Vector3(a.x-side*.36,_deck_height(za)-.13,za),Vector3.FORWARD)
		elif i == 55:
			_quad(shell,b,d,Vector3(d.x,_deck_height(zb)-.13,zb),
				Vector3(b.x-side*.36,_deck_height(zb)-.13,zb),Vector3.BACK)
	_commit("Continuous low outboard gallery port" if side<0 else "Continuous low outboard gallery starboard",shell,_steel)
	# Modest recessed vertical detail on the visible skirt, not stand-alone columns.
	for z: float in [9.0,23.8]:
		var x: float = side*(_gallery_edge(z)-.08)
		var deck_y: float = _deck_height(z)
		_box("Gallery side access panel",Vector3(x,(OUTER_DECK_Y+deck_y)*.5,z),
			Vector3(.20,1.16,.76),_hull_side)

func _gallery_edge(z: float) -> float:
	var result: float = 13.30
	for center: float in OUTER_STATIONS:
		var d: float = absf(z-center)/3.05
		if d < 1.:
			result = maxf(result,13.30+2.69*sqrt(1.-d*d))
	return result

func _provisional_rim(p: Vector3, side: float) -> void:
	for i: int in range(4):
		var r: Vector3 = p+Vector3(side*1.38,.145,-.82+float(i)*.55)
		var block := _box("Provisional sandbag parapet relief",r,Vector3(.36,.29,.52),canvas)
		block.rotation.y=side*float(i-1)*.093
func _exhibit(id: String, role: String, p: Vector3, shape: Vector3, rise: float, front: Vector3,bars: int,open: bool) -> void:
	var collar := _pipe("Static display collar",p+Vector3.UP*rise*.50,rise,shape.x*.43,shape.x*.42,1.,_dark)
	collar.set_meta("exhibit_owner",id)
	var c := GCase.new()
	c.center=p+Vector3.UP*(rise+shape.y*.5)
	c.width=shape.x
	c.height=shape.y
	c.length=shape.z
	c.front=front
	var lateral := Vector3(front.z,0,-front.x)
	var start: int = _group.get_child_count()
	if not open:
		if role=="dedicated_aa":
			_rounded_aa_outline(c,bars==2)
		else:
			_dated_enclosure(c)
		for side: float in [-1.,1.]:
			var at: Vector3 = c.center+lateral*side*c.width*.45-front*c.length*.20+Vector3.UP*c.height*.14
			if role != "dedicated_aa":
				_gallery("Side instrument hood",at,shape.x*.16,shape.y*.37,shape.z*.20,_steel)
				_spar("Recessed housing roof handhold",at+Vector3.UP*c.height*.37-front*c.length*.11,
					at+Vector3.UP*c.height*.37+front*c.length*.11,shape.x*.009,rim)
	else:
		_gallery("Open display pedestal",c.center-Vector3.UP*shape.y*.27,shape.x*.86,shape.y*.45,shape.z*.92,_steel)
		_box("Open silhouette crosspiece",c.center-front*.18,Vector3(shape.z*.52,shape.y*.62,shape.x*.54),_upper)
		for side: float in [-1.,1.]:
			var at: Vector3 = c.center+lateral*side*shape.x*.42-front*.4
			_gallery("Open outline seat relief",at-Vector3.UP*.13,.28,.21,.37,_steel)
	var faces: Array = _group.get_children().slice(start)
	var lines: Array[Node3D] = []
	var caps: Array[Node3D] = []
	var pivot := c.center+front*shape.z*.29
	var exposure: float = 1.17 if role == "main" else (.85 if role=="secondary" else (.96 if bars==2 else .69))
	for i: int in range(bars):
		var a: Vector3 = pivot+lateral*shape.x*.235*(i-(bars-1)*.5)
		var b: Vector3 = a+front*shape.z*exposure
		var d: Vector3 = b-a
		var item := _pipe("Closed tapered art outline",a.lerp(b,.50),d.length(),shape.x*.048,shape.x*.032,1.,_steel)
		item.quaternion=Quaternion(Vector3.UP,d.normalized())
		lines.append(item)
		var cap := _pipe("Recessed outline end",b+front*.01,.027,shape.x*.027,shape.x*.027,1.,_dark)
		cap.quaternion = item.quaternion
		caps.append(cap)
	var rig: Node3D = POSE.attach(self,id,role,p+Vector3.UP*rise,pivot,front,faces,lines)
	for i: int in range(lines.size()):
		caps[i].reparent(lines[i],true)
	# Only the gallery pose ranges are defined here, not combat or historic limits.
	var exhibit_yaw: float = float({"Main01":38.,"Main02":33.,"Main03":40.,
		"SecondaryForward":43.,"SecondaryAft":43.}.get(id,36.))
	rig.set_game_profile(rig.game_reach,exhibit_yaw,0.,rad_to_deg(rig.pitch_max_rad))

func _rounded_aa_outline(c: GCase, twin: bool) -> void:
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lateral := Vector3(c.front.z,0,-c.front.x)
	var rows: Array[Vector2] = [Vector2(-.48,1.0),Vector2(.05,.97),Vector2(.36,.76),Vector2(.50,.61)]
	for i: int in range(rows.size()-1):
		for j: int in range(16):
			var a: float = TAU*float(j)/16.0
			var b: float = TAU*float(j+1)/16.0
			var mid: float = (a+b)*.5
			_quad(shell,_aa_outline_point(c,lateral,rows[i],a),_aa_outline_point(c,lateral,rows[i],b),
				_aa_outline_point(c,lateral,rows[i+1],b),_aa_outline_point(c,lateral,rows[i+1],a),
				lateral*cos(mid)+c.front*sin(mid))
			if i == rows.size()-2:
				_tri(shell,c.center+Vector3.UP*c.height*.5,_aa_outline_point(c,lateral,rows[i+1],a),
					_aa_outline_point(c,lateral,rows[i+1],b),Vector3.UP)
	_commit("Rounded twin weather hood" if twin else "Low enclosed light hood",shell,_steel)
	for i: int in range(2 if twin else 3):
		var x: float = (float(i)-(.5 if twin else 1.))*c.width*.235
		var at: Vector3 = c.center+lateral*x+c.front*(c.length*.46)
		var slit := _box("Recess of display hood",at,Vector3(.065,c.height*.41,c.width*.127),glass)
		if absf(c.front.z)>absf(c.front.x):
			slit.rotation.y=PI*.5

func _aa_outline_point(c: GCase, lateral: Vector3, row: Vector2, angle: float) -> Vector3:
	return c.center+Vector3.UP*c.height*row.x+row.y*(lateral*c.width*.5*cos(angle)+c.front*c.length*.52*sin(angle))

func _dated_enclosure(c: GCase) -> void:
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	body.set_smooth_group(-1)
	var s := Vector3(c.front.z,0,-c.front.x)
	var low := PackedVector2Array([Vector2(-.40,-.51),Vector2(.40,-.51),Vector2(.5,-.40),Vector2(.5,.33),
		Vector2(.39,.51),Vector2(-.39,.51),Vector2(-.5,.33),Vector2(-.5,-.40)])
	var high := PackedVector2Array([Vector2(-.37,-.46),Vector2(.37,-.46),Vector2(.45,-.36),Vector2(.45,.11),
		Vector2(.33,.25),Vector2(-.33,.25),Vector2(-.45,.11),Vector2(-.45,-.36)])
	for i: int in range(low.size()):
		var j: int = (i+1)%low.size()
		var a: Vector3 = c.center+s*low[i].x*c.width+c.front*low[i].y*c.length-Vector3.UP*c.height*.50
		var b: Vector3 = c.center+s*low[j].x*c.width+c.front*low[j].y*c.length-Vector3.UP*c.height*.50
		var d: Vector3 = c.center+s*high[i].x*c.width+c.front*high[i].y*c.length+Vector3.UP*c.height*.50
		var e: Vector3 = c.center+s*high[j].x*c.width+c.front*high[j].y*c.length+Vector3.UP*c.height*.50
		_quad(body,a,b,e,d,(a+b)*.5-c.center)
		_tri(body,c.center+Vector3.UP*c.height*.5,d,e,Vector3.UP)
		_tri(body,c.center-Vector3.UP*c.height*.5,a,b,Vector3.DOWN)
	_commit("Faceted closed exhibit enclosure",body,_steel)
