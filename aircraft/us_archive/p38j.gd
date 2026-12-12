extends "res://aircraft/us_archive/visual_parts.gd"
## Pacific P-38J visual study. Museum geometry and documented wartime markings
## are separate references; not the Smithsonian museum airframe's paint.
const LABEL: String="P-38J Lightning / Marge-inspired / 1944"
const LENGTH_M: float=11.70
const SPAN_M: float=15.80
const POD: Array=[
	[-4.89,-.157,.037,.049,.054],[-4.80,-.135,.159,.184,.19],[-4.66,-.117,.273,.278,.31],
	[-4.48,-.089,.367,.362,.41],[-4.22,-.064,.467,.441,.493],[-3.94,-.044,.533,.497,.554],
	[-3.60,-.029,.584,.541,.621],[-3.16,-.017,.621,.572,.667],[-2.73,-.008,.650,.610,.703],
	[-2.29,.004,.661,.621,.712],[-1.87,.013,.652,.588,.695],[-1.43,.020,.625,.511,.646],
	[-1.04,.022,.598,.465,.569],[-.63,.021,.555,.409,.512],[-.18,.022,.499,.354,.44],
	[.29,.033,.430,.307,.367],[.74,.050,.354,.256,.295],[1.17,.071,.285,.207,.224],
	[1.53,.097,.213,.159,.166],[1.81,.126,.139,.114,.107],[2.02,.150,.070,.066,.062],[2.13,.161,.025,.031,.033]]
const BOOM: Array=[
	[-5.48,.13,.195,.204,.195],[-5.31,.131,.319,.337,.306],[-5.07,.132,.421,.436,.396],
	[-4.78,.137,.471,.489,.453],[-4.41,.146,.498,.519,.497],[-4.03,.162,.514,.523,.519],
	[-3.64,.184,.531,.529,.541],[-3.22,.209,.549,.528,.548],[-2.78,.230,.557,.522,.55],
	[-2.33,.25,.560,.512,.542],[-1.84,.272,.556,.490,.512],[-1.40,.281,.52,.447,.468],
	[-.957,.292,.471,.387,.410],[-.503,.308,.416,.330,.362],[-.025,.326,.38,.294,.329],
	[.45,.341,.358,.273,.306],[.92,.358,.339,.255,.285],[1.43,.378,.313,.239,.258],
	[1.94,.397,.283,.216,.229],[2.49,.422,.248,.187,.197],[3.04,.455,.211,.166,.174],
	[3.59,.489,.184,.149,.154],[4.10,.527,.157,.140,.135],[4.57,.555,.13,.125,.116],
	[4.98,.578,.103,.108,.097],[5.33,.602,.069,.086,.076],[5.60,.619,.044,.066,.065],[5.74,.629,.021,.035,.035]]
const WING: Array=[
	[0.,-2.24,3.08,.051,.140],[.70,-2.23,3.07,.057,.142],[1.55,-2.21,3.06,.061,.143],
	[2.42,-2.16,3.01,.075,.143],[2.82,-2.13,2.92,.109,.141],[3.28,-2.075,2.78,.15,.137],
	[4.21,-1.96,2.52,.224,.128],[5.21,-1.82,2.25,.310,.121],[6.12,-1.68,2.00,.391,.108],
	[6.88,-1.56,1.76,.456,.096],[7.36,-1.44,1.57,.498,.081],[7.62,-1.34,1.39,.522,.070],
	[7.77,-1.225,1.18,.542,.059],[7.85,-1.085,.90,.553,.048],[7.887,-.96,.63,.556,.039],
	[7.897,-.855,.40,.558,.030],[7.900,-.755,.16,.56,.021]]
const CANOPY: Array=[
	[-2.72,.590,.304,.066,.047],[-2.552,.570,.344,.211,.05],[-2.367,.545,.384,.387,.056],
	[-2.164,.520,.418,.540,.068],[-1.964,.500,.442,.594,.075],[-1.751,.479,.449,.632,.072],
	[-1.546,.461,.445,.629,.065],[-1.35,.451,.430,.590,.064],[-1.168,.447,.405,.507,.060],
	[-.978,.445,.373,.408,.054],[-.780,.444,.339,.293,.046],[-.570,.421,.301,.155,.040],
	[-.370,.389,.269,.066,.038]]
const TAIL: Array=[[0.,4.220,1.454,.643,.083],[.44,4.221,1.455,.645,.081],
	[1.07,4.218,1.451,.649,.077],[1.58,4.212,1.451,.650,.071],[2.05,4.211,1.438,.652,.066],
	[2.42,4.238,1.35,.654,.062],[2.76,4.302,1.19,.66,.053],[2.96,4.404,.96,.668,.041],
	[3.07,4.53,.68,.67,.032],[3.11,4.68,.38,.671,.025],[3.124,4.82,.09,.672,.018]]

func _ready() -> void:
	_set_paint(PALETTE.US.top, PALETTE.US.underside)
	var nacelle: Node3D=GEO.group(self,"CentralCockpitPod")
	GEO.part(nacelle,"NoseAndPod",GEO.loft(POD,-4.10,2.11,paint.top.albedo_color,paint.bottom.albedo_color,Vector4.ZERO,true),paint.skin)
	GEO.part(nacelle,"RedNoseCone",GEO.loft(POD,-4.89,-4.10,Color.WHITE,Color.WHITE,Vector4.ZERO,true),paint.red)
	_lightning_canopy(GEO.group(nacelle,"SingleSeatCanopy"))
	var wing: Node3D=GEO.group(self,"Wing")
	var tail: Node3D=GEO.group(self,"Tail")
	var marks: Node3D=GEO.group(self,"Markings")
	for side: float in [-1.,1.]:
		var root: Node3D=GEO.group(self,"PortBoom" if side<0. else "StarboardBoom",Vector3(side*2.42,0,0))
		_body(root,"PowerNacelleAndBoom",BOOM)
		_engine_cooling(root,side)
		GEO.part(wing,"MainWing",GEO.wing(WING,side,.0,7.18,.0,1.,Vector3.ZERO,paint.top.albedo_color,paint.bottom.albedo_color),paint.skin)
		GEO.part(wing,"PaintedWingtip",GEO.wing(WING,side,7.18,7.90,.0,1.,Vector3.ZERO,Color.WHITE,Color.WHITE),paint.red)
		_wing(tail,"LinkStabilizer",TAIL,side)
		_fin(root,"RudderAndFin",[[-.17,4.83,5.52,.023],[-.11,4.65,5.68,.047],[.02,4.52,5.779,.058],[.22,4.44,5.833,.075],
			[.53,4.34,5.865,.093],[.84,4.28,5.862,.102],[1.13,4.28,5.831,.096],[1.43,4.35,5.772,.090],
			[1.70,4.433,5.694,.077],[1.92,4.537,5.584,.062],[2.10,4.661,5.442,.046],
			[2.228,4.792,5.336,.036],[2.282,4.92,5.23,.023],[2.298,5.05,5.14,.009]],Vector3.ZERO,true)
		for span: float in [3.20,5.66,7.16]:
			_wing_seam(wing,WING,side,span)
		_lightning_wing_join(wing,side)
		var tip: Vector3=GEO.wing_point(WING,7.85,.41,true);tip.x*=side
		_ellipsoid(wing,"TipLamp",Vector3(.052,.032,.069),tip,paint.red if side<0. else paint.nav_green)
		_star_bar(root,"body",BOOM,Vector2(.31,.35),.255,side)
	_star_bar(marks,"wing",WING,Vector2(-6.02,-.48),.49,1.)
	_star_bar(marks,"wing",WING,Vector2(6.02,-.48),.49,-1.)

func _lightning_canopy(host: Node3D) -> void:
	var rail: Material = GEO.material(Color("7a7e66"))
	GEO.part(host,"CockpitGlazing",GEO.loft(CANOPY,CANOPY[0][0],CANOPY[-1][0],Color.WHITE,Color.WHITE,Vector4.ZERO,false,64),paint.glass)
	for bow: Vector2 in [Vector2(-2.644,.039),Vector2(-2.120,.055),Vector2(-1.493,.045),Vector2(-.665,.049)]:
		GEO.arch(host,"CanopyBow",CANOPY,bow.x,bow.y,rail,-1.54,1.54)
	for side: float in [-1.,1.]:
		for i: int in range(CANOPY.size()-1):
			var a: Vector3=GEO.shell_point(CANOPY,CANOPY[i][0],side*1.43)
			var b: Vector3=GEO.shell_point(CANOPY,CANOPY[i+1][0],side*1.43)
			GEO.rod(host,"CanopySill",a,b,.021,rail)
		for z: float in [-2.66,-2.53,-2.40,-2.27]:
			var a: Vector3=GEO.shell_point(CANOPY,z,side*.56)
			var b: Vector3=GEO.shell_point(CANOPY,z+.13,side*.56)
			GEO.rod(host,"WindshieldMullion",a+Vector3.UP*.009,b+Vector3.UP*.009,.011,rail)

func _lightning_wing_join(host: Node3D, side: float) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for top: bool in [true,false]:
		for i: int in 24:
			var x0: float=lerpf(3.07,7.51,i/24.)
			var x1: float=lerpf(3.07,7.51,(i+1)/24.)
			var t0: float=lerpf(.765,.69,i/24.)
			var t1: float=lerpf(.765,.69,(i+1)/24.)
			var a: Vector3=GEO.wing_point(WING,x0,t0-.004,top)
			var b: Vector3=GEO.wing_point(WING,x1,t1-.004,top)
			var c: Vector3=GEO.wing_point(WING,x1,t1+.004,top)
			var d: Vector3=GEO.wing_point(WING,x0,t0+.004,top)
			var flip:=Vector3(side,1,1)
			var lift:=Vector3.UP*(.009 if top else -.009)
			GEO.quad(st,a*flip+lift,b*flip+lift,c*flip+lift,d*flip+lift,Vector3.UP if top else Vector3.DOWN)
	GEO.part(host,"OuterWingHingeLines",GEO.finish(st),paint.seam)

func _engine_cooling(host: Node3D,side: float) -> void:
	# Visible J-model integrated chin and cooler relief, not an internal engine component.
	var chin: Array=[
		[-5.37,-.349,.291,.142,.133],[-5.33,-.355,.368,.183,.205],[-5.24,-.365,.422,.217,.228],
		[-5.06,-.375,.450,.221,.239],[-4.83,-.381,.438,.218,.225],[-4.58,-.396,.416,.195,.196],
		[-4.31,-.386,.38,.171,.161],[-4.05,-.345,.327,.146,.109],[-3.81,-.291,.220,.101,.076],
		[-3.56,-.241,.09,.069,.039]]
	var mouth: Array=[[-5.377,-.360,.257,.107,.115],[-5.320,-.360,.257,.108,.116]]
	var sleeve: StandardMaterial3D=paint.dark.duplicate()
	sleeve.cull_mode=BaseMaterial3D.CULL_DISABLED
	GEO.part(host,"LowerIntakeFairing",GEO.loft(chin,-5.37,-3.56,paint.top.albedo_color,paint.bottom.albedo_color,Vector4.ZERO,false),paint.skin)
	GEO.part(host,"RecessedChinLiner",GEO.loft(mouth,-5.377,-5.32,Color.WHITE,Color.WHITE,Vector4.ZERO,false),sleeve)
	_ellipsoid(host,"ChinShadow",Vector3(.26,.113,.026),Vector3(0,-.36,-5.326),paint.dark)
	for x: float in [-.095,.095]:
		GEO.rod(host,"ChinDivider",Vector3(x,-.468,-5.369),Vector3(x,-.270,-5.364),.014,paint.frame)
	for s: float in [-1.,1.]:
		var scoop: Array=[[-.59,.272,.123,.137,.128],[-.525,.270,.224,.240,.224],[-.391,.266,.267,.263,.248],
			[-.181,.265,.275,.275,.255],[.145,.276,.257,.273,.237],[.48,.296,.229,.248,.205],
			[.83,.321,.191,.217,.173],[1.19,.347,.144,.169,.134],[1.49,.369,.086,.119,.087],[1.73,.391,.039,.055,.034]]
		_body(host,"SideCoolerFairing",scoop,Vector3(s*.298,0,0))
		_ellipsoid(host,"RecessedSideOpening",Vector3(.105,.122,.026),Vector3(s*.409,.265,-.560),paint.dark)
	GEO.arch(host,"EngineCoverSeam",BOOM,-3.67,.020,paint.seam,-PI*.56,PI*.56)
	GEO.arch(host,"RearPanelSeam",BOOM,-2.52,.017,paint.seam,-PI*.51,PI*.51)
	_prop(host,Vector3(0,.13,-5.43),1.78,Vector3(.235,.231,.31),.21 if side<0. else -.35,side,paint.red)
