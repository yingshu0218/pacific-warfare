extends "res://scenes/ships/fleet_studies/hull.gd"
## Civil exterior details and upper works. No functional or mechanical modelling.

func deckhouse(base: Vector3, w: float, h: float, d: float, tint: Color, glazing: bool, brows: float=.26) -> void:
	var c := minf(w,d)*.19
	block(base,w,h,d,tint,c)
	if glazing:
		var level := base+Vector3.UP*h*.58
		block(level,w+.07,h*.275,d+.07,glass,c)
		# Individual mullions, continued around the front corners.
		for s: float in [-1.,1.]:
			var n := maxi(2,floori(w*.68))
			for j: int in range(n+1):
				var dx := lerpf(c-w*.5,w*.5-c,float(j)/n)
				block(level+Vector3(dx,-.01,(d*.5+.04)*s),.1,h*.31,.105,pale)
			n = maxi(2,floori(d*.57))
			for j: int in range(n+1):
				var dz := lerpf(c-d*.5,d*.5-c,float(j)/n)
				block(level+Vector3((w*.5+.04)*s,-.01,dz),.1,h*.31,.105,pale)
	var roof := base+Vector3.UP*(h-.13)
	block(roof,w+2*brows,.185,d+2*brows,cap,c)
	block(roof+Vector3.UP*.15,w+brows*1.94,.085,d+brows*1.94,pale,c)

func platform(base: Vector3,w: float, d: float, h: float=.38) -> void:
	block(base,w,h,d,steel,.24*minf(w,d))
	block(base+Vector3.UP*(h-.03),w-.2,.09,d-.2,cap,.24*minf(w,d))
	for s: float in [-1.,1.]:
		var a := base+Vector3(s*(w*.5-.09),h,-d*.28)
		line_rails(a,a+Vector3.BACK*d*.56,pale,.82,1.8)
		for end: float in [-.23,.23]:
			var foot := base+Vector3(w*.19*s,-minf(1.7,w*.22),d*end)
			rod(foot,base+Vector3(w*.438*s,.02,d*end),.094,steel)

func _banded_stack(base: Vector3,shape: PackedVector3Array,rise: Vector3) -> void:
	# Subdivide the tapered wall itself so the two sloping bands read from
	# either side, with no floating decals or coincident transparent faces.
	var previous := shape
	var colours := [steel,putty,steel,putty,steel]
	var levels := [.49,.542,.607,.659,1.]
	for j: int in levels.size():
		var ring := PackedVector3Array()
		for i: int in shape.size():
			var radius_m := shape[i]-base
			var u: float = levels[j]
			if j<4: u -= radius_m.z*.44/rise.y
			ring.append(base+rise*u+radius_m*(1.-.14*u))
		for i: int in shape.size():
			var normal := shape[i].lerp(shape[i-1],.5)-base
			quad(previous[i-1],previous[i],ring[i],ring[i-1],normal,colours[j])
			if j==0: face(shape[i-1],shape[i],base,Vector3.DOWN,steel)
			if j==4: face(ring[i-1],ring[i],base+rise,Vector3.UP,cap)
		previous = ring

func stack(base: Vector3,w: float,h: float,d: float,sweep: float,side_shift: float=0.,banded: bool=false) -> void:
	var top := base+Vector3(side_shift,h,sweep)
	var rise := top-base
	var shape := PackedVector3Array()
	for i: int in 24:
		var t := TAU*i/24.
		shape.append(base+Vector3(w*.5*cos(t),0,d*.5*sin(t)))
	if banded:
		_banded_stack(base,shape,rise)
	else:
		prism(shape,rise,.86,steel,cap)
	oval(base,w*1.13,.53,d*1.12,cap)
	for r: float in [.22,.59,.79]:
		if banded and r==.59: continue
		var pos2 := base+rise*r
		oval(pos2,w*(1.055-.14*r),.145,d*(1.05-.14*r),cap,1.,0.,20)
	oval(top-rise*.123,w*.913,h*.128,d*.92,shadow,.974,sweep*.12,20)
	oval(top,w*.926,.13,d*.935,cap,1.,0.,20)
	oval(top+Vector3.UP*.12,w*.806,.045,d*.815,Color("141f26"),1.,0.,20)
	for s: float in [-1.,1.]:
		var a := base+Vector3(s*w*.52,0,-.02*d)
		var b := top+Vector3(s*w*.456,.43,-.02*d)
		rod(a,b,.12*unit,cap)
		rod(b-Vector3.UP*.2,b,.154*unit,shadow)
		if w>=4.:
			for z: float in [-.28,.27]:
				rod(base+Vector3(s*w*.425,0,d*z),top+Vector3(s*w*.37,-.31,d*z),.084*unit,pale)

func mast(foot: Vector3,h: float,spread: float,tripod: bool=true,rake: float=.046) -> Vector3:
	var tip := foot+Vector3(0,h,rake*h)
	var knee := foot.lerp(tip,.58)
	rod(foot,tip,.23*unit,steel,.27,8)
	if tripod:
		for s: float in [-1.,1.]:
			var heel := foot+Vector3(s*spread*.21,-.05,spread*.19)
			rod(heel,knee,.16*unit,steel,.56)
			for j: int in 4:
				var p := heel.lerp(knee,j*.22)
				rod(p,foot.lerp(knee,j*.22+.15),.049,steel)
				rod(p,foot.lerp(knee,j*.22),.05,steel)
		oval(knee-Vector3.UP*.22,spread*.32,.32,spread*.28,cap)
	for level: float in [.65,.84]:
		var bar := foot.lerp(tip,level)
		var half := spread*(.55 if level<.8 else .38)
		rod(bar-Vector3.RIGHT*half,bar+Vector3.RIGHT*half,.09*unit,steel)
		for s: float in [-1.,1.]:
			var end := bar+Vector3.RIGHT*half*s
			rod(end,foot.lerp(tip,level+.115),.036,cap)
			rod(end,bar-Vector3.UP*.85,.049,steel)
			rod(end-Vector3.UP*.12,end+Vector3.UP*.45,.055,pale)
	return tip

func workshop_boat(center: Vector3,scale_m: float,covered: bool) -> void:
	var l := scale_m
	for z: float in [-.215,.215]:
		block(center+Vector3.BACK*z*l,l*.27,l*.063,.19,cap)
	var shape := PackedVector3Array()
	var plan: Array[Vector2] = [Vector2(0,-.5),Vector2(.11,-.33),Vector2(.145,-.12),Vector2(.136,.31),Vector2(.088,.5),Vector2(-.088,.5),Vector2(-.136,.31),Vector2(-.145,-.12),Vector2(-.11,-.33)]
	for v: Vector2 in plan:
		shape.append(center+Vector3(v.x*.75,.04,v.y*.94)*l)
	prism(shape,Vector3.UP*.105*l,1.23,pale,cap)
	if covered:
		block(center+Vector3.UP*.145*l,.236*l,.06*l,.64*l,putty.darkened(.21),.06*l,.84)
	else:
		for j: int in range(-2,3):
			block(center+Vector3(0,.15,j*.148)*l,.217*l,.044,.04*l,putty.darkened(.18))

func derrick(p: Vector3,h: float,reach: Vector3) -> void:
	var tip := p+reach
	oval(p,.99,h*.53,1.14,steel,.69)
	var heel := p+Vector3.UP*h*.36
	var peak := p+Vector3.UP*h
	rod(heel,peak,.225,steel,.72)
	for s: float in [-1.,1.]:
		var off := Vector3.RIGHT*s*.44
		rod(heel+off,tip+off*.45,.082,steel,.8)
		rod(peak,tip+off*.45,.042,cap)
	for j: int in 8:
		var a := heel.lerp(tip,float(j)/8.)
		var b := heel.lerp(tip,float(j+1)/8.)
		var sign_x := 1. if j%2==0 else -1.
		rod(a+Vector3.RIGHT*(.44-j*.03)*sign_x,b-Vector3.RIGHT*(.41-j*.03)*sign_x,.053,pale)
	rod(tip,tip-Vector3.UP*1.23,.047,shadow)

func gallery(p: Vector3, w: float, d: float) -> void:
	block(p,w,.27,d,steel,.43)
	for s: float in [-1.,1.]:
		var outer := p+Vector3(w*.5*s,.22,0)
		line_rails(outer-Vector3.BACK*(d*.5-.46),outer+Vector3.BACK*(d*.5-.46),pale,.78,2.4)
	var n := maxi(2,int(d/3.2))
	for j: int in n:
		var z := (float(j)+.5)/n-.5
		var knee := p+Vector3(0,0,d*z)
		rod(knee-Vector3(signf(p.x)*w*.73,w*.64,0),knee+Vector3(signf(p.x)*w*.34,0,0),.126,steel,.72)

func rope(a: Vector3,b: Vector3,dip: float) -> void:
	var last := a
	for i: int in range(1,11):
		var t := float(i)*.1
		var v := a.lerp(b,t)-Vector3.UP*(4.*dip*t*(1.-t))
		rod(last,v,.034,shadow,1.,4)
		last = v
