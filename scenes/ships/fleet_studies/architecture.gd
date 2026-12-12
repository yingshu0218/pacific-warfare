extends "res://scenes/ships/fleet_studies/outfit.gd"
## Visible structures only. Use separate layers so each silhouette can be revised
## without moving the hull or baking a camera-specific perspective into its shape.

func companionway(low: Vector3, rise: float, sense: float) -> void:
	var up := Vector3(0,rise,rise*.89*sense)
	var steps := ceili(rise/.27)
	for j: int in steps:
		block(low+up*float(j)/steps,.88,.096,.33,pale)
	for s: float in [-1.,1.]:
		var a := low+Vector3.RIGHT*.46*s
		rod(a,a+up,.085,steel)
		rod(a+Vector3.UP*.8,a+up+Vector3.UP*.8,.041,cap)
		for j: int in 4:
			var p := a+up*j/3.
			rod(p,p+Vector3.UP*.8,.053,steel)

func hood(o: Vector3, radius_m: float) -> void:
	var r := radius_m
	oval(o,r*1.91,r*1.04,r*2.,steel,.985,0,10)
	oval(o+Vector3.UP*r,r*2.15,r*.15,r*2.13,cap,.97,0,10)
	var top := o+Vector3.UP*r*1.11
	oval(top,r*1.92,r*.31,r*1.89,steel,.74,0,10)
	for j: int in range(-2,3):
		block(top+Vector3(r*.258*j,r*.298,0),r*.12,.063,r*.91,shadow)

func hatch(o: Vector3,w: float, h: float=0.36) -> void:
	block(o,w,h,w*1.27,steel,w*.075)
	var b := o+Vector3.UP*h
	block(b,w*1.12,.071,w*1.38,cap,.052)
	for j: int in [-1,1]:
		block(b+Vector3(j*w*.205,.06,0),w*.39,.051,w*1.18,pale,.063)
		block(b+Vector3(j*w*.45,.09,0),.097,.094,w*.49,shadow)

func boat_cradles() -> void:
	var is_large := kind=="battleship"
	var end: float = design.after
	var base_y := height(island)+1.98
	var span := end-island
	var aft_deck := family in ["tone","oyodo","mogami","takao","myoko"]
	var step: float = design.step
	var w: float = design.house
	layer("Companionways and deck fittings")
	for s: float in [-1.,1.]:
		var t := island+.035
		var b := pos(t,height(t)-.07,s*width*.351)
		if kind!="escort":
			companionway(b,base_y-b.y,1.)
			var rear := pos(end-.05,height(end-.05)-.07,s*width*.353)
			companionway(rear,base_y-rear.y,-1.)
		for u: float in [.19,.254,.79,.855,.904]:
			if design.has("apron") and u>.65: continue
			if u<.3 and radius(u)*.766<design.size_m*.596: continue
			var foot := port(u,-.075,.766*s)
			hatch(foot,unit*1.15,.42*unit)
		for u: float in [.272,.659,.709,.868]:
			if design.has("apron") and u>.65: continue
			if u==.272 and kind=="escort": continue
			if step>0. and absf(u-step)<.02: continue
			var foot := port(u,-.084,.794*s)
			oval(foot,unit*1.18,.4*unit,unit*1.18,cap)
			oval(foot+Vector3.UP*.4*unit,unit*.97,.53*unit,unit*.97,steel,.77)
			oval(foot+Vector3.UP*.91*unit,unit,.084,unit,cap)
	if kind=="escort":
		layer("Waist walkways")
		for t: float in [.46,.595]:
			var p := pos(t,height(t)-.14)
			block(p,width*.52,1.36,loa*.057,shell,.61)
			platform(p+Vector3.UP*1.14,width*.57,loa*.061,.27)
			for s: float in [-1.,1.]:
				var foot := p+Vector3(s*width*.185,1.405,loa*.011)
				hatch(foot,.88)
		for j: int in 3:
			hatch(pos(.903+j*.022,height(.903+j*.022)-.071),1.25)
		return
	layer("Stepped wing cabins")
	# The broad US central mass and the narrower split Japanese gallery are
	# separate architectural profiles. Heavy early masts retain open spaces.
	var wide := navy=="us" and is_large
	for s: float in [-1.,1.]:
		for i: int in (3 if wide else 2):
			var t: float = island+span*([.11,.532,.86][i] if wide else [.118,.794][i])
			var p := pos(t,base_y-.63,width*(.221 if wide else .215)*s)
			var dx := width*(.195 if wide else .165)
			var dz := w*(1.343 if wide else .91)
			var dy := 3.42 if wide else 2.26
			block(p,dx,dy,dz,steel,.67,.91)
			var flat := p+Vector3.UP*(dy-.04)
			block(flat,dx*1.09,.24,dz*1.07,cap,.7)
			var rim := flat+Vector3(s*dx*.513,.23,0)
			line_rails(rim-Vector3.BACK*dz*.4,rim+Vector3.BACK*dz*.4,pale,.81,2.4)
			for sign_z: float in [-1.,1.]:
				hood(flat+Vector3(0,.19,sign_z*dz*.279),dx*.24)
			for j: int in 4:
				var porthole := p+Vector3(s*dx*.468,dy*.66,(j-1.5)*dz*.17)
				rod(porthole,porthole+Vector3.RIGHT*s*.15,.192,shadow,1.,7)
		# Grouped life floats along the outside of the deckhouse.
		for index: int in 3:
			var f := island+span*(.32+.057*index)
			var p := pos(f,base_y-.67,s*width*.312)
			for j: int in 2:
				var o := p+Vector3.UP*.43*j
				block(o,1.08,.38,2.62,putty.darkened(.33),.47)
				block(o+Vector3.UP*.32,.76,.1,2.22,cap,.37)
				for gap: float in [-.7,.7]:
					block(o+Vector3(0,-.013,gap),1.1,.443,.078,shadow)
		if aft_deck:
			var t := .81 if family in ["tone","oyodo"] else .701
			var o := pos(t,height(t)-.055,s*width*.249)
			derrick(o,w,Vector3(s*1.35,w*.82,w*1.71))
			var start := o+Vector3(0,.2,-.12*w)
			block(start,1.43,.32,w*1.37,cap,.14)
			for edge: float in [-.56,.56]:
				block(start+Vector3(edge,.31,0),.105,.12,w*1.34,pale)
	if not design.has("apron"):
		# Tapered stern gallery and service markings follow the sheer.
		var t := .914
		var o := pos(t,height(t)-.18)
		var d := loa*.047
		block(o,radius(t)*1.01,.57,d,shell,1.07)
		block(o+Vector3.UP*.55,radius(t)*1.078,.14,d+.28,cap,1.12)
		for s: float in [-1.,1.]:
			hatch(o+Vector3(s*radius(t)*.23,.66,0),unit*1.28)
		if is_large or family in ["portland","orleans","cleveland","brooklyn","helena"]:
			derrick(pos(.954,height(.954)-.11),6.81*unit,Vector3(0,5.6*unit,-9.*unit))

func bridge_outlines(b: Vector3, w: float, tier: float, levels: int, sweep: float) -> void:
	var pagoda := navy=="jp" and kind=="battleship"
	var heavy := kind=="battleship"
	var is_small := kind=="escort"
	layer("Navigation wings and open galleries")
	if is_small:
		var t := b+Vector3(0,tier*.54,.64*w)
		platform(t,w*1.62,w*.84,.24)
		for s: float in [-1.,1.]:
			hood(t+Vector3(w*.555*s,.22,0),.52)
		return
	# Inset central tower, stepped chart room and open platforms.
	var side_levels: Array = [1,3,levels-2] if pagoda else [1,levels-2]
	for level: int in side_levels:
		var ratio := float(level)/levels
		var pos2 := b+Vector3(0,level*tier-.27,sweep*ratio-w*(.311 if pagoda else .556))
		var size := w*(1.26-.44*ratio)
		if pagoda:
			size *= .84
			pos2.z -= w*.088*level/levels
		elif family in ["iowa","carolina","south","tennessee"]:
			size *= 1.07
		platform(pos2,size*1.15,w*.555,.29)
		if level<=1:
			deckhouse(pos2+Vector3.UP*.24,size*.84,tier*1.31,w*.58,steel,true,.15)
		else:
			var edge := pos2+Vector3(0,.26,-w*.251)
			block(edge,size*.704,.67,.17,steel,.061)
			for s: float in [-1.,1.]:
				var p := pos2+Vector3(s*size*.413,.28,0)
				oval(p,size*.25,.6,size*.248,steel,1.,0,10)
				oval(p+Vector3.UP*.59,size*.23,.06,size*.23,cap,1.,0,10)
				rod(p,p+Vector3.UP*1.73,.107,pale)
	var flank := 1.06 if pagoda else .97
	for s: float in [-1.,1.]:
		var foot := b+Vector3(w*.397*s,-.11,w*.688)
		var upper := b+Vector3(w*.167*s,(levels-.41)*tier,w*.295+sweep)
		rod(foot,upper,.42 if heavy else .287,steel,.59)
		for level: int in range(1,levels-1):
			if not pagoda and level%2==0: continue
			var p := foot.lerp(upper,float(level)/levels)
			block(p,w*.315,.196,w*.391,cap,.296)
			var other := p+Vector3(s*.183*w,0,w*.171)
			rod(p-Vector3.UP*tier*.83,other,.093,steel)
			rod(other,other-Vector3.BACK*w*.36,.066,pale)
			if pagoda and level%2==1:
				oval(p+Vector3.UP*.176,w*.26,.81,w*.29,steel)
		var wing := b+Vector3(w*.518*flank*s,tier*2,w*.26)
		block(wing,w*.35,.312,w*.624,steel,.62)
		hood(wing+Vector3.UP*.255,w*.12)
		rod(wing+Vector3(w*.142*s,0,0),foot,.145,steel)

func flue_casing(foot: Vector3, diameter: float, h: float, sweep_m: float) -> void:
	var w := diameter
	var elbow := foot+Vector3(0,h*.41,sweep_m*.32)
	var curved := navy=="jp" and kind=="cruiser"
	if curved:
		var inlet := foot-Vector3.BACK*w*.62
		rod(inlet,elbow,w*.472,steel,.72,14)
		oval(inlet,w*1.25,.84,w*1.51,cap,.94)
	if kind=="battleship":
		var origin := foot-Vector3.UP*.12
		block(origin,w*1.65,h*.268,w*2.34,steel,w*.29,.83)
		platform(origin+Vector3.UP*(h*.265),w*1.59,w*2.17,.23)
		for s: float in [-1.,1.]:
			var lo := origin+Vector3(s*w*.62,h*.27,-w*.17)
			rod(lo,lo+Vector3(.0,h*.49,sweep_m*.71),.37,steel,.86)
			rod(lo+Vector3(0,h*.477,sweep_m*.69),lo+Vector3(0,h*.51,sweep_m*.73),.41,shadow)
	if kind!="escort":
		var halo := foot+Vector3(0,h*.695,sweep_m*.659)
		oval(halo,w*1.267,.209,w*1.597,cap)
		for s: float in [-1.,1.]:
			var st := halo+Vector3(s*w*.594,.2,-w*.23)
			line_rails(st,st+Vector3.BACK*w*.46,steel,.85,1.39)
			rod(st+Vector3.DOWN*h*.22-Vector3(s*w*.142,.0,.0),st,.128,steel)
