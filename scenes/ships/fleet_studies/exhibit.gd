extends "res://scenes/ships/fleet_studies/flight_decks.gd"
## Fixed-scale, decorative model for the archive only.
## Numbers in this scene control artistic contours, not a simulator or physical equipment.

func _ready() -> void:
	init_shape()
	hull()
	side_marking()
	if kind == "carrier":
		flight_deck()
	else:
		deckworks()
		group("DeckDetails")
		boat_cradles()
	flush()

func deckworks() -> void:
	var tall := kind=="battleship"
	var small := kind=="escort"
	var pagoda := tall and navy=="jp"
	var foundation := height(island)-.36
	var tier_h := 2.26*unit**.33
	var w: float = design.house
	var end: float = design.after
	var aft_y := height(end)-.36
	var span := (end-island)*loa
	group("Superstructure")
	layer("Promenade")
	# Insets prevent the promenade from cutting through the lower quarterdeck.
	var deck_y := minf(aft_y,foundation)-.16
	if not small:
		block(pos((island+end)/2.,deck_y),width*.607,foundation-deck_y+tier_h,span+w*.99,shell,w*.27)
		block(pos((island+end)/2.,foundation+tier_h-.12),width*.645,.33,span+w*1.04,cap,w*.23)
		for s: float in [-1.,1.]:
			var rail := pos((island+end)/2.,foundation+tier_h+.2,s*width*.315)
			line_rails(rail-Vector3.BACK*span*.44,rail+Vector3.BACK*span*.44,pale)
			for j: int in int(span/5.):
				var t := lerpf(island,end,j*5./span)
				block(pos(t,foundation+.52,s*width*.304),.087,1.31,.75,steel,.025)
		foundation += tier_h+.06
	else:
		block(pos(island,foundation),w*1.33,tier_h,w*2.7,shell,.74)
		platform(pos(island,foundation+tier_h-.26),w*1.51,w*2.82)
		foundation += tier_h
	layer("Bridge")
	var b := pos(island,foundation)
	var tiers: int = design.tiers
	var sweep: float = design.rake
	var setbacks: Array = design.get("pagoda_offsets",[])
	var round_front := family in ["south","iowa","tennessee","nevada","fletcher_round","mogami","takao"]
	for j: int in tiers:
		var ratio := float(j)/tiers
		var bi := b+Vector3(0,j*tier_h,ratio*sweep)
		var base_w := w*(1.15-.61*ratio)
		var d := w*(1.54-.68*ratio)
		if family in ["iowa","carolina","south","tennessee"]:
			base_w *= [1.01,1.04,.92,.78,.85,.77,.89,.83][j]
			d *= [1.07,1.06,1.,.823,.74,.836,.73,.68][j]
		if family=="takao":
			base_w *= 1.212 if j in [2,3,4] else 1.05
			d *= 1.26 if j<5 else .93
		if pagoda:
			base_w *= [1.01,.92,.79,.72,.69,.76,.63,.66,.72,.68,.59,.56,.63][j]
			d *= .76 if j%3!=0 else .92
			if setbacks.is_empty():
				bi.z += w*[.0,-.043,.0,.04,.063,.01,-.035,.039,.037,.0,.025,.021][j]
			else:
				bi.z += w*float(setbacks[j])
				# Fusō's forward gallery, recessed waist and projecting aft ledge.
				if j in [1,2,5,6,9]: d *= 1.21
				if j in [7,8,10,11]: base_w *= 1.19
		var glazed := j==tiers-2 or j==tiers-1 or (pagoda and j in [2,5])
		if round_front and not glazed:
			oval(bi,base_w*1.08,tier_h+.11,d,steel,.987,sweep/tiers)
			oval(bi+Vector3.UP*(tier_h-.13),base_w*1.12,.22,d*1.04,cap)
		else:
			deckhouse(bi,base_w,tier_h,d,steel,glazed,.26)
		if pagoda or j==tiers-2 or (j==1 and not small):
			var wing := base_w*(1.54+.49*sin(j*2.24) if pagoda else 1.53)
			platform(bi-Vector3.UP*.075,wing,d*.84)
			for s: float in [-1.,1.]:
				var wing_end := bi+Vector3(s*wing*.431,.26,0)
				oval(wing_end,wing*.158,.81,d*.46,steel,1.04,0.,10)
				oval(wing_end+Vector3.UP*.8,wing*.145,.085,d*.416,cap,1.,0.,10)
	bridge_outlines(b,w,tier_h,tiers,sweep)
	layer("Bridge crown")
	var roof := b+Vector3(0,tiers*tier_h,sweep)
	oval(roof,w*.49,1.13*unit,w*.6,steel,.83)
	block(roof+Vector3.UP*unit,w*.78,unit*.62,w*.25,cap,.28)
	layer("Foremast")
	var tip := mast(roof+Vector3(0,.81*unit,w*.195),design.mast,w*1.04,not pagoda,.059)
	if pagoda:
		for s: float in [-1.,1.]:
			rod(b+Vector3(w*.39*s,.02,w*.65),roof+Vector3(w*.18*s,0,w*.23),.24,steel)
	elif navy=="us" and not small and not design.get("retouched",false):
		# Openwork head silhouette and cross-braces.
		var top := tip-Vector3.UP*2.24
		var x := Vector3.RIGHT*w*.274
		var y := Vector3.UP*1.76
		for i: int in range(7):
			var p := top+x*(i/3.-1.)
			rod(p,p+y,.078,cap)
		for i: int in range(3):
			var p := top+y*i*.5
			rod(p-x,p+x,.077,cap)
	layer("Afterhouse")
	var stern_base := pos(end,foundation if not small else aft_y)
	var after_h := tier_h*(3.25 if tall else (1.3 if small else 2.05))
	if family in ["fuso","yamashiro"]: after_h *= 1.38
	if family=="oyodo":
		block(pos(.682,height(.682)-.26),width*.67,6.6,loa*.18,shell,.84)
		block(pos(.682,height(.682)+6.25),width*.68,.18,loa*.182,cap)
		var eaves := height(.682)+5.48
		for s: float in [-1.,1.]:
			var x := s*width*.345
			gallery(pos(.682,eaves,x),1.31,loa*.177)
			for j: int in 10:
				block(pos(.601+j*.018,height(.682),x),.164,5.63,.19,steel)
		var door := pos(.772,height(.682)-.13)
		block(door,width*.528,5.86,.19,shadow)
		for i: int in 14:
			block(door+Vector3(0,.392*i,.129),width*.514,.302,.11,steel)
		for j: int in 4:
			hatch(pos(.622+j*.041,eaves+.94),1.384)
	var slope := .727 if not small else 1.
	block(stern_base,w*1.18,after_h*.668,w*1.81,steel,.29*w,slope)
	deckhouse(stern_base+Vector3.UP*after_h*.613,w*.846,after_h*.387,w*1.26,steel,true)
	if not small:
		platform(stern_base+Vector3.UP*after_h*.58,w*1.37,w*1.48,.254)
	platform(stern_base+Vector3.UP*after_h,w*1.16,w*1.05)
	var second := mast(stern_base+Vector3.UP*(after_h+.12),design.rear_mast,w*.93,not small,.081)
	rope(tip-Vector3.UP*1.38,second-Vector3.UP*.12,1.24)
	if family in ["iowa","carolina","south","tennessee","nevada"]:
		var upper := stern_base+Vector3.UP*after_h
		oval(upper,w*.631,4.59,w*.683,steel,.66)
		platform(upper+Vector3.UP*3.93,w*.791,w*.735)
		deckhouse(upper+Vector3.UP*4.25,w*.423,2.4,w*.49,steel,true)
		for s: float in [-1.,1.]:
			var perch := upper+Vector3(w*.383*s,.0,w*.11)
			rod(perch,second-Vector3.UP*4.,.172,steel,.79)
			rod(perch,perch+Vector3.UP*5.,.139,steel)
			rope(perch+Vector3.UP*4.92,roof+Vector3(w*.199*s,0,0),1.46)
		# Rounded pilothouse against the front edge of the US tower.
		var fore := b-Vector3.BACK*w*.636
		oval(fore,w*.658,tier_h*3.15,w*.837,steel,.843)
		oval(fore+Vector3.UP*tier_h*3.14,w*.622,.398,w*.774,cap)
		oval(fore+Vector3.UP*tier_h*3.24,w*.534,1.48,w*.665,steel,.866)
	layer("Funnels")
	for funnel: Array in design.funnels:
		var t: float = funnel[0]
		var floor_y := height(t)-.33 if small else foundation
		var foot := pos(t,floor_y)
		var diameter: float = funnel[1]
		var stack_h: float = funnel[2]
		var sweep_m: float = funnel[3]
		flue_casing(foot,diameter,stack_h,sweep_m)
		oval(foot,diameter*1.46,stack_h*.185,diameter*1.99,steel,.83)
		var banded: bool = design.get("fore_funnel_bands",false) and funnel==design.funnels[0]
		stack(foot+Vector3.UP*(stack_h*.13),diameter,stack_h*.87,diameter*1.37,sweep_m,0.,banded)
		if not small:
			var ring := foot+Vector3(0,stack_h*.29,sweep_m*.16)
			for s: float in [-1.,1.]:
				var base := ring+Vector3(s*diameter*.568,0,0)
				block(base,diameter*.34,.23,diameter*1.24,cap,.39)
				line_rails(base+Vector3(s*diameter*.15,.22,-diameter*.51),base+Vector3(s*diameter*.15,.22,diameter*.51),steel,.71)
	layer("Working boats and davits")
	var boat_count := 1 if small else (3 if tall else 2)
	for side: float in [-1.,1.]:
		for i: int in boat_count:
			var t := lerpf(island+.036,end-.025,(float(i)+.5)/boat_count)
			var spread := width*(.33 if small else .392)
			var p := pos(t,height(t)-.15,side*spread)
			var length := minf(9.8*unit,span*.64/boat_count)
			block(p,2.1*unit,.42,length*.87,cap,.31)
			workshop_boat(p+Vector3.UP*.38,length,i%2==0)
			for s: float in [-1.,1.]:
				var a := p+Vector3(-side*length*.165,0,s*length*.28)
				var b1 := a+Vector3.UP*length*.36
				rod(a,b1,.105,steel)
				rod(b1,b1+Vector3.RIGHT*side*length*.19,.093,steel)
				rod(b1+Vector3.RIGHT*side*length*.19,p+Vector3(0,length*.14,s*length*.28),.026,shadow)
		if not small:
			var base := pos(end-.033,height(end-.033)-.15,side*width*.36)
			derrick(base,w*.79,Vector3(3.12*side,w*.54,w*.986))
	if design.has("apron"):
		layer("Aft handling deck")
		var top: float = freeboard+5.0
		var start: float = design.apron
		var half := width*.445
		block(pos((start+.94)/2.,height(.93)-.24),width*.64,top-height(.93),(.94-start)*loa,steel,2.1)
		block(pos((start+.975)/2.,top-.48),half*2.,.57,(.975-start)*loa,cap,2.38)
		# T-shaped hatch and the travelling deck's panel lines.
		for j: int in 44:
			var t := lerpf(start+.006,.967,j/44.)
			stripe(pos(t,top+.105,-half*.95),pos(t,top+.105,half*.95),.118,shell)
		for j: int in 2:
			var p := pos(.799+j*.033,top+.104)
			var w1 := 13.18 if j==0 else 6.35
			block(p,w1,.08,7.94,shadow,.38)
			block(p+Vector3.UP*.074,w1-.34,.041,7.64,steel,.28)
		for s: float in [-1.,1.]:
			gallery(pos(.838,top-2.37,half*.99*s),1.63,loa*.235)
			for j: int in 12:
				var t := lerpf(start+.021,.956,j/11.)
				var p := pos(t,height(t)-.27,s*radius(t)*.634)
				var q := pos(t,top-.37,s*half*.975)
				rod(p,q,.249,steel)
				rod(q-Vector3.RIGHT*s*4.03,q,.158,pale)
				if j%3==1: hatch(pos(t,top+.114,s*half*.881),1.06)
			for dx: float in [.62,.678]:
				stripe(pos(start+.018,top+.12,s*half*dx),pos(.963,top+.12,s*half*dx),.127,pale)
			for j: int in 3:
				var t := .878+j*.037
				stripe(pos(t,top+.129,s*half*.625),pos(t-.024,top+.129,s*half*.232),.145,steel)
		derrick(pos(.736,top+.064,-half*.814),7.07,Vector3(-1.61,7.89,14.61))
	group("Fixed silhouettes")
	# Low-poly, sealed set dressing. Each shape is a single static mesh in local space.
	for i: int in design.forms.size():
		layer("Deck silhouette %02d" % (i+1))
		var form: Array = design.forms[i]
		var offset: float = form[3] if form.size()>3 else 0.
		var t: float = form[0]
		var base := pos(t,height(t)-.32,offset)
		still_form(base,design.size_m,form[1],int(form[2]))
	layer("Ventilators and deck lockers")
	for s: float in [-1.,1.]:
		for i: int in range(4 if tall else 2):
			var t := lerpf(island-.005,end+.003,i/float(3 if tall else 1))
			var p := pos(t,height(t)-.16,s*width*.414)
			if absf(t-.5)<.055:continue
			oval(p,unit*2.,unit*1.54,unit*2.,steel)
			oval(p+Vector3.UP*1.48*unit,unit*2.24,.19,unit*2.24,cap)
			oval(p+Vector3.UP*1.67*unit,1.24*unit,.46*unit,1.24*unit,steel,.67)

func still_form(base: Vector3,w: float,raised: float,lines: int) -> void:
	var rise := .7+w*.054+raised
	oval(base,w*.83,rise,w*.83,shell,.976)
	oval(base+Vector3.UP*(rise-.14),w*.89,.21,w*.89,shadow)
	var o := base+Vector3.UP*rise
	var sign_z := signf(float(lines))
	var height_m := w*.392
	block(o,w,height_m,w*1.045,steel,w*.157,.82,-sign_z*w*.05)
	block(o+Vector3(0,height_m,-sign_z*w*.05),w*.841,.144,w*.871,cap,w*.126)
	var count := absi(lines)
	for j: int in count:
		var x := (j-(count-1)*.5)*w*.213
		var b := o+Vector3(x,height_m*.51,sign_z*w*.38)
		var outside := Vector3(0,.051,sign_z).normalized()
		rod(b,b+outside*w*.37,w*.084,shadow,.69,9)
		rod(b+outside*w*.29,b+outside*w*1.52,w*.045,steel,.63,9)
