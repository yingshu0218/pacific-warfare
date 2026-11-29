extends "res://aircraft/us_archive/visual_parts.gd"
## Game exterior only. Vought F4U-1A, VF-17 BuNo 55995.
## Reference: NARA 80-G-217819 (in flight) and 80-G-419957 (on the ground).
const LABEL: String="F4U-1A Corsair / VF-17 / February 1944"
const LENGTH_M: float=10.225
const SPAN_M: float=12.497

# Axis convention and archive dimensions unchanged. Rows are sampled by visual_parts.gd.
const BODY: Array=[
	[-4.929,.070,.621,.638,.615],[-4.886,.070,.692,.700,.685],[-4.810,.070,.742,.751,.727],
	[-4.700,.072,.759,.771,.742],[-4.425,.074,.763,.777,.746],[-4.110,.076,.764,.781,.748],
	[-3.807,.078,.764,.784,.745],[-3.752,.082,.763,.786,.745],[-3.365,.091,.751,.799,.753],
	[-2.902,.100,.735,.816,.755],[-2.510,.112,.729,.826,.771],[-2.125,.122,.728,.837,.790],
	[-1.735,.130,.721,.841,.805],[-1.460,.137,.709,.844,.812],[-1.080,.145,.696,.846,.807],
	[-.665,.151,.680,.837,.793],[-.329,.154,.655,.820,.772],[.041,.162,.620,.804,.738],
	[.530,.177,.572,.764,.694],[1.025,.195,.521,.697,.635],[1.565,.222,.463,.615,.558],
	[2.080,.254,.400,.537,.482],[2.650,.289,.338,.449,.407],[3.205,.319,.275,.357,.316],
	[3.619,.347,.224,.290,.245],[4.012,.374,.178,.219,.181],[4.380,.410,.121,.154,.135],
	[4.617,.432,.084,.119,.099],[4.759,.447,.060,.089,.070],[4.843,.450,.025,.050,.042],
	[4.886,.452,.002,.006,.006]]
const WING: Array=[
	[.37,-2.36,3.11,-.216,.143],[.66,-2.32,3.09,-.255,.145],[.87,-2.27,3.07,-.366,.142],
	[1.11,-2.17,2.98,-.511,.139],[1.36,-2.06,2.89,-.655,.136],[1.61,-1.99,2.83,-.761,.135],
	[1.807,-1.935,2.78,-.794,.133],[1.99,-1.89,2.73,-.785,.129],[2.18,-1.855,2.69,-.751,.126],
	[2.36,-1.82,2.65,-.704,.123],[2.67,-1.749,2.53,-.632,.121],[3.31,-1.623,2.37,-.491,.117],
	[3.98,-1.486,2.20,-.354,.113],[4.61,-1.351,2.04,-.218,.108],[5.17,-1.231,1.88,-.103,.102],
	[5.51,-1.159,1.75,-.035,.097],[5.77,-1.066,1.60,.010,.09],[5.965,-.955,1.41,.045,.082],
	[6.092,-.819,1.15,.066,.071],[6.176,-.684,.90,.077,.057],[6.224,-.555,.62,.083,.047],
	[6.243,-.442,.38,.086,.041],[6.2485,-.332,.12,.087,.029]]
const TAIL: Array=[
	[0.,3.025,1.76,.619,.087],[.29,3.020,1.77,.611,.087],[.66,3.09,1.66,.630,.082],
	[1.07,3.228,1.49,.657,.075],[1.44,3.338,1.34,.682,.070],[1.77,3.443,1.18,.702,.063],
	[2.02,3.538,.99,.714,.054],[2.19,3.642,.83,.725,.049],[2.30,3.733,.64,.731,.043],
	[2.37,3.823,.46,.734,.039],[2.41,3.928,.245,.736,.031],[2.42,4.021,.065,.737,.018]]
const FIN: Array=[
	[.535,2.725,4.867,.137],[.700,2.986,4.883,.142],[.84,3.161,4.882,.137],[1.06,3.295,4.851,.129],
	[1.34,3.468,4.824,.113],[1.62,3.581,4.798,.100],[1.88,3.672,4.766,.086],[2.085,3.749,4.720,.072],
	[2.24,3.830,4.639,.057],[2.35,3.930,4.536,.045],[2.403,4.042,4.418,.031],[2.429,4.159,4.254,.014],
	[2.431,4.200,4.213,.004]]
# Windscreen rises independently to the first bow, then the sliding hood's aft shoulder.
const CANOPY: Array=[
	[-1.749,.914,.316,.072,.043],[-1.644,.895,.355,.173,.056],[-1.485,.865,.395,.309,.068],
	[-1.294,.829,.423,.459,.080],[-1.176,.796,.441,.552,.081],[-1.078,.777,.455,.615,.072],
	[-.945,.770,.466,.644,.063],[-.754,.759,.471,.656,.066],[-.581,.745,.463,.655,.055],
	[-.402,.737,.441,.614,.055],[-.243,.734,.415,.535,.057],[-.096,.732,.380,.441,.055],
	[.026,.741,.336,.328,.044],[.104,.769,.286,.191,.036],[.152,.798,.228,.063,.027]]

func _ready() -> void:
	_set_paint(Color("365469"),Color("acb5aa"))
	paint.glass.albedo_color=Color("334f61")
	var fuselage: Node3D=GEO.group(self,"Fuselage")
	var wing: Node3D=GEO.group(self,"InvertedGullWing")
	var tail: Node3D=GEO.group(self,"Empennage")
	var engine: Node3D=GEO.group(self,"Cowling")
	var markings: Node3D=GEO.group(self,"Markings")
	var sheet: Node3D=GEO.group(self,"SurfaceDetails")
	paint.hood_rail=GEO.material(Color("536c7c"))
	paint.seam=GEO.material(Color("2d4150"))
	_body(fuselage,"MetalSkin",BODY,Vector3.ZERO,false)
	_radial_cowl(engine)
	for side: float in [-1.0,1.0]:
		_smooth_wing(wing,"Wing",WING,side)
		_smooth_wing(tail,"Stabilizer",TAIL,side)
		_root_fillet(wing,side)
		_wing_details(sheet,side)
		var tip: Vector3=GEO.wing_point(WING,6.18,.42,true)
		tip.x*=side
		_ellipsoid(wing,"TipLight",Vector3(.043,.023,.074),tip,paint.red if side<0 else paint.nav_green)
		_number29(markings,side)
		_star_bar(markings,"body",BODY,Vector2(1.77,.18),.356,side)
		_tank_tape(markings,side)
		_tail_hinge(tail,side)
	# Port upper and starboard lower marking, unchanged.
	_star_bar(markings,"wing",WING,Vector2(-4.67,-.26),.45,1.)
	_star_bar(markings,"wing",WING,Vector2(4.67,-.26),.45,-1.)
	_cockpit(GEO.group(self,"RaisedCockpit"))
	_fin(tail,"Fin",FIN)
	_vertical_trim(tail)
	_plate(fuselage,"AftMast",[[.92,.57],[1.38,.69],[1.411,.73],[.893,.75]],.056,paint.frame)
	_hull_sheet(sheet)

func _radial_cowl(host: Node3D) -> void:
	# A real recessed mouth: the opening lip turns inwards into an unlit shroud.
	var rim: Array=[[-4.936,.070,.576,.588,.564],[-4.932,.070,.621,.638,.615],[-4.903,.070,.667,.671,.654],[-4.877,.070,.704,.713,.694]]
	GEO.part(host,"RolledIntakeLip",GEO.loft(rim,-4.936,-4.877,Color.WHITE,Color.WHITE,Vector4.ZERO,false),paint.top)
	var sleeve: Array=[[-4.936,.070,.577,.589,.565],[-4.911,.070,.567,.580,.555],[-4.736,.070,.565,.576,.552]]
	var inner: StandardMaterial3D = paint.dark.duplicate()
	inner.cull_mode=BaseMaterial3D.CULL_DISABLED
	GEO.part(host,"RecessedShadowLiner",GEO.loft(sleeve,-4.936,-4.736,Color.WHITE,Color.WHITE,Vector4.ZERO,false),inner)
	_ellipsoid(host,"EngineShadow",Vector3(.563,.572,.024),Vector3(0,.07,-4.747),paint.dark)
	for i: int in 18:
		var a: float=TAU*i/18.
		var dir:=Vector3(cos(a),sin(a),0.)
		GEO.rod(host,"RecessedRadialRelief",Vector3(0,.07,-4.79)+dir*.21,Vector3(0,.07,-4.77)+dir*.547,.034,paint.frame)
	_ellipsoid(host,"DriveBoss",Vector3(.20,.20,.076),Vector3(0,.07,-4.822),paint.dark)
	for a: float in [-2.18,-1.91,-1.63,-1.35,-1.07,-.79,-.51,-.23,.05,.33,.61,.89,1.17,1.45,1.73,2.01,2.29]:
		_skin_line(host,"CowlFlapSplit",PackedVector2Array([Vector2(-3.98,a),Vector2(-3.74,a)]),.015,0)
	GEO.rod(host,"PropellerHubFairing",Vector3(0,.07,-4.827),Vector3(0,.07,-5.143),.126,paint.dark,.095)
	_prop(host,Vector3(0,.07,-5.092),2.03,Vector3(.129,.129,.187),0.,1.,paint.metal)

func _cockpit(host: Node3D) -> void:
	# Separate fixed windscreen, raised hood and curved sill. Frames hug the actual glazing.
	GEO.part(host,"CanopyGlass",GEO.loft(CANOPY,CANOPY[0][0],CANOPY[-1][0],Color.WHITE,Color.WHITE,Vector4.ZERO,false,64),paint.glass)
	for row: Vector3 in [Vector3(-1.69,.049,1.55),Vector3(-1.181,.066,1.58),Vector3(-.701,.043,1.57),Vector3(.080,.057,1.56)]:
		_cockpit_bow(host,row.x,row.y,row.z)
	for side: float in [-1.,1.]:
		for j: int in range(CANOPY.size()-1):
			var z0: float=CANOPY[j][0]
			var z1: float=CANOPY[j+1][0]
			var lower_a: Vector3=GEO.shell_point(CANOPY,z0,1.43*side)
			var lower_b: Vector3=GEO.shell_point(CANOPY,z1,1.43*side)
			GEO.rod(host,"SlidingCanopyRail",lower_a,lower_b,.025,paint.hood_rail)
			if z1<=-1.175:
				var a: Vector3=GEO.shell_point(CANOPY,z0,.61*side)+Vector3(side*.009,.013,0)
				var b: Vector3=GEO.shell_point(CANOPY,z1,.61*side)+Vector3(side*.009,.013,0)
				GEO.rod(host,"WindscreenMullion",a,b,.018,paint.hood_rail)

func _cockpit_bow(host: Node3D,z: float,width: float,angle: float) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i: int in 32:
		var a: float=lerpf(-angle,angle,i/32.)
		var b: float=lerpf(-angle,angle,(i+1)/32.)
		var normal:=Vector3(sin((a+b)*.5),cos((a+b)*.5),0.)
		var va:=Vector3(sin(a),cos(a),0.)*.014
		var vb:=Vector3(sin(b),cos(b),0.)*.014
		GEO.quad(st,GEO.shell_point(CANOPY,z-width*.5,a)+va,GEO.shell_point(CANOPY,z+width*.5,a)+va,
			GEO.shell_point(CANOPY,z+width*.5,b)+vb,GEO.shell_point(CANOPY,z-width*.5,b)+vb,normal)
	GEO.part(host,"CanopyFrameBow",GEO.finish(st),paint.hood_rail)

func _smooth_wing(host: Node3D, id: String, profile: Array, side: float) -> void:
	# Tessellate *each* station span; a constant-step mesh skips the tiny rounded-tip sections.
	var xs: Array[float]=[profile[0][0]]
	for i: int in range(profile.size()-1):
		var x0: float=profile[i][0]
		var x1: float=profile[i+1][0]
		var steps: int=maxi(1,ceili((x1-x0)/.135))
		for k: int in range(1,steps+1):
			xs.append(lerpf(x0,x1,float(k)/steps))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for upper: bool in [true,false]:
		var tint: Color=paint.top.albedo_color if upper else paint.bottom.albedo_color
		for i: int in range(xs.size()-1):
			for j: int in 28:
				# Cosine chords preserve the round leading edge rather than leave a bevel.
				var t0: float=.5-.5*cos(PI*j/28.)
				var t1: float=.5-.5*cos(PI*(j+1)/28.)
				GEO.quad(st,_foil_point(profile,xs[i],t0,side,upper),_foil_point(profile,xs[i+1],t0,side,upper),
					_foil_point(profile,xs[i+1],t1,side,upper),_foil_point(profile,xs[i],t1,side,upper),
					Vector3.UP if upper else Vector3.DOWN,tint)
	st.set_smooth_group(-1)
	for x: float in [xs[0],xs[-1]]:
		for j: int in 28:
			var t0: float=.5-.5*cos(PI*j/28.)
			var t1: float=.5-.5*cos(PI*(j+1)/28.)
			GEO.quad(st,_foil_point(profile,x,t0,side,true),_foil_point(profile,x,t1,side,true),
				_foil_point(profile,x,t1,side,false),_foil_point(profile,x,t0,side,false),
				Vector3(side*(-1. if x==xs[0] else 1.),0,0),paint.top.albedo_color)
	GEO.part(host,id,GEO.finish(st),paint.skin)

func _foil_point(profile: Array,x: float,t: float,side: float,upper: bool) -> Vector3:
	var p: Vector3=GEO.wing_point(profile,x,t,upper)
	p.x*=side
	return p

func _root_fillet(host: Node3D, side: float) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i: int in 32:
		for j: int in 7:
			GEO.quad(st,_fillet_point(i/32.,j/7.,side),_fillet_point(i/32.,(j+1)/7.,side),
				_fillet_point((i+1)/32.,(j+1)/7.,side),_fillet_point((i+1)/32.,j/7.,side),Vector3(side,.9,0),paint.top.albedo_color)
	GEO.part(host,"MoldedWingRootBlend",GEO.finish(st),paint.skin)

func _fillet_point(chord: float, fraction: float, side: float) -> Vector3:
	var outer: Vector3=GEO.wing_point(WING,.92,chord,true)
	var growth: float=pow(sin(chord*PI),.72)
	var shoulder: Vector3=GEO.shell_point(BODY,lerpf(-2.29,.75,chord),PI*.48+.20*absf(2.*chord-1.))
	shoulder.x-=.035
	var p: Vector3=shoulder.lerp(outer,fraction)
	p.y+=sin(fraction*PI)*growth*.075
	p.x*=side
	return p

func _body_surface(z: float, angle: float) -> Vector3:
	return GEO.shell_point(BODY,z,angle)+Vector3(sin(angle),cos(angle),0.)*.008

func _skin_line(host: Node3D,id: String,points: PackedVector2Array,width: float,direction: int) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var delta:=Vector2(width*.5,0) if direction==1 else Vector2(0,width*.5)
	for i: int in range(points.size()-1):
		var a:=points[i]; var b:=points[i+1]
		var angle: float=(a.y+b.y)*.5
		GEO.quad(st,_body_surface(a.x+delta.x,a.y+delta.y),_body_surface(b.x+delta.x,b.y+delta.y),
			_body_surface(b.x-delta.x,b.y-delta.y),_body_surface(a.x-delta.x,a.y-delta.y),Vector3(sin(angle),cos(angle),0))
	GEO.part(host,id,GEO.finish(st),paint.seam)

func _hull_sheet(host: Node3D) -> void:
	for station: Vector2 in [Vector2(-4.587,.012),Vector2(-3.744,.022),Vector2(-2.96,.010),Vector2(.165,.012),Vector2(2.81,.013),Vector2(4.15,.016)]:
		var points:=PackedVector2Array()
		for i: int in 75:
			points.append(Vector2(station.x,-PI+TAU*i/74.))
		_skin_line(host,"FuselagePanelJoin",points,station.y,1)
	# Subtle aft fuselage skin junctions; continue the curve across taper.
	for side: float in [-1.,1.]:
		for angle: float in [.59,1.1,2.21]:
			var points:=PackedVector2Array()
			for z: float in [.24,.54,1.025,1.565,2.080,2.650,3.205,3.619,4.012,4.38]:
				points.append(Vector2(z,angle*side))
			_skin_line(host,"AftSkinJoin",points,.011,0)

func _wing_strip(st: SurfaceTool,profile: Array,side: float,span_a: float,span_b: float,t_a: float,t_b: float,upper: bool,width: float) -> void:
	var spans: bool=absf(span_b-span_a)<.01
	var edge: float=width*.5
	var steps: int=maxi(3,ceili(absf(span_b-span_a)*6.+absf(t_b-t_a)*19.))
	for i: int in steps:
		var q0: float=float(i)/steps; var q1: float=float(i+1)/steps
		var dx: float=edge if spans else 0.
		var dt: float=0. if spans else edge
		var a:=_wing_surface(profile,lerpf(span_a,span_b,q0)-dx,lerpf(t_a,t_b,q0)-dt,side,upper)
		var b:=_wing_surface(profile,lerpf(span_a,span_b,q1)-dx,lerpf(t_a,t_b,q1)-dt,side,upper)
		var c:=_wing_surface(profile,lerpf(span_a,span_b,q1)+dx,lerpf(t_a,t_b,q1)+dt,side,upper)
		var d:=_wing_surface(profile,lerpf(span_a,span_b,q0)+dx,lerpf(t_a,t_b,q0)+dt,side,upper)
		GEO.quad(st,a,b,c,d,Vector3.UP if upper else Vector3.DOWN)

func _wing_surface(profile: Array,x: float,t: float,side: float,upper: bool) -> Vector3:
	var p: Vector3=GEO.wing_point(profile,x,t,upper)
	return Vector3(p.x*side,p.y+(.008 if upper else -.008),p.z)

func _wing_details(host: Node3D,side: float) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for upper: bool in [true,false]:
		_wing_strip(st,WING,side,2.19,2.19,.07,.99,upper,.034)
		_wing_strip(st,WING,side,1.04,2.20,.734,.742,upper,.010)
		_wing_strip(st,WING,side,2.21,3.53,.743,.756,upper,.008)
		_wing_strip(st,WING,side,3.54,5.91,.754,.690,upper,.010)
		for span: float in [1.13,1.71,2.72,3.54,5.90]:
			_wing_strip(st,WING,side,span,span,.74,.98,upper,.020)
		for span: float in [3.55,5.20,5.70]:
			_wing_strip(st,WING,side,span,span,.15,.70,upper,.013)
		_wing_strip(st,WING,side,2.20,5.66,.21,.188,upper,.005)
	GEO.part(host,"FoldsAndPanelJunctions",GEO.finish(st),paint.seam)

func _tail_hinge(host: Node3D,side: float) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face: bool in [true,false]:
		_wing_strip(st,TAIL,side,.15,2.29,.63,.60,face,.012)
		_wing_strip(st,TAIL,side,2.28,2.41,.60,.47,face,.015)
	GEO.part(host,"TailplanePanelJunction",GEO.finish(st),paint.seam)

func _fin_skin_x(row: Array,z: float) -> float:
	var t: float=clampf((z-row[1])/(row[2]-row[1]),0.,1.)
	return row[3]*sqrt(1.-pow(2.*t-1.,2.))+.006

func _vertical_trim(host: Node3D) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.,1.]:
		for i: int in range(2,FIN.size()-2):
			var a: Array=FIN[i];var b: Array=FIN[i+1]
			var za: float=lerpf(a[1],a[2],.49)
			var zb: float=lerpf(b[1],b[2],.47)
			GEO.quad(st,Vector3(side*_fin_skin_x(a,za-.009),a[0],za-.009),Vector3(side*_fin_skin_x(b,zb-.009),b[0],zb-.009),
				Vector3(side*_fin_skin_x(b,zb+.009),b[0],zb+.009),Vector3(side*_fin_skin_x(a,za+.009),a[0],za+.009),Vector3(side,0,0))
	GEO.part(host,"RudderSkinJunction",GEO.finish(st),paint.seam)

func _number29(host: Node3D,side: float) -> void:
	# Field-painted stencil from 80-G-217819. The counter is unpainted, not an overlapping decal.
	var two: Array[Vector2]=[Vector2(-.50,.73),Vector2(-.30,.95),Vector2(.42,.95),Vector2(.60,.72),Vector2(.52,.20),
		Vector2(.35,.04),Vector2(-.23,-.22),Vector2(-.32,-.56),Vector2(.39,-.56),Vector2(.36,-.81),Vector2(-.57,-.81),
		Vector2(-.48,-.27),Vector2(-.33,-.04),Vector2(.30,.27),Vector2(.37,.67),Vector2(-.19,.67),Vector2(-.30,.55)]
	var nine_outer: Array[Vector2]=[Vector2(-.48,.23),Vector2(-.43,.74),Vector2(-.21,.93),Vector2(.43,.93),
		Vector2(.58,.72),Vector2(.51,-.04),Vector2(-.31,-.04)]
	var nine_inner: Array[Vector2]=[Vector2(-.244,.29),Vector2(-.21,.57),Vector2(-.12,.69),Vector2(.27,.69),
		Vector2(.35,.58),Vector2(.31,.24),Vector2(-.19,.24)]
	var nine_tail: Array[Vector2]=[Vector2(.29,-.04),Vector2(.51,-.04),Vector2(.41,-.63),Vector2(.20,-.81),
		Vector2(-.42,-.81),Vector2(-.53,-.62),Vector2(-.50,-.43),Vector2(-.27,-.43),
		Vector2(-.26,-.56),Vector2(.17,-.56),Vector2(.23,-.46)]
	_number_stencil(host,two,0,side)
	_number_stencil(host,nine_tail,1,side)
	for i: int in nine_outer.size():
		var j: int=(i+1)%nine_outer.size()
		_number_stencil(host,[nine_outer[i],nine_outer[j],nine_inner[j],nine_inner[i]],1,side)

func _number_stencil(host: Node3D,shape: Array[Vector2],digit: int,side: float) -> void:
	var points: Array[Vector2]=[]
	for p: Vector2 in shape:
		points.append(Vector2(.035-side*((digit-.5)*.47+p.x*.365),.20+p.y*.311))
	_decal(host,"VF17Number", "body", BODY, points, side,.020,paint.white)

func _tank_tape(host: Node3D,side: float) -> void:
	# Airframe-specific field tape on tank cover, with the twin right-angle guides.
	for edge: Vector2 in [Vector2(-2.48,1.41),Vector2(-1.45,1.22)]:
		GEO.arch(host,"FieldTankTape",BODY,edge.x,.044,paint.white,side*.43,side*edge.y)
	var positions: PackedFloat32Array=PackedFloat32Array([-2.48,-2.28,-2.07,-1.92,-1.72,-1.45])
	var angles: PackedFloat32Array=PackedFloat32Array([1.41,1.41,1.41,1.29,1.29,1.22])
	for j: int in range(positions.size()-1):
		var a:=_body_surface(positions[j],side*angles[j])
		var b:=_body_surface(positions[j+1],side*angles[j+1])
		GEO.rod(host,"TankTapeSeam",a,b,.016,paint.white)
