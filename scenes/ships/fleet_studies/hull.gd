extends "res://scenes/ships/fleet_studies/surfaces.gd"
## Bow towards -Z. Stations use the full silhouette length, from bow (0) to stern (1).
const PALETTE := preload("res://scripts/presentation/models/national_paint.gd")
@export var design: Dictionary
var loa: float
var width: float
var freeboard: float
var depth: float
var shell: Color
var steel: Color
var cap: Color
var deck: Color
var pale: Color
var glass := Color("1b333f")
var shadow := Color("283138")
var putty := Color("d7d2bb")
var copper := PALETTE.BOTTOM
var band := PALETTE.WATERLINE
var family: String
var navy: String
var kind: String
var island: float
var unit: float

func init_shape() -> void:
	_root = self
	loa = design.length
	width = design.beam
	freeboard = design.freeboard
	depth = design.depth
	family = design.family
	navy = design.country
	kind = design.kind
	island = design.bridge
	unit = clampf(width/21.0,.62,1.35)
	_set_palette(PALETTE.BY_COUNTRY[navy])

func _set_palette(colours: Dictionary) -> void:
	shell = colours.hull
	steel = colours.steel
	cap = colours.cap
	deck = colours.deck
	pale = colours.upper

func pos(t: float,y: float,x: float=0.) -> Vector3:
	return Vector3(x,y,(t-.5)*loa)

func height(t: float) -> float:
	var stem: float = design.sheer*pow(maxf(0,1.0-t/.265),2.18)
	var step: float = design.get("step",0.)
	var drop: float = 0.0
	if step>0:
		drop = smoothstep(step-.008,step+.008,t)*freeboard*.295
	return freeboard+stem-drop-freeboard*.09*smoothstep(.57,.98,t)

func radius(t: float) -> float:
	# Two independent shoulders, varying forefoot fullness and transom.
	var a: float = clampf(t/.42,0.,1.)
	var b: float = clampf((1-t)/.405,0.,1.)
	var entry: float = pow(sin(a*PI*.5),float(design.entry))
	var stern: float = lerpf(design.transom,1.,pow(sin(b*PI*.5),.72))
	return maxf(.075,width*.5*minf(entry,stern))

func port(t: float, y: float, s: float) -> Vector3:
	return pos(t,height(t)+y,radius(t)*s)

func _slice(t: float, s: float) -> PackedVector3Array:
	var r := radius(t)*s
	var h := height(t)
	var bow := pow(maxf(0.,1.-t/.27),2.)
	var stern := pow(maxf(0.,(t-.76)/.24),2.)
	var rake: float = loa*(.020*bow-.032*stern)
	if design.has("waterline"):
		# The water surface crosses the strake between y=-.22 and y=.34.
		# Constrain that intersection independently of the deck endpoints.
		var crossing := lerpf(1.,.94,inverse_lerp(-.22,.34,0.))
		rake *= (loa-float(design.waterline))/(loa*.052*crossing)
	var pinch := 1.0-.33*bow-.19*stern
	var below := depth*(1.-.68*bow-.82*stern)
	var wl := pinch*r
	var z := (t-.5)*loa
	return PackedVector3Array([
		Vector3(0,-below,z+1.55*rake), Vector3(wl*.42,-below*.975,z+1.45*rake),
		Vector3(wl*.72,-below*.86,z+1.33*rake), Vector3(wl*.895,-below*.665,z+1.24*rake),
		Vector3(wl*.97,-below*.43,z+1.17*rake), Vector3(wl*.994,-below*.19,z+1.09*rake),
		Vector3(wl,-.22,z+rake),Vector3(wl,.34,z+.94*rake),
		Vector3(lerpf(wl,r,.34),h*.49,z+.54*rake),Vector3(lerpf(wl,r,.76),h*.80,z+.22*rake),
		Vector3(r,h-.13,z),Vector3(r,h,z),Vector3(0,h,z)
	])

func _paint_plate(t: float, row: int) -> Color:
	if row<6: return copper.darkened(.204-.031*row)
	if row==6: return band
	if row==10: return cap
	if row==11:
		if kind=="carrier" or t<.079 or t>.952: return cap
		return deck.darkened(.075+.02*cos(loa*t*2.08))
	# A slight value change at each strake preserves the curvature in flat light.
	return shell.darkened(.036*(9-row))

func _panel(a: Vector3,b: Vector3,c: Vector3,d: Vector3,reverse: bool,tint: Color) -> void:
	# Follow the station order, even where an end section curves round so far
	# that a triangle's normal is almost perpendicular to the beam.
	if reverse:
		face(a,c,b,Vector3.ZERO,tint)
		face(a,d,c,Vector3.ZERO,tint)
	else:
		face(a,b,c,Vector3.ZERO,tint)
		face(a,c,d,Vector3.ZERO,tint)

func hull() -> void:
	group("Hull")
	layer("ContinuousHull")
	const STEPS := 100
	for side: float in [-1.,1.]:
		var last := _slice(0,side)
		for j: int in range(1,STEPS+1):
			var t := float(j)/STEPS
			var nxt := _slice(t,side)
			for i: int in range(last.size()-1):
				_panel(last[i],last[i+1],nxt[i+1],nxt[i],side>0,_paint_plate(t,i))
			last = nxt
		for end: float in [0.,1.]:
			var edge := _slice(end,side)
			for i: int in range(edge.size()-2):
				var a := edge[i]
				var b := edge[i+1]
				_panel(a,b,Vector3(0,b.y,b.z),Vector3(0,a.y,a.z),(end>.5)==(side>0),_paint_plate(end,i))
	layer("Sheer and rubbing strakes")
	for s: float in [-1.,1.]:
		for i: int in 48:
			var a := float(i)/48.
			var b := float(i+1)/48.
			rod(port(a,-.08,s),port(b,-.08,s),.103,steel,1.,5)
			if kind not in ["carrier"] or a<.16 or a>.83:
				line_rails(port(a,0,s*.996),port(b,0,s*.996),pale,.8,3.8)
			if i>3 and i<44 and kind!="carrier":
				stripe(port(a,.048,s*.896),port(b,.048,s*.896),width*.039,cap)
				stripe(port(a,.06,s*.84),port(b,.06,s*.84),.066,steel)
		for i: int in range(1,STEPS):
			var a := _slice(float(i-1)/STEPS,s)
			var b := _slice(float(i)/STEPS,s)
			var offset := Vector3.RIGHT*s*.024
			quad(a[8]+offset,b[8]+offset,b[8]+offset+Vector3.UP*.1,a[8]+offset+Vector3.UP*.1,offset,shell.darkened(.244))
			if i<8 or i>92: continue
			for j: int in range(1,12):
				var x := float(j)/12.
				var p := a[12].lerp(a[11],x)+Vector3.UP*.02
				var q := b[12].lerp(b[11],x)+Vector3.UP*.02
				if kind!="carrier":
					stripe(p,q,.038,deck.darkened(.355))
	layer("Lights and fairleads")
	for s: float in [-1.,1.]:
		var count := int(loa/3.3)
		for j: int in range(3,count-3):
			var t := float(j)/count
			if j%8==0 or absf(t-float(design.get("step",0)))<.017: continue
			var p := port(t,-.85,s)
			rod(p-Vector3(s*.32,0,0),p+Vector3(s*.07,0,0),.145,cap,1.,8)
			rod(p+Vector3(s*.065,0,0),p+Vector3(s*.09,0,0),.105,glass,1.,8)
		for t: float in [.076,.107,.899,.93]:
			var b := port(t,-.04,.68*s)
			block(b,1.05,.15,1.6,cap,.18)
			for back: float in [-.4,.4]:
				oval(b+Vector3(0,.1,back),.36,.45,.36,steel,1.18,0,8)
		for t: float in [.056,.072]:
			var a := pos(t,height(t)+.05,radius(t)*.49*s)
			oval(a,.82,.22,1.3,band)
			rod(a,pos(.139,height(.139)+.06,s*width*.075),.105,cap)
		var b := pos(.14,height(.14)-.09,s*width*.075)
		oval(b,.98,.69,1.,steel,.82)
		oval(b+Vector3.UP*.65,1.07,.15,1.07,cap)
	layer("Stem and stern rails")
	for t: float in [.014,.989]:
		var a := pos(t,height(t)-.05)
		var b := a+Vector3(0,3.6*unit,signf(t-.5)*.8)
		rod(a,b,.089,pale,.61)
		rod(a+Vector3(.1,0,0),b,.026,cap)
		if t>.5: line_rails(port(1,0,-1),port(1,0,1),pale)
