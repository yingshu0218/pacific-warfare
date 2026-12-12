extends "res://aircraft/us_archive/batch_airframe_finish.gd"
## Representative 1945 Pacific P-51D, static, clean airborne pose.
## Cosmetic geometry only. Source descriptions are in p51d.md.
const LABEL: String = "P-51D Mustang / Pacific 1945"
const LENGTH_M: float = 9.83
const SPAN_M: float = 11.28
# z, datum y, half breadth, crown height, lower depth.
const BODY: Array = [
	[-4.56,.004,.350,.315,.381],[-4.47,.016,.389,.371,.396],[-4.21,.036,.445,.463,.413],
	[-3.88,.061,.485,.532,.446],[-3.50,.073,.517,.572,.454],[-3.08,.076,.536,.609,.487],
	[-2.64,.077,.553,.646,.520],[-2.19,.078,.558,.676,.544],[-1.74,.079,.570,.649,.575],
	[-1.30,.075,.563,.584,.599],[-.83,.070,.543,.502,.622],[-.32,.067,.516,.438,.615],
	[.23,.067,.477,.408,.594],[.81,.079,.430,.366,.541],[1.39,.101,.376,.334,.477],
	[1.98,.129,.322,.307,.399],[2.56,.165,.267,.271,.310],[3.13,.204,.218,.235,.242],
	[3.68,.245,.169,.195,.172],[4.13,.287,.121,.153,.124],[4.49,.313,.079,.111,.077],
	[4.76,.326,.046,.072,.053],[4.92,.332,.025,.043,.025]]
const WING: Array = [
	[.27,-1.86,2.71,-.298,.143],[.57,-1.80,2.65,-.319,.141],[.87,-1.69,2.55,-.371,.139],
	[1.19,-1.60,2.48,-.365,.134],[2.09,-1.463,2.30,-.295,.126],[3.18,-1.31,2.09,-.200,.114],
	[4.25,-1.167,1.88,-.111,.101],[5.05,-1.058,1.70,-.044,.089],[5.33,-1.006,1.58,-.023,.083],
	[5.49,-.940,1.46,-.012,.072],[5.57,-.870,1.30,-.004,.063],[5.614,-.775,1.05,.001,.052],
	[5.637,-.650,.80,.005,.041],[5.640,-.535,.48,.008,.031]]
const TAIL: Array = [
	[.0,3.15,1.32,.352,.113],[.45,3.24,1.24,.365,.101],[1.07,3.43,.99,.399,.086],
	[1.55,3.603,.76,.431,.071],[1.84,3.738,.57,.449,.059],[1.98,3.851,.43,.458,.049],
	[2.028,3.936,.297,.461,.036],[2.045,4.009,.13,.463,.023]]
const SCREEN: Array = [
	[-2.242,.717,.229,.038,.040],[-2.12,.704,.273,.157,.046],[-1.997,.689,.308,.273,.057],
	[-1.864,.672,.339,.398,.062],[-1.725,.662,.365,.520,.074]]
const BUBBLE: Array = [
	[-1.731,.662,.365,.514,.074],[-1.61,.643,.394,.568,.070],[-1.45,.621,.418,.611,.066],
	[-1.23,.602,.430,.639,.056],[-1.01,.579,.419,.648,.048],[-.80,.557,.389,.621,.046],
	[-.59,.533,.351,.563,.044],[-.39,.512,.307,.471,.042],[-.20,.495,.262,.351,.036],
	[-.032,.488,.212,.221,.035],[.104,.482,.149,.112,.032],[.248,.468,.072,.033,.023]]
const SCOOP: Array = [
	[-.704,-.650,.319,.182,.171],[-.622,-.664,.392,.237,.220],[-.430,-.668,.442,.304,.342],
	[-.151,-.655,.467,.349,.386],[.160,-.630,.464,.368,.389],[.49,-.601,.442,.364,.372],
	[.83,-.556,.412,.342,.340],[1.13,-.508,.365,.302,.311],[1.45,-.451,.310,.257,.270],
	[1.78,-.382,.251,.211,.223],[2.05,-.321,.183,.177,.164],[2.27,-.266,.110,.146,.11]]
const SCOOP_LIP: Array = [
	[-.748,-.654,.298,.159,.146],[-.733,-.654,.324,.183,.171],
	[-.698,-.652,.350,.211,.195],[-.66,-.651,.375,.236,.221]]
const SCOOP_INNER: Array = [
	[-.748,-.654,.264,.117,.111],[-.700,-.654,.259,.113,.103],
	[-.565,-.647,.263,.108,.100]]

func _ready() -> void:
	# Paint the antiglare panel in the same blue family as the airframe.
	_set_batch_paint(PALETTE.US.top, PALETTE.US.underside)
	paint.antiglare = GEO.material(PALETTE.US.frame)
	paint.mouth = GEO.material(Color("242b30"))
	var hull: Node3D = GEO.group(self,"Fuselage")
	_body(hull,"TaperedMetalShell",BODY)
	_long_cowl(hull)
	_radiator(GEO.group(self,"BellyRadiator"))
	var glass: Node3D = GEO.group(self,"BubbleCockpit")
	_body_glass(glass)
	var panels: Node3D = GEO.group(self,"LaminarWings")
	var feathers: Node3D = GEO.group(self,"Empennage")
	var marks: Node3D = GEO.group(self,"NationalMarks")
	for side: float in [-1.0,1.0]:
		_wing(panels,"PortMainplane" if side<0.0 else "StarboardMainplane",WING,side)
		_wing(feathers,"Stabilizer",TAIL,side)
		_wing_joint(panels,WING,side,.69,2.78,.80)
		_wing_joint(panels,WING,side,2.89,5.26,.77)
		_wing_seam(panels,WING,side,2.84)
		_wing_seam(panels,WING,side,5.15)
		_wing_joint(feathers,TAIL,side,.40,1.92,.71)
		_retracted_main_gear(panels,side)
		var tip: Vector3=GEO.wing_point(WING,5.59,.42,true)
		tip.x*=side
		_ellipsoid(panels,"NavigationLens",Vector3(.042,.027,.061),tip,paint.red if side<0.0 else paint.nav_green)
		_star_bar(marks,"body",BODY,Vector2(1.30,.126),.267,side)
	_star_bar(marks,"wing",WING,Vector2(-3.83,-.11),.414,1.0)
	_star_bar(marks,"wing",WING,Vector2(3.83,-.12),.414,-1.0)
	_fin(feathers,"DorsalFinAndRudder",[
		[.392,1.46,4.94,.087],[.482,2.16,4.938,.093],[.556,2.55,4.935,.089],
		[.677,2.93,4.929,.086],[.812,3.149,4.922,.081],[1.016,3.355,4.907,.073],
		[1.243,3.483,4.871,.064],[1.501,3.589,4.817,.058],[1.757,3.701,4.752,.050],
		[1.946,3.825,4.677,.043],[2.060,3.951,4.605,.035],[2.119,4.089,4.532,.025],
		[2.139,4.235,4.439,.014],[2.141,4.316,4.368,.007]])
	GEO.rod(feathers,"RudderHingeLine",Vector3(.024,.58,4.54),Vector3(.019,2.07,4.40),.009,paint.panel)
	GEO.rod(feathers,"RudderHingeLine",Vector3(-.024,.58,4.54),Vector3(-.019,2.07,4.40),.009,paint.panel)
	_four_blade_prop(GEO.group(self,"FourBladePropeller",Vector3(0,-.009,-4.58)))

func _long_cowl(host: Node3D) -> void:
	var paint_strip: SurfaceTool = SurfaceTool.new()
	paint_strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 20:
		var z: float = lerpf(-4.25,-2.22,float(i)/20.)
		var z1: float = lerpf(-4.25,-2.22,float(i+1)/20.)
		for j: int in 16:
			var a: float = lerpf(-.43,.43,float(j)/16.)
			var b: float = lerpf(-.43,.43,float(j+1)/16.)
			var p: Vector3=GEO.shell_point(BODY,z,a)+Vector3.UP*.012
			var q: Vector3=GEO.shell_point(BODY,z1,a)+Vector3.UP*.012
			var r: Vector3=GEO.shell_point(BODY,z1,b)+Vector3.UP*.012
			var s: Vector3=GEO.shell_point(BODY,z,b)+Vector3.UP*.012
			GEO.quad(paint_strip,p,q,r,s,Vector3.UP)
	GEO.part(host,"OliveAntiglarePanel",GEO.finish(paint_strip),paint.antiglare)
	for side: float in [-1.0,1.0]:
		var panel_y: float=.276
		var outline: Array[Vector2] = [Vector2(-3.83,.231),Vector2(-3.77,.332),Vector2(-2.42,.332),Vector2(-2.38,.245)]
		_decal(host,"ExhaustRecessOutline","body",BODY,outline,side,.012,paint.mouth)
		for i: int in 6:
			var z: float = -3.68+.21*i
			var row: Array=GEO.sample(BODY,z)
			var x: float = side*float(row[2])*sqrt(1.0-pow((panel_y-row[1])/row[3],2.0))
			GEO.rod(host,"ExhaustStub",Vector3(x-side*.026,panel_y,z),Vector3(x+side*.070,panel_y-.008,z+.105),.040,paint.dark,.035)
	GEO.arch(host,"CowlingEndLine",BODY,-2.18,.014,paint.panel,-1.97,1.97)

func _radiator(host: Node3D) -> void:
	# Visibly dipped belly, forward lip and shaded cavity; exterior geometry only.
	GEO.part(host,"FairingShell",GEO.loft(SCOOP,SCOOP[0][0],SCOOP[-1][0],paint.top.albedo_color,paint.bottom.albedo_color,Vector4.ZERO,false),paint.skin)
	GEO.part(host,"RoundedIntakeLip",GEO.loft(SCOOP_LIP,SCOOP_LIP[0][0],SCOOP_LIP[-1][0],Color.WHITE,Color.WHITE,Vector4.ZERO,false),paint.silver)
	var ring: SurfaceTool = SurfaceTool.new()
	ring.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 48:
		var a: float = TAU*float(i)/48.
		var b: float = TAU*float(i+1)/48.
		var outer_a: Vector3 = GEO.shell_point(SCOOP_LIP,-.748,a)
		var outer_b: Vector3 = GEO.shell_point(SCOOP_LIP,-.748,b)
		var inner_a: Vector3 = GEO.shell_point(SCOOP_INNER,-.748,a)
		var inner_b: Vector3 = GEO.shell_point(SCOOP_INNER,-.748,b)
		GEO.quad(ring,outer_a,outer_b,inner_b,inner_a,Vector3.FORWARD)
	GEO.part(host,"IntakeOpeningRim",GEO.finish(ring),paint.silver)
	GEO.part(host,"DarkIntakeWall",GEO.loft(SCOOP_INNER,-.748,-.565,Color.WHITE,Color.WHITE,Vector4.ZERO,false),paint.mouth)
	_ellipsoid(host,"RecessedDarkFace",Vector3(.261,.110,.045),Vector3(0,-.646,-.562),paint.mouth)
	# Small trailing seam in the same satin finish; no separate projecting box.
	for side: float in [-1.,1.]:
		GEO.rod(host,"RadiatorExitPanelSeam",Vector3(side*.160,-.692,1.44),
			Vector3(side*.120,-.577,1.77),.011,paint.panel)

func _body_glass(host: Node3D) -> void:
	# One windscreen frame, then a clear silhouette without extra canopy ribs.
	for pack: Array in [["WindscreenGlass",SCREEN],["SlidingBubbleGlass",BUBBLE]]:
		var p: Array=pack[1]
		GEO.part(host,pack[0],GEO.loft(p,p[0][0],p[-1][0],Color.WHITE,Color.WHITE,Vector4.ZERO,false,64),paint.glass)
	GEO.arch(host,"WindscreenMainBow",BUBBLE,-1.704,.047,paint.silver,-PI*.51,PI*.51)
	for side: float in [-1.0,1.0]:
		var s: Vector3=GEO.shell_point(SCREEN,-2.236,side*.83)
		var t: Vector3=GEO.shell_point(SCREEN,-1.743,side*.54)
		GEO.rod(host,"WindscreenSideMullion",s,t,.017,paint.frame)
		for i: int in range(BUBBLE.size()-1):
			var a: Vector3=GEO.shell_point(BUBBLE,BUBBLE[i][0],side*PI*.44)
			var b: Vector3=GEO.shell_point(BUBBLE,BUBBLE[i+1][0],side*PI*.44)
			GEO.rod(host,"CanopyLowerFrame",a,b,.020,paint.frame)

func _four_blade_prop(host: Node3D) -> void:
	var spinner: Array=[[-.33,.0,.029,.029,.029],[-.30,0,.089,.089,.089],[-.23,0,.159,.159,.159],
		[-.13,0,.223,.223,.223],[-.035,0,.279,.279,.279],[.026,0,.330,.325,.329]]
	GEO.part(host,"TaperedSpinner",GEO.loft(spinner,-.33,.026,Color.WHITE,Color.WHITE),paint.silver)
	for i: int in 4:
		var blade: Node3D = GEO.group(host,"Blade%d"%i)
		blade.rotation.z=.35+TAU*float(i)/4.0
		var slab: Node3D = GEO.group(blade,"BladePlane")
		slab.rotation.y=PI*.5
		_plate(slab,"PropellerAirfoil",[[.24,-.032],[.57,-.10],[1.07,-.139],[1.56,-.128],[1.78,-.074],
			[1.82,-.003],[1.78,.072],[1.45,.108],[.96,.107],[.42,.062],[.24,.029]],.038,paint.dark)
		_plate(slab,"TipColor",[[1.676,-.100],[1.78,-.074],[1.82,-.003],[1.78,.072],[1.676,.084]],.040,paint.yellow)

func _wing_joint(host: Node3D,p: Array,side: float,x0: float,x1: float,t: float) -> void:
	for i: int in 10:
		var a: Vector3 = GEO.wing_point(p,lerpf(x0,x1,float(i)/10.0),t,true)
		var b: Vector3 = GEO.wing_point(p,lerpf(x0,x1,float(i+1)/10.0),t,true)
		a.x*=side;b.x*=side
		GEO.rod(host,"ControlSurfaceJoin",a+Vector3.UP*.008,b+Vector3.UP*.008,.008,paint.panel)

func _retracted_main_gear(host: Node3D,side: float) -> void:
	var points: Array[Vector2] = [Vector2(.64,-.92),Vector2(.68,-.42),Vector2(1.13,-.39),
		Vector2(1.68,-.49),Vector2(1.92,-.61),Vector2(1.87,-.89),Vector2(1.18,-.96)]
	for i: int in points.size():
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i+1)%points.size()]
		for j: int in 5:
			var p: Vector2 = a.lerp(b,float(j)/5.)
			var q: Vector2 = a.lerp(b,float(j+1)/5.)
			GEO.rod(host,"ClosedGearDoorLine",_projection("wing",WING,Vector2(p.x*side,p.y),-1.0,.009),
				_projection("wing",WING,Vector2(q.x*side,q.y),-1.0,.009),.009,paint.panel)
