extends "res://scenes/ships/fleet_studies/architecture.gd"
## Preserve the twelve archive hulls and individual bridges. Read the actual
## transverse sections after the parent has built its (occasionally raked) bow.
## Only display dressing is added, never simulation state or interaction.

func _ready() -> void:
	_finish.call_deferred()

func _finish() -> void:
	if not is_inside_tree(): return
	var model := get_parent() as Node3D
	var stations: Array[Vector4] = model.call("_stations")
	if stations.size()<2: return
	_root = self
	loa = stations[-1].x-stations[0].x
	for section: Vector4 in stations: width = maxf(width,2.*section.y)
	unit = clampf(width/21.,.64,1.29)
	_set_palette(PALETTE.DE)
	group("Weather deck")
	layer("Boot stripe and capping")
	var size := stations.size()
	for s: float in [-1.,1.]:
		var last: PackedVector3Array = model.call("_section",stations[0],s)
		for j: int in range(1,size):
			var points: PackedVector3Array = model.call("_section",stations[j],s)
			var n := Vector3.RIGHT*s
			var shift := n*.028
			var a := last[2]+shift
			var b := points[2]+shift
			quad(a,b,points[3]+shift,last[3]+shift,n,band)
			if j!=1 and j!=size-1:
				quad(last[4]+shift,points[4]+shift,points[4]+shift+Vector3.UP*.13,last[4]+shift+Vector3.UP*.13,n,cap)
			rod(last[5],points[5],.087,steel,1.,5)
			for i: int in range(1,14):
				var u := i/14.
				var p := last[5]*Vector3(u,1,1)+Vector3.UP*.023
				var q := points[5]*Vector3(u,1,1)+Vector3.UP*.023
				stripe(p,q,.061 if i!=13 else width*.018,deck.darkened(.24) if i!=13 else cap)
			last = points
	layer("Companion hatches and ventilator cowls")
	for s: float in [-1.,1.]:
		for t: float in [.129,.22,.32,.685,.786,.878,.916]:
			var z := stations[0].x+t*loa
			for i: int in range(1,size):
				if stations[i].x<z: continue
				var a := stations[i-1]
				var b := stations[i]
				var v := a.lerp(b,inverse_lerp(a.x,b.x,z))
				var foot := Vector3(s*v.y*.767,v.z-.115,v.x)
				if t in [.129,.32,.685,.878]:
					hood(foot,unit*.728)
				else:
					hatch(foot,unit*1.436,.46)
				break
	_deckhouses(model)
	layer("Raked funnel trim")
	for path: String in ["Funnels","Funnel"]:
		var trunk := model.get_node_or_null(path)
		if trunk == null: continue
		var seen: Array[float] = []
		for part: MeshInstance3D in trunk.find_children("*","MeshInstance3D",true,false):
			var bounds := part.transform*part.get_aabb()
			if bounds.size.y<5. or bounds.size.x<1.6: continue
			var mid := bounds.get_center()
			var skip := false
			for z: float in seen:
				if absf(z-mid.z)<bounds.size.z*.55: skip = true
			if skip: continue
			seen.append(mid.z)
			for r: float in [.23,.655,.87]:
				var p := mid+Vector3(0,bounds.size.y*(r-.5),.44*(r-.5))
				oval(p,bounds.size.x*1.075,.138,bounds.size.z*1.01,cap,1.,0.,24)
			for s: float in [-1.,1.]:
				var a := mid+Vector3(s*bounds.size.x*.513,-bounds.size.y*.492,-.27)
				var b := a+Vector3(0,bounds.size.y*.936,.53)
				rod(a,b,.132*unit,steel,.95)
				rod(b,b+Vector3.UP*.26,.157*unit,cap)
				for i: int in 8:
					var v := a.lerp(b,i/8.)
					rod(v-Vector3.BACK*.492,v+Vector3.BACK*.492,.053,pale)
	layer("Signal yards")
	var masts := model.get_node_or_null("Masts")
	var tops: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
	if masts!=null:
		for part: MeshInstance3D in masts.find_children("*","MeshInstance3D",true,false):
			var bounds := part.transform*part.get_aabb()
			if bounds.size.y<3. or bounds.size.y<bounds.size.z*1.5: continue
			var mid := bounds.get_center()
			var idx := 0 if mid.z<0. else 1
			if bounds.end.y>tops[idx].y: tops[idx]=Vector3(0,bounds.end.y,mid.z)
	for p: Vector3 in tops:
		if p.y<12:continue
		var ledge := p-Vector3.UP*3.35*unit
		oval(ledge,unit*1.59,.23,unit*1.54,cap)
		for s: float in [-1.,1.]:
			var end := ledge+Vector3(s*3.34*unit,.06,0)
			rod(ledge,end,.087*unit,steel,.71)
			rod(end,p-Vector3.UP*.48,.041,cap)
			rod(end,ledge-Vector3.UP*2.08,.04,steel)
	if tops[0].y>12. and tops[1].y>12.:
		rope(tops[0]-Vector3.UP*.77,tops[1]-Vector3.UP*.82,1.57)
		rope(tops[0]-Vector3.UP*2.81,tops[1]-Vector3.UP*2.45,1.32)
	flush()

func _deckhouses(model: Node3D) -> void:
	# Determine the roof edges on the actual source geometry. The individual
	# archive scripts use different bridge shapes, deck breaks and roof heights.
	layer("Side galleries and doors")
	var large := loa>160.
	var first := true
	for path: String in ["Deckhouses","WeatherDeckhouse"]:
		var houses := model.get_node_or_null(path)
		if houses==null: continue
		for part: MeshInstance3D in houses.find_children("*","MeshInstance3D",true,false):
			var box := part.transform*part.get_aabb()
			if box.size.z<10.0 or box.size.y<1.6 or box.size.x<3.: continue
			var c := box.get_center()
			var span := box.size.z*.75
			for s: float in [-1.,1.]:
				var lip := Vector3(s*box.size.x*.485,box.end.y-.22,c.z)
				gallery(lip,1.43*unit,span)
				var count := maxi(2,floori(span/2.57))
				for j: int in count:
					var p := lip+Vector3(0,-box.size.y*.32,span*((j+.5)/count-.5))
					if j%5==1:
						block(p-Vector3.UP*.94,.326,1.47,.76,cap,.11)
						block(p+Vector3(.158*s,-.83,0),.07,1.29,.62,steel,.039)
					else:
						rod(p-Vector3.RIGHT*.22*s,p+Vector3.RIGHT*.196*s,.166,glass,1.,8)
				var low := lip+Vector3(s*.82*unit,-box.size.y+.33,span*.266)
				companionway(low,box.size.y-.12,1.)
				if large and first:
					var z := c.z+box.size.z*.14
					var p := Vector3(s*width*.409,model.call("_deck_height",z),z)
					derrick(p-Vector3.UP*.114,8.34*unit,Vector3(s*1.1,7.23*unit,11.36*unit))
					for j: int in 2:
						hood(p+Vector3(0,-.116,(-4.-2.4*j)*unit),.88*unit)
			first = false
	layer("Bridge gallery struts")
	var bridge := model.get_node_or_null("Bridge")
	if bridge==null: return
	for part: MeshInstance3D in bridge.find_children("*","MeshInstance3D",true,false):
		var box := part.transform*part.get_aabb()
		if box.size.y<4.2 or box.size.x<4. or box.size.z<4.: continue
		var c := box.get_center()
		var h := box.size.y
		var w := box.size.x
		var d := box.size.z
		for s: float in [-1.,1.]:
			var corner := c+Vector3(w*.447*s,h*.057,d*.217)
			platform(corner,w*.39,d*.613,.224)
			hood(corner+Vector3.UP*.189,w*.106)
			for z: float in [-.33,.23]:
				var foot := c+Vector3(w*.46*s,-h*.47,d*z)
				var outside := c+Vector3(w*.612*s,h*.427,d*z)
				rod(foot,outside,.142*unit,steel,.79)
				rod(outside,outside-Vector3.RIGHT*w*.24*s,.141*unit,steel)
			var fin := c+Vector3(s*w*.328,h*.408,d*.424)
			rod(fin,c+Vector3(s*w*.295,-h*.406,d*.632),.183*unit,steel)
		if h>7.:
			var step := c+Vector3(0,-.23*h,-d*.458)
			deckhouse(step,w*.694,h*.497,d*.489,steel,true,.194)
			platform(step,w*.825,d*.637,.311)
