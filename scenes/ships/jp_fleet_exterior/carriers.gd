extends "res://scenes/ships/jp_fleet_exterior/fleet_detail_geometry.gd"
## Non-operating flight deck and external gallery geometry. Source notes live in the fleet ledger.

const profile_key := "zuikaku"

const PROFILE := {"size":[257.5,26.0,8.7,6.75,15.55,29.0], "overhang":[-.73,.75], "edge":[-.93,.93,.69,.88], "island":[-.23,.72,4.05,4.85], "style":"small", "tone":["62726c","8a8a74"], "ends":"late"}
const HULL_GUIDE := [
	[-1.0,.012,1.34,.28],[-.97,.16,1.28,.30],[-.91,.35,1.19,.42],[-.81,.59,1.09,.63],
	[-.67,.80,1.03,.80],[-.51,.93,1.00,.89],[-.33,.99,.98,.95],[-.05,1.0,.98,.98],
	[.24,.99,.99,.96],[.46,.94,1.00,.91],[.62,.85,1.00,.86],[.75,.68,1.02,.78],
	# The archival stern has rounded shoulders, not a second pointed bow.
	[.87,.57,1.025,.81],[.923,.50,1.03,.79],[.959,.435,1.036,.74],
	[.98,.373,1.042,.68],[.994,.305,1.048,.61],[1.0,.245,1.05,.55],
]
var deck_y: float
var deck_half_width: float
var deck_rows: Array[Vector2] = []
var profile: Dictionary


func _ready() -> void:
	profile = PROFILE
	var dimensions: Array = profile.size
	length = dimensions[0]
	beam = dimensions[1]
	hull_depth = dimensions[2]
	freeboard = dimensions[3]
	deck_y = dimensions[4]
	deck_half_width = dimensions[5]*.5
	_paint_exterior(profile.tone[0], profile.tone[1])
	_draw_hull(HULL_GUIDE)
	_draw_flight_deck()
	_hangar_and_outriggers(true)
	_refined_island()
	_refined_flight_edge()
	_refined_weather_platforms()
	_detail_finish()
	set_meta("archive_static_visual",true)
	set_meta("fleet_profile","zuikaku")


func _draw_flight_deck() -> void:
	var f: Array = profile.edge
	var ends: Array[Vector2] = [
		Vector2(f[0],f[2]),Vector2(f[0]+.052,.91),Vector2(f[0]+.16,.99),
		Vector2(-.48,1.),Vector2(.22,1.),Vector2(.63,.985),
		Vector2(f[1]-.085,.96),Vector2(f[1],f[3]),
	]
	for row: Vector2 in ends:
		deck_rows.append(Vector2(row.x*_half_length(),row.y*deck_half_width))
	_group = _layer("Flight deck")
	var floor := SurfaceTool.new()
	var bands := SurfaceTool.new()
	for surface: SurfaceTool in [floor,bands]:
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)
	for index: int in range(deck_rows.size()-1):
		var a: Vector2 = deck_rows[index]
		var b: Vector2 = deck_rows[index+1]
		var p := Vector3(-a.y,deck_y,a.x)
		var q := Vector3(a.y,deck_y,a.x)
		var r := Vector3(b.y,deck_y,b.x)
		var s := Vector3(-b.y,deck_y,b.x)
		var down := Vector3.DOWN*.52
		_quad(floor,p,q,r,s,Vector3.UP)
		_quad(bands,p+down,q+down,r+down,s+down,Vector3.DOWN)
		_quad(bands,p,s,s+down,p+down,Vector3.LEFT)
		_quad(bands,q,r,r+down,q+down,Vector3.RIGHT)
		if index == 0:
			_quad(bands,p,q,q+down,p+down,Vector3.FORWARD)
		if index == deck_rows.size()-2:
			_quad(bands,s,r,r+down,s+down,Vector3.BACK)
	_commit("Continuous flight surface",floor,_deck)
	_commit("Flight deck fascia",bands,_steel)
	_paint_deck_lines()


func _paint_deck_lines() -> void:
	var is_wood: bool = profile.ends in ["wood","late"]
	var markings := SurfaceTool.new()
	markings.begin(Mesh.PRIMITIVE_TRIANGLES)
	if is_wood:
		for index: int in range(deck_rows.size()-1):
			var a: Vector2 = deck_rows[index]
			var b: Vector2 = deck_rows[index+1]
			var margin: float = minf(a.y,b.y) * .92
			for plank_index: int in range(-10,11):
				var x: float = plank_index*deck_half_width*.086
				if absf(x) <= margin:
					_deck_ink(markings,x-.016,x+.016,a.x,b.x,deck_y+.013)
		_commit("Subtle longitudinal deck seams",markings,plank)
	var from_z: float = deck_rows[0].x+.11*length
	var to_z: float = deck_rows[-1].x-.10*length
	for t: float in [.12,.28,.46,.65,.83]:
		var z: float = lerpf(from_z,to_z,t)
		_box("Painted center dashes",Vector3(0.,deck_y+.017,z),Vector3(.12,.02,length*.028),line)
	for part: float in [-.52,.45]:
		var z: float = part*_half_length()
		var hatch_side: float = deck_half_width * .38
		var half_length: float = length*.025
		var y: float = deck_y+.008
		_box("Inset flight-deck panel",Vector3(0.,y-.02,z),Vector3(hatch_side*2.,.045,half_length*2.),_paint("817f71"))
		for x: float in [-hatch_side,hatch_side]:
			_box("Flush panel seam",Vector3(x,y+.026,z),Vector3(.063,.018,half_length*2.),trim)
		for a: float in [-half_length,half_length]:
			_box("Flush panel seam",Vector3(0.,y+.026,z+a),Vector3(hatch_side*2.,.018,.063),trim)
	if profile.ends == "late":
		var end: float = deck_rows[-1].x-length*.016
		for j: int in range(4):
			_box("Aft transverse stripe",Vector3(0.,deck_y+.015,end-length*.012*j),
				Vector3(deck_half_width*1.64,.025,.24),line)


func _deck_ink(buffer: SurfaceTool, x0: float, x1: float, a: float, b: float, y: float) -> void:
	_quad(buffer,Vector3(x0,y,a),Vector3(x1,y,a),Vector3(x1,y,b),Vector3(x0,y,b),Vector3.UP)


func _hangar_and_outriggers(refine_outer: bool = false) -> void:
	_group = _layer("Hangar exterior and cantilever supports")
	var ends: Array = profile.overhang
	var closed_bow: bool = profile.style == "enclosed"
	var z0: float = ends[0]*_half_length()
	var z1: float = ends[1]*_half_length()
	var rows: Array[float] = [z0,lerpf(z0,z1,.11),lerpf(z0,z1,.29),lerpf(z0,z1,.53),lerpf(z0,z1,.73),lerpf(z0,z1,.89),z1]
	var bulk := SurfaceTool.new()
	bulk.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index: int in range(rows.size()-1):
		var a: float = rows[index]
		var b: float = rows[index+1]
		for side: float in [-1.,1.]:
			var aw := _deck_width(a)
			var bw := _deck_width(b)
			var p := Vector3(side*aw*.97,_deck_height(a)-.09,a)
			var q := Vector3(side*bw*.97,_deck_height(b)-.09,b)
			var r := Vector3(side*bw*.94,deck_y-.41,b)
			var s := Vector3(side*aw*.94,deck_y-.41,a)
			_quad(bulk,p,q,r,s,Vector3(side,0.,0.))
	for end: float in [z0,z1]:
		var w: float = _deck_width(end)*.96
		var low: float = _deck_height(end)-.08
		_quad(bulk,Vector3(-w,low,end),Vector3(w,low,end),Vector3(w*.98,deck_y-.41,end),
			Vector3(-w*.98,deck_y-.41,end),Vector3(0.,0.,signf(end)))
	_commit("Closed hangar shell",bulk,_hull_side)
	for side: float in [-1.,1.]:
		if refine_outer:
			var stem: float = maxf(deck_rows[0].x+length*.041,z0-length*.061)
			var stern: float = minf(deck_rows[-1].x-length*.032,z1+length*.077)
			_fitted_end_support(side,stem,z0+length*.031)
			_fitted_end_support(side,stern,z1-length*.020)
			_layered_service_bays(side,z0,z1)
			continue
		if not closed_bow:
			_end_braces(side,-.79,-.69)
		if profile_key == "taiho":
			_fitted_end_support(side,_half_length()*.906,_half_length()*.809)
		elif profile_key == "shinano":
			_fitted_end_support(side,_half_length()*.902,_half_length()*.773)
		else:
			_end_braces(side,.80,.87)
		_carrier_gallery(side,z0,z1,closed_bow)
		if profile.style == "flush":
			_flush_hangar_level(side)


func _flush_hangar_level(side: float) -> void:
	var z: float = -.025*length
	var width: float = _deck_width(z)
	var level: float = deck_y-4.10
	_octagon("Flush carrier lower hangar shoulder",Vector3(side*width*.86,level,z),
		2.12,1.84,length*.39,.95,_steel,.97)
	var a := Vector3(side*(width*.86+1.01),level+.91,z-length*.152)
	var b := Vector3(a.x,a.y,z+length*.152)
	_walk_guard("Lower hangar walk",a,b,.47,trim)
	for station: float in [-.12,-.035,.063,.145]:
		var window_z: float = z+length*station
		_box("Dark lower hangar opening",Vector3(a.x,level+.20,window_z),Vector3(.16,.92,length*.044),glass)


func _end_braces(side: float, inner_fraction: float, outer_fraction: float) -> void:
	var inside: float = inner_fraction*_half_length()
	var outside: float = outer_fraction*_half_length()
	var pin := Vector3(side*_deck_width(inside)*.56,_deck_height(inside)-.04,inside)
	var pa := Vector3(side*deck_half_width*.67,deck_y-.47,inside)
	var pb := Vector3(side*deck_half_width*.62,deck_y-.48,outside)
	_spar("Cantilever leg",pin,pa,.37,_steel)
	_spar("Raking deck brace",pin,pb,.29,_steel)
	_spar("Deck lip reinforcement",pa,pb,.29,trim)


func _carrier_gallery(side: float, z0: float, z1: float, closed_bow: bool) -> void:
	var gallery_y: float = deck_y-2.42
	var fractions: Array = [.29,.49,.65,.78] if closed_bow else [.19,.35,.58,.75]
	for t: float in fractions:
		var z: float = lerpf(z0,z1,t)
		var width: float = _deck_width(z)
		var x: float = side*width*.95
		var reach: float = minf(2.35,(deck_half_width-width)*1.08+.42)
		var span: float = length*(.042 if closed_bow else .058)
		_octagon("Fitted gallery lip",Vector3(x,gallery_y-.14,z),reach*2.0,.35,span,.51,_steel)
		var a := Vector3(x+side*reach*.88,gallery_y,z-span*.30)
		var b := Vector3(x+side*reach*.88,gallery_y,z+span*.30)
		_walk_guard("Gallery guard",a,b,.64,trim)
		_spar("Gallery connection",Vector3(x-side*.64,gallery_y-1.45,z),Vector3(a.x,gallery_y-.19,z),.18,_steel)
		_box("Shadowed service opening",Vector3(x, gallery_y+.70,z),Vector3(.13,.93,span*.61),glass)
		if is_equal_approx(t,fractions[2]):
			_duty_boat(Vector3(x+side*reach*.28,gallery_y+.07,z),side,.66)
	if profile.style in ["small","flush"] and side > 0.0:
		for station: float in [-.15,.17]:
			var z: float = station*_half_length()
			var x: float = _deck_width(z)*.90
			_spar("Low outboard stack cover",Vector3(x,gallery_y+.26,z),Vector3(x+2.47,gallery_y-.79,z+.36),2.23,_steel)
			_box("Shaded outboard end",Vector3(x+2.40,gallery_y-.80,z+.36),Vector3(.21,1.38,1.69),_dark)


func _flight_width(z: float) -> float:
	for i: int in range(deck_rows.size()-1):
		var a: Vector2 = deck_rows[i]
		var b: Vector2 = deck_rows[i+1]
		if z <= b.x:
			return lerpf(a.y,b.y,clampf(inverse_lerp(a.x,b.x,z),0.,1.))
	return deck_rows[-1].y


func _refined_flight_edge() -> void:
	_group = _layer("Fitted flight-deck eaves and beam seats")
	for side: float in [-1.,1.]:
		var rings: Array[PackedVector3Array] = []
		for row: Vector2 in deck_rows:
			var x: float = row.y
			rings.append(PackedVector3Array([
				Vector3(side*(x-.20),deck_y+.045,row.x),Vector3(side*(x+.072),deck_y+.031,row.x),
				Vector3(side*(x+.072),deck_y-.33,row.x),Vector3(side*(x-.11),deck_y-.57,row.x),
				Vector3(side*(x-.24),deck_y-.57,row.x),
			]))
		_loft_detail("Rounded flight-deck rim",rings,_upper)
	for end: float in [deck_rows[0].x,deck_rows[-1].x]:
		var sign_: float = signf(end)
		var w: float = _flight_width(end)-.045
		_spar("Fitted end header",Vector3(-w,deck_y-.29,end+sign_*.034),
			Vector3(w,deck_y-.29,end+sign_*.034),.29,_steel)


func _fitted_end_support(side: float, outer: float, inner: float) -> void:
	var lower := Vector3(side*_deck_width(outer)*.76,_deck_height(outer)-.012,outer)
	var inner_foot := Vector3(side*_deck_width(inner)*.74,_deck_height(inner)-.012,inner)
	var top: float = deck_y-.48
	var a := Vector3(side*_flight_width(outer)*.77,top,outer)
	var b := Vector3(side*_flight_width(inner)*.76,top,inner)
	_spar("Cantilever stanchion seated on bow or stern",lower,a,.31,_steel)
	_spar("Cantilever inner column",inner_foot,b,.38,_steel)
	_spar("Knee from deck to overhead beam",inner_foot.lerp(b,.29),a-Vector3.UP*.11,.25,_steel)
	_spar("Longitudinal underside sill",a-Vector3.UP*.14,b-Vector3.UP*.14,.31,trim)
	if side > 0.0 and outer > 0.0:
		_zuikaku_aft_gallery(lower,a)
	for endpoint: Vector3 in [a,b]:
		_spar("Crosshead under flight deck",Vector3(endpoint.x*.19,top-.145,endpoint.z),
			endpoint-Vector3.UP*.145,.34,_steel)
	_detail_deck_seat("Cantilever column feet",lower)
	_detail_deck_seat("Cantilever column feet",inner_foot)
	_detail_surface_seat("Cantilever heads",top,deck_y-.52)


func _refined_island() -> void:
	_group = _layer("Stepped navigating bridge and fitted brows")
	var lean: bool = profile.style == "lean"
	var island: Array = profile.island
	var x: float = float(island[1])*deck_half_width
	var z: float = float(island[0])*_half_length()
	var h: float = float(island[2])
	var span: float = length*(.087 if lean else (.056 if profile_key == "unryu" else .063))
	var w: float = beam*(.256 if lean else .237)
	var nav_z: float = z-span*(.257 if profile_key == "junyo" else .204)
	var foot_h: float = h*(.42 if lean else .51)
	_octagon("Fitted foot at flight deck",Vector3(x,deck_y+.13,z),w*1.14,.32,span*1.09,.95,_upper)
	_octagon("Splayed sheltered foot",Vector3(x,deck_y+foot_h*.50-.035,z),w,foot_h+.018,
		span,1.04,_steel,.82 if lean else .91)
	var upper_h: float = h*(.53 if lean else .57)
	var glass_w: float = w*(.86 if profile_key == "soryu" else .95)
	_windowed_deckhouse("Wraparound recessed bridge glazing",Vector3(x,deck_y+foot_h-.014,nav_z),
		Vector3(glass_w,upper_h,span*.468),PackedInt32Array([0,1,2,6,7]))
	var brow: float = deck_y+foot_h+upper_h-.014
	_bridge_roof("Overhanging continuous bridge brow",x,brow,nav_z,glass_w*1.10,span*.545)
	var roof_span: float = span*(.254 if lean else .230)
	_octagon("Stepped signal shelter",Vector3(x,brow+.40,nav_z-.29),w*.61,.85,roof_span,.48,_steel,.91)
	_mast("Mast with deck seat",x,brow+.82,nav_z-.16,h*.83,w*.43)
	for side: float in [-1.,1.]:
		var edge: float = x+side*w*.548
		var deck: float = deck_y+foot_h-.098
		var catwalk_z: float = nav_z+span*.04
		var wide: float = w*(.34 if lean else .27)
		_octagon("Short gallery joined to island wall",Vector3(edge-side*wide*.28,deck-.075,catwalk_z),
			wide,.21,span*.41,.40,_steel)
		_detail_rail("Open bridge wing guards",PackedVector3Array([
			Vector3(edge,deck+.03,catwalk_z-span*.145),Vector3(edge,deck+.03,catwalk_z+span*.131)]),.50,1.76,.034)
		_spar("Gallery underside knee",Vector3(x+side*w*.345,deck-.78,catwalk_z),
			Vector3(edge,deck-.16,catwalk_z),.16,_steel)
	if lean:
		var rear: float = z+span*.257
		var top: float = deck_y+h*.45
		_octagon("Narrow transition against the inclined stack",Vector3(x+.17,deck_y+h*.257,rear),w*.79,
			h*.40,span*.389,.8,_steel,.85)
		_stack("Raked stack above original island",Vector3(x+.16,top,rear),float(island[3]),w*.677,
			span*.36,.45,w*(.80 if profile_key == "junyo" else .72))
		_detail_surface_seat("Inclined stack on its transition",top,deck_y+h*.457)
	else:
		_mast("Short after signal staff",x,deck_y+.025,z+span*.59,h*.67,w*.23)
	_detail_surface_seat("Island foot against flight deck",deck_y+.13-.32*.5,deck_y)
	_detail_surface_seat("Glazed shelter against shoulder",deck_y+foot_h-.014,deck_y+foot_h-.026)


func _layered_service_bays(side: float, first: float, last: float) -> void:
	var y: float = deck_y-(2.76 if profile.style == "lean" else 2.43)
	var range_: Array = [.17,.385,.615,.818] if profile_key == "zuikaku" else [.18,.44,.63,.79]
	for fraction: float in range_:
		var z: float = lerpf(first,last,fraction)
		var span: float = length*(.029 if fraction < .3 else .037)
		var inner: float = _deck_width(z)*.933
		var outer: float = minf(_flight_width(z)+.3,inner+2.62)
		var width: float = outer-inner+.43
		var seat_x: float = side*(inner+outer)*.50
		_octagon("Projecting fitted gallery",Vector3(seat_x,y-.12,z),width,.28,span,.51,_steel)
		var x: float = side*(outer-.11)
		_detail_rail("Gallery rails turning back to the hangar",PackedVector3Array([
			Vector3(side*(inner+.23),y+.02,z-span*.40),Vector3(x,y+.02,z-span*.40),
			Vector3(x,y+.02,z+span*.40),Vector3(side*(inner+.23),y+.02,z+span*.40)]),.59,2.1,.035)
		for f: float in [-.30,.30]:
			var joint: float = z+span*f
			_spar("Gallery return to continuous hangar",Vector3(side*_deck_width(joint)*.931,y-1.12,joint),
				Vector3(x,y-.21,joint),.18,_steel)
		var shade: float = side*(inner+.27)
		_box("Recessed service bay shadow",Vector3(shade,y+.65,z),Vector3(.08,1.04,span*.68),glass)
		for lip: float in [-.58,.59]:
			_spar("Service bay outer trim",Vector3(shade+side*.069,y+.65+lip,z-span*.36),
				Vector3(shade+side*.069,y+.65+lip,z+span*.36),.093,_upper)
		if is_equal_approx(fraction,range_[2]) and width > 1.20:
			_seated_launch("Low launch in original side recess",Vector3(seat_x,y+.02,z),minf(width*.60,1.46),span*.79)
		_detail_surface_seat("Gallery rail feet on catwalk",y+.02,y-.12+.14)
	if side > 0.0 and profile.style == "small":
		for fraction: float in [-.115,.17]:
			var z: float = _half_length()*fraction
			var inside := Vector3(_deck_width(z)*.943,y+.27,z)
			_spar("Existing downturned external trunk",inside,inside+Vector3(2.65,-.96,.36),1.74,_steel)


func _refined_weather_platforms() -> void:
	_group = _layer("Fore and aft exposed edge fittings")
	_deck_margin_detail("Continuous line where deck meets hull")
	_deck_rail_detail("Exposed bow guard on lower deck",-.982,-.792,.64,2.20)
	_deck_rail_detail("Exposed stern guard on lower deck",.804,.986,.62,2.14)
	_mooring_detail(-.960,-.874,.86)
	for f: float in [.865,.945]:
		var z: float = _half_length()*f
		for side: float in [-1.,1.]:
			_mooring_pair(Vector3(side*_deck_width(z)*.51,_deck_height(z),z),.84)


func _zuikaku_aft_gallery(foot: Vector3, head: Vector3) -> void:
	# The 1944 stern view supports a recessed lower tier beneath the intact flight deck.
	var joint: Vector3 = foot.lerp(head,.40)
	var edge: float = joint.x-.29
	var surface: float = joint.y+.016
	var fore_aft_center: float = joint.z-.45
	var depth: float = length*.031
	var thickness: float = .41
	var underside: float = surface-thickness
	_octagon("Zuikaku recessed after gallery",Vector3(0.,surface-thickness*.5,fore_aft_center),
		edge*2.,thickness,depth,1.06,_steel)
	var wall: float = float(profile.overhang[1])*_half_length()-.04
	var front: float = fore_aft_center-depth*.5
	_box("Zuikaku gallery return into the existing bulkhead",Vector3(0.,surface-thickness*.5,(wall+front)*.5),
		Vector3(edge*.80,thickness,front-wall),_steel)
	var beam_y: float = underside-.087
	var column: Vector3 = foot.lerp(head,inverse_lerp(foot.y,head.y,beam_y))
	_spar("Zuikaku crossbeam across the original end columns",Vector3(-column.x,beam_y,column.z),
		Vector3(column.x,beam_y,column.z),.36,_steel)
	var brace: Vector3 = foot.lerp(head,.235)
	for side: float in [-1.,1.]:
		_spar("Zuikaku gallery knee returning to the end column",Vector3(side*brace.x,brace.y,brace.z),
			Vector3(side*edge*.76,underside+.025,fore_aft_center+1.67),.30,_steel)
	var edge_z: float = fore_aft_center+depth*.43
	_detail_rail("Zuikaku rail returning around the aft gallery",PackedVector3Array([
		Vector3(-edge*.86,surface,fore_aft_center+.67),Vector3(-edge*.86,surface,edge_z-.92),
		Vector3(-edge*.66,surface,edge_z),Vector3(edge*.66,surface,edge_z),
		Vector3(edge*.86,surface,edge_z-.92),Vector3(edge*.86,surface,fore_aft_center+.67)]),.52,1.83,.033)
	_detail_surface_seat("Zuikaku after gallery at transverse beam",underside,beam_y+.18)
	_detail_surface_seat("Zuikaku after gallery guard at deck",surface,surface)
