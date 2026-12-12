extends "res://aircraft/de_archive/skin.gd"
## Trim, glazing and sculpted exterior forms. These meshes are inert.
func round_form(o: Vector3,r: Vector3,color: Color,segments: int=20) -> void:
	for i: int in 10:
		var u := PI*(i/10.-.5)
		var v := PI*((i+1)/10.-.5)
		for j: int in segments:
			var a := TAU*j/segments
			var b := TAU*(j+1)/segments
			var p := Vector3(cos(a),0,sin(a))
			var q := Vector3(cos(b),0,sin(b))
			quad(o+(p*cos(u)+Vector3.UP*sin(u))*r,o+(q*cos(u)+Vector3.UP*sin(u))*r,
				o+(q*cos(v)+Vector3.UP*sin(v))*r,o+(p*cos(v)+Vector3.UP*sin(v))*r,
				p+q+Vector3.UP*sin(u+v),color)

# Profiles laid along the longitudinal axis, with absolute waterline heights.
func pod(x: float,profile: Array,tint: Color,underside: Color) -> void:
	for i: int in range(1,profile.size()):
		var low: Array = profile[i-1]
		var high: Array = profile[i]
		var origin := at(low[0],low[1],x)
		var end := at(high[0],high[1],x)
		for j: int in 28:
			var a := TAU*j/28.
			var b := TAU*(j+1)/28.
			var p := origin+Vector3(low[2]*cos(a),low[3]*sin(a),0)
			var q := origin+Vector3(low[2]*cos(b),low[3]*sin(b),0)
			var r := end+Vector3(high[2]*cos(b),high[3]*sin(b),0)
			var v := end+Vector3(high[2]*cos(a),high[3]*sin(a),0)
			var c := underside if sin(a+.1)<-.42 else tint
			quad(p,q,r,v,p+q-origin*2.,c)
			if i==1: face(p,q,origin,Vector3.FORWARD,tint)
			if i==profile.size()-1: face(v,r,end,Vector3.BACK,underside)

func cabin(rows: Array) -> void:
	# He 111 uses the actual nose sections as the windscreen and roof.
	if rows.is_empty(): return
	layer("Glazing")
	for i: int in range(1,rows.size()):
		var a: Array = rows[i-1]
		var b: Array = rows[i]
		for j: int in 16:
			var p := _pane(a,j)
			var q := _pane(a,j+1)
			var r := _pane(b,j+1)
			var v := _pane(b,j)
			var n := Vector3(cos((j+.5)*PI/16.),sin((j+.5)*PI/16.),0.)
			var c := GLASS.lerp(GLINT,.14+.43*n.y+.087*sin(i*3.1+j*.35))
			quad(p,q,r,v,n,c)
			if i==1: face(p,q,at(a[0],a[2]),Vector3.FORWARD,c)
			if i==rows.size()-1: face(v,r,at(b[0],b[2]),Vector3.BACK,c)
		quad(_pane(a,0),_pane(b,0),_pane(b,16),_pane(a,16),Vector3.DOWN,shade)
	layer("Canopy frames")
	for i: int in rows.size():
		var a: Array=rows[i]
		var strut := (.026 if style=="fw190" else .021)*unit
		if a.size()==4 or i==0 or i==rows.size()-1:
			for j: int in 16:
				rod(_pane(a,j),_pane(a,j+1),strut,shade if style=="fw190" else top,1.,7)
		if i==0: continue
		var b: Array=rows[i-1]
		for j: int in [0,4,12,16]:
			if style in ["bf109","fw190","me262"] and i>1 and j in [4,12]: continue
			rod(_pane(b,j),_pane(a,j),strut*(1.55 if j%16==0 else .89),shade,1.,7)

func _pane(row: Array,k: int) -> Vector3:
	var theta := k*PI/16.
	var rounded := style in ["fw190","me262","ju88"]
	var x := cos(theta)
	var y := sin(theta)
	if not rounded:
		x=signf(x)*pow(absf(x),.61)
		y=pow(maxf(0.,y),.696)
	return at(row[0],lerpf(row[2],row[3],y),x*row[1])

func side_windows() -> void:
	if not design.has("windows"): return
	layer("Side windows")
	var info: Array = design.windows
	var centres: Array = design.get("window_centres",[])
	if centres.is_empty():
		for i: int in int(info[1]): centres.append(info[0]+i*info[2])
	var half := float(info[3])*.5
	var dy := float(info[4])*.5
	var frame := ALLOY.darkened(.37) if style=="he111" else ALLOY
	for s: float in SIDES:
		for t: float in centres:
			var sec := sample(body,t)
			var y := lerpf(sec.y,sec.z,float(info[5]))
			var rim := PackedVector3Array()
			for uv: Vector2 in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,1),Vector2(1,-1)]:
				rim.append(skin_point(t+half*uv.x/size_z,y+dy*uv.y,s,.019))
			quad(rim[0],rim[1],rim[2],rim[3],Vector3.RIGHT*s,GLASS.darkened(.19))
			for j: int in 4:
				rod(rim[j-1],rim[j],.021*unit,frame,1.,6)
			rod(rim[1].lerp(rim[0],.17),rim[2].lerp(rim[3],.17),.014*unit,GLINT)

func fairings() -> void:
	# Decorative closed covers have no rig, sockets or moving internals.
	# Each side is a separate mesh so a displaced cover can be caught by the art test.
	group("Surface trim")
	for s: float in SIDES:
		layer("Port cover" if s<0. else "Starboard cover")
		var station: float = design.cover[0]
		var w: float = design.cover[1]
		var sec := sample(wing,station)
		var o := foil(s*station,sec,.38,-1.)
		var length := size_z*(sec.y-sec.x)*.305
		round_form(o,Vector3(w,w*.795,length),sky.darkened(.13))
		var low := o-Vector3.UP*.753*w
		rod(low-Vector3.BACK*length*.46,low+Vector3.BACK*length*.46,w*.094,seam,1.,8)
	if design.has("crowns"):
		for i: int in design.crowns.size():
			var it: Array = design.crowns[i]
			var t: float=it[0]
			var w: float=it[1]
			var base := at(t,sample(body,t).z-.145*w)
			layer("Dorsal blister %d"%(i+1))
			oval(base-Vector3.UP*w*.25,2.1*w,.52*w,2.16*w,shade,.96,0,24)
			round_form(base+Vector3.UP*.134*w,Vector3(w,.934*w,w),GLASS)
			for j: int in 12:
				var a := Vector3(cos(PI*j/12.),sin(PI*j/12.)*.934+.134,0.)*w
				var b := Vector3(cos(PI*(j+1)/12.),sin(PI*(j+1)/12.)*.934+.134,0.)*w
				for ang: float in [0.,PI*.5]:
					rod(base+a.rotated(Vector3.UP,ang),base+b.rotated(Vector3.UP,ang),.024*unit,top)

# Curved blades are swept through a set of sections around a static hub.
func propeller(center: Vector3,r: float,count: int,phase: float,nose: float,tint: Color) -> void:
	var axis := Vector3.BACK
	rod(center-axis*.07*r,center+axis*.104*r,.127*r,DARK,1.,20)
	for i: int in count:
		var angle := phase+i*TAU/count
		var up := Vector3(cos(angle),sin(angle),0)
		var chord := axis.cross(up)
		var last := PackedVector3Array()
		for section: Array in [[.041,.019,.88],[.218,.044,.66],[.428,.077,.464],
				[.705,.074,.29],[.924,.045,.18],[.982,.023,.13],[1.,.002,.11]]:
			var f: float = section[0]
			var half: float=section[1]
			var ax := chord.rotated(up,section[2])
			var origin := center+r*(up*f-chord*f*f*.037)
			var loop := PackedVector3Array()
			for k: int in 10:
				var a := TAU*k/10.
				loop.append(origin+r*half*(ax*cos(a)+axis*sin(a)*.194))
			if not last.is_empty():
				for k: int in 10:
					quad(last[k-1],last[k],loop[k],loop[k-1],loop[k]+loop[k-1]-origin*2.,
						DARK if f<.98 else DARK.lightened(.094))
			last=loop
	var point_z := (center.z-nose)/size_z+.5
	var base_z := center.z/size_z+.5
	var radius := minf(nose*.854,r*.239)
	var parts: Array=[]
	for i: int in 9:
		var a := i*PI/16.
		var w := radius*maxf(.013,sin(a))
		parts.append([lerpf(point_z,base_z,1.-cos(a)),center.y,w,w])
	pod(center.x,parts,tint,tint)
	rod(center,center+Vector3.BACK*.05*unit,radius,shade,.99,20)

func powerplants() -> void:
	group("Propulsion")
	for i: int in design.motors.size():
		var engine: Array=design.motors[i]
		var offset: float=engine[0]
		var sides: Array=SIDES if offset>0. else [1.]
		for s: float in sides:
			var x := offset*s
			var y: float=engine[1]
			var start: float=engine[2]
			var finish: float=engine[3]
			var r: float=engine[4]
			var nose: float=engine[5]
			var radial: bool=engine[7]
			var tag := str(i+1)+("L" if s<0. else "R")
			layer("Cowling "+tag)
			var base := at(start,y,x)
			var len_z := (finish-start)*size_z
			if style=="me262":
				pod(x,[[start,y,r*.739,r*.753],[start+.023,y,r*.91,r*.943],
					[start+.106,y,r,r],[finish-.168,y,r*.94,r*.96],[finish-.058,y,r*.67,r*.69],
					[finish,y,r*.59,r*.61]],top,sky)
				rod(base-Vector3.BACK*.001,base+Vector3.BACK*.051,r*.692,DARK,1.,28)
				var end := at(finish,y,x)
				rod(end-Vector3.BACK*.13,end+Vector3.BACK*.12,r*.61,ALLOY,.927,24)
				rod(end+Vector3.BACK*.119,end+Vector3.BACK*.13,r*.47,DARK,1.,24)
				round_form(base,Vector3(.158,.159,.217),ALLOY)
				round_form(end,Vector3(.189,.189,.256),seam)
				continue
			if len_z>0.:
				var roll := minf(.318,.56*r/len_z)
				var m := 1. if radial else .73
				var rear_y: float=engine[8]
				pod(x,[[start,y,r*m*.91,r*m*.915],
					[lerpf(start,finish,roll*.45),y,r*m,r*m],
					[lerpf(start,finish,roll),y,r*.981,r],
					[lerpf(start,finish,.48),lerpf(y,rear_y,.29),r*.931,r*.951],
					[lerpf(start,finish,.79),lerpf(y,rear_y,.74),r*.636,r*.613],
					[finish,rear_y,r*.096,r*.107]],shade,sky)
			if radial:
				rod(base-Vector3.BACK*.022,base+Vector3.BACK*.047,.85*r,DARK,.996,32)
				for k: int in 14:
					var v := Vector3(cos(TAU*k/14.),sin(TAU*k/14.),0)*r
					rod(base+v*.338-Vector3.BACK*.018,base+v*.79-Vector3.BACK*.018,
						r*.065,seam.lightened(.187),1.28,7)
			rod(base-Vector3.BACK*.152,base+Vector3.BACK*.151,r*.333,ALLOY,1.,18)
			var hub := base-Vector3.BACK*.138
			layer("Propeller "+tag)
			var paint: Color = PALETTE.DE.frame
			propeller(hub,engine[6],int(engine[9]),s*.338+i*.853,nose,paint)
			flush()
			_host.get_child(-1).set_meta("propeller_center_m", hub)

func wheel(center: Vector3,r: float,half: float) -> void:
	rod(center-Vector3.RIGHT*half,center+Vector3.RIGHT*half,r,RUBBER,1.,30)
	for s: float in SIDES:
		var c := center+Vector3.RIGHT*s*half
		rod(c,c+Vector3.RIGHT*s*half*.31,r,Color("333736"),.862,30)
		rod(c,c+Vector3.RIGHT*s*half*.34,r*.57,ALLOY,.9,24)
		rod(c,c+Vector3.RIGHT*s*half*.38,r*.439,shade,.9,22)
		rod(c,c+Vector3.RIGHT*s*half*.51,r*.22,ALLOY,.8,14)
