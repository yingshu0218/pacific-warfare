extends "res://aircraft/de_archive/details.gd"
## One display state per airframe. No gameplay or physics nodes.
func _ready() -> void:
	initialise()
	fuselage()
	airfoil(wing,true)
	airfoil(design.tail,false)
	for x: float in design.fins: fin(x,design.fin)
	group("Cabin")
	cabin(design.cabin)
	side_windows()
	group("Livery")
	layer("Wing markings")
	for s: float in SIDES: insignia(s,true)
	layer("Body markings")
	for s: float in SIDES: insignia(s,false)
	powerplants()
	fairings()
	group("Silhouette")
	match style:
		"ar196": _floats()
		"bv138": _twin_boom()
		"do24": _parasol()
		"fw200": _condor()
		"ju87","ju52": _undercarriage()
		"bf109","fw190": _chin()
		"he111","ju88","bf110": _twins()
		"me262": _jet()
	if design.has("wire"): _rigging()
	flush()

func _floats() -> void:
	for s: float in SIDES:
		layer("Port float" if s<0. else "Starboard float")
		var x := 1.596*s
		pod(x,[[.031,-1.798,.046,.048],[.069,-1.851,.224,.164],
			[.206,-1.936,.382,.324],[.382,-1.977,.405,.375],[.448,-1.99,.394,.364],
			[.45,-1.93,.389,.292],[.653,-1.903,.251,.205],[.811,-1.853,.071,.104]],
			top,sky)
		for t: float in [.239,.491]:
			var foot := at(t,-1.788,x)
			var hull := at(t+.025,-.318,s*.369)
			var wing_tip := foil(s*2.88,sample(wing,2.88),.17 if t<.4 else .83,0.)
			rod(foot,hull,.076,shade,.939,9)
			rod(foot,wing_tip,.056,shade,.89,8)
			rod(foot,at(.72-t,-.321,s*.28),.012,seam)
			rod(foot,foil(s*2.61,sample(wing,2.61),.87 if t<.4 else .15,0.),.012,seam)
		for i: int in 8:
			var t := .217+i*.03
			var p := at(t,lerpf(-1.612,-1.602,clampf((t-.206)/.176,0.,1.))-.034,x)
			block(p,.394,.052,.036,ALLOY,.012)
		rod(at(.466,-.273,1.27*s),at(.466,-1.784,x),.02,seam)

func _twin_boom() -> void:
	for s: float in SIDES:
		layer("Port boom" if s<0. else "Starboard boom")
		var x := s*3.86
		pod(x,[[.342,1.904,.64,.58],[.486,1.853,.528,.568],
			[.536,1.829,.442,.442],[.731,1.795,.348,.361],
			[.911,1.783,.247,.305],[.967,1.782,.137,.22]],top,sky)
		var outer := 10.37*s
		pod(outer,[[.221,-.805,.055,.056],[.278,-.924,.424,.315],
			[.355,-.993,.481,.376],[.463,-.921,.29,.235],[.509,-.858,.066,.101]],top,sky)
		for t: float in [.304,.41]:
			var p := at(t,-.85,outer)
			for off: float in [-.634,.524]:
				var tip := outer+s*off
				rod(p,foil(tip,sample(wing,absf(tip)),.26 if t<.4 else .81,0.),.081,shade,.952,8)
			rod(p,foil(outer,sample(wing,absf(outer)),.8 if t<.4 else .21,0.),.021,shade)
	layer("Centre saddle")
	block(at(.33,1.096),1.18,1.51,3.98,top,.511,.932)

func _parasol() -> void:
	layer("Centre pylon")
	oval(at(.381,1.181),1.38,2.264,4.054,top,.68,0.,24)
	for s: float in SIDES:
		layer("Port sponson" if s<0. else "Starboard sponson")
		round_form(at(.411,-.507,s*1.281),Vector3(1.78,.351,2.27),top)
		for t: float in [.319,.467]:
			var p := at(t,-.428,2.245*s)
			var high := sample(wing,5.972).z
			rod(p,at(t,high,5.972*s),.114,shade,.871,9)
			rod(p,at(.773-t,high,5.962*s),.026,shade)
			rod(at(t,.48,.992*s),at(t,sample(wing,2.37).z,2.37*s),.083,top,.93,9)

func _condor() -> void:
	layer("Lower gondola")
	pod(0.,[[.102,-.826,.149,.185],[.144,-1.124,.467,.515],
		[.29,-1.241,.54,.591],[.496,-1.082,.521,.529],[.536,-.791,.285,.258]],shade,sky)
	for s: float in SIDES:
		for i: int in 4:
			var p := at(.181+.076*i,-1.388,s*.487)
			block(p,.064,.24,.421,GLASS,.024)

func _rigging() -> void:
	layer("Aerial")
	var wire: Array = design.wire
	var t: float=wire[0]
	var foot := at(t,sample(body,t).z-.097)
	var pole := at(t+.018,wire[1])
	rod(foot,pole,.034*unit,shade,.471,8)
	rod(pole,at(wire[2],wire[3]),.009*unit,DARK,1.,5)

func _undercarriage() -> void:
	var small := style=="ju87"
	var tx := .297 if small else .268
	var x := 1.601 if small else 2.337
	var y := -2.046 if small else -2.226
	var r := .403 if small else .564
	for s: float in SIDES:
		layer("Port gear" if s<0. else "Starboard gear")
		var c := at(tx,y,x*s)
		wheel(c,r,.127 if small else .193)
		var upper := foil(s*x,sample(wing,x),.33,0.)
		rod(c,upper,.117,shade,.81,12)
		if small:
			var o := c+Vector3.UP*.177
			round_form(o,Vector3(.229,.388,.664),sky)
			block(o,.296,upper.y-o.y,.608,sky,.117,1.14,upper.z-c.z)
			layer("Port brace" if s<0. else "Starboard brace")
			rod(foil(1.73*s,sample(design.tail,1.73),.32,0.),at(.761,-.127,s*.183),.039,shade)
		else:
			rod(c,at(.229,-.645,s*.659),.087,ALLOY,.972,8)
			rod(c,at(.415,-.863,s*.773),.078,shade,.92,8)
	var aft := at(.909,-.536)
	if not small: aft.y=-.851
	var back := at(.873,sample(body,.873).z-.266)
	layer("Tailwheel")
	rod(aft,back,.074,shade,.92,9)
	wheel(aft,.154 if small else .212,.053)

func _chin() -> void:
	var narrow := style=="bf109"
	layer("Lower cowling")
	var h := -.483 if narrow else -.52
	pod(0.,[[.112,h+.1,.162,.097],[.141,h,.27,.198],
		[.216,h,.259,.175],[.269,h+.221,.11,.079]],sky,sky)
	rod(at(.132,h-.03),at(.15,h-.03),.124,seam,1.,16)
	for s: float in SIDES:
		layer("Port louvres" if s<0. else "Starboard louvres")
		for i: int in 6:
			var t := .137+i*.0149
			var p := skin_point(t,.087,s,.017)
			rod(p-Vector3.RIGHT*s*.068,p+Vector3(.041*s,-.013,.071),.054,DARK,.861,9)
		var t := .232
		var c := skin_point(t,.254,s,.01)
		round_form(c,Vector3(.065,.092,.429),shade)

func _twins() -> void:
	layer("Ventral contour")
	if style=="he111":
		pod(0.,[[.151,-.883,.12,.17],[.178,-1.046,.512,.44],
			[.381,-1.007,.457,.372],[.416,-.75,.194,.154]],sky,sky)
	for s: float in SIDES:
		var e: Array=design.motors[0]
		var x: float=e[0]*s
		var t: float=e[2]+.064
		var y: float=e[1]-.74*e[4]
		round_form(at(t,y,x),Vector3(.367,.237,.765),sky)

func _jet() -> void:
	layer("Fairing fillets")
	for s: float in SIDES:
		oval(at(.467,-.616,2.146*s),.62,.342,2.13,shade,.89)
	layer("Side contours")
	for s: float in SIDES:
		var c := skin_point(.328,-.041,s,.003)
		round_form(c,Vector3(.072,.093,.357),sky)
