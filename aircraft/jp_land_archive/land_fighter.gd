extends "res://aircraft/us_archive/batch_airframe_finish.gd"
## Archive-only silhouettes. +X starboard; -Z forward. All details are closed display meshes.
@export_enum("Ki-43-II Hayabusa","Ki-61-I Hien") var variant: int = 0

const HAYA_BODY := [
	[-4.08,.14,.427,.432,.411],[-4.00,.14,.516,.513,.508],[-3.81,.14,.565,.570,.553],
	[-3.53,.14,.569,.582,.564],[-3.22,.142,.549,.576,.550],[-2.93,.138,.524,.556,.53],
	[-2.52,.135,.512,.542,.525],[-2.00,.135,.501,.553,.549],[-1.53,.140,.49,.57,.550],
	[-1.01,.162,.478,.591,.529],[-.55,.180,.456,.575,.509],[-.10,.192,.419,.513,.467],
	[.48,.227,.366,.428,.410],[1.16,.265,.31,.347,.347],[1.83,.295,.252,.268,.281],
	[2.44,.315,.190,.195,.219],[3.04,.328,.14,.14,.161],[3.58,.342,.098,.103,.117],
	[4.04,.347,.059,.071,.078],[4.43,.352,.025,.042,.050],[4.61,.358,.013,.022,.023]]
const HIEN_BODY := [
	[-4.17,.154,.226,.225,.224],[-4.06,.16,.284,.271,.285],[-3.88,.164,.328,.301,.327],
	[-3.59,.164,.361,.340,.373],[-3.29,.171,.395,.378,.409],[-2.91,.182,.422,.418,.43],
	[-2.48,.195,.446,.461,.453],[-1.99,.207,.469,.494,.478],[-1.52,.224,.478,.516,.510],
	[-1.12,.235,.478,.531,.544],[-.66,.249,.475,.539,.571],[-.19,.257,.454,.537,.571],
	[.37,.274,.412,.500,.515],[.87,.298,.363,.441,.441],[1.40,.324,.321,.377,.380],
	[2.02,.346,.263,.307,.309],[2.56,.357,.207,.242,.252],[3.09,.368,.149,.177,.183],
	[3.60,.381,.100,.128,.131],[4.01,.388,.066,.088,.092],[4.31,.394,.032,.051,.056],
	[4.43,.397,.016,.030,.031]]
const HAYA_WING := [
	[0.25,-2.52578,2.53773,0.02,0.138],[0.55,-2.52655,2.48494,0.022,0.13],[0.86,-2.51895,2.4165,0.065,0.132],
	[1.48,-2.50329,2.27126,0.111,0.128],[2.16,-2.48351,2.10941,0.174,0.12],[3.11,-2.45909,1.87983,0.275,0.107],
	[4.12,-2.43176,1.61435,0.375,0.097],[4.82,-2.40395,1.42993,0.441,0.08],[5.13,-2.33806,1.22097,0.47,0.074],
	[5.31,-2.13512,0.80454,0.488,0.055],[5.4,-1.73472,0.36782,0.496,0.03],[5.42,-1.5876,0.1492,0.503,0.014]]
const HIEN_WING := [
	[0.24,-2.31052,2.51472,0.005,0.146],[0.6,-2.26158,2.41401,0.018,0.145],[1.03,-2.20093,2.27859,0.055,0.136],
	[1.64,-2.12892,2.08601,0.105,0.126],[2.45,-2.05332,1.85771,0.185,0.115],[3.52,-1.96817,1.60883,0.29,0.105],
	[4.61,-1.85619,1.32143,0.399,0.092],[5.35,-1.77148,1.10358,0.474,0.084],[5.66,-1.70561,0.9689,0.507,0.073],
	[5.85,-1.60875,0.79303,0.526,0.06],[5.95,-1.42665,0.56569,0.536,0.047],[5.99,-1.30956,0.39305,0.539,0.028],
	[6.0,-1.23785,0.27306,0.54,0.019]]
const HAYA_TAIL := [[.025,2.76,1.40,.371,.109],[.33,2.80,1.38,.38,.10],[.68,2.89,1.25,.389,.085],
	[1.14,3.06,1.06,.42,.078],[1.47,3.26,.80,.441,.064],[1.66,3.46,.53,.46,.044],[1.73,3.68,.18,.470,.02]]
const HIEN_TAIL := [[.025,2.65,1.49,.431,.103],[.35,2.71,1.46,.440,.097],[.72,2.83,1.31,.45,.085],
	[1.20,3.00,1.14,.48,.074],[1.59,3.18,.91,.506,.06],[1.86,3.39,.65,.524,.043],[1.98,3.55,.31,.535,.026],[2.00,3.65,.12,.537,.015]]
const HAYA_GLASS := [
	[-1.77,0.665,0.27482,0.04466,0.04],[-1.69,0.662,0.32998,0.16037,0.048],[-1.53,0.659,0.35066,0.39483,0.039],
	[-1.35,0.65,0.35756,0.49227,0.047],[-1.09,0.644,0.3615,0.50242,0.045],[-0.78,0.63,0.34869,0.46791,0.048],
	[-0.53,0.605,0.32604,0.38164,0.052],[-0.25,0.562,0.29254,0.25476,0.042],[-0.03,0.538,0.23738,0.1421,0.03],[0.16,0.528,0.14381,0.06293,0.025]]
const HIEN_GLASS := [
	[-1.64,0.765,0.28928,0.04092,0.05],[-1.54,0.768,0.31752,0.14322,0.05],[-1.38,0.771,0.3448,0.3069,0.049],
	[-1.21,0.777,0.35941,0.37944,0.046],[-1,0.783,0.3672,0.40176,0.046],[-0.76,0.776,0.36135,0.38781,0.039],
	[-0.51,0.76,0.33993,0.35712,0.041],[-0.27,0.735,0.32337,0.30411,0.05],[-0.03,0.706,0.29512,0.21762,0.047],[0.14,0.666,0.25324,0.1395,0.036],[0.29,0.634,0.20844,0.0372,0.024]]

func _ready() -> void:
	var hayabusa: bool = variant == 0
	var body: Array = HAYA_BODY if hayabusa else HIEN_BODY
	var wing: Array = HAYA_WING if hayabusa else HIEN_WING
	var tail: Array = HAYA_TAIL if hayabusa else HIEN_TAIL
	_set_batch_paint(Color("a9aa9c") if hayabusa else Color("b9bbaf"), Color("a1a79e") if hayabusa else Color("aeb3ab"))
	paint.rubber = GEO.material(Color("262a29"))
	paint.radial = GEO.material(Color("353d37"))
	paint.olive = GEO.material(Color("656b4e"))
	paint.mottle = GEO.material(Color("6f755e") if hayabusa else Color("8a8d77"))
	paint.red = GEO.material(Color("9e3930"))
	paint.warm_dark = GEO.material(Color("493c33"))
	var frame: Node3D = GEO.group(self,"Fuselage")
	var aero: Node3D = GEO.group(self,"WingsAndTail")
	var nose: Node3D = GEO.group(self,"EngineExterior")
	var insignia: Node3D = GEO.group(self,"AppliedMarkings")
	_body(frame,"ClosedFuselageLoft",body)
	_canopy(GEO.group(self,"Canopy"),HAYA_GLASS if hayabusa else HIEN_GLASS)
	if hayabusa:
		_fin(aero,"RoundedTallTail",[[.36,2.43,4.585,.116],[.60,2.87,4.59,.114],[.95,3.10,4.58,.096],[1.25,3.29,4.54,.081],
			[1.53,3.43,4.46,.066],[1.78,3.54,4.37,.051],[1.91,3.66,4.24,.036],[1.96,3.81,4.03,.018],[1.96,3.88,3.91,.009]])
		_radial_cowl(nose,body)
	else:
		_fin(aero,"SweptDorsalFin",[[.44,2.30,4.425,.112],[.61,2.70,4.432,.104],[.81,2.96,4.423,.102],[1.16,3.24,4.41,.084],
			[1.50,3.56,4.40,.066],[1.77,3.74,4.40,.050],[1.94,3.88,4.38,.038],[2.04,4.02,4.33,.021],[2.09,4.12,4.25,.009]])
		_inline_forms(nose,body)
		_radiator(GEO.group(self,"DeepVentralRadiator"))
	for side: float in [-1.0,1.0]:
		_wing(aero,"Mainplane",wing,side)
		_wing(aero,"Tailplane",tail,side)
		_wing_hinge_line(aero,wing,side,2.81 if hayabusa else 3.09,5.04 if hayabusa else 5.65,.76,.009)
		_wing_hinge_line(aero,tail,side,.52,1.58 if hayabusa else 1.87,.73,.008)
		_wing_seam(aero,wing,side,2.54)
		_wing_seam(aero,wing,side,4.3)
		var tip: Vector3 = GEO.wing_point(wing,5.29 if hayabusa else 5.87,.36,true)
		tip.x *= side
		_ellipsoid(aero,"TipGlazing",Vector3(.041,.022,.065),tip,paint.red if side<0.0 else paint.nav_green)
		_gear(side,hayabusa)
		_disc(insignia,"FuselageRoundel","body",body,Vector2(1.14 if hayabusa else 1.27,.305),.278 if hayabusa else .354,side)
		for surface: float in [-1.0,1.0]:
			var roundel_x: float = 3.49 if hayabusa else 4.03
			var wing_row: Array = GEO.sample(wing,roundel_x)
			var center := Vector2(side*roundel_x,wing_row[1]+wing_row[2]*.48)
			_disc(insignia,"WingRoundel","wing",wing,center,.486 if hayabusa else .475,surface)
		if hayabusa:
			_rear_band(insignia,body,side)
		# Aircraft-specific field mottling is cosmetic and independent of national marks.
		_spray_patches(insignia, body, wing, side, hayabusa)
	var hub := Vector3(0,-.426,3.8 if hayabusa else 3.71)
	GEO.rod(self,"TailLeg",Vector3(0,.190,3.54),hub,.047,paint.frame)
	_ellipsoid(self,"TailWheel",Vector3(.074,.151,.151),hub,paint.rubber)
	GEO.rod(self,"ShortAntenna",Vector3(0,.590,.51),Vector3(0,1.42,.63),.019,paint.frame)

func _radial_cowl(host: Node3D,body: Array) -> void:
	GEO.arch(host,"CowlRearSheetLine",body,-3.11,.022,paint.radial)
	_ellipsoid(host,"ClosedDarkRadialFace",Vector3(.409,.412,.047),Vector3(0,.142,-4.091),paint.radial)
	for slot: int in 14:
		var a: float = TAU*slot/14.0
		var radial := Vector3(sin(a),cos(a),0)
		GEO.rod(host,"ClosedRecessFacet",Vector3(0,.142,-4.09)+radial*.132,Vector3(0,.142,-4.097)+radial*.370,.028,paint.frame)
	# Museum airframe/cowling: the ring stays thick with a tucked lower shoulder.
	GEO.arch(host,"RolledCowlLip",body,-3.997,.018,paint.metal)
	GEO.arch(host,"CollectorSheetBoundary",body,-3.41,.010,paint.seam)
	_prop(host,Vector3(0,.145,-4.105),1.462,Vector3(.157,.156,.150),.42,1.0,paint.metal)
	for side: float in [-1.,1.]:
		var fairing := Vector3(side*.446,-.186,-3.29)
		_ellipsoid(host,"ClosedCollectorFairing",Vector3(.096,.063,.189),fairing,paint.warm_dark)

func _inline_forms(host: Node3D,body: Array) -> void:
	_prop(host,Vector3(0,.151,-4.177),1.48,Vector3(.211,.211,.112),.43,1.,paint.metal)
	GEO.arch(host,"SlimCowlingSheetLine",body,-2.38,.020,paint.frame)
	for side: float in [-1.,1.]:
		for i: int in 6:
			var z: float = -3.57+i*.143
			var row: Array = GEO.sample(body,z)
			_ellipsoid(host,"ClosedExhaustShadow",Vector3(.039,.033,.096),Vector3(side*(row[2]-.001),.105+i*.009,z),paint.warm_dark)
		var lo: Vector3=Vector3(side*.307,-.111,-3.89)
		var hi: Vector3=Vector3(side*.448,-.091,-2.31)
		GEO.rod(host,"NarrowCowlingPanelLowerEdge",lo,hi,.011,paint.seam)

func _radiator(host: Node3D) -> void:
	var rows: Array = [[-.53,-.265,.16,.120,.10],[-.35,-.335,.280,.134,.189],[-.15,-.389,.353,.142,.208],
		[.15,-.398,.358,.150,.228],[.52,-.362,.322,.139,.190],[.84,-.306,.245,.129,.119],
		[1.15,-.268,.158,.111,.061],[1.36,-.241,.040,.052,.038]]
	_body(host,"ClosedRoundedRadiatorHousing",rows)
	_ellipsoid(host,"RecessedRadiatorFace",Vector3(.239,.105,.058),Vector3(0,-.416,-.36),paint.radial)

func _gear(side: float,hayabusa: bool) -> void:
	var g: Node3D = GEO.group(self,"PortLandingGear" if side<0. else "StarboardLandingGear")
	var mount := Vector3(side*(1.81 if hayabusa else 1.77),-.10,-1.66 if hayabusa else -1.58)
	var hub := Vector3(side*(1.93 if hayabusa else 1.96),-1.069,-1.78 if hayabusa else -1.69)
	GEO.rod(g,"OleoLeg",mount,hub,.064,paint.metal)
	GEO.rod(g,"Brace",mount+Vector3(side*-.27,.02,.49),hub+Vector3.UP*.19,.033,paint.frame)
	_ellipsoid(g,"Tyre",Vector3(.124,.281,.281),hub,paint.rubber)
	_ellipsoid(g,"HubCover",Vector3(.023,.128,.128),hub+Vector3.RIGHT*side*.107,paint.metal)
	_ellipsoid(g,"UpperGearSkin",Vector3(.066,.393,.224),mount.lerp(hub,.37)+Vector3.RIGHT*side*.102,paint.top)

func _disc(host: Node3D,id: String,kind: String,profile: Array,c: Vector2,r: float,side: float) -> void:
	var pts: Array[Vector2] = []
	for i: int in 30:
		var theta: float = TAU*i/30.0
		pts.append(c+Vector2(cos(theta),sin(theta))*r)
	_decal(host,id,kind,profile,pts,side,.018,paint.red)

func _rear_band(host: Node3D,body: Array,side: float) -> void:
	var pts: Array[Vector2] = [Vector2(2.42,.123),Vector2(2.58,.117),Vector2(2.58,.502),Vector2(2.42,.523)]
	_decal(host,"RearFuselageWhiteBand","body",body,pts,side,.016,paint.white)

func _spray_patches(host: Node3D, body: Array, wing: Array, side: float, hayabusa: bool) -> void:
	for i: int in 14:
		var z: float = -2.92 + i*.4
		var row: Array = GEO.sample(body,z)
		var c := Vector2(z,row[1]+row[3]*(.50+.22*sin(i*4.96+side)))
		if not hayabusa and c.distance_to(Vector2(1.27, .305)) < .52:
			continue
		_olive_island(host,"body",body,c,Vector2(.13+.066*sin(i*4.22),.042+.014*cos(i*3.3)),side,i)
	for ix: int in 10:
		var sx: float = side*(.86+.386*ix)
		var row: Array = GEO.sample(wing,absf(sx))
		for j: int in 3:
			var z: float = row[1]+row[2]*(.19+j*.29+.07*sin(ix*3.9+j))
			var c := Vector2(sx+.04*sin(j*2.6+ix),z)
			if not hayabusa and c.distance_to(Vector2(side * 4.03, row[1] + row[2] * .48)) < .66:
				continue
			_olive_island(host,"wing",wing,c,Vector2(.173+.069*sin(ix*4.75+j),.154+.089*cos(ix*2.55+j)),1.0,ix*4+j)

func _olive_island(host: Node3D,kind: String,profile: Array,c: Vector2,sz: Vector2,side: float,n: int) -> void:
	var pts: Array[Vector2] = []
	for i: int in 8:
		var a: float = TAU*i/8.0
		var spread: float = .87+.15*sin(i*3.7+n*2.4)
		pts.append(c+Vector2(cos(a)*sz.x,sin(a)*sz.y)*spread)
	_decal(host,"AgeSoftenedFieldMottle",kind,profile,pts,side,.008,paint.olive if n%3==0 else paint.mottle)
