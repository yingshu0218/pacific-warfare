extends "res://scenes/ships/fleet_studies/exhibit.gd"
## Exterior studies for DE13–DE24. Retain the shared watertight mesh topology.
## Each scene supplies a silhouette and a small set of painted surfaces.

var old_liner: bool
var small_ship: bool
var foredeck: float
var bridge_floor: float
var after_floor: float

func init_shape() -> void:
	super.init_shape()
	old_liner = design.kind=="battleship"
	small_ship = design.kind=="escort"
	foredeck = float(design.step)

func radius(t: float) -> float:
	var shoulder: float = design.shoulder
	var run: float = design.runout
	var forward := sin(PI*.5*minf(1.,t/shoulder))
	var aft := sin(PI*.5*minf(1.,(1.-t)/run))
	var fullness: float = design.transom
	var tail := lerpf(fullness,1.,pow(aft,float(design.quarter)))
	return maxf(.068,width*.5*minf(pow(forward,float(design.entry)),tail))

func height(t: float) -> float:
	var bow := (1.-smoothstep(0.,.267,t))*float(design.sheer)
	var fall := smoothstep(.58,.93,t)*freeboard*.078
	var cut := float(design.drop)*smoothstep(foredeck-.008,foredeck+.008,t)
	return freeboard+bow-fall-cut

func _slice(t: float,s: float) -> PackedVector3Array:
	var ring := super._slice(t,s)
	var base_z := (t-.5)*loa
	var slope := float(design.stem) if t<.4 else float(design.counter)
	# Straight stems on the old hulls, a swept stem on the rebuilt cruisers.
	for j: int in 10:
		var v := ring[j]
		v.z = lerpf(base_z,v.z,slope)
		if old_liner and j in [2,3,4,5]:
			v.x = lerpf(v.x,radius(t)*s,.196)
		if t<.19 and j in [7,8,9]:
			v.x *= 1.-minf(.15,.077*slope)*(1.-t/.19)
		ring[j] = v
	return ring

func _broad_strake(t: float,u: float,s: float,frac: float,rise: float,tint: Color) -> void:
	var a := _slice(t,s)
	var b := _slice(u,s)
	var p := a[7].lerp(a[8],frac)+Vector3.RIGHT*s*.032
	var q := b[7].lerp(b[8],frac)+Vector3.RIGHT*s*.032
	quad(p,q,q+Vector3.UP*rise,p+Vector3.UP*rise,Vector3.RIGHT*s,tint)

func german_plating() -> void:
	group("Shell finish")
	layer("Seams and waterline")
	for s: float in [-1.,1.]:
		for i: int in range(2,98):
			var t := float(i)*.01
			_broad_strake(t,t+.01,s,.085,.11,band.lightened(.17))
			if old_liner:
				_broad_strake(t,t+.01,s,.73,.28,cap)
		if old_liner:
			for i: int in range(4,44):
				var t := float(i)*.021
				var ring := _slice(t,s)
				var p := ring[8].lerp(ring[9],.19)
				rod(p-Vector3.RIGHT*.064*s,p+Vector3.RIGHT*s*.08,.157,pale,1.,10)
				rod(p+Vector3.RIGHT*s*.075,p+Vector3.RIGHT*s*.095,.116,glass,1.,10)
	if family=="z4_richard_beitzen":
		layer("White numerals")
		for s: float in [-1.,1.]:
			for x: float in [-.66,.66]:
				_letter(s,.309,x,-1.32,x,1.31,.148)
				_letter(s,.309,x-.61,.67,x+.08,1.36,.136)
	if family=="jaguar":
		layer("Ship initials")
		var outline := [[-.91,.71,-.26,.71],[-.46,.71,-.46,-.63],[-.46,-.63,-.99,-.63],
			[-.99,-.63,-.99,-.28],[.01,-.74,.01,.71],[.01,.71,.86,.71],[.86,.71,.86,.04],
			[.86,.04,.05,.04],[.43,.04,.96,-.74]]
		for s: float in [-1.,1.]:
			for line: Array in outline:
				_letter(s,.128,line[0],line[1],line[2],line[3],.094)

func _letter(s: float,t: float,x: float,y: float,u: float,v: float,w: float) -> void:
	var p := _paint_point(s,t-s*x/loa,y)
	var q := _paint_point(s,t-s*u/loa,v)
	var d := (q-p).cross(Vector3.RIGHT).normalized()*w
	quad(p-d,p+d,q+d,q-d,Vector3.RIGHT*s,putty)

func _paint_point(s: float,t: float,vertical: float) -> Vector3:
	var r := _slice(t,s)
	var y := height(t)*.545+vertical
	var k := 7 if y<r[8].y else (8 if y<r[9].y else 9)
	return r[k].lerp(r[k+1],inverse_lerp(r[k].y,r[k+1].y,y))+Vector3.RIGHT*.073*s

func german_funnel(item: Array) -> void:
	var t: float = item[0]
	var w: float = item[1]
	var d: float = item[2]
	var high: float = item[3]
	var rake: float = item[4]
	var top_slope: float = item[5]
	var y := height(t)-.27
	var origin := pos(t,y)
	var trunk := high-y
	var collar := trunk*.22
	oval(origin,w*1.29,collar+.16,d*1.23,shell,.95,.16,24)
	if old_liner and t<.55:
		# A bent trunk joins the large first funnel.
		var a := origin-Vector3.BACK*d*.74+Vector3.UP*1.06
		var b := a+Vector3.UP*trunk*.372
		var c := origin+Vector3.UP*trunk*.61
		rod(a,b,w*.34,steel,.95,18)
		rod(b,c,w*.324,steel,.92,18)
		oval(a-Vector3.UP*.94,w*.87,1.22,w*.98,cap)
	if family=="leipzig":
		for sign_z: float in [-1.,1.]:
			oval(origin+Vector3.BACK*sign_z*d*.61,w*.99,trunk*.427,d*.715,steel,.76,-sign_z*d*.36)
	var foot := origin+Vector3.UP*collar
	var peak := pos(t,high)+Vector3.BACK*rake
	var rise := peak-foot
	var overall := w*.5
	var half := d*.5
	var last := PackedVector3Array()
	for level: float in [0.,.39,.76,.874,1.]:
		var ring := PackedVector3Array()
		for j: int in 28:
			var a := TAU*j/28.
			var inset := 1.-level*.094
			var pitch := -sin(a)*top_slope*maxf(0.,(level-.874)/.126)
			ring.append(foot+rise*level+Vector3(overall*cos(a)*inset,pitch,half*sin(a)*inset))
		for j: int in 28:
			if not last.is_empty():
				var out := (ring[j]+ring[j-1])*.5-peak
				out.y=0.
				quad(last[j-1],last[j],ring[j],ring[j-1],out,shadow if level>.99 else steel)
			if level>.99:
				face(ring[j-1],ring[j],peak,Vector3.UP,Color("20272a"))
			rod(ring[j-1],ring[j],.091 if level>.99 else .054,cap,1.,5)
		last = ring
	for s: float in [-1.,1.]:
		var p := foot+Vector3.RIGHT*(overall+.15)*s
		var q := peak+Vector3.RIGHT*(overall*.91+.16)*s
		rod(p-Vector3.UP*.51,q,.121*unit,cap,1.,8)
		for f: float in [.21,.64,.76]:
			var b := p.lerp(q,f)
			rod(b,b-Vector3.RIGHT*.34*s,.057,pale)
		if not small_ship:
			var r := foot+rise*.47+Vector3.RIGHT*overall*s
			gallery(r,w*.303,d*.95)
	if not small_ship:
		var bottom := foot+Vector3.BACK*(half+.146)
		var top := foot+rise*.738+Vector3.BACK*(half*.931+.146)
		for s: float in [-1.,1.]:
			var edge := Vector3.RIGHT*.24*s
			rod(bottom+edge,top+edge,.041,steel)
			for f: float in [0.,.39,.74,1.]:
				var bracket := bottom.lerp(top,f)+edge
				rod(bracket,bracket-Vector3.BACK*.35,.056,steel)
		var steps := ceili((top.y-bottom.y)/.35)
		for j: int in range(steps+1):
			var step := bottom.lerp(top,float(j)/steps)
			rod(step-Vector3.RIGHT*.24,step+Vector3.RIGHT*.24,.042,cap)
		for s: float in [-.3,0.,.3]:
			rod(peak+Vector3(s*w,-top_slope*.7,half*.334),peak+Vector3(s*w,top_slope*.7,-half*.334),.067,cap)
