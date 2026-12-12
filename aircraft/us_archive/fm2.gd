extends "res://aircraft/us_archive/batch_airframe_finish.gd"
## Late-war FM-2 visual study. The wings are spread; no runtime aircraft or weapons.
const LABEL: String = "FM-2 Wildcat / Pacific, 1944"
const SPAN_M: float = 11.58
const LENGTH_M: float = 8.81
const BODY: Array = [
	[-4.122,.06,.562,.572,.595],[-4.070,.060,.639,.667,.654],[-3.975,.060,.686,.703,.693],
	[-3.795,.060,.704,.720,.708],[-3.55,.062,.705,.733,.719],[-3.30,.066,.705,.751,.736],
	[-3.055,.072,.707,.764,.754],[-2.776,.083,.716,.785,.787],[-2.437,.100,.721,.821,.829],
	[-2.071,.117,.714,.842,.868],[-1.709,.129,.700,.850,.896],[-1.384,.138,.671,.842,.901],
	[-1.014,.146,.631,.816,.887],[-.60,.158,.592,.775,.850],[-.124,.168,.546,.722,.792],
	[.41,.187,.488,.646,.719],[.97,.218,.43,.551,.626],[1.55,.246,.36,.452,.536],
	[2.13,.272,.287,.370,.438],[2.70,.295,.224,.301,.347],[3.22,.315,.160,.231,.247],
	[3.68,.330,.107,.177,.169],[4.03,.343,.064,.129,.104],[4.245,.353,.036,.078,.060],[4.32,.36,.022,.048,.039]]
const WING: Array = [
	[.38,-1.88,2.74,-.031,.148],[.67,-1.83,2.68,-.003,.147],[1.16,-1.774,2.61,.038,.144],
	[2.15,-1.691,2.48,.112,.135],[2.98,-1.614,2.32,.183,.126],[3.94,-1.539,2.14,.262,.116],
	[4.76,-1.472,1.99,.331,.104],[5.31,-1.415,1.89,.381,.094],[5.54,-1.37,1.79,.405,.083],
	[5.665,-1.280,1.60,.430,.070],[5.732,-1.160,1.38,.446,.059],[5.771,-1.026,1.09,.456,.045],
	[5.786,-.892,.80,.463,.034],[5.790,-.732,.43,.467,.022]]
const TAIL: Array = [
	[.05,2.857,1.411,.45,.094],[.43,2.89,1.365,.476,.085],[.91,3.051,1.20,.502,.075],
	[1.40,3.218,1.008,.531,.066],[1.78,3.395,.814,.553,.055],[1.977,3.529,.637,.566,.044],
	[2.075,3.625,.45,.572,.034],[2.111,3.730,.252,.577,.027],[2.120,3.822,.080,.580,.014]]
const CANOPY: Array = [
	[-2.342,.899,.260,.071,.039],[-2.183,.868,.307,.194,.044],[-2.024,.830,.350,.365,.055],
	[-1.891,.799,.390,.482,.066],[-1.776,.781,.413,.565,.073],[-1.587,.763,.432,.597,.072],
	[-1.362,.757,.429,.602,.072],[-1.122,.748,.405,.562,.066],[-.907,.743,.375,.475,.059],
	[-.71,.739,.34,.367,.057],[-.543,.732,.303,.259,.052],[-.392,.724,.264,.148,.049],
	[-.243,.723,.227,.059,.038]]
@export var display_gear_down: bool = false

func _ready() -> void:
	_set_batch_paint(PALETTE.US.top, PALETTE.US.underside)
	paint.rubber = GEO.material(Color("232a2b"))
	var body: Node3D = GEO.group(self,"Fuselage")
	var tail: Node3D = GEO.group(self,"TallEmpennage")
	var wings: Node3D = GEO.group(self,"SpreadWing")
	var cowl: Node3D = GEO.group(self,"ShortRadialCowling")
	var marks: Node3D = GEO.group(self,"USNMarkings")
	_body(body,"FuselageSkin",BODY,Vector3.ZERO,false)
	_wildcat_canopy(GEO.group(self,"Cockpit"))
	_fin(tail,"TallFM2Fin",[[.39,2.375,4.30,.113],[.514,2.779,4.342,.129],[.742,3.012,4.372,.13],
		[.998,3.176,4.387,.123],[1.292,3.329,4.402,.110],[1.603,3.464,4.397,.091],
		[1.914,3.579,4.384,.072],[2.147,3.690,4.353,.058],[2.337,3.767,4.299,.044],
		[2.460,3.856,4.217,.032],[2.520,3.956,4.10,.020],[2.533,4.030,4.047,.009]])
	for side: float in [-1.0,1.0]:
		_wing(wings,"RoundedMainplane",WING,side)
		_wing(tail,"Tailplane",TAIL,side)
		_wing_seam(wings,WING,side,2.82)
		_wing_hinge_line(wings,WING,side,2.88,5.37,.75,.011)
		_wing_hinge_line(tail,TAIL,side,.49,1.86,.73,.009)
		_star_bar(marks,"body",BODY,Vector2(.75,.29),.30,side)
		var tip: Vector3 = GEO.wing_point(WING,5.71,.43,true)
		tip.x *= side
		_ellipsoid(wings,"NavigationLens",Vector3(.046,.025,.071),tip,paint.red if side < 0.0 else paint.nav_green)
		_well(body,side)
	_star_bar(marks,"wing",WING,Vector2(-4.55,-.36),.395,1.0)
	_star_bar(marks,"wing",WING,Vector2(4.55,-.36),.395,-1.0)
	_wildcat_cowl(cowl)
	_plate(body,"RadioMast",[[.955,-1.20],[1.465,-1.045],[1.471,-1.009],[.947,-1.017]],.047,paint.frame)
	GEO.rod(tail,"TailwheelFork",Vector3(0,.17,3.52),Vector3(0,-.08,3.77),.04,paint.metal)
	_ellipsoid(tail,"Tailwheel",Vector3(.067,.13,.13),Vector3(0,-.12,3.80),paint.rubber)
	for side: float in [-1.0,1.0]:
		GEO.rod(tail,"RudderSkinJoin",Vector3(side*.042,.61,4.08),Vector3(side*.024,2.39,4.075),.010,paint.seam)

func _wildcat_canopy(host: Node3D) -> void:
	GEO.part(host,"CanopyGlazing",GEO.loft(CANOPY,CANOPY[0][0],CANOPY[-1][0],Color.WHITE,Color.WHITE,Vector4.ZERO,false,64),paint.glass)
	var rim: Material=GEO.material(Color("657a86"))
	for bow: Vector2 in [Vector2(-2.277,.039),Vector2(-1.833,.058),Vector2(-1.401,.038),Vector2(-.691,.047)]:
		GEO.arch(host,"CanopyFrame",CANOPY,bow.x,bow.y,rim,-1.55,1.55)
	for side: float in [-1.,1.]:
		for i: int in range(CANOPY.size()-1):
			var a: Vector3=GEO.shell_point(CANOPY,CANOPY[i][0],side*1.43)
			var b: Vector3=GEO.shell_point(CANOPY,CANOPY[i+1][0],side*1.43)
			GEO.rod(host,"SlidingCanopyRail",a,b,.022,rim)

func _wildcat_cowl(host: Node3D) -> void:
	var lip: Array=[[-4.169,.06,.503,.521,.540],[-4.154,.06,.555,.565,.580],[-4.12,.06,.579,.597,.619],
		[-4.08,.06,.629,.658,.663],[-4.061,.06,.649,.683,.683]]
	var inner: Array=[[-4.169,.06,.504,.522,.541],[-4.142,.06,.481,.497,.517],[-3.995,.06,.478,.491,.505]]
	var sleeve: StandardMaterial3D=paint.dark.duplicate()
	sleeve.cull_mode=BaseMaterial3D.CULL_DISABLED
	GEO.part(host,"RolledCoolRing",GEO.loft(lip,-4.169,-4.061,Color.WHITE,Color.WHITE,Vector4.ZERO,false),paint.top)
	GEO.part(host,"ShadowSleeve",GEO.loft(inner,-4.169,-3.995,Color.WHITE,Color.WHITE,Vector4.ZERO,false),sleeve)
	_ellipsoid(host,"DeepEngineShadow",Vector3(.481,.497,.025),Vector3(0,.06,-4.005),paint.dark)
	for i: int in 9:
		var angle: float = TAU*i/9.0
		var radial: Vector3 = Vector3(sin(angle),cos(angle),0)
		GEO.rod(host,"RadialBaffle",Vector3(0,.06,-4.074)+radial*.17,Vector3(0,.06,-4.047)+radial*.468,.033,paint.frame)
	GEO.arch(host,"CowlBreak",BODY,-3.104,.019,paint.frame,-2.33,2.33)
	for side: float in [-1.,1.]:
		GEO.arch(host,"CowlShellJoin",BODY,-3.94,.013,paint.seam,side*.35,side*2.2)
	GEO.rod(host,"PropellerHubFairing",Vector3(0,.06,-4.04),Vector3(0,.06,-4.325),.114,paint.dark,.084)
	_prop(host,Vector3(0,.06,-4.215),1.51,Vector3(.13,.13,.147),.31,1.0,paint.metal)

func _well(host: Node3D, side: float) -> void:
	# Flush exterior well outlines distinguish the fuselage-mounted gear.
	var outline: Array[Vector2] = []
	for i: int in 22:
		var a: float = TAU*i/22.0
		outline.append(Vector2(-2.24+.342*cos(a),-.45+.335*sin(a)))
	_decal(host,"WheelWell", "body", BODY,outline,side,.014,paint.frame)
	if not display_gear_down:
		_ellipsoid(host,"RetractedWheel",Vector3(.13,.245,.245),Vector3(side*.455,-.435,-2.24),paint.rubber)
		return
	var hub: Vector3 = Vector3(side*.94,-1.57,-2.03)
	GEO.rod(host,"MainGearLeg",Vector3(side*.23,-.39,-2.62),hub,.08,paint.metal)
	GEO.rod(host,"MainGearBrace",Vector3(side*.43,-.49,-1.83),hub+Vector3.UP*.12,.033,paint.frame)
	_ellipsoid(host,"MainWheel",Vector3(.139,.348,.348),hub,paint.rubber)
	_ellipsoid(host,"MainWheelHub",Vector3(.032,.147,.147),hub+Vector3.RIGHT*side*.141,paint.metal)
