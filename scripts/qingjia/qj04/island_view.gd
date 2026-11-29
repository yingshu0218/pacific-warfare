extends "res://scripts/qingjia/qj03/archipelago_view.gd"

const AGANO_EXTERIOR := preload("res://scenes/ships/agano_1942/agano_visual.tscn")
const YUKIKAZE_EXTERIOR := preload("res://scenes/ships/yukikaze/yukikaze.tscn")
const BAG := preload("res://scenes/qingjia/qj04_props/round_sandbags.tscn")
const FIXED := preload("res://scenes/qingjia/qj04_props/permanent_concrete.tscn")
var batch_heading := Basis.IDENTITY
var batch_origin := Vector3.ZERO
var angled := false
var port_decks: Array[Dictionary] = []
var west_woods_trees := 0
var waterfront_outline := PackedVector2Array()
var waterfront_y := 0.

func build(data: Dictionary) -> void:
	port_decks.assign(data.source.objects.filter(func(row: Dictionary) -> bool: return row.kind == "quay" and str(row.id).begins_with("south_")))
	waterfront_outline.clear()
	for at: Array in data.source.south_waterfront.profile_xz_m:
		waterfront_outline.append(Vector2(at[0],at[1]))
	waterfront_y = float(data.source.south_waterfront.deck_y_m)
	super.build(data)
	var zones := preload("res://scripts/qingjia/qj04/zones_view.gd").new()
	zones.name = "QJ04_ScenicZones"
	add_child(zones)
	zones.build(data)
	var tableau := preload("res://scripts/qingjia/qj04/scenic_clusters.gd").new()
	tableau.name = "ScenicAATableaux"
	add_child(tableau)
	tableau.build(data, data.source.get("scenic_clusters", []))
	var islet_works := preload("res://scripts/qingjia/qj04/islet_works.gd").new()
	islet_works.name = "IsletCrossingsAndLandscapes"
	add_child(islet_works)
	islet_works.build(data)
	statistics["west_woods_trees"] = west_woods_trees

func _build_vegetation(material: Material) -> void:
	super._build_vegetation(material)
	# Populate the far-west land without reseeding the existing coast and town.
	_surface_start()
	var rng := RandomNumberGenerator.new()
	rng.seed = 512473
	var planted := 0
	var main_bounds: Array = terrain.islands[0].bounds
	for x: int in range(floori(main_bounds[0].x),-125,70):
		for z: int in range(floori(main_bounds[0].z),ceili(main_bounds[1].z),70):
			if x>=-1775 and z>=-1925:
				continue
			var p := Vector3(x+rng.randf_range(-17.,17.),0,z+rng.randf_range(-17.,17.))
			var grove := sin(p.x*.010-p.z*.005)*.4+cos(p.z*.016+p.x*.004)*.35
			if rng.randf()>lerpf(.2,.87,smoothstep(-.53,.67,grove)):
				continue
			p.y = TerrainQueries.height_data(terrain,p)
			if p.y<12. or p.y>342.:
				continue
			var tint := Color("31563a").lerp(Color("647e50"),rng.randf())
			_tree(p,rng.randf_range(5.3,13.8),tint,rng.randf())
			planted += 1
	if planted>0:
		_surface_finish("QJ04_WestForest",false)
	green_count += planted
	west_woods_trees = planted

func _object(obj: Dictionary) -> void:
	if obj.get("profile_only",false):
		return
	batch_origin = SimData.vec3(obj.position_m)
	batch_heading = Basis(Vector3.UP,float(obj.get("heading_rad",0.)))
	angled = obj.has("heading_rad")
	var row := obj.duplicate()
	if obj.has("visual_size_m"):
		row.size_m = obj.visual_size_m
	var style := str(row.get("style",""))
	match style:
		"canvas_tent":
			_canvas_tent(row)
		"camp_one", "camp_two":
			_camp_house(row,style=="camp_two")
		"port_warehouse":
			_port_warehouse(row)
		"fish_factory", "ice_plant", "factory_store":
			_factory_hall(row,style)
		"net_workshop", "joinery_shop", "pottery_shop":
			_street_workshop(row,style)
		"wood_hall":
			_timber_hall(row)
		_:
			if style.begins_with("shrine"):
				row.id = "shrine"
			super._object(row)
	angled = false

func _factory_hall(row: Dictionary,style: String) -> void:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var base := Color(str(row.color))
	var hx := s.x*.5
	var hz := s.z*.5
	var plinth := float(row.foundation_bottom_m)
	_box(Vector3(p.x,(plinth+p.y)*.5,p.z),Vector3(s.x,p.y-plinth,s.z),Color("8c8773"))
	_box(p+Vector3.UP*s.y*.5,s,base)
	_box(p+Vector3.UP*.4,Vector3(s.x+.1,.8,s.z+.1),base.darkened(.23))
	var sheet := Color("646d66") if style=="fish_factory" else Color("746e60")
	var roof_pieces := 4 if style=="fish_factory" else (2 if style=="ice_plant" else 1)
	for i: int in roof_pieces:
		var x0 := -hx+float(i)*s.x/roof_pieces
		var x1 := -hx+float(i+1)*s.x/roof_pieces
		var peak := x0+(x1-x0)*.79
		var h := s.y + (2.6 if style=="fish_factory" else 1.7)
		var a := p+Vector3(x0,s.y,-hz-.33)
		var b := p+Vector3(peak,h,-hz-.33)
		var c := p+Vector3(x1,s.y,-hz-.33)
		var d := Vector3(0,0,s.z+.66)
		_quad(a,b,b+d,a+d,sheet)
		_quad(b,c,c+d,b+d,sheet.darkened(.18))
		_tri(a,c,b,base)
		_tri(a+d,b+d,c+d,base.darkened(.09))
		if style=="fish_factory":
			var dir:= (c-b).normalized()
			var band := b+dir*.4
			_quad(band,band+dir*.96,band+dir*.96+d,band+d,Color("98a79b"))
	var count := 5 if style=="fish_factory" else 3
	for i: int in count:
		var x := -hx+(float(i)+.5)*s.x/count
		_box(p+Vector3(x,2.25,hz+.06),Vector3(4.3,4.2,.17),Color("51564d"))
		_box(p+Vector3(x,4.56,hz+.07),Vector3(4.64,.34,.19),base.lightened(.09))
		for j: int in 3:
			_box(p+Vector3(x+float(j-1)*1.1,s.y*.66,hz+.065),Vector3(.91,1.13,.13),Color("748681"))
	_box(p+Vector3(0,4.56,hz+1.18),Vector3(s.x*.89,.21,2.5),sheet)
	if style=="fish_factory":
		for point: Vector3 in [p+Vector3(-20,0,-11),p+Vector3(14,0,-11)]:
			_rod(point+Vector3.UP*(s.y-.8),point+Vector3.UP*(s.y+5.7),.49,Color("7d6859"))
			_rod(point+Vector3.UP*(s.y+5.4),point+Vector3.UP*(s.y+5.65),.58,Color("5e5c54"))
	elif style=="ice_plant":
		_box(p+Vector3(-8,s.y+1.2,-3.9),Vector3(3.7,2.4,5.9),sheet.darkened(.2))
		_box(p+Vector3(10,s.y+1.35,6),Vector3(6.,.43,4.3),Color("999785"))
	for i: int in 4:
		_crate(p+Vector3(-hx+4.+float(i)*2.9,.9,hz+2.25),2.38,Color("98805e").darkened(.045*float(i%2)))

func _street_workshop(row: Dictionary,style: String) -> void:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var base := Color(str(row.color))
	var plinth := float(row.foundation_bottom_m)
	var hx := s.x*.5
	var hz := s.z*.5
	_box(Vector3(p.x,(plinth+p.y)*.5,p.z),Vector3(s.x,p.y-plinth,s.z),Color("8c8773"))
	_box(p+Vector3.UP*s.y*.5,s,base)
	var roof := Color("686255") if style!="pottery_shop" else Color("8d6e5a")
	var a := p+Vector3(-hx-.36,s.y,-hz-.42)
	var b := p+Vector3(hx+.36,s.y,-hz-.42)
	var c := p+Vector3(0,s.y+1.36,-hz-.42)
	var d := Vector3(0,0,s.z+.84)
	_quad(a,c,c+d,a+d,roof)
	_quad(c,b,b+d,c+d,roof.darkened(.12))
	_tri(a,b,c,base)
	_tri(a+d,c+d,b+d,base.darkened(.12))
	_box(p+Vector3(0,1.35,hz+.067),Vector3(s.x*.56,2.55,.16),Color("51534b"))
	_box(p+Vector3(0,2.93,hz+.61),Vector3(s.x*.80,.18,1.48),roof)
	for x: float in [-hx*.86,hx*.86]:
		_box(p+Vector3(x,1.45,hz+.18),Vector3(.16,2.89,.16),Color("766959"))
	if style=="net_workshop":
		for k: int in 5:
			_rod(p+Vector3(-2.+k*.61,.51,hz+.16),p+Vector3(-2.+k*.61,2.28,hz+.18),.04,Color("b19b73"))
		for j: int in 4:
			_rod(p+Vector3(-2.2,.63+j*.43,hz+.17),p+Vector3(.65,.63+j*.43,hz+.17),.038,Color("b29c74"))
	elif style=="joinery_shop":
		_box(p+Vector3(.83,.79,hz+.30),Vector3(2.6,.16,.42),Color("9e8061"))
		for k: int in 3:
			_box(p+Vector3(.83,.91+k*.09,hz+.33),Vector3(2.3,.09,.21),base.lightened(.12*k))
	else:
		_box(p+Vector3(.75,.67,hz+.30),Vector3(2.9,.14,.50),Color("8c7457"))
		for k: int in 4:
			_box(p+Vector3(-.15+.59*k,.91,hz+.34),Vector3(.40,.38,.34),Color("a07659").lightened(.08*(k%2)))

func _tri(a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	if angled:
		super._tri(batch_origin+batch_heading*(a-batch_origin),batch_origin+batch_heading*(b-batch_origin),batch_origin+batch_heading*(c-batch_origin),color)
	else:
		super._tri(a,b,c,color)

func _road(road: Dictionary) -> void:
	# Render each centered ribbon against the same terrain queried by the viewer.
	var style: String = road.get("style","local")
	if style == "quay":
		return
	# Small pedestrian/court branches use a single terrain ribbon, keeping
	# rounded junctions from sitting above their walking surface.
	if str(road.id) in ["canvas_court_walk","wood_court_walk"]:
		return
	var palette := {"main":"827c69","local":"aaa089","hill":"92846e","foot":"bdad8f"}
	var base := Color(palette.get(style,"a3987e"))
	var points: Array = road.points_m
	for i: int in points.size()-1:
		var a := SimData.vec3(points[i])
		var b := SimData.vec3(points[i+1])
		var s := (b-a).cross(Vector3.UP).normalized()
		var n := maxi(1,ceili(a.distance_to(b)/2.5))
		for j: int in n:
			var p := a.lerp(b,float(j)/n)
			var q := a.lerp(b,float(j+1)/n)
			_strip(p,q,s,float(road.width_m)*.55,.14,base.darkened(.26))
			_strip(p,q,s,float(road.width_m)*.47,.22,base)
	for p: Array in points:
		var point := SimData.vec3(p)
		var radius := float(road.width_m)*.49
		point.y = _visual_grade(point)+.25
		for x: int in 12:
			var a := point+Vector3(cos(TAU*x/12.0)*radius,0,sin(TAU*x/12.0)*radius)
			var b := point+Vector3(cos(TAU*(x+1)/12.0)*radius,0,sin(TAU*(x+1)/12.0)*radius)
			a.y = _visual_grade(a)+.245
			b.y = _visual_grade(b)+.245
			_tri(point,a,b,base)

func _strip(a: Vector3,b: Vector3,s: Vector3,width: float,height: float,color: Color) -> void:
	var pts: Array[Vector3] = [a-s*width,a+s*width,b+s*width,b-s*width]
	for k: int in pts.size():
		pts[k].y = _visual_grade(pts[k])+height
	_quad(pts[0],pts[1],pts[2],pts[3],color)

func _visual_grade(p: Vector3) -> float:
	var y := TerrainQueries.height_data(terrain,p)
	if p.z>=992. and p.z<1151. and p.x>-302. and p.x<300. and Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),waterfront_outline):
		y = maxf(y,waterfront_y)
	if p.z > 1016. and p.z < 1155.:
		for deck: Dictionary in port_decks:
			var center := SimData.vec3(deck.position_m)
			var half := SimData.vec3(deck.size_m)*.5
			if absf(p.x-center.x)<=half.x and absf(p.z-center.z)<=half.z:
				y = maxf(y,center.y+half.y*2.)
	return y

func _build_civil_and_shrine_details() -> void:
	_surface_start()
	_civic_details()
	_industry_frontage()
	_frontages()
	_shrine_precinct()
	_port_hardscape()
	_landing_details()
	_upland_facilities()
	_surface_finish("QJ04_Precinct_And_Infrastructure",true)
	# Keep terrain-following paths and yard paving out of the geometry shadow pass.
	_surface_start()
	_small_courts()
	for road: Dictionary in terrain.source.roads:
		if str(road.id) in ["canvas_court_walk","wood_court_walk"]:
			super._road(road)
	_surface_finish("QJ04_Pedestrian_Courts",false)
	statistics["canvas_tents"] = terrain.source.objects.filter(func(o:Dictionary)->bool: return o.get("style","")=="canvas_tent").size()
	statistics["small_support"] = terrain.source.objects.filter(func(o:Dictionary)->bool: return str(o.get("style","")).begins_with("camp_")).size()
	statistics["traditional_halls"] = terrain.source.objects.filter(func(o:Dictionary)->bool: return o.get("style","")=="wood_hall").size()
	statistics["frontage_houses"] = terrain.source.objects.filter(func(o:Dictionary)->bool: return o.has("frontage_m")).size()
	statistics["infill_houses"] = terrain.source.objects.filter(func(o:Dictionary)->bool: return o.get("infill",false)).size()
	_build_concrete_yards()
	
func _industry_frontage() -> void:
	for row: Dictionary in terrain.source.objects:
		if not row.has("access_m"):
			continue
		var at := SimData.vec3(row.position_m)
		var touch := SimData.vec3(row.access_m)
		var toward := Vector3(touch.x-at.x,0,touch.z-at.z).normalized()
		var visual: Array = row.visual_size_m
		var front := at+toward*(float(visual[2])*.50+.4)
		var is_factory := str(row.kind)=="warehouse"
		var width := (float(visual[0])*.42 if is_factory else 1.35)
		var segments := maxi(1,ceili(front.distance_to(touch)/3.8))
		for i: int in segments:
			var a := front.lerp(touch,float(i)/segments)
			var b := front.lerp(touch,float(i+1)/segments)
			_strip(a,b,toward.cross(Vector3.UP),width,.17,Color("989385") if is_factory else Color("b8a586"))


func _build_airfield_details() -> void:
	_surface_start()
	var features: Dictionary = terrain.source.features
	# Build planar, non-overlapping surfaces at the crossing. Concrete takes
	# precedence over gravel at a crossing, including its visible slab joints.
	var covered: Array[PackedVector2Array] = []
	var ordered: Array = [features.runway,features.secondary_runway]+features.cross_runways
	for row: Dictionary in ordered:
		_draw_main_strip(row,covered)
	var apron: Dictionary = features.apron
	var apron_pos := SimData.vec3(apron.position_m)
	var apron_size := SimData.vec3(apron.size_m)
	_box(apron_pos+Vector3.UP*.07,apron_size,Color("a6a293"))
	for route: Dictionary in terrain.source.features.taxiways:
		_airfield_taxiway(route)
	var bays := {}
	for row: Dictionary in terrain.source.objects:
		if str(row.id) in ["hangar_w","hangar_e","cargo_hall"]:
			bays[row.id] = row
	var cargo := SimData.vec3(bays.cargo_hall.position_m)
	for i: int in 22:
		var c := cargo+Vector3(-15.+float(i%6)*4.4,.9,33.+float((i/6)%2)*5.0)
		if i >= 12: c.y += 1.6
		_crate(c,3.55,Color("968361").lightened(float(i%4)*.06))
	for id: String in ["hangar_w","hangar_e"]:
		var row: Dictionary = bays[id]
		var p := SimData.vec3(row.position_m)
		var depth: float = float(row.size_m[2])*.5
		_box(p+Vector3(0,3.6,depth+.22),Vector3(22.,7.2,.45),Color("5a6a63"))
		for rib: float in [-9.,-6.,-3.,0.,3.,6.,9.]:
			_box(p+Vector3(rib,3.6,depth+.50),Vector3(.16,7.2,.11),Color("889384"))
		_box(p+Vector3(0,6.6,depth+.55),Vector3(22.,.3,.06),Color("9aa396"))
	var pylon := cargo+Vector3(20,0,41)
	_box(pylon+Vector3.UP*5,Vector3(.6,10.,.6),Color("687267"))
	_box(pylon+Vector3(1.45,9.6,0),Vector3(2.8,.85,.87),Color("c17b52"))
	_surface_finish("AirfieldRoadMarkingsAndDetails",false)
	statistics["airfield_runways"] = ordered.size()
	statistics["airfield_taxiways"] = terrain.source.features.taxiways.size()
	_surface_start()
	for row: Dictionary in terrain.source.features.auxiliary_strips:
		_auxiliary_airstrip(row)
	_surface_finish("QJ04_AuxiliaryAirstrips",false)
	_surface_start()
	for row: Dictionary in terrain.source.features.auxiliary_strips:
		var center := SimData.vec3(row.position_m)
		_start_airfield_heading(center,float(row.heading_deg))
		var h := SimData.vec3(row.hangar.position_m)
		_simple_runway_shed(center+batch_heading.inverse()*(h-center),SimData.vec3(row.hangar.size_m))
		angled = false
	_surface_finish("QJ04_AuxiliarySheds",true)
	statistics["auxiliary_strips"] = terrain.source.features.auxiliary_strips.size()

func _airfield_rectangle(p: Vector3,heading: Basis,lo: float,hi: float,half: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for corner: Vector3 in [Vector3(lo,0,-half),Vector3(lo,0,half),Vector3(hi,0,half),Vector3(hi,0,-half)]:
		var at := p+heading*corner
		result.append(Vector2(at.x,at.z))
	return result

func _draw_main_strip(row: Dictionary,covered: Array[PackedVector2Array]) -> void:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var h := s.x*.5
	var w := s.z*.5
	var heading := Basis(Vector3.UP,-deg_to_rad(float(row.heading_deg)))
	var concrete := str(row.surface)=="concrete"
	var slab := Color("aaa79a") if concrete else Color("a1977c")
	var joints := Color("929085") if concrete else Color("93886e")
	var whole := _airfield_rectangle(p,heading,-h,h,w)
	_paint_airfield_cut(whole,covered,p.y+.253,joints)
	var count := ceili(s.x/(13. if concrete else 24.))
	for i: int in count:
		var lo := lerpf(-h,h,float(i)/count)+(.12 if concrete else 0.)
		var hi := lerpf(-h,h,float(i+1)/count)-(.12 if concrete else 0.)
		var shade := slab.darkened(.043*(.5+.5*sin(i*71.27+p.z*.6)))
		var panel := _airfield_rectangle(p,heading,lo,hi,w-.15)
		_paint_airfield_cut(panel,covered,p.y+.268,shade)
		if concrete and i%2==0:
			for sign_value: float in [-1.,1.]:
				var a := p+heading*Vector3(lo,.275,sign_value*w*.46)
				var b := p+heading*Vector3(hi,.275,sign_value*w*.46)
				var normal := (b-a).normalized().cross(Vector3.UP)*.045
				var strip := PackedVector2Array([Vector2((a-normal).x,(a-normal).z),Vector2((a+normal).x,(a+normal).z),Vector2((b+normal).x,(b+normal).z),Vector2((b-normal).x,(b-normal).z)])
				_paint_airfield_cut(strip,covered,p.y+.281,joints.lightened(.08))
	covered.append(whole)

func _paint_airfield_cut(poly: PackedVector2Array,covered: Array[PackedVector2Array],y: float,tint: Color) -> void:
	var layers: Array[PackedVector2Array] = [poly]
	for prior: PackedVector2Array in covered:
		var after: Array[PackedVector2Array] = []
		for shape: PackedVector2Array in layers:
			after.append_array(Geometry2D.clip_polygons(shape,prior))
		layers = after
	for shape: PackedVector2Array in layers:
		_paved_face(shape,Vector3(0,y,0),Vector3.UP,0.,tint)

func _start_airfield_heading(p: Vector3,angle: float) -> void:
	batch_origin = p
	batch_heading = Basis(Vector3.UP,-deg_to_rad(angle))
	angled = true

func _auxiliary_airstrip(row: Dictionary) -> void:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	_start_airfield_heading(p,float(row.heading_deg))
	var color := Color("8a7958") if row.surface=="earth" else (Color("9e9175") if row.surface=="gravel" else Color("6f8154"))
	var line := Color("b6aa83") if row.surface=="earth" else Color("b6b18b")
	# Irregular mowing and wheel-rut colors distinguish the small strips from concrete.
	for i: int in ceili(s.x/11.):
		var n := ceili(s.x/11.)
		var step := s.x/n
		var dx := -s.x*.5+(float(i)+.5)*step
		_strip_top(p+Vector3(dx,.26,0),step,s.z,color.darkened(.031*(.5+.5*sin(i*2.83))))
		for side: float in [-1.,1.]:
			var edge := side*(s.z*.5+1.2+.27*cos(i*2.4))
			_strip_top(p+Vector3(dx,.245,edge),step,2.52,color.darkened(.12))
			_strip_top(p+Vector3(dx,.291,side*s.z*.19),step,.74,color.darkened(.13))
	for dx: float in [-s.x*.5+3.,s.x*.5-3.]:
		for sign_value: float in [-1.,1.]:
			_box(p+Vector3(dx,.23,sign_value*s.z*.45),Vector3(2.2,.13,.9),line)
	var door := p+batch_heading.inverse()*(SimData.vec3(row.lead_in.start_m)-p)
	var threshold := p+batch_heading.inverse()*(SimData.vec3(row.lead_in.end_m)-p)
	var path_w: float = float(row.lead_in.width_m)
	_strip_top((door+threshold)*.5+Vector3.UP*.253,door.distance_to(threshold),path_w,color.darkened(.09))
	angled = false

func _strip_top(p: Vector3,length: float,width: float,tint: Color) -> void:
	var u := Vector3.RIGHT*length*.5
	var v := Vector3.BACK*width*.5
	_quad(p-u-v,p-u+v,p+u+v,p+u-v,tint)

func _simple_runway_shed(p: Vector3,s: Vector3) -> void:
	# The open eastern doorway faces the visible run-up apron, not a solid wall.
	var wood := Color("746e58")
	var roof := Color("61665d")
	var hx := s.x*.5
	var hz := s.z*.5
	_box(p+Vector3(0,.13,0),Vector3(s.x,.25,s.z),Color("8c8067"))
	_box(p+Vector3(-hx+.21,2.6,0),Vector3(.42,5.2,s.z),wood)
	for sign_value: float in [-1.,1.]:
		_box(p+Vector3(0,2.6,sign_value*(hz-.19)),Vector3(s.x,5.2,.38),wood.lightened(.07))
		var e0 := p+Vector3(-hx-.63,5.3,sign_value*(hz+.61))
		var e1 := p+Vector3(hx+.63,5.3,sign_value*(hz+.61))
		_quad(e0,e1,p+Vector3(hx+.63,s.y,0),p+Vector3(-hx-.63,s.y,0),roof)
		_box(p+Vector3(hx-.18,2.65,sign_value*(hz-.32)),Vector3(.63,5.3,.63),wood.darkened(.15))
	_tri(p+Vector3(hx,5.3,-hz),p+Vector3(hx,5.3,hz),p+Vector3(hx,s.y,0),wood)
	_box(p+Vector3(hx+.08,5.22,0),Vector3(.29,.41,s.z),roof.lightened(.12))

func _airfield_taxiway(route: Dictionary) -> void:
	# Isolated static airfield dressing, not a navigation network. Mitered
	# shoulders share vertices along bends so no terrain-colored gaps appear.
	var points: Array[Vector3] = []
	for p: Array in route.points_m:
		points.append(SimData.vec3(p))
	var width: float = float(route.width_m)*.5
	var sides: Array[Vector3] = []
	for i: int in points.size():
		var incoming := (points[i]-points[i-1]).normalized() if i>0 else (points[1]-points[0]).normalized()
		var outgoing := (points[i+1]-points[i]).normalized() if i<points.size()-1 else incoming
		var a := incoming.cross(Vector3.UP)
		var b := outgoing.cross(Vector3.UP)
		var miter := (a+b).normalized()
		sides.append(miter*width/maxf(.68,miter.dot(a)))
	var pavement := Color("958c77")
	var paint := Color("cdb273")
	for i: int in points.size()-1:
		var p := points[i]+Vector3.UP*.186
		var q := points[i+1]+Vector3.UP*.186
		_quad(p-sides[i],p+sides[i],q+sides[i+1],q-sides[i+1],pavement)
		var d := q-p
		var length := d.length()
		var across := d.normalized().cross(Vector3.UP)*.34
		for offset: int in range(6,maxi(6,int(length)-4),13):
			var a := p+d*(float(offset)/length)+Vector3.UP*.028
			var b := p+d*(minf(float(offset)+7.,length-2.)/length)+Vector3.UP*.028
			_quad(a-across,a+across,b+across,b-across,paint)

func _frontages() -> void:
	for o: Dictionary in terrain.source.objects:
		if not o.has("frontage_m"):
			continue
		var at := SimData.vec3(o.position_m)
		var roadside := SimData.vec3(o.frontage_m)
		var d := Vector3(roadside.x-at.x,0,roadside.z-at.z).normalized()
		var front := at+d*(float(o.size_m[2])*.5+1.)
		var side := d.cross(Vector3.UP)
		_strip(front,roadside,side,1.2,.23,Color("91836b"))
		var court := front+d*2.4
		court.y = TerrainQueries.height_data(terrain,court)+.10
		var tint := Color("b0a187").darkened(.04*sin(at.x))
		_box(court,Vector3(3.1,.15,2.2),tint)

func _shrine_precinct() -> void:
	var stone := Color("a49e8e")
	var gravel := Color("b6aa90")
	var cedar := Color("9b4d38")
	var eave := Color("554a40")
	var court := Vector3(687,49,19)
	var grade := TerrainQueries.height_data(terrain,court)
	_box(Vector3(court.x,grade+.04,court.z),Vector3(48,.16,42),gravel)
	for z: float in [1.,37.]:
		_box(Vector3(687,grade+.35,z),Vector3(47,.65,1.08),stone.darkened(.22))
	for x: float in [665.,709.]:
		_box(Vector3(x,grade+.35,19),Vector3(1.08,.65,34),stone.darkened(.22))
	# Actual footpath meshes touch the terrain and turn into short stone treads.
	for i: int in range(34):
		var z := 34.+i*1.02
		var x := 684.-clampf((z-54.)/14.,0,1)*7.7
		var at := Vector3(x,0,z)
		var level := TerrainQueries.height_data(terrain,at)
		var near := TerrainQueries.height_data(terrain,at+Vector3(0,0,.51))
		var far := TerrainQueries.height_data(terrain,at-Vector3(0,0,.51))
		var top := maxf(level,maxf(near,far))+.25
		var bottom := minf(level,minf(near,far))-.14
		_box(Vector3(x,(top+bottom)*.5,z),Vector3(5.2,top-bottom,1.03),stone.darkened(.04*(i%4)))
	for gate: Vector2 in [Vector2(683,42),Vector2(678,64)]:
		var y := TerrainQueries.height_data(terrain,Vector3(gate.x,0,gate.y))
		_torii(Vector3(gate.x,y,gate.y),cedar,eave)
	for z: float in [19.,31.,48.,59.]:
		for dx: float in [-5.5,5.5]:
			var p := Vector3(684+dx,0,z)
			p.y = TerrainQueries.height_data(terrain,p)
			_box(p+Vector3.UP*.58,Vector3(.45,1.16,.45),stone.darkened(.19))
			_box(p+Vector3.UP*1.30,Vector3(.66,.34,.66),stone)
			_box(p+Vector3.UP*1.55,Vector3(.81,.18,.76),stone.darkened(.16))
	for p: Vector3 in [Vector3(660,0,13),Vector3(712,0,50),Vector3(650,0,42),Vector3(718,0,18)]:
		p.y=TerrainQueries.height_data(terrain,p)
		_tree(p,9.0,Color("405337"),p.x)
	# A low veranda and two cedar screen panels distinguish the buildings from houses.
	_box(Vector3(684,grade+.24,35),Vector3(20,.43,4.7),eave.lightened(.15))
	for dx: float in [-9.0,9.0]:
		_box(Vector3(684+dx,grade+1.03,35),Vector3(3.2,1.17,.25),cedar.darkened(.12))

func _torii(p: Vector3,wood: Color,roof: Color) -> void:
	for side: float in [-1.,1.]:
		_box(p+Vector3(side*2.5,2.80,0),Vector3(.52,5.6,.59),wood)
		_box(p+Vector3(side*2.5,.25,0),Vector3(.73,.5,.77),roof)
	_box(p+Vector3(0,4.21,0),Vector3(6.9,.42,.67),wood.darkened(.12))
	_box(p+Vector3(0,5.46,0),Vector3(7.8,.52,.84),wood)
	_box(p+Vector3(0,5.79,0),Vector3(8.2,.22,1.),roof)
	_box(p+Vector3(0,4.86,0),Vector3(.66,.86,.17),wood.lightened(.23))

func _build_harbor_details() -> void:
	_surface_start()
	_build_shore_berth()
	# Low timber landing and two fishing boats; the commercial basin moved south.
	for x: int in range(1094,1130,2):
		_box(Vector3(x,1.24,175),Vector3(.10,.07,7.),Color("6e5947"))
		if x%6==0:
			for side: float in [-1.,1.]:
				_box(Vector3(x,.72,175+side*3.25),Vector3(.41,2.4,.43),Color("665549"))
	_small_boat(Vector3(1135,.18,185),10.,3.2,Color("ad9270"))
	_small_boat(Vector3(1147,.18,213),12.,3.6,Color("788482"))
	_surface_finish("QJ04_EastLanding",true)

	_surface_start()
	_build_contiguous_terrace()
	for deck: Dictionary in port_decks:
		if deck.id == "south_port_link":
			continue
		_dress_main_quay(deck,deck.id == "south_cargo_quay")
	_surface_finish("QJ04_SouthPort",true)

	_surface_start()
	var ext := fleet_berth_sections()
	var edge_land: Vector3 = ext[0].land
	var edge_sea: Vector3 = ext[0].sea
	var west_land := Vector3(298,waterfront_y+.014,1012)
	var west_sea := Vector3(298,waterfront_y+.014,1051)
	_quad(west_land,west_sea,edge_sea,edge_land,Color("a2a297"))
	_quad(west_sea,west_sea-Vector3.UP*6.4,edge_sea-Vector3.UP*6.4,edge_sea,Color("69736f"))
	_draw_shore_berth(ext,"fleet_berth_length_m",Color("a2a398"),false)
	for row: Dictionary in terrain.source.south_fleet_shore.ships:
		var center := SimData.vec3(row.position_m)
		var along := Basis(Vector3.UP,deg_to_rad(float(row.yaw_deg)))*Vector3.FORWARD
		for sign_value: float in [-1.,1.]:
			var aboard := center+along*float(row.length_m)*.35+Vector3.UP*(6.3 if row.model=="agano" else 4.65)
			var shore_line := _nearest_berth_edge(aboard,ext)
			var mooring := shore_line+Vector3.UP*.45
			var mid := (aboard+mooring)*.5-Vector3.UP*.32
			_box(mooring-Vector3.UP*.17,Vector3(.46,.56,.46),Color("444d46"))
			_rod(aboard,mid,.072,Color("77715f"))
			_rod(mid,mooring,.072,Color("77715f"))
	_surface_finish("QJ04_SouthFleetBerth",true)
	_build_fleet_exhibits()

func _nearest_berth_edge(point: Vector3, sections: Array[Dictionary]) -> Vector3:
	var best := Vector3.ZERO
	var distance := INF
	for i: int in sections.size()-1:
		var start: Vector3 = sections[i].sea
		var end: Vector3 = sections[i+1].sea
		var near := Geometry3D.get_closest_point_to_segment(point,start,end)
		if near.distance_squared_to(point)<distance:
			best = near.lerp((sections[i].land as Vector3).lerp(sections[i+1].land,near.distance_to(start)/start.distance_to(end)),.06)
			distance = near.distance_squared_to(point)
	return best

func _build_fleet_exhibits() -> void:
	var exhibits := Node3D.new()
	exhibits.name = "MooredFleetExteriors"
	add_child(exhibits)
	for row: Dictionary in terrain.source.south_fleet_shore.ships:
		var packed: PackedScene = AGANO_EXTERIOR if row.model == "agano" else YUKIKAZE_EXTERIOR
		var ship: Node3D = packed.instantiate()
		ship.name = row.id
		ship.position = SimData.vec3(row.position_m)
		ship.rotation.y = deg_to_rad(float(row.yaw_deg))
		ship.process_mode = Node.PROCESS_MODE_DISABLED
		exhibits.add_child(ship)

## Cross sections share their edge vertices; no stacked top surfaces at bends.
func shore_berth_sections() -> Array[Dictionary]:
	return _compute_berth_sections(terrain.source.east_shore_berth.sections)

func fleet_berth_sections() -> Array[Dictionary]:
	return _compute_berth_sections(terrain.source.south_fleet_shore.sections)

func _compute_berth_sections(source: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i: int in source.size():
		var shore := _shore_point(source[i])
		var tangent := (_shore_point(source[mini(i+1,source.size()-1)])-_shore_point(source[maxi(i-1,0)])).normalized()
		var seaward := tangent.cross(Vector3.UP)
		if TerrainQueries.land_data(terrain,shore+seaward*10.):
			seaward = -seaward
		var sea_edge := shore+seaward*float(source[i].seaward_m)
		var land_edge := shore-seaward*float(source[i].landward_m)
		sea_edge.y = float(source[i].deck_m)
		land_edge.y = maxf(sea_edge.y,TerrainQueries.height_data(terrain,land_edge)+.24)
		result.append({"sea":sea_edge,"land":land_edge,"shore":shore})
	return result

func _shore_point(row: Dictionary) -> Vector3:
	return Vector3(float(row.shore_xz_m[0]),0.,float(row.shore_xz_m[1]))

func _build_shore_berth() -> void:
	_draw_shore_berth(shore_berth_sections(),"east_landing_length_m",Color("939b97"))

func _draw_shore_berth(sections: Array[Dictionary],stat_id: String,deck: Color,close_start := true) -> void:
	var facing := Color("6d7c7d")
	var seam := Color("777f79")
	var paint := Color("d2cbaa")
	var rubber := Color("3f4947")
	var span := 0.
	for i: int in sections.size()-1:
		var a: Vector3 = sections[i].sea
		var b: Vector3 = sections[i+1].sea
		var x: Vector3 = sections[i].land
		var y: Vector3 = sections[i+1].land
		var step_count := ceili(a.distance_to(b)/20.)
		span += Vector2(a.x,a.z).distance_to(Vector2(b.x,b.z))
		for step: int in step_count:
			var t := float(step)/step_count
			var u := float(step+1)/step_count
			var sa := a.lerp(b,t)
			var sb := a.lerp(b,u)
			var la := x.lerp(y,t)
			var lb := x.lerp(y,u)
			var tone := deck.lightened(.013*float((i*3+step)%4))
			var is_seam := step>0 or i>0
			var inside_a := sa.lerp(la,.83)
			var inside_b := sb.lerp(lb,.83)
			_quad(sa,sb,inside_b,inside_a,tone)
			_quad(inside_a,inside_b,lb,la,tone.darkened(.10))
			_quad(sa,Vector3(sa.x,-.85,sa.z),Vector3(sb.x,-.85,sb.z),sb,facing)
			_quad(la,lb,Vector3(lb.x,-.85,lb.z),Vector3(la.x,-.85,la.z),facing.darkened(.10))
			if is_seam:
				_quad(sa+Vector3.UP*.045,sa.lerp(sb,.010)+Vector3.UP*.045,la.lerp(lb,.010)+Vector3.UP*.045,la+Vector3.UP*.045,seam)
			var ra := sa.lerp(la,.10)+Vector3.UP*.045
			var rb := sb.lerp(lb,.10)+Vector3.UP*.045
			_quad(ra,rb,sb.lerp(lb,.106)+Vector3.UP*.045,sa.lerp(la,.106)+Vector3.UP*.045,paint)
			var normal := ((sb-sa).cross(Vector3.UP)).normalized()
			if normal.dot(sa-la)<0.:
				normal = -normal
			var edge := a.lerp(b,(t+u)*.5)
			_box(edge+normal*.32-Vector3.UP*2.25,Vector3(.92,3.3,.92),rubber)
			_box(edge-normal*1.7+Vector3.UP*.40,Vector3(.84,.8,.84),rubber)
	for k: int in ([0,sections.size()-1] if close_start else [sections.size()-1]):
		var a: Vector3 = sections[k].sea
		var b: Vector3 = sections[k].land
		_quad(a,b,Vector3(b.x,-.85,b.z),Vector3(a.x,-.85,a.z),facing)
	statistics[stat_id] = span

func _cargo_coaster(p: Vector3,hull: Color) -> void:
	# A non-interactive coastal freighter silhouette provides scale at the freight berth.
	var rail := Color("aeaaa0")
	var deck := Color("817364")
	var outline: Array[Vector2] = [
		Vector2(0,-36),Vector2(4.3,-30),Vector2(7.0,-20),Vector2(7.2,28),
		Vector2(5.2,34),Vector2(-5.2,34),Vector2(-7.2,28),Vector2(-7.0,-20),
		Vector2(-4.3,-30)]
	for i: int in outline.size():
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var aa := Vector3(a.x,4.25,a.y)
		var bb := Vector3(b.x,4.25,b.y)
		_quad(p+Vector3(a.x*.84,-.52,a.y),p+aa,p+bb,p+Vector3(b.x*.84,-.52,b.y),hull)
		_tri(p+Vector3(0,4.25,0),p+bb,p+aa,deck)
		_quad(p+aa-Vector3.UP*.36,p+aa,p+bb,p+bb-Vector3.UP*.36,rail)
	for z: float in [-15.,0.,14.]:
		_box(p+Vector3(0,4.66,z),Vector3(9.5,.82,9.4),Color("5e665a"))
		_box(p+Vector3(0,5.09,z),Vector3(9.9,.17,9.8),Color("9b9380"))
	_box(p+Vector3(0,6.45,25),Vector3(10.4,4.4,9.2),rail)
	_box(p+Vector3(0,8.77,24),Vector3(10.7,.35,9.4),Color("555d5c"))
	_box(p+Vector3(0,10.05,28),Vector3(2.25,2.5,2.6),hull)
	for x: float in [-3.,-1.5,0.,1.5,3.]:
		_box(p+Vector3(x,7.6,20.35),Vector3(.8,.66,.14),Color("434e55"))

func _port_warehouse(row: Dictionary) -> void:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var tin := Color(row.color)
	var roof := Color("5e6b6e").lerp(Color("8a7761"),.46+.45*sin(p.x))
	var hx := s.x*.5
	var hz := s.z*.5
	_footing(p,s,float(row.foundation_bottom_m),Color("827f6e"))
	_box(p+Vector3.UP*s.y*.5,s,tin)
	_box(p+Vector3.UP*.45,Vector3(s.x+.45,.9,s.z+.43),Color("a49d89"))
	var fl := p+Vector3(-hx-.55,s.y,hz+.6)
	var fr := p+Vector3(hx+.55,s.y,hz+.6)
	var bl := p+Vector3(-hx-.55,s.y,-hz-.6)
	var br := p+Vector3(hx+.55,s.y,-hz-.6)
	var ridge_a := p+Vector3(-hx-.52,s.y+2.8,0)
	var ridge_b := p+Vector3(hx+.52,s.y+2.8,0)
	_quad(fl,fr,ridge_b,ridge_a,roof)
	_quad(ridge_a,ridge_b,br,bl,roof.darkened(.16))
	_tri(fl,ridge_a,bl,tin.darkened(.15))
	_tri(fr,br,ridge_b,tin.darkened(.10))
	for i: int in range(1,maxi(2,int(s.x/4.))):
		var at := -hx+float(i)*4.
		if at>hx-1.:
			break
		_rod(p+Vector3(at,s.y+.04,hz+.51),p+Vector3(at,s.y+2.85,0),.10,roof.lightened(.16))
		_rod(p+Vector3(at,s.y+.04,-hz-.51),p+Vector3(at,s.y+2.85,0),.10,roof.lightened(.12))
	var bays := maxi(2,int(s.x/10.))
	for n: int in bays:
		var x := s.x*((float(n)+.5)/bays-.5)
		_box(p+Vector3(x,2.1,hz+.05),Vector3(3.8,4.0,.18),Color("3d4944"))
		_box(p+Vector3(x,4.23,hz+.12),Vector3(4.2,.29,.25),Color("a09b88"))
		_box(p+Vector3(x,5.9,hz+.07),Vector3(3.9,1.03,.20),Color("6c7874"))
	_box(p+Vector3(0,4.45,hz+1.4),Vector3(s.x*.89,.24,2.8),Color("797764"))

func _build_contiguous_terrace() -> void:
	var y := waterfront_y
	var joints := Color("83867e")
	var xs := -302
	var zs := 991
	var step := 11
	for x: int in range(xs,299,step):
		for z: int in range(zs,1151,step):
			var lo := Vector2(x,z)+Vector2.ONE*.065
			var hi := lo+Vector2.ONE*(step-.13)
			var panel := PackedVector2Array([lo,Vector2(hi.x,lo.y),hi,Vector2(lo.x,hi.y)])
			for cut: PackedVector2Array in Geometry2D.intersect_polygons(waterfront_outline,panel):
				var base := Color("aaa79a") if x<4 else Color("9c9f95")
				if z<1037:
					base = Color("92918a")
				var weathering := float(posmod((x*73727) ^ (z*92821),997))/997.
				_paved_face(cut,Vector3(0,y+.014,0),Vector3.UP,0.,base.darkened(.046*weathering))
	_paved_face(waterfront_outline,Vector3(0,y,0),Vector3.UP,0.,joints)
	for i: int in waterfront_outline.size():
		var a2 := waterfront_outline[i]
		var b2 := waterfront_outline[(i+1)%waterfront_outline.size()]
		if maxf(a2.y,b2.y)<1035.:
			continue
		var a := Vector3(a2.x,y,a2.y)
		var b := Vector3(b2.x,y,b2.y)
		_quad(a,b,b-Vector3.UP*6.35,a-Vector3.UP*6.35,Color("676f6e"))
		var runs := maxi(1,ceili(a.distance_to(b)/5.5))
		for j: int in runs:
			var at := a.lerp(b,float(j)/runs)
			var to := a.lerp(b,float(j+1)/runs)
			_rod(at-Vector3.UP*.28,to-Vector3.UP*.28,.31,Color("8f9184"))
			if minf(a.z,b.z)>1075. and j%3==1:
				_rod(at-Vector3.UP*1.05,at-Vector3.UP*4.45,.15,Color("3d4744"))
	var slip: Dictionary = terrain.source.south_waterfront.slip
	var cx := (float(slip.left_m)+float(slip.right_m))*.5
	var head := float(slip.head_m)
	# A low service landing at the recessed waterline. The mouth stays open.
	for i: int in range(5):
		_box(Vector3(cx,waterfront_y-float(i)*.76,head+2.3+float(i)*2.0),Vector3(17.2,1.05,2.2),Color("929189").darkened(float(i)*.047))
	_small_boat(Vector3(cx-3.,.18,head+28.),18.,4.8,Color("616b64"))

func _port_hardscape() -> void:
	var avenue := float(terrain.source.south_waterfront.inner_lane_z_m)
	var edge := Color("bfb094")
	for x: int in range(-235,208,18):
		for side: float in [-1.,1.]:
			_box(Vector3(x,waterfront_y+.29,avenue+side*4.4),Vector3(8.,.022,.23),edge)
	for at: Vector2 in [Vector2(-235,1046),Vector2(-151,1046),Vector2(-56,1046),Vector2(56,1048),Vector2(128,1048),Vector2(233,1048)]:
		var p := Vector3(at.x,waterfront_y,at.y)
		_box(p+Vector3.UP*.24,Vector3(1.25,.49,1.25),Color("7e7e71"))
		_rod(p,p+Vector3.UP*8.2,.14,Color("4f5954"))
		_rod(p+Vector3.UP*8.2,p+Vector3(1.25,8.2,0),.11,Color("4f5954"))
		_box(p+Vector3(1.33,8.08,0),Vector3(.44,.28,.38),Color("bfb395"))

func _dress_main_quay(deck: Dictionary, freight: bool) -> void:
	var p := SimData.vec3(deck.position_m)
	var s := SimData.vec3(deck.size_m)
	var y := p.y+s.y
	var z_edge := p.z+s.z*.5
	var iron := Color("515950")
	_box(Vector3(p.x,y-.23,z_edge+.15),Vector3(s.x,.45,.40),Color("727c76"))
	for off: int in range(10,int(s.x)-8,15):
		var x := p.x-s.x*.5+off
		_box(Vector3(x,y+.39,z_edge-1.65),Vector3(.69,.82,.70),iron)
		_box(Vector3(x,y-2.1,z_edge+.52),Vector3(1.18,3.1,.98),iron.darkened(.25))
	if not freight:
		# No gameplay or weapon mounting. Distinguish the two terminals by silhouette.
		_moored_coaster(Vector3(p.x+19,0,z_edge+15.),Color("68756e"))
		_port_jib(Vector3(p.x-68.,y,z_edge-20.),8.8,12.5,Color("697874"))
		_port_jib(Vector3(p.x+53.,y,z_edge-19.),8.0,11.2,Color("6a7470"))
		for at: Vector2 in [Vector2(-52,-42),Vector2(-24,-48),Vector2(29,-49),Vector2(71,-36)]:
			var base := Vector3(p.x+at.x,y,z_edge+at.y)
			_box(base+Vector3.UP*.22,Vector3(8.8,.44,3.3),Color("8d8778"))
			for dx: float in [-2.8,0.,2.8]:
				_crate(base+Vector3(dx,.9,0),1.92,Color("8c7c5f").lightened(.042*dx))
		return
	_moored_coaster(Vector3(p.x-9,0,z_edge+13.),Color("435560"))
	for cx: float in [-71.,-15.,59.]:
		for i: int in range(12):
			_crate(Vector3(p.x+cx+i%4*6.2,y+.85+(1.7 if i>=8 else 0.),p.z+4.+(int(i/4)%2)*4.8),5.2,Color("9f8260").lightened(.051*(i%4)))
	for x: float in [-76.,0.,74.]:
		_port_jib(Vector3(p.x+x,y,z_edge-13.),12.6,16.,Color("998362"))

func _port_jib(p: Vector3,height: float,reach: float,tint: Color) -> void:
	var iron := Color("4d5550")
	_box(p+Vector3.UP*.45,Vector3(5.5,.91,4.9),iron)
	for dx: float in [-2.05,2.05]:
		for dz: float in [-1.8,1.8]:
			var foot := p+Vector3(dx,.75,dz)
			var seat := p+Vector3(dx*.48,3.2,dz*.45)
			_rod(foot,seat,.34,tint.darkened(.15))
	_box(p+Vector3.UP*3.4,Vector3(3.8,1.15,3.45),tint)
	_box(p+Vector3(-.88,4.3,-.9),Vector3(1.82,1.47,2.13),tint.lightened(.13))
	var pivot := p+Vector3(0,4.7,.3)
	var apex := p+Vector3(0,height,-2.9)
	var tip := p+Vector3(0,height*.85,reach)
	_rod(pivot,apex,.25,tint)
	_rod(apex,tip,.33,tint.lightened(.14))
	_rod(pivot,tip,.29,tint)
	for j: int in range(1,6):
		var t := float(j)/6.
		var u := float(j+1)/6.
		_rod(pivot.lerp(tip,t),apex.lerp(tip,u),.14,tint.darkened(.12))
		_rod(pivot.lerp(tip,t),apex.lerp(tip,t),.116,tint.darkened(.08))
	_rod(tip,tip-Vector3.UP*4.7,.068,iron)
	_box(tip-Vector3.UP*4.7,Vector3(.34,.49,.27),iron)

func _moored_coaster(p: Vector3, hull: Color) -> void:
	batch_origin = p
	batch_heading = Basis(Vector3.UP,PI*.5)
	angled = true
	_cargo_coaster(p,hull)
	angled = false

func _landing_details() -> void:
	for i: int in 21:
		_box(Vector3(856,1.4,858+i*1.9),Vector3(6,.31,1.86),Color("8b7460").darkened(float(i%4)*.04))
		if i%5==0:
			for side: float in [-1.,1.]:
				_box(Vector3(856+side*2.74,.25,858+i*1.9),Vector3(.56,3.4,.56),Color("675547"))
	_small_boat(Vector3(862,.18,887),9,2.3,Color("af926d"))

func _upland_facilities() -> void:
	for p: Vector3 in [Vector3(544,0,-229),Vector3(430,0,-219),Vector3(459,0,99)]:
		var y := TerrainQueries.height_data(terrain,p)
		_box(Vector3(p.x,y+.09,p.z),Vector3(8,.16,5),Color("a89d88"))
		for dx: float in [-3.,3.]:
			_box(Vector3(p.x+dx,y+.55,p.z-2),Vector3(.3,1.1,.36),Color("6f6452"))
		_box(Vector3(p.x,y+1.03,p.z-2),Vector3(6.7,.2,.21),Color("9a8868"))
	var at := Vector3(550,0,-239)
	var y := TerrainQueries.height_data(terrain,at)
	_box(Vector3(at.x,y+1.8,at.z),Vector3(.17,3.6,.17),Color("7e8074"))
	_box(Vector3(at.x,y+3.58,at.z),Vector3(1.12,.18,.21),Color("c5c6af"))

func _build_coastal_exhibits() -> void:
	var container := Node3D.new()
	container.name = "StaticCoastalScenery"
	add_child(container)
	# Art exhibits, intentionally not simulation entities.
	for row: Array in [[BAG,Vector3(1415,0,-150)],[FIXED,Vector3(1453,0,-183)]]:
		var p: Vector3 = row[1]
		p.y = TerrainQueries.height_data(terrain,p)
		var art: Node3D = row[0].instantiate()
		container.add_child(art)
		art.position = p

func _footing(p: Vector3,s: Vector3,datum: float,finish: Color) -> void:
	if datum < p.y:
		_box(Vector3(p.x,(p.y+datum)*.5,p.z),Vector3(s.x,p.y-datum,s.z),finish)

func _canvas_tent(row: Dictionary) -> void:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var canvas := Color(str(row.color))
	var shadow := canvas.darkened(.28)
	var rope := Color("6e624b")
	var base := float(row.get("foundation_bottom_m",p.y-.23))
	_footing(p,s,base,Color("827762"))
	var e := s.x*.5
	var a := s.z*.5
	var y := s.y*.34
	var ridge := s.y
	var lo := p+Vector3(-e,y,-a)
	var hi := p+Vector3(e,y,-a)
	var ridge_b := p+Vector3(0,ridge,-a)
	var lf := p+Vector3(-e,y,a)
	var rf := p+Vector3(e,y,a)
	var ridge_f := p+Vector3(0,ridge,a)
	_quad(lo,lf,ridge_f,ridge_b,canvas.lightened(.06))
	_quad(ridge_b,ridge_f,rf,hi,canvas)
	_quad(p+Vector3(-e,0,-a),p+Vector3(-e,0,a),lf,lo,shadow)
	_quad(hi,rf,p+Vector3(e,0,a),p+Vector3(e,0,-a),canvas.darkened(.14))
	_tri(lo,ridge_b,hi,shadow)
	_quad(lo,hi,p+Vector3(e,0,-a),p+Vector3(-e,0,-a),shadow)
	_tri(lf,rf,ridge_f,canvas.lightened(.04))
	_quad(lf,p+Vector3(-e,0,a),p+Vector3(e,0,a),rf,canvas.darkened(.16))
	# Separate dark flap and crease lines at the sight-facing entrance.
	_tri(p+Vector3(0,s.y*.83,a+.052),p+Vector3(-s.x*.136,.04,a+.052),p+Vector3(s.x*.147,.04,a+.052),shadow.darkened(.56))
	_rod(p+Vector3(0,s.y*.85,a+.07),p+Vector3(-s.x*.139,.06,a+.075),.048,canvas.lightened(.15))
	_rod(p+Vector3(0,s.y*.85,a+.07),p+Vector3(s.x*.151,.06,a+.075),.044,canvas.lightened(.13))
	for z: float in [-a*.82,-a*.24,a*.33,a*.86]:
		for sign_x: float in [-1.,1.]:
			var u := p+Vector3(sign_x*e,y+.05,z)
			var v := p+Vector3(sign_x*(e+1.34),.12,z*1.11)
			_rod(u,v,.028,rope)
			_box(v+Vector3.UP*.056,Vector3(.08,.17,.08),rope.darkened(.14))
			_rod(u,p+Vector3(0,ridge+.047,z),.019,canvas.lightened(.19))
	_rod(ridge_b+Vector3.UP*.042,ridge_f+Vector3.UP*.042,.037,canvas.lightened(.20))

func _rod(a: Vector3,b: Vector3,r: float,color_value: Color) -> void:
	var f := (b-a).normalized()
	var j := f.cross(Vector3.UP)
	if j.length_squared()<.001:
		j = f.cross(Vector3.RIGHT)
	j=j.normalized()*r
	var k := f.cross(j).normalized()*r
	for sides: Array in [[j,k],[k,-j],[-j,-k],[-k,j]]:
		var l: Vector3=sides[0]
		var m: Vector3=sides[1]
		_quad(a+l,b+l,b+m,a+m,color_value)

func _camp_house(row: Dictionary,two_storey: bool) -> void:
	super._object(row)
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var frame := Color("6e6655")
	var glass := Color("485653")
	var front := s.z*.505
	_box(p+Vector3(-s.x*.27,1.22,front),Vector3(1.65,2.34,.19),frame.darkened(.20))
	_box(p+Vector3(-s.x*.27,2.62,front+.57),Vector3(3.22,.16,1.44),Color("a1957f"))
	var rows: Array = [1.80,4.38] if two_storey else [1.83]
	for y: float in rows:
		for x: float in [-s.x*.03,s.x*.21,s.x*.39]:
			_box(p+Vector3(x,y,front),Vector3(1.44,1.12,.14),frame)
			_box(p+Vector3(x,y,front+.083),Vector3(1.19,.91,.08),glass)
			_box(p+Vector3(x,y,front+.132),Vector3(.074,.92,.036),Color("cec5a9"))
	for sign_x: float in [-1.,1.]:
		for z: float in [-s.z*.21,s.z*.21]:
			for y: float in rows:
				_box(p+Vector3(sign_x*s.x*.503,y,z),Vector3(.16,1.06,1.42),frame)
				_box(p+Vector3(sign_x*s.x*.513,y,z),Vector3(.11,.82,1.17),glass)
				_box(p+Vector3(sign_x*s.x*.517,y,z),Vector3(.11,.84,.077),Color("b6ac91"))
	for y: float in range(1,floori(s.y)-1):
		_box(p+Vector3(0,y,-front),Vector3(s.x*.96,.055,.09),frame.lightened(.21))

func _timber_hall(row: Dictionary) -> void:
	var p := SimData.vec3(row.position_m)
	var s := SimData.vec3(row.size_m)
	var wood := Color(str(row.color))
	var timber := Color("5e4939")
	var infill := Color("e0d1aa").darkened(.06*sin(p.x))
	var tile := Color("647271").lerp(Color("727367"),.5+sin(p.x)*.5)
	_footing(p,s,float(row.get("foundation_bottom_m",p.y-.26)),Color("929286"))
	_box(p+Vector3.UP*.48,Vector3(s.x*1.09,.70,s.z*1.11),Color("a9a394"))
	_box(p+Vector3(0,(s.y+.72)*.5,0),Vector3(s.x*.94,s.y-.72,s.z*.94),infill)
	for y: float in [1.08,s.y*.57,s.y*.90]:
		for dz: float in [-s.z*.478,s.z*.478]:
			_box(p+Vector3(0,y,dz),Vector3(s.x*.96,.24,.13),timber)
		for dx: float in [-s.x*.478,s.x*.478]:
			_box(p+Vector3(dx,y,0),Vector3(.14,.24,s.z*.96),timber)
	# Front veranda, exposed columns, transoms and shuttered screen bays.
	var veranda := s.z*.56
	_box(p+Vector3(0,.73,veranda),Vector3(s.x*1.02,.30,s.z*.23),wood.darkened(.31))
	for i: int in 9:
		var fx := (float(i)/8.0-.5)*s.x*.94
		for dz: float in [veranda+s.z*.069,-s.z*.48]:
			_box(p+Vector3(fx,s.y*.47,dz),Vector3(.29,s.y*.87,.31),timber)
		if i<8:
			var cell := fx+s.x*.058
			_box(p+Vector3(cell,s.y*.50,s.z*.479),Vector3(s.x*.096,s.y*.48,.16),wood)
			for lattice: float in [-1.,0.,1.]:
				_box(p+Vector3(cell+lattice*s.x*.022,s.y*.50,s.z*.495),Vector3(.088,s.y*.40,.09),timber.lightened(.15))
			_box(p+Vector3(cell,s.y*.57,s.z*.495),Vector3(s.x*.098,.10,.11),timber)
	var riser := .18
	for index: int in 3:
		var top := .12+index*riser
		_box(p+Vector3(0,top,veranda+s.z*.13-index*.36),Vector3(s.x*.34,.26,.48),Color("9c9785"))
	var e := s.x*.56
	var d := s.z*.66
	var crown := s.y+(.22*s.z+.52)
	var eave := s.y-.15
	var prev := Vector2(0,crown)
	for i: int in 7:
		var t := float(i+1)/7.0
		var current := Vector2(d*t,lerpf(eave,crown,pow(1.-t,1.42)))
		for sign_z: float in [-1.,1.]:
			var an := p+Vector3(-e,prev.y,sign_z*prev.x)
			var bn := p+Vector3(e,prev.y,sign_z*prev.x)
			var af := p+Vector3(-e,current.y,sign_z*current.x)
			var bf := p+Vector3(e,current.y,sign_z*current.x)
			_quad(an,bn,bf,af,tile.darkened(.045*(i%3)))
			_rod(af,bf,.045,tile.lightened(.11))
			for dx: float in [-e,e]:
				_tri(p+Vector3(dx,eave,sign_z*d),p+Vector3(dx,current.y,sign_z*current.x),p+Vector3(dx,prev.y,sign_z*prev.x),timber.lightened(.12))
			for run: int in range(-17,18):
				var x := float(run)*e/18.
				_rod(p+Vector3(x,prev.y+.035,sign_z*prev.x),p+Vector3(x,current.y+.035,sign_z*current.x),.026,tile.lightened(.09))
		prev = current
	_rod(p+Vector3(-e-.24,crown+.13,0),p+Vector3(e+.24,crown+.13,0),.18,tile.darkened(.37))
	for side: float in [-1.,1.]:
		var top := p+Vector3(side*(e+.32),crown+.22,0)
		_box(top,Vector3(.56,.23,.37),tile.darkened(.26))
		_box(p+Vector3(0,eave-.08,side*d),Vector3(e*2.,.22,.24),timber)

func _small_courts() -> void:
	var pebble := Color("a19780")
	var earthen := Color("9b8b70")
	_grade_rect(Vector2(351,328),Vector2(43,35),earthen)
	_grade_rect(Vector2(392,326),Vector2(42,37),earthen.darkened(.075))
	_grade_rect(Vector2(856,498),Vector2(52,26),pebble)
	for where: Vector2 in [Vector2(824,491),Vector2(878,493),Vector2(855,516),Vector2(409,353)]:
		var p := Vector3(where.x,0,where.y)
		p.y=TerrainQueries.height_data(terrain,p)
		_tree(p,6.2,Color("4e6843"),where.x)
	for i: int in 4:
		var x := 382.+i*2.1
		var z := 342.5
		var y := TerrainQueries.height_data(terrain,Vector3(x,0,z))
		_crate(Vector3(x,y+.87,z),1.45,Color("9d835c"))
	for x: float in [830.,841.,867.,878.]:
		var p := Vector3(x,0,507.5)
		p.y=TerrainQueries.height_data(terrain,p)
		_box(p+Vector3.UP*.17,Vector3(2.1,.43,2.0),Color("8a8c77"))
		_box(p+Vector3.UP*.45,Vector3(.26,.83,.25),Color("766d55"))
		_box(p+Vector3.UP*.87,Vector3(.46,.19,.42),Color("877b61"))

func _grade_rect(at: Vector2,s: Vector2,color_value: Color) -> void:
	for u: int in 8:
		for v: int in 6:
			var a:=at+s*Vector2(float(u)/8.-.5,float(v)/6.-.5)
			var b:=a+Vector2(s.x/8.,s.y/6.)
			var points: Array[Vector3] = [Vector3(a.x,0,a.y),Vector3(b.x,0,a.y),Vector3(b.x,0,b.y),Vector3(a.x,0,b.y)]
			for i: int in 4:
				points[i].y = TerrainQueries.height_data(terrain,points[i])+.15
			_quad(points[0],points[1],points[2],points[3],color_value.darkened(.035*sin(u*4.+v*2.)))

# Sample cuts against each exact terrain triangle; slab edges follow changes
# in grade without floating over the ground or paving the water around the port.
func _build_concrete_yards() -> void:
	_surface_start()
	var counts := {}
	for row: Dictionary in terrain.source.get("concrete_yards",[]):
		var outline := PackedVector2Array()
		var bounds := Rect2(Vector2(row.points_xz_m[0][0],row.points_xz_m[0][1]),Vector2.ZERO)
		for at: Array in row.points_xz_m:
			var point := Vector2(at[0],at[1])
			outline.append(point)
			bounds = bounds.expand(point)
		var begin := _triangles
		var panel := Vector2(row.panel_m[0],row.panel_m[1])
		var columns := ceili(bounds.size.x/panel.x)
		var rows := ceili(bounds.size.y/panel.y)
		for tri: Dictionary in terrain.triangles:
			var a: Vector3 = tri.a
			var b: Vector3 = tri.b
			var c: Vector3 = tri.c
			var footprint := PackedVector2Array([Vector2(a.x,a.z),Vector2(b.x,b.z),Vector2(c.x,c.z)])
			var footprint_bounds := Rect2(footprint[0],Vector2.ZERO).expand(footprint[1]).expand(footprint[2])
			if tri.island_id != "qingjia_main" or not bounds.intersects(footprint_bounds):
				continue
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(outline,footprint):
				var cuts: Array[PackedVector2Array] = [piece]
				if str(row.id).begins_with("south_"):
					cuts = Geometry2D.clip_polygons(piece,waterfront_outline)
				for visible_panel: PackedVector2Array in cuts:
					var normal: Vector3 = tri.normal
					_paved_face(visible_panel,a,normal,.075,Color(row.edge))
					var cell := Rect2(visible_panel[0],Vector2.ZERO)
					for at: Vector2 in visible_panel:
						cell = cell.expand(at)
					var low := (cell.position-bounds.position)/panel
					var high := (cell.end-bounds.position)/panel
					for x: int in range(maxi(0,floori(low.x)),mini(columns,ceili(high.x))):
						for z: int in range(maxi(0,floori(low.y)),mini(rows,ceili(high.y))):
							# The base shows through narrow expansion joints.
							var origin := bounds.position+Vector2(x,z)*panel+Vector2.ONE*.065
							var end := origin+panel-Vector2.ONE*.13
							var form := PackedVector2Array([origin,Vector2(end.x,origin.y),end,Vector2(origin.x,end.y)])
							var salt := .5+.5*sin(float(x)*12.9898+float(z)*78.233)
							var shade := Color(row.tint).darkened(salt*.085)
							for clipped: PackedVector2Array in Geometry2D.intersect_polygons(visible_panel,form):
								_paved_face(clipped,a,normal,.096,shade)
		counts[row.id] = _triangles-begin
	# Joint detail on the pre-existing, flat parking apron. It stays below
	# the existing parking marks at 16.28 m and does not touch the taxiway.
	var apron: Dictionary = terrain.source.features.apron
	var p := SimData.vec3(apron.position_m)
	var s := SimData.vec3(apron.size_m)
	var joint := Color("777b70")
	var top := p.y+.07+s.y*.5+.012
	for i: int in range(1,18):
		var x := p.x-s.x*.5+s.x*float(i)/18.
		_box(Vector3(x,top,p.z),Vector3(.11,.012,s.z-.1),joint)
	for i: int in range(1,7):
		var z := p.z-s.z*.5+s.z*float(i)/7.
		_box(Vector3(p.x,top+.003,z),Vector3(s.x-.1,.011,.12),joint)
	_surface_finish("QJ04_ConcreteYards",false)
	statistics["concrete_yards"] = counts

func _paved_face(poly: PackedVector2Array, a: Vector3, normal: Vector3, lift: float, tint: Color) -> void:
	var indices := Geometry2D.triangulate_polygon(poly)
	var face: Array[Vector3] = []
	for p: Vector2 in poly:
		var y := a.y-(normal.x*(p.x-a.x)+normal.z*(p.y-a.z))/normal.y
		face.append(Vector3(p.x,y+lift,p.y))
	for i: int in range(0,indices.size(),3):
		_tri(face[indices[i]],face[indices[i+1]],face[indices[i+2]],tint)
