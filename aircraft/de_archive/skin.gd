extends "res://scenes/ships/fleet_studies/surfaces.gd"
const PALETTE := preload("res://scripts/presentation/models/national_paint.gd")
## Closed, static gallery surfaces. Nose points toward -Z, starboard toward +X.
## Station curves are art controls for the exterior silhouette, in game metres.
@export var design: Dictionary
var size_z: float
var span: float
var style: String
var body: Array
var wing: Array
var unit: float
var top: Color
var shade: Color
var sky: Color
var seam: Color
const GLASS := Color("365566")
const GLINT := Color("7c9fa7")
const DARK := Color("242a2d")
const IVORY := Color("ebe8d8")
const ALLOY := Color("919a98")
const RUBBER := Color("22272a")
const SIDES := [-1.,1.]
const N := 36

func initialise() -> void:
	_root = self
	style = design.style
	size_z = design.length
	span = design.span
	body = design.body
	wing = design.wing
	unit = clampf(span/14.,.76,1.63)
	top = PALETTE.DE.top
	shade = PALETTE.DE.shade
	sky = PALETTE.DE.underside
	seam = top.darkened(.36)

func z_at(t: float) -> float:
	return (t-.5)*size_z

func at(t: float,y: float=0.,x: float=0.) -> Vector3:
	return Vector3(x,y,z_at(t))

func sample(rows: Array,u: float) -> Vector4:
	var i := 1
	while i<rows.size()-1 and float(rows[i][0])<u: i+=1
	var a: Array = rows[i-1]
	var b: Array = rows[i]
	var f := clampf(inverse_lerp(a[0],b[0],u),0.,1.)
	return Vector4(lerpf(a[1],b[1],f),lerpf(a[2],b[2],f),lerpf(a[3],b[3],f),
		lerpf(a[4],b[4],f) if a.size()>4 else 0.)

func _body_pt(t: float,sec: Vector4,phi: float,keel: bool) -> Vector3:
	var h := sin(phi)
	var x := cos(phi)
	if keel:
		if h<0.:
			x=signf(x)*pow(absf(x),.61)
			h= -1.+pow(1.+h,.68)
		else:
			x=signf(x)*pow(absf(x),.76)
	if style=="ju52":
		x=signf(x)*pow(absf(x),.56)
		h=signf(h)*pow(absf(h),.65)
	return at(t,lerpf(sec.y,sec.z,(h+1.)*.5),x*sec.x)

func skin_point(t: float,y: float,s: float,off: float=.009) -> Vector3:
	var sec := sample(body,t)
	var h := clampf((y-sec.y)/(sec.z-sec.y)*2.-1.,-.994,.994)
	if style in ["bv138","do24"] and h<0.: h=pow(h+1.,1./.68)-1.
	if style=="ju52": h=signf(h)*pow(absf(h),1./.65)
	var p := _body_pt(t,sec,asin(h),style in ["bv138","do24"])
	p.x = s*(p.x+off)
	return p

# Split the triangles along a paint boundary. This keeps the original curved
# surface and its edges intact, including in the low-resolution wing tips.
func _paint_triangle(vertices: PackedVector3Array,values: Vector3,n: Vector3,one: Color,two: Color) -> void:
	for side: int in 2:
		var polygon := PackedVector3Array()
		for i: int in 3:
			var j := (i+2)%3
			if (values[j]<0.)!=(values[i]<0.):
				var f := values[j]/(values[j]-values[i])
				polygon.append(vertices[j].lerp(vertices[i],f))
			if (values[i]<0.)==(side==0):
				polygon.append(vertices[i])
		for i: int in range(2,polygon.size()):
			face(polygon[0],polygon[i-1],polygon[i],n,one if side==0 else two)

func _paint(p: Vector3,q: Vector3,r: Vector3,v: Vector3,n: Vector3,
		d: Vector4,one: Color,two: Color) -> void:
	if d[d.min_axis_index()]>=0. or d[d.max_axis_index()]<0.:
		quad(p,q,r,v,n,one if d.x<0. else two)
		return
	_paint_triangle(PackedVector3Array([p,q,r]),Vector3(d.x,d.y,d.z),n,one,two)
	_paint_triangle(PackedVector3Array([p,r,v]),Vector3(d.x,d.z,d.w),n,one,two)

func _belt(t: float,h: float) -> float:
	return h+.34+.04*cos(t*22.)

func _patch(t: float,phi: float) -> float:
	var m := fposmod(t*3.1+cos(phi)*.143+sin(phi)*.18,.99)
	return minf(m-.384,.99-m) if m>.384 else maxf(-m,m-.384)

func _skin_color(t: float,phi: float) -> Color:
	var h := sin(phi)
	if style in ["do24","bv138"] and h<-.62: return seam
	if _belt(t,h)<0.:
		return sky.darkened(.065*(1.-h))
	return top if _patch(t,phi)>.0 else shade

func fuselage() -> void:
	group("Airframe")
	layer("Painted skin")
	var boat := style in ["do24","bv138"]
	var first: float = body[0][0]
	var last: float = body.back()[0]
	var stations: Array[float]=[]
	for i: int in range(1,body.size()):
		var low: float=body[i-1][0]
		var high: float=body[i][0]
		var steps := maxi(1,ceili((high-low)*64.))
		for j: int in steps: stations.append(lerpf(low,high,float(j)/steps))
	stations.append(last)
	for i: int in range(1,stations.size()):
		var t := stations[i-1]
		var u := stations[i]
		var a := sample(body,t)
		var b := sample(body,u)
		var start := at(t,(a.y+a.z)*.5)
		var end := at(u,(b.y+b.z)*.5)
		for j: int in N:
			var phi := TAU*j/N
			var psi := TAU*(j+1 if j<N-1 else 0)/N
			var p := _body_pt(t,a,phi,boat)
			var q := _body_pt(t,a,psi,boat)
			var r := _body_pt(u,b,psi,boat)
			var v := _body_pt(u,b,phi,boat)
			var tint := _skin_color((t+u)*.5,phi+PI/N)
			if design.has("glass_to") and u<=float(design.glass_to)+.0001:
				var elevation := sin(phi+PI/N)
				if style=="he111":
					# Glazing recedes at the chin. Keep a painted roof behind
					# the windscreen, continuous with the upper fuselage.
					if u<=.056 or (elevation>-.43 and (u<=.093 or elevation<.82)):
						tint=GLASS.lerp(GLINT,.14+.23*elevation+.11*cos(phi*3.))
				elif sin(phi+.087)>-.44:
					tint=GLASS.lerp(GLINT,.27+.21*cos(phi*3.))
			var lateral := Vector3(cos(phi+PI/N),sin(phi+PI/N),0)
			if u<=float(design.get("glass_to",0.))+.0001 or tint==seam:
				quad(p,q,r,v,lateral,tint)
			elif _belt(t,sin(phi))>0. and _belt(t,sin(psi))>0. and _belt(u,sin(phi))>0. and _belt(u,sin(psi))>0.:
				var field := Vector4(_patch(t,phi),_patch(t,psi),_patch(u,psi),_patch(u,phi))
				_paint(p,q,r,v,lateral,field,shade,top)
			else:
				var field := Vector4(_belt(t,sin(phi)),_belt(t,sin(psi)),_belt(u,sin(psi)),_belt(u,sin(phi)))
				_paint(p,q,r,v,lateral,field,sky.darkened(.065*(1.-lateral.y)),
					top if _patch((t+u)*.5,phi+PI/N)>0. else shade)
			if i==1: face(start,q,p,Vector3.FORWARD,tint)
			if i==stations.size()-1: face(end,v,r,Vector3.BACK,tint)
	layer("Shell joints")
	for row: Array in body:
		var t: float = row[0]
		if t<=first or t>=last: continue
		var sec := sample(body,t)
		var nose := t<float(design.get("glass_to",0.))+.0001
		for j: int in N:
			var phi := TAU*j/N
			var p := _body_pt(t,sec,phi,boat)
			var q := _body_pt(t,sec,phi+TAU/N,boat)
			var c := seam if nose else _skin_color(t,phi).darkened(.267)
			rod(p,q,(.018 if nose else .0056)*unit,c,1.,4)
	if design.has("glass_to"):
		for i: int in range(1,body.size()):
			var t: float=body[i-1][0]
			var u: float=body[i][0]
			if u>float(design.glass_to)+.0001: break
			var divisions := 12 if style=="he111" else 10
			for j: int in divisions:
				var a := TAU*j/divisions
				if style=="he111" and u>.056 and (sin(a)<-.43 or (u>.093 and sin(a)>.82)): continue
				rod(_body_pt(t,sample(body,t),a,false),_body_pt(u,sample(body,u),a,false),
					.016*unit,top,1.,6)
	if style=="ju52":
		for s: float in SIDES:
			for i: int in range(1,body.size()):
				for j: int in range(-9,10):
					var t: float=body[i-1][0]
					var u: float=body[i][0]
					var phi := PI*.039*j+(PI if s<0. else 0.)
					rod(_body_pt(t,sample(body,t),phi,false),_body_pt(u,sample(body,u),phi,false),
						.011,(_skin_color(t,phi)).lightened(.077),1.,5)

# Span sections store leading and trailing edges, height, and full thickness.
func foil(x: float,sec: Vector4,u: float,s: float=1.) -> Vector3:
	var v := clampf(u,0.,1.)
	var crown := sqrt(v*(1.-v))*(1.275-.72*v)
	return Vector3(x,sec.z+sec.w*(crown*s+.061*sin(PI*v)),z_at(lerpf(sec.x,sec.y,v)))

func _wing_patch(x: float,f: float,main: bool,side: float) -> float:
	var u := absf(x)/span*2.
	if not main: return f+u*1.6-.85
	var a := u+f*(.29 if side<0. else -.25)
	var b := u-f*.18
	return maxf(maxf(minf(a-.38,.685-b),a-.91),minf(.22-u,f-.4))

func airfoil(profile: Array,main: bool) -> void:
	for s: float in SIDES:
		layer(("Port" if s<0. else "Starboard")+(" wing" if main else " stabilizer"))
		for i: int in range(1,profile.size()):
			var low: float=profile[i-1][0]
			var high: float=profile[i][0]
			var steps := maxi(1,ceili((high-low)/span*(110. if main else 76.)))
			for j: int in steps:
				var x := lerpf(low,high,float(j)/steps)
				var y := lerpf(low,high,float(j+1)/steps)
				var a := sample(profile,x)
				var b := sample(profile,y)
				for k: int in 18:
					var f := (1.-cos(PI*k/18.))*.5
					var g := (1.-cos(PI*(k+1)/18.))*.5
					for up: float in SIDES:
						var p := foil(s*x,a,f,up)
						var q := foil(s*x,a,g,up)
						var r := foil(s*y,b,g,up)
						var v := foil(s*y,b,f,up)
						var color := sky.darkened(.022*(f+g))
						if up<0.:
							quad(p,q,r,v,Vector3.UP*up,color)
						else:
							var d := Vector4(_wing_patch(x,f,main,s),_wing_patch(x,g,main,s),
								_wing_patch(y,g,main,s),_wing_patch(y,f,main,s))
							var shade_amount := .066 if f>.774 else 0.
							_paint(p,q,r,v,Vector3.UP,d,top.darkened(shade_amount),shade.darkened(shade_amount))
							color=shade if d.x>0. else top
						if j==0 and i==1:
							face(p,q,foil(s*x,a,.5,0.),Vector3.LEFT*s,color)
						if j==steps-1 and i==profile.size()-1:
							face(v,r,foil(s*y,b,.5,0.),Vector3.RIGHT*s,color)
		layer(("Port" if s<0. else "Starboard")+(" wing panels" if main else " tail panels"))
		var last: float=profile.back()[0]
		var num := 22 if main else 9
		for j: int in range(1,num):
			var x := last*float(j)/num
			var sec := sample(profile,x)
			var dense := style=="ju52" and main
			for k: int in 13:
				var a := foil(s*x,sec,k/13.)
				var b := foil(s*x,sec,(k+1)/13.)
				rod(a,b,(.011 if dense else .005)*unit,seam,1.,4)
		for f: float in [.106,.756]:
			for i: int in range(1,profile.size()):
				var a: float = profile[i-1][0]
				var b: float = profile[i][0]
				for up: float in SIDES:
					var ink := seam if up>0. else sky.darkened(.25)
					rod(foil(s*a,sample(profile,a),f,up),foil(s*b,sample(profile,b),f,up),
						(.007 if f<.5 else .012)*unit,ink,1.,5)
		if main:
			var x := last*.991
			var p := foil(s*x,sample(profile,x),.38)
			rod(p+Vector3.FORWARD*.053*unit,p+Vector3.BACK*.041*unit,.046*unit,
				Color("b74a3e") if s<0 else Color("578c76"),.85,10)

func fin(x: float,profile: Array) -> void:
	layer("Fin" if x==0. else ("Port fin" if x<0. else "Starboard fin"))
	for i: int in range(1,profile.size()):
		var y: float=profile[i-1][0]
		var h: float=profile[i][0]
		var a := sample(profile,y)
		var b := sample(profile,h)
		for j: int in 18:
			var f := j/18.
			var g := (j+1)/18.
			for s: float in SIDES:
				var p := _fin_point(x,y,a,f,s)
				var q := _fin_point(x,y,a,g,s)
				var r := _fin_point(x,h,b,g,s)
				var v := _fin_point(x,h,b,f,s)
				var c := shade if j>=11 else top
				quad(p,q,r,v,Vector3.RIGHT*s,c)
				if i==1: face(p,q,_fin_point(x,y,a,.5,0.),Vector3.DOWN,c)
				if i==profile.size()-1: face(v,r,_fin_point(x,h,b,.5,0.),Vector3.UP,c)
				if j==11: rod(p,v,.009*unit,seam,1.,5)

func _fin_point(x: float,y: float,sec: Vector4,f: float,s: float) -> Vector3:
	return at(lerpf(sec.x,sec.y,f),y,x+sec.z*s*sqrt(f*(1.-f)))

# A tessellated paint mask on the skin keeps the markings flush in a close view.
func _mark_pos(x: float,y: float,s: float,on_wing: bool) -> Vector3:
	if on_wing:
		var sec := sample(wing,x)
		return foil(s*x,sec,inverse_lerp(sec.x,sec.y,y))+Vector3.UP*.012*unit
	return skin_point(x,y,s,.013*unit)

func insignia(s: float,on_wing: bool) -> void:
	var center := Vector2.ZERO
	var radius: float
	if on_wing:
		center.x=span*.339
		var sec := sample(wing,center.x)
		center.y=lerpf(sec.x,sec.y,.452)
		radius=minf(span*.043,(sec.y-sec.x)*size_z*.338)
	else:
		center.x=design.mark
		var sec := sample(body,center.x)
		center.y=lerpf(sec.y,sec.z,.532)
		radius=(sec.z-sec.y)*.343
	var scale_uv := Vector2(1.,1./size_z) if on_wing else Vector2(1./size_z,1.)
	var cuts := [-1.,-.33,-.182,.182,.33,1.]
	var n := Vector3.UP if on_wing else Vector3.RIGHT*s
	for j: int in 5:
		for k: int in 5:
			if j in [0,4] and k in [0,4]: continue
			var tint := DARK if j==2 or k==2 else IVORY
			var low := Vector2(cuts[j],cuts[k])
			var end := Vector2(cuts[j+1],cuts[k+1])
			for i: int in 3:
				for h: int in 3:
					var pts := PackedVector3Array()
					for offset: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
						var f := (offset+Vector2(i,h))/3.
						var uv := center+(low+(end-low)*f)*scale_uv*radius
						pts.append(_mark_pos(uv.x,uv.y,s,on_wing))
					quad(pts[0],pts[1],pts[2],pts[3],n,tint)
