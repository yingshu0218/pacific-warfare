extends "res://scenes/ships/fleet_studies/architecture.gd"
## Weathered paint and deck graphics are illustrative. No flight/ship systems.
const NUMERALS := ["abcdef","bc","abged","abgcd","fgbc","afgcd","afgedc","abc","abcdefg","abcdfg"]

func digit(n: int, center: Vector3, w: float, h: float, tint: Color) -> void:
	var l := Vector3.RIGHT*w*.5
	var v := Vector3.BACK*h*.5
	var lines := [ [-l-v,l-v],[l-v,l],[l,l+v],[l+v,-l+v],[-l+v,-l],[-l,-l-v],[-l,l] ]
	for i: int in lines.size():
		if NUMERALS[n].contains("abcdefg"[i]):
			stripe(center+lines[i][0],center+lines[i][1],w*.17,tint)

func side_marking() -> void:
	var digits: String = design.get("bow_mark","")
	if digits.is_empty(): return
	layer("Painted bow number")
	for s: float in [-1.,1.]:
		for i: int in digits.length():
			var t := .157-s*(float(i)-(digits.length()-1)*.5)*.0113
			var a := _slice(t+s*.0039,s)
			var b := _slice(t-s*.0039,s)
			var offset := Vector3.RIGHT*s*.058
			var lt := a[9].lerp(a[10],.55)+offset
			var rt := b[9].lerp(b[10],.55)+offset
			var lb := a[8].lerp(a[9],.1)+offset
			var rb := b[8].lerp(b[9],.1)+offset
			var lm := a[9]+offset
			var rm := b[9]+offset
			var bars := [[lt,rt],[rt,rm],[rm,rb],[lb,rb],[lm,lb],[lt,lm],[lm,rm]]
			for j: int in bars.size():
				if not NUMERALS[int(digits[i])].contains("abcdefg"[j]): continue
				var start: Vector3 = bars[j][0]
				var end: Vector3 = bars[j][1]
				var w := (end-start).cross(Vector3.RIGHT).normalized()*.087
				quad(start-w,start+w,end+w,end-w,Vector3.RIGHT*s,putty)

func flight_deck() -> void:
	var top: float = design.flight
	var w: float = design.span
	var ext: float = design.run
	var f: float = design.get("deck_start",.5-.5*ext/loa)
	var a := f+ext/loa
	var is_us := navy=="us"
	var edge := deck
	var straight := family in ["essex","york","langley","lexington","wasp"]
	var enclosed := family=="taiho"
	var profile: Array[Vector2] = []
	if straight:
		profile = [Vector2(0,.68),Vector2(.031,.88),Vector2(.102,1),Vector2(.864,1),Vector2(.948,.93),Vector2(.99,.78),Vector2(1,.74)]
	elif is_us:
		profile = [Vector2(0,.82),Vector2(.029,.96),Vector2(.09,1),Vector2(.93,1),Vector2(.984,.96),Vector2(1,.78)]
	else:
		profile = [Vector2(0,.64),Vector2(.022,.82),Vector2(.116,1),Vector2(.84,1),Vector2(.947,.88),Vector2(.992,.76),Vector2(1,.70)]
	group("Hangar")
	layer("Enclosed galleries" if not is_us else "Open bays")
	var hanger_width := minf(w*.83,width*.87)
	var edge_bow: float = .082 if enclosed else maxf(f+.068,.141)
	var edge_stern := minf(.857,a-.061)
	if family=="kaga":
		edge_bow = .124
		edge_stern = .849
		profile = [Vector2(0,.69),Vector2(.016,.81),Vector2(.085,.97),Vector2(.18,1),
			Vector2(.81,1),Vector2(.942,.915),Vector2(.992,.81),Vector2(1,.725)]
	elif family=="zuikaku":
		profile = [Vector2(0,.63),Vector2(.031,.88),Vector2(.113,1),Vector2(.839,1),Vector2(.952,.935),Vector2(1,.803)]
		edge_stern = .873
	elif family=="zuiho":
		profile = [Vector2(0,.49),Vector2(.035,.76),Vector2(.13,1),Vector2(.872,1),Vector2(.958,.91),Vector2(1,.79)]
	if family=="ryujo":
		edge_bow = .131
		edge_stern = edge_bow+102.4/loa
		hanger_width = 18.9
		profile = [Vector2(0,.423),Vector2(.007,.691),Vector2(.021,.884),Vector2(.046,.99),Vector2(.893,1),Vector2(.98,.945),Vector2(1,.861)]
	var lower := freeboard*.82
	var h := top-lower-.78
	var center := (edge_bow+edge_stern)*.5
	var body_length := (edge_stern-edge_bow)*loa
	block(pos(center,lower),hanger_width,h,body_length,steel.darkened(.19),hanger_width*.31,.966)
	if enclosed:
		var extents: Array[Vector2] = [Vector2(.001,.01),Vector2(.04,.44),Vector2(.088,.77),Vector2(.17,.95)]
		for s: float in [-1.,1.]:
			for i: int in range(1,extents.size()):
				var v := extents[i-1]
				var q := extents[i]
				quad(port(v.x,-.4,s),port(q.x,-.4,s),pos(q.x,top-.42,w*.5*q.y*s),pos(v.x,top-.42,w*.5*v.y*s),Vector3(s,0,-.8),shell)
	for s: float in [-1.,1.]:
		var steps := ceili(body_length/10.)
		var bay_length := body_length/steps
		for i: int in range(1,steps-1):
			var t := lerpf(edge_bow,edge_stern,(i+.5)/steps)
			var base := pos(t,lower+h*.22,s*hanger_width*.495)
			var shut := not is_us or i%5==1
			block(base,.62,h*.68,bay_length*.957,steel if shut else shadow)
			for j: int in range(1,4):
				block(base+Vector3(s*.32,h*.14*j,0),.09,.075,bay_length*.884,cap if shut else steel)
			block(base+Vector3(0,-.22*h,bay_length*.487),.78,h,.48,steel)
		# Separate hanging catwalks and exterior supports leave the bays readable.
		for i: int in 6:
			if i==2 and family=="essex" and s<0.: continue
			var t := .158+i*.136
			var mid := pos(t,top-2.27,s*(w*.5-.26))
			gallery(mid,2.25,ext*.119)
			for delta: float in [-.037,.0,.037]:
				rod(pos(t+delta,lower+.8,hanger_width*s*.465),pos(t+delta,top-.72,s*(w*.5-.25)),.173,steel)
				rod(pos(t+delta,top-2.26,hanger_width*s*.46),pos(t+delta,top-2.26,s*w*.5),.14,steel)
	layer("Cantilever framing")
	if family=="zuikaku":
		# The photograph from off Oita shows a recessed gallery below the stern.
		var rail_y := top-4.33
		var tail := pos(a-.048,rail_y)
		gallery(tail,w*.61,ext*.038)
		for x: float in [-.25,-.085,.085,.25]:
			var base := tail+Vector3.RIGHT*x*w
			rod(base-Vector3.UP*.15,base+Vector3.UP*3.49,.21,steel)
			rod(base,base+Vector3(0,3.43,ext*.026),.137,steel)
			rod(base,pos(edge_stern,rail_y,x*w),.22,cap)
		block(tail+Vector3.UP*3.08,w*.693,.44,1.3,steel)
	for s: float in [-1.,1.]:
		for t: float in [f+.025,f+.056,f+.089,a-.027,a-.063,a-.1]:
			if enclosed and t<edge_bow: continue
			var x := s*minf(radius(t)*.77,w*.26)
			var low := pos(t,height(t)-.35,x)
			var high := pos(t,top-.72,x)
			rod(low,high,.31*unit,steel,.95,8)
			rod(high-Vector3.UP*2.7,high+Vector3.RIGHT*s*2.2,.135,steel)
			rod(high,pos(t,top-.72,0),.29,cap)
			rod(low+Vector3.UP*.15,pos(t,top-.76,-x),.12,steel)
	group("FlightDeck")
	var apron := _host
	layer("Cambered apron")
	for i: int in range(1,profile.size()):
		var p := profile[i-1]
		var q := profile[i]
		var z1 := lerpf(f,a,p.x)
		var z2 := lerpf(f,a,q.x)
		var left := pos(z1,top,-p.y*w*.5)
		var right := pos(z2,top,-q.y*w*.5)
		var one := pos(z1,top,p.y*w*.5)
		var two := pos(z2,top,q.y*w*.5)
		var down := Vector3.DOWN*.86
		quad(left,right,two,one,Vector3.UP,edge)
		quad(left+down,right+down,two+down,one+down,Vector3.DOWN,shadow)
		quad(left,right,right+down,left+down,Vector3.LEFT,steel)
		quad(one,two,two+down,one+down,Vector3.RIGHT,steel)
		if i==1: quad(left,one,one+down,left+down,Vector3.FORWARD,steel)
		if i==profile.size()-1: quad(right,two,two+down,right+down,Vector3.BACK,steel)
		for s: float in [-1.,1.]:
			rod(pos(z1,top-.035,p.y*w*.5*s),pos(z2,top-.035,q.y*w*.5*s),.125,pale,1.,5)
	layer("Planking and paint")
	for j: int in 200:
		var u := (float(j)+.5)/200.
		var t := lerpf(f,a,u)
		var span := w*minf(.939,.6+3.*minf(u,1.-u))
		var tint := edge.darkened(.025+.05*(1.+cos(j*23.)))
		stripe(pos(t,top+.014,-span*.5),pos(t,top+.014,span*.5),ext/205.,tint)
		stripe(pos(t,top+.022,-span*.5),pos(t,top+.022,span*.5),.079,edge.darkened(.31))
	var line_color := putty.darkened(.15) if not is_us else Color("d3c8a9")
	for s: float in [-1.,1.]:
		stripe(pos(f+.058,top+.04,.35*w*s),pos(a-.062,top+.04,.35*w*s),.19,line_color)
		for j: int in 42:
			var t := lerpf(f+.117,a-.118,j/42.)
			stripe(pos(t,top+.044,s*w*.36),pos(t,top+.044,s*w*(.432 if j%5==0 else .396)),.17,line_color)
	for j: int in 36:
		var t := lerpf(f+.09,a-.096,j/36.)
		stripe(pos(t,top+.049),pos(t+.011,top+.049),.24,line_color)
	var lifts: Array = design.lifts
	for index: int in lifts.size():
		var t: float = lifts[index]
		var dl := minf(15.,ext*.072)
		var dw := w*.49
		var dx := 0.
		if design.has("lift_outlines"):
			var outline: Array = design.lift_outlines[index]
			dw = outline[0]
			dl = outline[1]
			dx = outline[2]
		block(pos(t,top+.021,dx),dw,.051,dl,shadow,.65)
		block(pos(t,top+.069,dx),dw-.37,.02,dl-.41,edge.lightened(.045),.52)
		stripe(pos(t,top+.10)-Vector3.BACK*dl*.45,pos(t,top+.10)+Vector3.BACK*dl*.45,.17,line_color)
	if family=="essex" or design.has("side_platform"):
		var lift_t: float = design.get("side_platform",.47)
		var lift_w := 7.25 if family=="essex" else 4.92
		var lift_d := 15.4 if family=="essex" else 12.52
		block(pos(lift_t,top-.74,-w*.5-lift_w*.394),lift_w,.78,lift_d,edge,1.31)
		for s: float in [-1.,1.]:
			rod(pos(lift_t,top-4.,-w*.41),pos(lift_t,top-.72,-w*.5-lift_w*.55)+Vector3.BACK*s*lift_d*.29,.245,steel)
	if is_us:
		var digits: String = design.number
		for j: int in digits.length():
			var x := (j-(digits.length()-1)*.5)*w*.19
			digit(int(digits[j]),pos(f+.052,top+.073,x),w*.142,w*.277,line_color)
	else:
		for j: int in 15:
			var x := (j-7)*w*.041
			stripe(pos(a-.024,top+.055,x),pos(a-.003,top+.055,x),w*.0405,Color("9d5247") if j%2==0 else putty)
	apron.position.x = design.get("deck_offset",0.)
	group("Island")
	layer("Bridge and observation wings")
	var side: float = -1. if family=="akagi" else 1.
	var x := w*.49*side
	var size: float = design.house
	if family in ["soryu","zuikaku","unryu"]: x += size*.463
	if family=="taiho": x += size*.18
	var base := pos(island,top-.81,x)
	if family in ["ryujo","zuiho"]:
		var lookout := pos(f+.027,top-3.84)
		deckhouse(lookout,w*.57,2.83,6.6,steel,true,.25)
		platform(lookout-Vector3.UP*.41,w*.75,6.5)
	else:
		var ledge := pos(island,top-1.6,x-side*size*.48)
		block(ledge,size*2.39,.83,size*4.08,steel,1.18)
		for i: float in [-1.4,-.79,0.,.79,1.4]:
			var end := ledge+Vector3(side*size*.996,.13,size*i)
			var knee := Vector3(side*hanger_width*.451,freeboard+.22,end.z)
			rod(knee,end,.275,steel,.74,8)
			rod(knee+Vector3.UP*(top-freeboard-1.9),end,.185,steel)
		block(base,size*1.35,1.05,size*3.93,shell,.63)
		for j: int in range(3 if size<5. else 4):
			var tier := base+Vector3(0,.95+j*2.33,-size*.55+j*.44)
			var breadth := size*(1.12-.13*j)
			if is_us and j==2: breadth *= 1.36
			deckhouse(tier,breadth,2.33,size*(2.5-.39*j),steel,j>0,.39)
			if j==1: platform(tier-Vector3.UP*.18,size*1.76,size*2.19)
			if j==2:
				var lookout := tier+Vector3(0,-.2,-size*.77)
				platform(lookout,size*1.22,size*.82,.23)
				for s: float in [-1.,1.]:
					hood(lookout+Vector3(s*size*.413,.21,-size*.15),size*.113)
		var roof := base+Vector3(0,7.86 if size<5. else 10.1,-size*.47)
		oval(roof,size*.68,1.23,size*.72,pale,.82)
		var head := mast(roof+Vector3.UP*.86,design.mast,size*1.69,true)
		if family in ["essex","york","lexington","wasp"]:
			var platform_y := base+Vector3(0,3.98,size*1.49)
			platform(platform_y,size*1.55,size*1.74)
			var back := platform_y+Vector3.BACK*size*.74
			oval(back,size*.55,3.14,size*.61,steel,.74)
			var aft_head := mast(back+Vector3.UP*2.87,design.mast*.84,size*.94,true)
			rope(head-Vector3.UP*2.,aft_head,1.82)
			# The island overhangs the deck. Use the apron itself for the crane foot.
			# The long Lexington funnel occupies the space behind the bridge.
			layer("Deck crane")
			var aft: float = size*2.81
			if family=="lexington":
				aft = float(design.get("stack_offset",size*1.79))+15.
			var foot := Vector3(apron.position.x+side*(w*.5-.84),top-.11,base.z+aft)
			derrick(foot,8.,Vector3(side*2.21,6.32,11.8))
	layer("Uptakes and masts")
	match family:
		"kaga":
			_kaga_funnel(w,top)
		"langley":
			for j: int in 4:
				stack(pos(.455+.062*j,top-4.3,w*.46),2.14,8.5,2.6,.68,2.3)
		"junyo","hiyo","shinano","taiho":
			stack(base+Vector3.BACK*size*1.05,size*1.01,13.4,size*1.37,2.34,size*.96)
		"lexington":
			var offset: float = design.get("stack_offset",size*1.79)
			if design.has("stack_offset"):
				block(base+Vector3.BACK*offset,size*1.34,.92,27.7,steel,1.7)
			stack(base+Vector3.BACK*offset,size*1.14,18.3,25.9,.26)
		_:
			if family in ["casablanca","sangamon"]:
				for s: float in [-1.,1.]:
					stack(pos(.684,top-5.22,s*w*.476),1.44,design.stack,2.64,.84,s*1.7)
			elif is_us:
				stack(base+Vector3.BACK*size*1.06,size*.97,design.stack,size*1.55,1.2)
			else:
				for j: int in range(1 if family in ["akagi","zuiho"] else 2):
					var a0 := pos(.456+j*.066,top-3.95,w*.424)
					var a1 := a0+Vector3(3.99,0,1.03)
					var a2 := a1+Vector3(2.42,-2.36,1.53)
					rod(a0,a1,2.15*unit,shell,.88,16)
					rod(a1,a2,1.9*unit,steel,.92,16)
					rod(a2,a2+Vector3(.51,-.47,.27),1.79*unit,shadow,.95,16)
	layer("Boat decks and side galleries")
	for s: float in [-1.,1.]:
		var tower := pos(.704 if s<0 else .784,top-2.31,w*.51*s)
		mast(tower,8.15 if not is_us else 6.65,3.54,false)
		var stops: Array = [.136,.244,.572,.687,.814,.884] if is_us else [.13,.213,.288,.594,.714,.799,.896]
		for t: float in stops:
			if absf(t-island)<.083 and side==s: continue
			if s>0. and family=="langley" and t>.4 and t<.69: continue
			if s>0. and not is_us and t>.433 and t<.59: continue
			var mid := pos(t,top-3.39,s*w*.505)
			if family=="zuikaku" and t>.85: mid.x *= .84
			var wing := w*.172
			var length := ext*(.045 if t<.3 else .048)
			block(mid-Vector3.UP*.71,wing*1.29,.87,length,shell,1.14,1.06)
			gallery(mid,wing*1.52,length*1.072)
			for j: float in [-.29,.29]:
				var p := mid+Vector3(s*wing*.382,.27,length*j)
				oval(p,wing*.813,.93,wing*.813,steel,1.06)
				oval(p+Vector3.UP*.9,wing*.79,.096,wing*.79,cap)
				hood(p+Vector3.UP*.952,wing*.19)
				rod(pos(t,lower+.62,hanger_width*s*.417),p-Vector3.UP*.55,.39,steel)
		if not is_us:
			for t: float in [.177,.624,.858]:
				var foot := pos(t,top-3.,s*w*.49)
				var head := foot+Vector3(s*1.15,8.45 if t>.5 else 6.,.84)
				rod(foot,head,.136,steel,.51)
				rod(head-Vector3.BACK*1.73,head+Vector3.BACK*1.73,.062,steel)
				rod(head,foot+Vector3.BACK*2.26,.045,shadow)
		for t: float in [.329,.644,.733]:
			if s>0 and absf(t-island)<.083: continue
			var boat := pos(t,freeboard+.9,s*minf(w*.49,hanger_width*.53))
			block(boat-Vector3.UP*.28,3.1,.37,11.,steel,.6)
			workshop_boat(boat,8.,true)

# Broad downward curve visible in NH 73060. Use one continuous oval shell
# instead of a chain of capped cylinders crossing each other at the bends.
func _kaga_funnel(w: float,top: float) -> void:
	layer("Curved funnel")
	var origin := pos(.456,top-4.1,w*.384)
	var previous := PackedVector3Array()
	var sections := [
		[0.,0.,0.,0.,2.85,7.36],[3.6,.03,.35,.08,2.77,7.19],
		[5.13,-.29,.87,.37,2.58,6.99],[6.36,-1.,1.43,.68,2.29,6.77],
		[7.24,-2.14,1.98,.96,2.12,6.54],[7.63,-2.83,2.28,1.08,2.05,6.43]]
	for index: int in sections.size():
		var row: Array = sections[index]
		var centre := origin+Vector3(row[0],row[1],row[2])
		var up := Vector3(sin(row[3]),cos(row[3]),0.)*float(row[4])
		var along := Vector3.BACK*float(row[5])
		var ring := PackedVector3Array()
		for i: int in 32:
			var a := TAU*i/32.
			ring.append(centre+up*cos(a)+along*sin(a))
		for i: int in 32:
			if index==0:
				face(ring[i-1],ring[i],centre,Vector3.LEFT,shell)
				continue
			var normal := ring[i-1].lerp(ring[i],.5)-centre
			var lip := index==sections.size()-1
			quad(previous[i-1],previous[i],ring[i],ring[i-1],normal,cap if lip else steel)
			if lip:
				face(ring[i-1],ring[i],centre,Vector3.DOWN,shadow)
				rod(ring[i-1],ring[i],.097,cap)
		previous = ring
