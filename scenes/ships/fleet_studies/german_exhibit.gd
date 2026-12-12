extends "res://scenes/ships/fleet_studies/german_profile.gd"
## German gallery ships use the same inert mesh pipeline as the rest of the fleet.
## All positions below are artistic scene controls, in the local space of the hull.

func deckworks() -> void:
	german_plating()
	group("Superstructure")
	layer("Promenade")
	var end: float = design.after
	var house: float = design.house
	var tower: String = design.tower
	var base_h := 2.26*pow(unit,.24)
	var base_y := height(island)-.21
	var aft_y := height(end)-.23
	bridge_floor = base_y+base_h
	after_floor = aft_y+base_h*.91
	if old_liner:
		_stepped_gallery()
		bridge_floor += 1.94
		after_floor += 1.86
	else:
		var breadth := minf(width*.725,house*1.67)
		var total := house*(2.08 if not small_ship else 1.88)
		block(pos(island,base_y),breadth,base_h,total,shell,house*.36,.956)
		block(pos(island,bridge_floor-.22),breadth*1.04,.28,total*1.02,cap,house*.32)
		var deck_l := house*1.51
		block(pos(end,aft_y),house*1.34,base_h*.91,deck_l,shell,house*.33,.965)
		block(pos(end,after_floor-.168),house*1.45,.214,deck_l+.37,cap,house*.38)
		for s: float in [-1.,1.]:
			var p := pos(island,bridge_floor+.058,breadth*.495*s)
			line_rails(p-Vector3.BACK*total*.29,p+Vector3.BACK*total*.29,pale)
			var q := pos(end,after_floor+.03,house*.663*s)
			line_rails(q-Vector3.BACK*deck_l*.24,q+Vector3.BACK*deck_l*.24,pale)
			# The hull narrows under the forward corners of the bridge.
			var axis := minf(breadth*.5+.44,radius(island)-.69)
			var lower := pos(island,height(island)-.04,s*axis)
			var rise := bridge_floor-lower.y
			companionway(lower,rise,1.)
			var landing := lower+Vector3(-s*.23,rise-.11,rise*.89+.24)
			block(landing,1.52,.17,.93,steel,.087)
			rod(landing-Vector3(s*.7,.91,0),landing+Vector3.RIGHT*.31*s,.086,steel)
			var edge := pos(island,base_y,s*breadth*.489)
			for j: float in [-.239,-.138,.102,.189]:
				var portlight := edge+Vector3(0,base_h*.627,j*total)
				rod(portlight-Vector3.RIGHT*s*.065,portlight+Vector3.RIGHT*s*.125,.173,pale,1.,10)
				rod(portlight+Vector3.RIGHT*s*.123,portlight+Vector3.RIGHT*s*.149,.118,glass,1.,10)
			var stern := pos(end,after_floor-.13,s*house*.529)
			rod(stern,stern+Vector3.UP*2.85,.108,cap)
		_ventilation_decks()

	layer("Bridge")
	var b := pos(island,bridge_floor)
	var roof: Vector3
	match tower:
		"liner","school":
			roof = _old_bridge(b,house,tower=="school")
		"column","cone","slab":
			roof = _heavy_bridge(b,house,tower)
		"forward","tiered","spring","pedestal":
			roof = _light_bridge(b,house,tower)
		_:
			roof = _low_bridge(b,house,tower)
	layer("Afterhouse")
	var stern_roof := _afterhouse(pos(end,after_floor),house)
	layer("Funnels")
	for item: Array in design.funnels:
		german_funnel(item)
	layer("Signal yards")
	var fore_tip := _yard(roof,design.mast,design.yard,true)
	var back_tip := _yard(stern_roof,design.rear_mast,design.yard*.74,false)
	var lift := minf(fore_tip.y,back_tip.y)-.9
	var clear := true
	for item: Array in design.funnels:
		if float(item[3])+float(item[5])+1.2>lift: clear=false
	if clear:
		rope(fore_tip-Vector3.UP*.94,back_tip-Vector3.UP*.55,minf(.98,loa*.005))
	group("Fixed silhouettes")
	for i: int in design.forms.size():
		layer("Deck silhouette %02d" % (i+1))
		var form: Array = design.forms[i]
		var t: float = form[0]
		var offset: float = form[3] if form.size()>3 else 0.
		still_form(pos(t,height(t)-.29,offset),design.size_m,form[1],int(form[2]))

func _ventilation_decks() -> void:
	layer("Ventilation and skylights")
	for item: Array in design.funnels:
		var t: float = item[0]
		var w := minf(float(item[1])*1.63,width*.461)
		var d := float(item[2])*(2.27 if small_ship else 1.64)
		var h := 1.43 if small_ship else 2.08
		var floor_y := height(t)-.23
		var foot := pos(t,floor_y)
		# Carry the forward trunk down to the lower deck at the break.
		var low := minf(floor_y,height(t+d*.5/loa)-.08)
		block(pos(t,low),w,h+floor_y-low,d,shell,w*.176,.963)
		block(foot+Vector3.UP*(h-.17),w+.18,.21,d+.14,cap,w*.18)
		for s: float in [-1.,1.]:
			var vent := foot+Vector3(w*.494*s,h*.22,0)
			block(vent,.078,h*.506,d*.534,shadow)
			for j: int in 5:
				block(vent+Vector3.UP*h*.115*j,.119,.075,d*.535,steel)
			var curb := foot+Vector3(w*.393*s,h,-d*.304)
			line_rails(curb,curb+Vector3.BACK*d*.608,pale,.641,1.57)
		for j: float in [-1.,1.]:
			hatch(foot+Vector3(0,h,j*d*.408),minf(d*.125,1.38),.164)
	if family=="z39":
		# A shadowed middle deck and a pale, continuous upper edge in the Boston views.
		var p := pos(.476,height(.476)-.073)
		block(p,4.35,1.29,11.38,cap,.92)
		block(p+Vector3.UP*1.23,4.52,.162,11.57,steel,.87)
		for s: float in [-1.,1.]:
			var rail := p+Vector3(s*2.11,1.39,-4.75)
			line_rails(rail,rail+Vector3.BACK*9.5,pale,.85,1.7)
			for j: int in range(-2,3):
				var upright := p+Vector3(s*2.18,0,j*1.93)
				rod(upright,upright+Vector3.UP*1.31,.085,steel)

func _stepped_gallery() -> void:
	var p := pos(.476,height(.48)-.245)
	var l := loa*.448
	block(p,width*.829,2.38,l,shell,4.52,.98)
	block(p+Vector3.UP*2.24,width*.86,.31,l+.35,cap,4.68)
	block(p+Vector3.UP*2.5,width*.58,1.81,l*.913,steel,4.48,.93)
	block(p+Vector3.UP*4.12,width*.703,.21,l*.945,cap,3.54)
	for s: float in [-1.,1.]:
		var projection := width*.417*s
		for i: int in 10:
			var start := p+Vector3(projection,.358,(i-4.5)*l*.078)
			block(start,.136,1.24,2.67,cap,.05)
			for j: float in [-.76,.0,.76]:
				var c := start+Vector3(s*.056,.18,j)
				block(c,.118,.862,.491,glass,.042)
		var ledge := p+Vector3(s*width*.344,4.28,0.)
		line_rails(ledge-Vector3.BACK*l*.37,ledge+Vector3.BACK*l*.37,pale,.82)
		for j: int in [-2,-1,0,1,2]:
			var rim := ledge+Vector3.BACK*j*8.
			rod(rim-Vector3(s*1.35,1.81,0),rim,.113,pale)

func _old_bridge(b: Vector3,w: float,school: bool) -> Vector3:
	var wing := w*(1.68 if school else 1.935)
	oval(b,w*1.18,2.42,w*1.09,shell,.915)
	platform(b+Vector3.UP*2.24,wing,w*.89,.32)
	deckhouse(b+Vector3.UP*2.55,w,2.37,w*.632,steel,true,.193)
	platform(b+Vector3.UP*4.88,wing*.88,w*.759,.29)
	var top := b+Vector3(0,5.13,w*.165)
	oval(top,w*.57,2.36,w*.632,steel,.74)
	if school:
		deckhouse(top+Vector3.UP*1.91,w*.732,1.86,w*.559,steel,true)
	else:
		oval(top+Vector3.UP*2.29,w*.873,.325,w*.872,cap)
		oval(top+Vector3.UP*2.52,w*.672,1.045,w*.686,steel,.921)
	for s: float in [-1.,1.]:
		var foot := b+Vector3(s*w*.425,.0,w*.282)
		rod(foot,top+Vector3(0,2.54,.0),.224,steel,.58)
		var post := b+Vector3(.425*wing*s,2.47,.0)
		rod(post,post+Vector3.UP*2.54,.113,steel)
	return top+Vector3.UP*3.48

func _heavy_bridge(b: Vector3,w: float,tower: String) -> Vector3:
	var c := b+Vector3.BACK*w*.203
	block(b,w*1.235,3.65,w*1.642,steel,w*.32,.877,.37)
	platform(b+Vector3.UP*3.38,w*1.49,w*1.55)
	var wheel := b+Vector3(0,3.74,-w*.461)
	deckhouse(wheel,w*1.09,2.51,w*.72,steel,true)
	platform(wheel+Vector3.UP*2.47,w*1.572,w*.69,.28)
	var top := c+Vector3.UP*3.62
	if tower=="slab":
		# Three separate setbacks on the stepped bridge, with a low forward face.
		for i: int in 3:
			var size := w*(.88-i*.128)
			deckhouse(top,size,2.62,size*1.081,steel,i>0)
			top += Vector3(0,2.61,.46)
			platform(top-Vector3.UP*.196,size*(1.24 if i==0 else 1.56),size*1.09,.283)
		top.y += .105
	else:
		var r := .674 if tower=="cone" else .461
		var h := 8.298 if tower=="cone" else 9.46
		oval(top,w*r,h,w*r*1.16,steel,.714,.295)
		for f: float in [.29,.596,.97]:
			var perch := top+Vector3(0,h*f,f*.295)
			platform(perch,w*(r+.396 if f<.9 else 1.231),w*.773,.287)
			if f<.4:
				deckhouse(perch+Vector3.UP*.27,w*r*1.05,1.65,w*.735,steel,true,.135)
		top += Vector3(0,h+.197,.295)
	oval(top,w*.681,1.828,w*.71,steel,.868)
	oval(top+Vector3.UP*1.727,w*.795,.218,w*.764,cap)
	deckhouse(top+Vector3.UP*1.9,w*.52,1.7,w*.524,steel,true,.147)
	for s: float in [-1.,1.]:
		var walk := wheel+Vector3(w*.614*s,2.76,.63)
		oval(walk,1.67,.75,1.875,steel)
		oval(walk+Vector3.UP*.752,1.51,.075,1.707,cap)
		rod(walk-Vector3.UP*2.461,walk,.11,pale)
	return top+Vector3(0,3.514,.452)

func _light_bridge(b: Vector3,w: float,tower: String) -> Vector3:
	var h := 2.42
	deckhouse(b,w*1.24,h,w*1.53,steel,false)
	var base := b+Vector3.UP*h
	platform(base-Vector3.UP*.11,w*1.62,w*1.31)
	deckhouse(base+Vector3.UP*.205,w*1.013,h,w*.958,steel,true)
	base += Vector3(0,h+.157,w*.115)
	var bridge_span := w*(1.919 if tower=="pedestal" else 1.49)
	platform(base,bridge_span,w*.951,.25)
	if tower=="forward":
		deckhouse(base+Vector3.UP*.237,w*.819,1.82,w*.77,steel,true,.124)
		return base+Vector3(0,1.998,.69)
	var top := base+Vector3.UP*.17
	var high := 6.37 if tower=="tiered" else (5.7 if tower=="spring" else 6.74)
	var shaft := w*(.584 if tower=="spring" else .42)
	oval(top,shaft,high,shaft*1.14,steel,.624,.37)
	for i: int in 2:
		var src := top+Vector3(0,high*(.46+.514*i),.18+.19*i)
		if i==0 and tower=="pedestal":
			oval(src,w*.781,.244,w*.726,cap)
			continue
		platform(src,w*(1.02+.17*i),w*.797,.245)
		deckhouse(src+Vector3.UP*.21,w*.717,1.846,w*.653,steel,true,.163)
		if tower=="tiered":
			for s: float in [-1.,1.]:
				var start := top+Vector3(s*w*.375,0,w*.241)
				rod(start,src+Vector3(s*w*.239,.0,w*.201),.151,steel)
	return top+Vector3(0,high*.974+2.,.37)

func _low_bridge(b: Vector3,w: float,tower: String) -> Vector3:
	var high := 1.97 if tower=="boat" else 2.18
	var splay := 1.38 if tower=="boat" else 1.576
	deckhouse(b,w*1.135,high,w*1.37,steel,false)
	platform(b+Vector3.UP*(high-.13),w*splay,w*1.37,.209)
	var upper := b+Vector3(0,high+.07,-w*.142)
	deckhouse(upper,w,high,w*.971,steel,true,.155)
	platform(upper+Vector3.UP*(high-.04),w*1.297,w,.19)
	var top := upper+Vector3(0,high+.125,w*.12)
	oval(top,w*.697,1.02,w*.62,steel,.87)
	if tower=="tall":
		platform(top+Vector3.UP*.94,w*.978,w*.88,.245)
		deckhouse(top+Vector3.UP*1.155,w*.56,1.72,w*.592,steel,true,.129)
		top.y += 1.816
	return top+Vector3(0,1.,.345)

func _afterhouse(b: Vector3,w: float) -> Vector3:
	var high: float = design.pavilion
	var d := w*(1.23 if old_liner else .97)
	block(b,w*1.056,high*.639,d,shell,w*.27,.88)
	platform(b+Vector3.UP*(high*.639-.24),w*1.294,d*1.16,.268)
	deckhouse(b+Vector3.UP*(high*.639),w*.776,high*.361,d*.773,steel,not small_ship,.16)
	platform(b+Vector3.UP*(high-.074),w*.983,d*.873,.215)
	if not small_ship:
		oval(b+Vector3.UP*high,w*.469,1.26,d*.443,steel,.88)
	return b+Vector3.UP*(high+.09)

func _yard(heel: Vector3,high: float,span: float,fore: bool) -> Vector3:
	var rise := maxf(high-heel.y,4.86)
	var post := heel+Vector3(0,rise,.031*rise)
	var pole := .38 if old_liner else (.19 if small_ship else .266)
	rod(heel-Vector3.UP*.51,post,pole,steel,.212,10)
	if family=="karlsruhe" and not fore:
		for s: float in [-1.,1.]:
			var foot := heel+Vector3(s*span*.258,-.43,span*.14)
			rod(foot,heel.lerp(post,.51),pole*.58,steel,.69)
	for j: int in 3:
		var f := .375+j*.228
		var bar := heel.lerp(post,f)
		var half := (.47 if j==0 else (.514 if j==1 else .27))*span
		for s: float in [-1.,1.]:
			var end := bar+Vector3.RIGHT*s*half
			rod(bar,end,.085*unit,cap,.735)
			rod(end,bar+Vector3.UP*1.14,.033,shadow)
			rod(end,end+Vector3.UP*.5,.047,steel)
			if j==1:
				rope(end,heel+Vector3(s*span*.15,.03,0.),.318)
	if fore:
		for s: float in [-1.,1.]:
			var foot := heel+Vector3(s*span*.121,-.46,.0)
			rod(foot,heel.lerp(post,.562),pole*.5,steel,.64)
			rope(foot,heel.lerp(post,.802),.086)
		var perch := heel.lerp(post,.307)
		oval(perch,span*.224,.154,span*.248,cap)
		oval(perch+Vector3.UP*.14,span*.186,.369,span*.216,steel,.9)
	if fore and not small_ship:
		var p := heel.lerp(post,.364)
		oval(p,span*.262,.37,span*.232,cap)
		oval(p+Vector3.UP*.31,span*.224,.748,span*.21,steel,.91)
		for s: float in [-1.,1.]:
			var low := heel+Vector3(s*span*.129,-.42,.49)
			rod(low,p,.114,pale,.673)
	return post

func boat_cradles() -> void:
	layer("Boat decks and davits")
	var end: float = design.after
	var from: float = design.boats[0]
	var to: float = design.boats[1]
	var count: int = design.boats[2]
	var l := minf(10.2*unit,(to-from)*loa/count*.878)
	var y := height((from+to)*.5)+(4.16 if old_liner else (1.11 if small_ship else 1.76))
	var center := (from+to)*.5
	var span := (to-from)*loa
	for s: float in [-1.,1.]:
		var x := width*(.33 if not old_liner else .269)*s
		var base := pos(center,y,x)
		var walk_w := minf(l*.422,width*.304)
		gallery(base,walk_w,span)
		for i: int in count:
			var t := lerpf(from,to,(i+.5)/count)
			var heel := pos(t,height(t)-.16,x)
			var p := pos(t,y+.26,x)
			for dir: float in [-1.,1.]:
				var bracket := Vector3.BACK*dir*l*.295
				rod(heel+bracket,p+bracket,.114,steel)
				rod(heel+bracket,p+bracket+Vector3.RIGHT*walk_w*.42*s,.101,steel)
				var stanchion := p+bracket-Vector3.RIGHT*.145*l*s
				var top := stanchion+Vector3.UP*.357*l
				var tip := top+Vector3.RIGHT*s*.193*l+Vector3.UP*.03*l
				rod(stanchion,top,.131,steel,.78)
				rod(top,tip,.11,steel,.75)
				rod(tip,tip-Vector3.UP*l*.231,.035,shadow)
			workshop_boat(p+Vector3.UP*.045,l,i%2==0)
		if not small_ship:
			var heel := pos(end-.034,height(end-.034)-.045,.356*s*width)
			if old_liner: heel.y = y
			derrick(heel,7.36*unit,Vector3(1.65*s,6.884,-9.41)*unit)
	layer("Deck furniture")
	for s: float in [-1.,1.]:
		for u: float in [.106,.159,.219,.324,.53,.648,.736,.792,.847,.915]:
			if absf(foredeck-u)<.02: continue
			var foot := port(u,-.083,.785*s)
			if u<.24 or u>.718:
				if absf(foot.x)>float(design.size_m)*.622:
					hatch(foot,1.08*unit,.36*unit)
			elif not old_liner:
				hood(foot,.621*unit)
	for t: float in [.093,.121,.909,.934]:
		var p := pos(t,height(t)-.141)
		oval(p,.97*unit,.617*unit,1.15*unit,cap)
		oval(p+Vector3.UP*(.576*unit),1.12*unit,.164*unit,1.18*unit,pale)
	if not small_ship and not old_liner:
		layer("Side ladders")
		for s: float in [-1.,1.]:
			var p := port(.574,-.061,s)
			var q := p+Vector3(s*.581,-3.69,5.08)
			for j: int in 15:
				var step := p.lerp(q,j/14.)
				block(step,.819,.098,.356,steel)
			for dx: float in [-.35,.35]:
				var v := Vector3.RIGHT*dx
				rod(p+v,q+v,.07,cap)
				rod(p+v+Vector3.UP*.73,q+v+Vector3.UP*.73,.041,pale)
				for a: float in [.0,.25,.5,.75,1.]:
					var b := p.lerp(q,a)+v
					rod(b,b+Vector3.UP*.737,.043,pale)
