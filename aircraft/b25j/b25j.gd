extends Node3D
const PALETTE := preload("res://scripts/presentation/models/national_paint.gd")
## AV04 B-25J-1-NC, representative early glazed bomber / 1944-07.
## Pure snapshot model. Geometric datum is not a measured historical CG.
const G: Script = preload("res://aircraft/b25j/geometry.gd")
const LENGTH_M: float = 16.30045 # 53 ft 5.75 in, excluding armament
const SPAN_M: float = 20.5994 # 67 ft 7 in
const PROP_RADIUS_M: float = 1.91 # photo estimate; full swept disc must be checked
const ENGINE_CENTER_M: Vector3 = Vector3(3.12,0.12,-2.80)
const MAIN_WHEEL_CENTER_M: Vector3 = Vector3(3.12,-1.65,0.30)
const MAIN_WHEEL_RADIUS_M: float = 0.52
const NOSE_WHEEL_CENTER_M: Vector3 = Vector3(0,-1.85,-5.85)
const NOSE_WHEEL_RADIUS_M: float = 0.35
const BAY_START_M: float = -2.70
const BAY_END_M: float = 0.15
const CUT: Vector4 = Vector4(BAY_START_M,BAY_END_M,PI*0.75,PI*1.25)
# [z, centre_y, half_width, upper_radius, lower_radius]; new AV04 reconstruction.
const BODY: Array = [
	[-5.65,0.0,0.88,1.03,0.94],[-4.60,0.0,0.91,1.08,1.04],[-3.40,0.0,0.92,1.10,1.08],
	[-2.70,0.0,0.92,1.10,1.08],[-1.00,0.0,0.91,1.09,1.07],[0.15,0.0,0.89,1.07,1.04],
	[1.80,0.02,0.81,1.00,0.96],[3.20,0.04,0.71,0.88,0.82],[4.70,0.07,0.59,0.73,0.67],
	[5.65,0.10,0.49,0.62,0.54],[6.65,0.12,0.40,0.51,0.45],[7.30,0.13,0.35,0.44,0.39],
	[7.85,0.13,0.29,0.32,0.30],[8.150225,0.13,0.14,0.16,0.16]]
const NOSE: Array = [
	[-8.150225,0.04,0.10,0.10,0.10],[-8.09,0.04,0.26,0.27,0.25],[-8.00,0.04,0.37,0.40,0.36],
	[-7.85,0.04,0.47,0.53,0.46],[-7.64,0.04,0.55,0.62,0.55],[-7.39,0.036,0.62,0.71,0.63],
	[-7.08,0.030,0.70,0.80,0.72],[-6.75,0.023,0.76,0.88,0.80],[-6.41,0.015,0.80,0.94,0.85],
	[-6.06,0.007,0.84,0.99,0.90],[-5.65,0.0,0.88,1.03,0.94]]
const WING: Array = [
	[0,-2.60,4.45,0.12,0.16],[1.0,-2.59,4.42,0.14,0.16],[3.12,-2.40,4.00,0.40,0.14],
	[4.10,-2.22,3.77,0.37,0.13],[7.20,-1.48,3.00,0.25,0.115],[9.10,-1.04,2.57,0.19,0.105],
	[9.63,-0.90,2.35,0.17,0.10],[9.88,-0.76,2.13,0.16,0.095],[10.07,-0.56,1.79,0.15,0.085],
	[10.21,-0.32,1.36,0.15,0.07],[10.28,-0.10,0.91,0.15,0.052],[10.2997,0.14,0.43,0.15,0.048]]
const H_TAIL: Array = [[0,5.70,2.12,0.50,0.10],[0.55,5.70,2.12,0.50,0.10],[3.30,5.85,1.90,0.53,0.09],[3.86,5.99,1.66,0.54,0.09],[4.03,6.19,1.23,0.54,0.09]]
const NACELLE: Array = [
	[-1.56,0.0,0.72,0.72,0.72],[-1.50,0.0,0.81,0.81,0.81],[-1.39,0.0,0.86,0.86,0.86],
	[-1.24,0.0,0.88,0.88,0.88],[-0.98,0.0,0.89,0.88,0.89],[-0.68,0.0,0.87,0.84,0.91],
	[-0.38,0.0,0.86,0.78,0.94],[0.10,0.01,0.81,0.74,0.97],[0.65,0.03,0.77,0.64,1.00],
	[1.20,0.04,0.73,0.54,1.03],[2.30,0.09,0.64,0.40,0.92],[2.80,0.12,0.58,0.34,0.81],
	[3.48,0.14,0.48,0.27,0.66],[3.95,0.16,0.39,0.22,0.49],[4.56,0.19,0.24,0.15,0.31],
	[4.91,0.19,0.14,0.10,0.17],[5.24,0.20,0.025,0.025,0.035]]
# Port and starboard share the same pane geometry. x/y/z per explicit corner,
# independent of the lower bombardier compartment.
const COCKPIT_FRONT_CENTER_LO := Vector3(0.0,1.041,-5.56)
const COCKPIT_FRONT_CENTER_HI := Vector3(0.0,1.493,-4.98)
const COCKPIT_WINDSHIELD_LO := Vector3(0.46,0.951,-5.48)
const COCKPIT_WINDSHIELD_HI := Vector3(0.443,1.474,-4.96)
const COCKPIT_CORNER_LO := Vector3(0.701,0.681,-5.28)
const COCKPIT_CORNER_HI := Vector3(0.648,1.430,-4.81)
const COCKPIT_SIDE_DIV_LO := Vector3(0.737,0.67,-4.56)
const COCKPIT_SIDE_DIV_HI := Vector3(0.685,1.433,-4.48)
const COCKPIT_SIDE_AFT_LO := Vector3(0.719,0.681,-3.89)
const COCKPIT_SIDE_AFT_HI := Vector3(0.654,1.387,-3.93)
const TAIL_HOOD: Array = [[6.65,0.45,0.25,0.19,0],[7.06,0.45,0.37,0.59,0],[7.55,0.45,0.36,0.57,0],[8.00,0.35,0.26,0.19,0],[8.11,0.30,0.16,0.08,0]]
const GUN_SPECS: Dictionary = {
	"nose_flexible":{"at":Vector3(0,0.07,-7.91),"forward":Vector3.FORWARD,"limits":Vector4(-22,22,-25,25),"barrels":1,"length":0.59},
	"nose_fixed":{"at":Vector3(0.55,0.03,-7.32),"forward":Vector3.FORWARD,"limits":Vector4(0,0,0,0),"barrels":1,"length":1.05},
	"cheek_left_upper":{"at":Vector3(-1.05,-0.04,-4.49),"forward":Vector3.FORWARD,"limits":Vector4(0,0,0,0),"barrels":1,"length":1.12},
	"cheek_left_lower":{"at":Vector3(-1.05,-0.46,-4.49),"forward":Vector3.FORWARD,"limits":Vector4(0,0,0,0),"barrels":1,"length":1.12},
	"cheek_right_upper":{"at":Vector3(1.05,-0.04,-4.49),"forward":Vector3.FORWARD,"limits":Vector4(0,0,0,0),"barrels":1,"length":1.12},
	"cheek_right_lower":{"at":Vector3(1.05,-0.46,-4.49),"forward":Vector3.FORWARD,"limits":Vector4(0,0,0,0),"barrels":1,"length":1.12},
	"dorsal":{"at":Vector3(0,1.42,-2.76),"forward":Vector3.FORWARD,"limits":Vector4(-180,180,10,80),"barrels":2,"length":1.18},
	"waist_left":{"at":Vector3(-0.81,0.25,2.11),"forward":Vector3(-1,0,0.24),"limits":Vector4(-30,30,-30,40),"barrels":1,"length":0.73},
	"waist_right":{"at":Vector3(0.81,0.25,2.60),"forward":Vector3(1,0,0.24),"limits":Vector4(-30,30,-30,40),"barrels":1,"length":0.73},
	"tail":{"at":Vector3(0,0.15,8.03),"forward":Vector3.BACK,"limits":Vector4(-25,25,-25,35),"barrels":2,"length":0.94}}
var damage_modules: Dictionary = {}
var markers: Dictionary = {}
var surfaces: Dictionary = {}
var propellers: Dictionary = {}
var gear_axes: Dictionary = {}
var gear_covers: Array[Node3D] = []
var guns: Dictionary = {}
var materials: Dictionary = {}
var fixed_groups: Array[Node3D] = []
var bomb_visuals: Array[Node3D] = []
var bay_doors: Dictionary = {}
var raw_mesh_count: int = 0
var state: Dictionary = {"gear":1.0,"flap":0.0,"bay_door":0.0,"payload_mode":"bombs_6x500","propeller_left_rad":0.0,"propeller_right_rad":0.0}

func _ready() -> void:
	for row: Array in [["top",PALETTE.US.top.to_html(false)],["bottom",PALETTE.US.underside.to_html(false)],["glass","31444c"],["frame",PALETTE.US.frame.to_html(false)],["dark","222827"],["steel","8d9698"],["tyre","262a2b"],["yellow","d0ae43"],["bomb","5c6250"],["blue","263e51"],["white","deded2"]]:
		materials[row[0]]=G.material(Color(row[1]),0.2 if row[0]=="steel" else 0.0)
	materials.skin = G.material(Color.WHITE)
	materials.skin.vertex_color_use_as_albedo = true
	materials.skin.vertex_color_is_srgb = true
	var glazing: StandardMaterial3D=G.material(Color("415960"),0.0)
	glazing.roughness=0.27
	materials.clear=glazing
	var tail_glazing: StandardMaterial3D = glazing.duplicate() as StandardMaterial3D
	tail_glazing.albedo_color = Color("50676c")
	materials["tail_glazing"] = tail_glazing
	materials.glass.roughness=0.23
	materials["seam"]=G.material(PALETTE.US.frame)
	materials["cowl"]=G.material(PALETTE.US.top,0.12)
	for id: String in ["center","left_wing","right_wing","tail"]:damage_modules[id]=G.group(self,id.to_pascal_case())
	for id: String in ["left","right"]:
		damage_modules["engine_"+id]=G.group(damage_modules[id+"_wing"],"Engine"+id.to_pascal_case(),ENGINE_CENTER_M*Vector3(-1 if id=="left" else 1,1,1))
	for id: String in damage_modules:damage_modules[id].set_meta("damage_part_id",id)
	_build_body();_build_wings();_build_tail();_build_glazing();_build_engines();_build_gear();_build_bay();_build_guns()
	mark(damage_modules.center,"FLIGHT_DATUM",Vector3.ZERO,"immutable geometric datum; NOT measured CG")
	mark(damage_modules.tail,"DAMAGE_TAIL_CUT",Vector3(0,0.1,5.65),"tail assembly includes fins, rudders, elevators and tail guns")
	raw_mesh_count=G.meshes(self,false).size()
	for host: Node3D in fixed_groups:G.merge_fixed(host)
	apply_visual_state({})
	set_meta("configuration","B-25J-1-NC representative early glazed bomber / 1944-07; land based, no hook/fold/torpedo/rockets")

func fixed(host: Node3D,id: String="FixedSkin") -> Node3D:
	var node: Node3D=G.group(host,id);fixed_groups.append(node);return node

func mark(host: Node3D,id: String,at: Vector3,source: String,forward: Vector3=Vector3.FORWARD) -> Marker3D:
	var node: Marker3D=Marker3D.new();node.name=id;node.position=at
	if not forward.is_equal_approx(Vector3.FORWARD):node.basis=Basis.looking_at(forward.normalized(),Vector3.UP)
	node.set_meta("source_status",source);host.add_child(node);markers[id]=node;return node

func _build_body() -> void:
	var skin: Node3D=fixed(damage_modules.center)
	G.part(skin,"Fuselage",G.loft(BODY,-5.65,5.65,materials.top.albedo_color,materials.bottom.albedo_color,CUT),materials.skin)
	G.part(fixed(damage_modules.tail),"TailFuselage",G.loft(BODY,5.65,8.150225,materials.top.albedo_color,materials.bottom.albedo_color),materials.skin)
	for side: float in [-1.0,1.0]:
		for y: float in [-0.04,-0.46]:
			G.sphere(skin,"CheekFairing",Vector3(0.29,0.16,0.75),Vector3(side*0.90,y,-4.18),materials.top)
		# Waist window panels follow the narrowing shell; no floating bubbles.
		var z: float=2.11 if side<0 else 2.60
		var shell: Array=G.sample(BODY,z)
		var window: MeshInstance3D=G.box(skin,"WaistGlazing",Vector3(0.025,0.65,0.71),Vector3(side*(shell[2]-0.025),0.25,z),materials.glass)
		window.rotation.z=-side*0.13
		for dz: float in [-0.37,0.37]:G.rod(skin,"WaistFrame",Vector3(side*shell[2],-0.07,z+dz),Vector3(side*(shell[2]-0.06),0.59,z+dz),0.023,materials.frame)
		_fuselage_insignia(skin,side)
		# Shell-conforming fine panels rather than parallel extruded decorations.
		for section: float in [-3.55,-2.19,0.48,3.64,5.10]:
			for portion: int in range(7):
				var angle: float=lerpf(PI*0.18,PI*0.53,portion/7.0)*side
				var next: float=lerpf(PI*0.18,PI*0.53,(portion+1)/7.0)*side
				var a: Vector3=G.shell_point(BODY,section,angle)
				var b: Vector3=G.shell_point(BODY,section,next)
				var n: Vector3=Vector3(sin((angle+next)*0.5),cos((angle+next)*0.5),0)
				G.box(skin,"SheetJoint",Vector3(0.014,0.014,a.distance_to(b)),(a+b)*0.5+n*0.007,materials.seam).basis=Basis.looking_at((b-a).normalized(),Vector3.RIGHT)

func _build_wings() -> void:
	for side: float in [-1.0,1.0]:
		var id: String="left" if side<0 else "right"
		var host: Node3D=damage_modules[id+"_wing"];var skin: Node3D=fixed(host)
		G.part(skin,"WingLeading",G.wing(WING,side,0.65,10.2997,0,0.73,Vector3.ZERO,materials.top.albedo_color,materials.bottom.albedo_color),materials.skin)
		for row: Array in [["flap_inner",0.88,2.45],["flap_outer",3.84,5.90],["aileron",5.90,10.2997]]:
			var pivot: Vector3=G.wing_point(WING,row[1],0.73,true);pivot.x*=side
			var axis: Node3D=G.group(host,row[0].to_pascal_case(),pivot)
			G.part(axis,"Surface",G.wing(WING,side,row[1],row[2],0.73,1,pivot,materials.top.albedo_color,materials.bottom.albedo_color),materials.skin)
			surfaces[row[0]+"_"+id]=axis
			mark(axis,(row[0]+"_"+id+"_HINGE").to_upper(),Vector3.ZERO,"photo-estimated finite +X control hinge; no aerodynamic authority")
		# Nacelle interrupts flap, but a fixed strip closes the wing behind its host.
		G.part(skin,"NacelleTrailingWing",G.wing(WING,side,2.45,3.84,0.73,1,Vector3.ZERO,materials.top.albedo_color,materials.bottom.albedo_color),materials.skin)
		G.part(skin,"RootTrailingWing",G.wing(WING,side,0.65,0.88,0.73,1,Vector3.ZERO,materials.top.albedo_color,materials.bottom.albedo_color),materials.skin)
		mark(host,"DAMAGE_WING_"+id.to_upper()+"_CUT",Vector3(side*0.65,0.14,-0.6),"whole wing carries its engine, propeller and main landing gear")
		if side<0:_wing_insignia(skin,side,true)
		else:_wing_insignia(skin,side,false)
		_wing_skin_details(skin,side)

func _build_tail() -> void:
	var host: Node3D=damage_modules.tail;var skin: Node3D=fixed(host,"Empennage")
	for side: float in [-1.0,1.0]:
		var id: String="left" if side<0 else "right"
		G.part(skin,"Stabilizer",G.wing(H_TAIL,side,0,3.85,0,0.70,Vector3.ZERO,materials.top.albedo_color,materials.bottom.albedo_color),materials.skin)
		var pivot: Vector3=G.wing_point(H_TAIL,0.5,0.70,true);pivot.x*=side
		var elevator: Node3D=G.group(host,"Elevator"+id.to_pascal_case(),pivot)
		G.part(elevator,"Skin",G.wing(H_TAIL,side,0.5,3.85,0.70,1,pivot,materials.top.albedo_color,materials.bottom.albedo_color),materials.skin)
		surfaces["elevator_"+id]=elevator
		mark(elevator,"ELEVATOR_"+id.to_upper()+"_HINGE",Vector3.ZERO,"photo-estimated +X finite hinge")
		var fin: Node3D=G.group(skin,"Fin"+id.to_pascal_case(),Vector3(side*3.82,0,0))
		# Rounded leading edges and a smooth aft fin edge; the fixed airfoil and moving
		# rudder use a common seam at z=7.44 and remain separate render meshes.
		var outline: PackedVector2Array=PackedVector2Array([Vector2(-0.44,5.82),Vector2(-0.57,5.99),Vector2(-0.64,6.22),
			Vector2(-0.65,7.22),Vector2(-0.61,7.44),Vector2(2.70,7.44),Vector2(2.78,7.25),Vector2(2.81,7.03),
			Vector2(2.80,6.79),Vector2(2.72,6.51),Vector2(2.60,6.24),Vector2(2.43,6.09),Vector2(2.21,5.99),Vector2(0.05,5.70)])
		G.part(fin,"FinSkin",_tapered_fin_shell(outline,0.135,Vector3.ZERO),materials.top)
		var rudder_pivot: Vector3=Vector3(side*3.82,0.45,7.44)
		var rudder: Node3D=G.group(host,"Rudder"+id.to_pascal_case(),rudder_pivot)
		var rudder_shape: PackedVector2Array=PackedVector2Array([Vector2(-0.61,7.44),Vector2(-0.55,7.70),Vector2(-0.43,7.91),
			Vector2(-0.23,8.00),Vector2(2.29,8.00),Vector2(2.45,7.91),Vector2(2.58,7.72),Vector2(2.70,7.44)])
		G.part(rudder,"RudderSkin",_tapered_fin_shell(rudder_shape,0.085,Vector3(0,0.45,7.44)),materials.top)
		surfaces["rudder_"+id]=rudder
		mark(rudder,"RUDDER_"+id.to_upper()+"_HINGE",Vector3.ZERO,"photo-estimated local +Y hinge; no common centre fin")

func _tapered_fin_shell(outline: PackedVector2Array, thickness: float, pivot: Vector3) -> ArrayMesh:
	var st: SurfaceTool=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(0)
	var center: Vector2=Vector2.ZERO
	for point: Vector2 in outline: center+=point
	center/=outline.size()
	for j: int in range(outline.size()):
		var a: Vector2=outline[j];var b: Vector2=outline[(j+1)%outline.size()]
		var pa: Vector3=Vector3(0,a.x,a.y)-pivot
		var pb: Vector3=Vector3(0,b.x,b.y)-pivot
		for side: float in [-1.0,1.0]:
			var inner_a: Vector2=a.lerp(center,0.24)
			var inner_b: Vector2=b.lerp(center,0.24)
			var va: Vector3=Vector3(side*thickness*0.82,inner_a.x,inner_a.y)-pivot
			var vb: Vector3=Vector3(side*thickness*0.82,inner_b.x,inner_b.y)-pivot
			G.quad(st,pa,pb,vb,va,Vector3(side,0,0))
			G.triangle(st,va,vb,Vector3(side*thickness,center.x,center.y)-pivot,Vector3(side,0,0))
	return G.finish(st)

func _cockpit_side(corner: Vector3, side: float) -> Vector3:
	return Vector3(corner.x*side,corner.y,corner.z)

func _cockpit_rim(st: SurfaceTool, a: Vector3, b: Vector3, ref: Vector3, width: float) -> void:
	var along: Vector3 = (b-a).normalized()
	var across: Vector3 = ref.cross(along).normalized()*width*0.5
	var rise: Vector3 = ref.normalized()*0.005
	G.quad(st,a+across+rise,b+across+rise,b-across+rise,a-across+rise,ref)

func _cockpit_shell_projection(point: Vector3) -> Vector3:
	var section: Array = G.sample(BODY,point.z)
	var ratio: float = point.x/float(section[2])
	var y: float = float(section[1])+float(section[3])*sqrt(maxf(0.0,1.0-ratio*ratio))
	return Vector3(point.x,minf(y-.024,point.y-.025),point.z)

func _cockpit_sill(st: SurfaceTool, a: Vector3, b: Vector3, normal: Vector3) -> void:
	# Follow the convex fuselage rather than bridging an unsupported straight lip.
	for i: int in range(6):
		var p: Vector3 = a.lerp(b,float(i)/6.0)
		var q: Vector3 = a.lerp(b,float(i+1)/6.0)
		G.quad(st,p,q,_cockpit_shell_projection(q),_cockpit_shell_projection(p),normal)

func _build_flight_deck_canopy(host: Node3D) -> void:
	var roof := SurfaceTool.new(); roof.begin(Mesh.PRIMITIVE_TRIANGLES); roof.set_smooth_group(0)
	var glass := SurfaceTool.new(); glass.begin(Mesh.PRIMITIVE_TRIANGLES)
	var frames := SurfaceTool.new(); frames.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win: StandardMaterial3D = G.material(Color("50646a"),0.0)
	win.roughness = 0.28
	for side: float in [-1.0,1.0]:
		var front_normal := Vector3(side*0.06,0.46,-0.89)
		var quarter_normal := Vector3(side*0.61,0.31,-0.69)
		var side_normal := Vector3(side,0.16,0)
		var w0: Vector3 = _cockpit_side(COCKPIT_WINDSHIELD_LO,side)
		var w1: Vector3 = _cockpit_side(COCKPIT_WINDSHIELD_HI,side)
		var c0: Vector3 = _cockpit_side(COCKPIT_CORNER_LO,side)
		var c1: Vector3 = _cockpit_side(COCKPIT_CORNER_HI,side)
		var d0: Vector3 = _cockpit_side(COCKPIT_SIDE_DIV_LO,side)
		var d1: Vector3 = _cockpit_side(COCKPIT_SIDE_DIV_HI,side)
		var a0: Vector3 = _cockpit_side(COCKPIT_SIDE_AFT_LO,side)
		var a1: Vector3 = _cockpit_side(COCKPIT_SIDE_AFT_HI,side)
		G.quad(glass,COCKPIT_FRONT_CENTER_LO,w0,w1,COCKPIT_FRONT_CENTER_HI,front_normal)
		G.quad(glass,w0,c0,c1,w1,quarter_normal)
		G.quad(glass,c0,d0,d1,c1,side_normal)
		G.quad(glass,d0,a0,a1,d1,side_normal)
		_cockpit_sill(roof,COCKPIT_FRONT_CENTER_LO,w0,front_normal)
		_cockpit_sill(roof,w0,c0,quarter_normal)
		_cockpit_sill(roof,c0,d0,side_normal)
		_cockpit_sill(roof,d0,a0,side_normal)
		for row: Array in [[w0,w1,quarter_normal,.025],[c0,c1,side_normal,.040],
			[d0,d1,side_normal,.025],[a0,a1,side_normal,.032],
			[COCKPIT_FRONT_CENTER_LO,w0,front_normal,.040],[COCKPIT_FRONT_CENTER_HI,w1,front_normal,.036],
			[w0,c0,quarter_normal,.032],[w1,c1,quarter_normal,.036],
			[c0,d0,side_normal,.038],[d0,a0,side_normal,.038],
			[c1,d1,side_normal,.034],[d1,a1,side_normal,.034]]:
			_cockpit_rim(frames,row[0],row[1],row[2],row[3])
		# High points run along the crown and turn into the existing fuselage.
		var crown_mid := Vector3(0,1.485,-4.53)
		var crown_aft := Vector3(0,1.443,-3.96)
		var crown_taper := Vector3(0,1.235,-3.43)
		var crown_join: Vector3 = G.shell_point(BODY,-3.03,0.0)
		var shoulder_taper := Vector3(side*.562,1.118,-3.46)
		var skin_join: Vector3 = G.shell_point(BODY,-3.03,side*.53)
		G.triangle(roof,COCKPIT_FRONT_CENTER_HI,w1,c1,Vector3.UP)
		G.quad(roof,COCKPIT_FRONT_CENTER_HI,c1,d1,crown_mid,Vector3.UP)
		G.quad(roof,crown_mid,d1,a1,crown_aft,Vector3.UP)
		G.quad(roof,crown_aft,a1,shoulder_taper,crown_taper,Vector3.UP)
		G.quad(roof,crown_taper,shoulder_taper,skin_join,crown_join,Vector3.UP)
		var side_join: Vector3 = G.shell_point(BODY,-3.44,side*.93)
		G.quad(roof,a0,side_join,shoulder_taper,a1,side_normal)
		G.triangle(roof,side_join,skin_join,shoulder_taper,side_normal)
	_cockpit_rim(frames,COCKPIT_FRONT_CENTER_LO,COCKPIT_FRONT_CENTER_HI,Vector3(0,.46,-.89),.045)
	G.part(host,"CockpitCrownAndDorsalBlend",G.finish(roof),materials.top)
	G.part(host,"CockpitWindshieldAndSideWindows",G.finish(glass),win)
	G.part(host,"CockpitFlushFrames",G.finish(frames),materials.frame)

func _nose_point(z: float,a: float) -> Vector3:
	return G.shell_point(NOSE,z,a)

func _build_glazing() -> void:
	var skin: Node3D=fixed(damage_modules.center,"Glazing")
	var roof: SurfaceTool=SurfaceTool.new();roof.begin(Mesh.PRIMITIVE_TRIANGLES);roof.set_smooth_group(0)
	var glass: SurfaceTool=SurfaceTool.new();glass.begin(Mesh.PRIMITIVE_TRIANGLES);glass.set_smooth_group(0)
	var split: Array[float]=[-8.150225,-8.09,-8.00,-7.85,-7.64,-7.39,-7.08,-6.75,-6.41,-6.06,-5.86,-5.65]
	for j: int in range(split.size()-1):
		for k: int in range(64):
			var a: float=TAU*k/64.0;var b: float=TAU*(k+1)/64.0
			var n: Vector3=Vector3(sin((a+b)*0.5),cos((a+b)*0.5),0)
			var painted: bool=(j>=10) or (j>=3 and n.y<(-0.82 if j<7 else -0.47)) or (j>=8 and n.y>0.52)
			G.quad(roof if painted else glass,_nose_point(split[j],a),_nose_point(split[j+1],a),_nose_point(split[j+1],b),_nose_point(split[j],b),n,materials.bottom.albedo_color if n.y<0.0 else materials.top.albedo_color)
	G.part(skin,"PaintedNoseKeelAndShoulders",G.finish(roof),materials.skin)
	G.part(skin,"BombardierGlazing",G.finish(glass),materials.clear)
	# Opaque shaded panes avoid the detached floor / wireframe artifact at viewer distances.
	# The lower fairing wraps beneath the separate glass nose; no interior geometry is exposed.
	_detail_ellipsoid(skin,"NoseTipSeal",Vector3(0.106,0.103,0.016),Vector3(0,0.04,-8.134225),materials.glass)
	for z: float in [-8.01,-7.52,-6.96,-6.44,-5.88]:
		var arc: float=PI*0.66 if z>-7.45 else PI*0.83
		G.arch(skin,"NoseCrossFrame",NOSE,z,0.029,materials.frame,TAU-arc,TAU+arc)
	for a: float in [0.0,PI*0.28,-PI*0.28,PI*0.58,-PI*0.58]:
		for j: int in range(1,split.size()-1):
			if j>=9 and absf(a)<PI*0.28: continue
			G.rod(skin,"NoseLongitudinalFrame",_nose_point(split[j],a),_nose_point(split[j+1],a),0.018,materials.frame)
	_build_flight_deck_canopy(skin)
	var tail: Node3D=fixed(damage_modules.tail,"TailGlass")
	G.part(tail,"TailGunnerHood",G.loft(TAIL_HOOD,6.65,8.11,Color.WHITE,Color.WHITE,Vector4.ZERO,false),materials["tail_glazing"])
	for z: float in [7.07,7.55,7.99]:G.arch(tail,"TailHoodFrame",TAIL_HOOD,z,0.03,materials.frame,PI*1.5,PI*2.5)
	for side: float in [-1,1]:G.rod(tail,"TailHoodRail",Vector3(side*0.25,0.51,6.70),Vector3(side*0.28,0.45,8.04),0.022,materials.frame)

func _build_engines() -> void:
	for id: String in ["left","right"]:
		var engine: Node3D=damage_modules["engine_"+id];var skin: Node3D=fixed(engine)
		G.part(skin,"Nacelle",G.loft(NACELLE,-1.56,5.24,materials.top.albedo_color,materials.bottom.albedo_color,Vector4.ZERO,false),materials.skin)
		var lip: Array=[[-1.56,0.0,0.72,0.72,0.72],[-1.57,0.0,0.66,0.66,0.66],[-1.53,0.0,0.61,0.61,0.61],[-1.24,0.0,0.60,0.60,0.60]]
		# A recessed visual face behind a rounded lip reads as an opening, not a flat disc.
		lip.reverse()
		G.part(skin,"RoundedInletLip",_cowl_lip(lip),materials.cowl)
		_detail_ellipsoid(skin,"RecessBehindLip",Vector3(0.64,0.64,0.04),Vector3(0,0,-1.24),materials.dark)
		for k: int in range(14):
			var a: float=TAU*k/14.0
			var v: Vector3=Vector3(cos(a),sin(a),0)
			G.box(skin,"RecessDetail",Vector3(0.324,0.084,0.062),v*0.401+Vector3(0,0,-1.284),materials.cowl).rotation.z=a
		G.arch(skin,"CowlingJoint",NACELLE,-0.42,0.026,materials.seam)
		_detail_ellipsoid(skin,"IntakeFairing",Vector3(0.18,0.115,0.35),Vector3(0,0.86,-0.83),materials.top)
		_detail_ellipsoid(skin,"IntakeOpening",Vector3(0.118,0.046,0.022),Vector3(0,0.883,-1.09),materials.dark)
		
		var prop: Node3D=G.group(engine,"Propeller",Vector3(0,0,-1.64));propellers[id]=prop
		G.sphere(prop,"Hub",Vector3(0.17,0.17,0.27),Vector3(0,0,-0.04),materials.steel)
		for i: int in range(3):
			var blade: Node3D=G.group(prop,"Blade%d"%i);blade.rotation.z=TAU*i/3.0
			var shape: PackedVector2Array=PackedVector2Array([Vector2(0.13,-0.07),Vector2(0.65,-0.15),Vector2(1.47,-0.19),Vector2(1.82,-0.13),Vector2(1.91,-0.035),Vector2(1.86,0.08),Vector2(1.48,0.14),Vector2(0.62,0.12),Vector2(0.13,0.05)])
			var panel: MeshInstance3D=G.plate(blade,"BladeSkin",shape,0.036,materials.dark);panel.rotation.y=PI*0.5
			var tip: MeshInstance3D=G.plate(blade,"PaintedTip",PackedVector2Array([Vector2(1.75,-0.15),Vector2(1.82,-0.13),Vector2(1.91,-0.035),Vector2(1.86,0.08),Vector2(1.75,0.10)]),0.039,materials.yellow);tip.rotation.y=PI*0.5
		mark(prop,"PROP_CENTER_"+id.to_upper(),Vector3.ZERO,"full swept radius photo estimate 1.91m")
		mark(engine,"ENGINE_"+id.to_upper()+"_SMOKE",Vector3(0,0.35,0.2),"simulation requested smoke only")
		mark(engine,"ENGINE_"+id.to_upper()+"_CUT",Vector3.ZERO,"engine subhost inherits entire corresponding wing")

func _cowl_lip(rings: Array) -> ArrayMesh:
	var st: SurfaceTool=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(0)
	for j: int in range(rings.size()-1):
		for i: int in range(48):
			var a: float=TAU*i/48.0;var b: float=TAU*(i+1)/48.0
			var u: Array=rings[j];var v: Array=rings[j+1]
			var radial: Vector3=Vector3(sin((a+b)*0.5),cos((a+b)*0.5),0)
			var n: Vector3=-radial if j==0 else Vector3.FORWARD
			G.quad(st,Vector3(u[2]*sin(a),u[2]*cos(a),u[0]),Vector3(v[2]*sin(a),v[2]*cos(a),v[0]),Vector3(v[2]*sin(b),v[2]*cos(b),v[0]),Vector3(u[2]*sin(b),u[2]*cos(b),u[0]),n)
	return G.finish(st)

func _wing_skin_details(host: Node3D,side: float) -> void:
	# Trace selected sheet joins onto the actual curved surface.
	for span: float in [4.38,6.31,8.83]:
		for j: int in range(9):
			var a: Vector3=G.wing_point(WING,span,0.10+0.61*j/9.0,true)
			var b: Vector3=G.wing_point(WING,span,0.10+0.61*(j+1)/9.0,true)
			a.x*=side;b.x*=side
			G.box(host,"WingSheetJoint",Vector3(0.016,0.014,a.distance_to(b)),(a+b)*0.5+Vector3.UP*0.007,materials.seam).basis=Basis.looking_at((b-a).normalized(),Vector3.UP)
	var tip: Vector3=G.wing_point(WING,10.14,0.58,true)
	# Position lights inset just inboard of the measured span limit.
	tip.x*=side
	if not materials.has("nav_port"):
		materials.nav_port=G.material(Color("7b302c"));materials.nav_starboard=G.material(Color("2b5b49"))
	_detail_ellipsoid(host,"NavigationLight",Vector3(0.066,0.034,0.13),tip+Vector3.DOWN*0.012,materials.nav_port if side<0 else materials.nav_starboard)

func _fuselage_insignia(host: Node3D,side: float) -> void:
	var z: float=4.58
	var paint: Node3D=_insignia(host,Vector3(side*0.595,0.10,z),Vector3(side,0,0),0.39)
	paint.basis=Basis(Vector3(0,0,side),Vector3.UP,Vector3(-side,0,0))
	_conform_paint(paint,false,side,true)

func _detail_ellipsoid(host: Node3D,id: String,size: Vector3,at: Vector3,mat: Material) -> void:
	var mesh: SphereMesh=SphereMesh.new()
	mesh.radius=1.0;mesh.height=2.0;mesh.radial_segments=12;mesh.rings=5
	G.part(host,id,mesh,mat,at).scale=size

func _wheel(host: Node3D,id: String,at: Vector3,radius: float,width: float) -> void:
	var profile: Array=[[-width*0.5,0,radius*0.86,radius*0.86,radius*0.86],[-width*0.39,0,radius*0.96,radius*0.96,radius*0.96],[-width*0.19,0,radius,radius,radius],
		[width*0.19,0,radius,radius,radius],[width*0.39,0,radius*0.96,radius*0.96,radius*0.96],[width*0.5,0,radius*0.86,radius*0.86,radius*0.86]]
	var node: MeshInstance3D=G.part(host,id,G.loft(profile,-width*0.5,width*0.5,Color.WHITE,Color.WHITE,Vector4.ZERO,true,24),materials.tyre,at);node.rotation.y=PI*0.5
	var hub: CylinderMesh=CylinderMesh.new();hub.top_radius=radius*0.48;hub.bottom_radius=radius*0.48;hub.height=width+0.018;hub.radial_segments=20
	node=G.part(host,id+"Hub",hub,materials.steel,at);node.rotation.z=PI*0.5
	for side: float in [-1,1]:
		_detail_ellipsoid(host,"HubCap",Vector3(0.038,radius*0.25,radius*0.25),at+Vector3(side*(width*0.5+0.012),0,0),materials.cowl)

func _build_gear() -> void:
	for id: String in ["left","right","nose"]:
		var is_nose: bool=id=="nose";var side: float=-1 if id=="left" else 1
		var host: Node3D=damage_modules.center if is_nose else damage_modules["engine_"+id]
		var body_center: Vector3=NOSE_WHEEL_CENTER_M if is_nose else MAIN_WHEEL_CENTER_M*Vector3(side,1,1)
		var pivot: Vector3=Vector3(0,-0.66,-5.90) if is_nose else Vector3(0,-0.43,2.35)
		var center: Vector3=body_center-(Vector3.ZERO if is_nose else host.position)-pivot
		var axis: Node3D=G.group(host,"Gear"+id.to_pascal_case(),pivot);gear_axes[id]=axis
		G.rod(axis,"Oleo",Vector3.ZERO,center+Vector3(0,0.12,0),0.055 if is_nose else 0.07,materials.steel)
		G.rod(axis,"SimpleBrace",Vector3(0,0,0.52),center*0.5,0.032,materials.steel)
		G.rod(axis,"Fork",center+Vector3(0.15,0.25,0),center+Vector3(0.15,0,0),0.04,materials.steel)
		G.rod(axis,"Axle",center-Vector3(0.16,0,0),center+Vector3(0.16,0,0),0.055,materials.steel)
		var radius: float=NOSE_WHEEL_RADIUS_M if is_nose else MAIN_WHEEL_RADIUS_M
		_wheel(axis,"Tyre",center,radius,0.20 if is_nose else 0.31)
		mark(axis,"WHEEL_"+id.to_upper(),center,"photo-estimated actual wheel cylinder center; circle radius below").set_meta("radius_m",radius)
		mark(axis,"GEAR_"+id.to_upper()+"_HINGE",Vector3.ZERO,"simplified finite aft retraction +X; not precise multi-link mechanics")
		var cover: Node3D=G.group(host,"FlushGearCover"+id);gear_covers.append(cover)
		if is_nose:G.box(cover,"Cover",Vector3(0.39,0.04,1.23),Vector3(0,-0.98,-5.58),materials.bottom)
		else:
			# Keep the nacelle continuous; no detailed well/door sequencing in this model.
			# Actual strut support intersects the nacelle shell. Retracted gear hides inside it.
			pass

func _build_bay() -> void:
	var host: Node3D=damage_modules.center;var skin: Node3D=fixed(host,"BayFixed")
	G.box(skin,"Ceiling",Vector3(1.24,0.05,2.75),Vector3(0,0.41,-1.27),materials.dark)
	for side: float in [-1,1]:
		G.box(skin,"Wall",Vector3(0.05,1.07,2.75),Vector3(side*0.63,-0.25,-1.27),materials.dark)
		G.box(skin,"LadderRack",Vector3(0.06,1.03,0.09),Vector3(side*0.60,-0.24,-1.30),materials.steel)
		var id: String="left" if side<0 else "right"
		var hinge: Vector3=G.shell_point(BODY,-1.27,CUT.w if side<0 else CUT.z)
		var door: Node3D=G.group(host,"BayDoor"+id.to_pascal_case(),hinge);bay_doors[id]=door
		var st: SurfaceTool=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j: int in range(18):
			for i: int in range(8):
				var z: float=lerpf(BAY_START_M,BAY_END_M,j/18.0);var z1: float=lerpf(BAY_START_M,BAY_END_M,(j+1)/18.0)
				var a: float=lerpf(PI,CUT.w,i/8.0) if side<0 else lerpf(CUT.z,PI,i/8.0)
				var b: float=lerpf(PI,CUT.w,(i+1)/8.0) if side<0 else lerpf(CUT.z,PI,(i+1)/8.0)
				G.quad(st,G.shell_point(BODY,z,a)-hinge,G.shell_point(BODY,z1,a)-hinge,G.shell_point(BODY,z1,b)-hinge,G.shell_point(BODY,z,b)-hinge,Vector3.DOWN)
		var mat: StandardMaterial3D=materials.bottom.duplicate();mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		G.part(door,"DoorSkin",G.finish(st),mat)
		mark(door,"BAY_DOOR_"+id.to_upper()+"_HINGE",Vector3.ZERO,"outer longitudinal +Z hinge; simplified outward/down 0-85deg")
	for z: float in [BAY_START_M+0.04,BAY_END_M-0.04]:G.box(skin,"EndBulkhead",Vector3(1.25,1.04,0.06),Vector3(0,-0.24,z),materials.dark)
	# Two vertical ladder racks, three 500-lb stores each. Coordinates are conservative fit estimates.
	# Lower tier indices first; BOMB must clear lower stores before dropping higher tiers.
	for tier: int in range(3):
		for side_index: int in range(2):
			var index: int=tier*2+side_index;var side: float=-1 if side_index==0 else 1
			var at: Vector3=Vector3(side*0.36,-0.77+tier*0.47,-1.26)
			var bomb: Node3D=G.group(host,"AN_M64_%02d"%index,at);bomb_visuals.append(bomb)
			var profile: Array=[[-0.7513,0,0.008,0.008,0.008],[-0.67,0,0.09,0.09,0.09],[-0.50,0,0.178,0.178,0.178],[0.30,0,0.178,0.178,0.178],[0.48,0,0.085,0.085,0.085],[0.62,0,0.04,0.04,0.04]]
			G.part(bomb,"Body",G.loft(profile,-0.7513,0.62,Color.WHITE,Color.WHITE),materials.bomb)
			G.box(bomb,"VerticalFin",Vector3(0.015,0.40,0.39),Vector3(0,0,0.5563),materials.bomb)
			G.box(bomb,"HorizontalFin",Vector3(0.40,0.015,0.39),Vector3(0,0,0.5563),materials.bomb)
			G.rod(skin,"RackArm",Vector3(side*0.60,at.y+0.05,at.z),Vector3(side*0.48,at.y+0.05,at.z),0.022,materials.steel)
			mark(bomb,"BOMB_%02d_RELEASE"%index,Vector3.ZERO,"actual displayed store centre; nominal 500lb AN-M64-class; BOMB owns inventory")
			mark(bomb,"BOMB_%02d_NOSE"%index,Vector3(0,0,-0.7513),"actual nose; -Z forward, fins aft")
			mark(host,"BOMB_%02d_RACK"%index,at+Vector3(side*0.18,0.05,0),"approximate side suspension to ladder rack; not top-hung extra deck")

func _build_guns() -> void:
	for id: String in GUN_SPECS:
		var spec: Dictionary=GUN_SPECS[id]
		var host: Node3D=damage_modules.tail if id=="tail" else damage_modules.center
		var base: Node3D=G.group(host,"Gun"+id.to_pascal_case(),spec.at);base.basis=Basis.looking_at(spec.forward.normalized(),Vector3.UP)
		var yaw: Node3D=G.group(base,"Yaw");var elevation: Node3D=G.group(yaw,"Elevation")
		if id=="dorsal":
			G.rod(base,"TurretBearing",Vector3(0,-0.37,0),Vector3(0,-0.24,0),0.51,materials.frame)
			# Exterior glazing only. The existing dome pivot and all mount data stay in place.
			G.sphere(yaw,"DorsalDome",Vector3(0.52,0.45,0.52),Vector3(0,-0.08,0),materials.clear)
			G.rod(yaw,"DomeTopFrame",Vector3(-0.36,0.20,0),Vector3(0.36,0.20,0),0.022,materials.frame)
		elif id.begins_with("cheek_"):
			G.rod(base,"FixedMount",Vector3(-0.09 if "right" in id else 0.09,0,0.20),Vector3(0,0,0.07),0.06,materials.frame)
		elif id.begins_with("waist_"):G.rod(base,"WindowBearing",Vector3(0,-0.27,0.06),Vector3.ZERO,0.048,materials.steel)
		elif id=="nose_flexible":G.sphere(base,"NoseBallBearing",Vector3(0.13,0.13,0.12),Vector3.ZERO,materials.frame)
		elif id=="tail":G.sphere(base,"TailCanvasBoot",Vector3(0.27,0.20,0.22),Vector3(0,0,0.04),materials.frame)
		else:G.rod(base,"FixedNoseSupport",Vector3(0,-0.16,0.15),Vector3.ZERO,0.035,materials.steel)
		var muzzles: Array[Marker3D]=[]
		for i: int in range(spec.barrels):
			var dx: float=(i-(spec.barrels-1)*0.5)*0.22
			G.box(elevation,"Receiver",Vector3(0.12,0.13,0.29),Vector3(dx,0,0.08),materials.dark)
			G.rod(elevation,"Barrel",Vector3(dx,0,-0.05),Vector3(dx,0,-spec.length),0.021,materials.dark)
			muzzles.append(mark(elevation,"MUZZLE_"+id.to_upper()+"_%d"%i,Vector3(dx,0,-spec.length),"real moving .50 muzzle; conservative view limit is not historical firing clearance"))
		mark(base,"GUN_"+id.to_upper()+"_PIVOT",Vector3.ZERO,"photo-estimated local +Y yaw / +X elevation; fixed mounts have zero travel")
		guns[id]={"base":base,"yaw":yaw,"elevation":elevation,"muzzles":muzzles,"limits_deg":spec.limits,"barrels":spec.barrels,"weapon":"AN_M2_50_aircraft"}

func _insignia(host: Node3D,at: Vector3,normal: Vector3,radius: float) -> Node3D:
	# Original geometry paint only: USAAF star/bar. No copied image texture.
	var node: Node3D=G.group(host,"StarAndBar",at);node.basis=Basis.looking_at(normal,Vector3.FORWARD if absf(normal.y)>0.9 else Vector3.UP)
	var disc: CylinderMesh=CylinderMesh.new();disc.top_radius=radius;disc.bottom_radius=radius;disc.height=0.009;disc.radial_segments=32
	var mesh: MeshInstance3D=G.part(node,"BlueDisc",disc,materials.blue);mesh.rotation.x=PI*0.5
	G.box(node,"BlueBar",Vector3(radius*3.7,radius*0.57,0.01),Vector3.ZERO,materials.blue)
	G.box(node,"WhiteBar",Vector3(radius*3.45,radius*0.39,0.012),Vector3(0,0,-0.009),materials.white)
	var st: SurfaceTool=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(10):
		var a: float=PI*0.5+TAU*i/10.0;var b: float=PI*0.5+TAU*(i+1)/10.0
		var r0: float=radius*(0.94 if i%2==0 else 0.37);var r1: float=radius*(0.94 if (i+1)%2==0 else 0.37)
		G.triangle(st,Vector3(0,0,-0.020),Vector3(cos(a)*r0,sin(a)*r0,-0.020),Vector3(cos(b)*r1,sin(b)*r1,-0.020),Vector3.FORWARD)
	G.part(node,"WhiteStar",G.finish(st),materials.white)
	return node

func _wing_insignia(host: Node3D,side: float,upper: bool) -> void:
	var at: Vector3=G.wing_point(WING,7.72,0.44,upper);at.x*=side
	var paint: Node3D=_insignia(host,at,Vector3.UP if upper else Vector3.DOWN,0.62)
	paint.basis=Basis(Vector3(-1 if upper else 1,0,0),Vector3.FORWARD,Vector3(0,-1 if upper else 1,0))
	_conform_paint(paint,true,side,upper)

func _conform_paint(paint: Node3D,wing: bool,side: float,upper: bool) -> void:
	for node: MeshInstance3D in G.meshes(paint,false):
		var xf: Transform3D=paint.transform*node.transform
		var st: SurfaceTool=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for surface: int in range(node.mesh.get_surface_count()):
			var data: Array=node.mesh.surface_get_arrays(surface)
			var verts: PackedVector3Array=data[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array=data[Mesh.ARRAY_INDEX] if data[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			for i: int in range(indices.size() if not indices.is_empty() else verts.size()):
				var v: Vector3=xf*verts[indices[i] if not indices.is_empty() else i]
				var layer: float=maxf(0.0,-(node.transform*verts[indices[i] if not indices.is_empty() else i]).z)
				if wing:
					var row: Array=G.sample(WING,absf(v.x));v.y=G.wing_point(WING,absf(v.x),(v.z-row[1])/row[2],upper).y+(0.006+layer)*(1 if upper else -1)
				else:
					var row: Array=G.sample(BODY,v.z);var height: float=row[3] if v.y>=row[1] else row[4]
					v.x=side*(row[2]*sqrt(maxf(0,1.0-pow((v.y-row[1])/height,2)))+0.006+layer)
				st.add_vertex(xf.affine_inverse()*v)
		st.generate_normals();node.mesh=st.commit()

func _number(snapshot: Dictionary,key: String,fallback: float,low: float,high: float) -> float:
	var v: Variant=snapshot.get(key,fallback)
	return clampf(float(v),low,high) if (v is int or v is float) and is_finite(float(v)) else fallback

func apply_visual_state(snapshot: Dictionary) -> void:
	for key: String in ["gear","flap","bay_door"]:state[key]=_number(snapshot,key,float(state[key]),0,1)
	for id: String in ["left","right"]:
		var key: String="propeller_"+id+"_rad";state[key]=_number(snapshot,key,float(state[key]),-1e8,1e8);propellers[id].rotation.z=fposmod(state[key],TAU)
		gear_axes[id].rotation.x=deg_to_rad(-88)*(1.0-state.gear);gear_axes[id].visible=state.gear>0.001
		bay_doors[id].rotation.z=deg_to_rad(-85 if id=="left" else 85)*state.bay_door
		for kind: String in ["flap_inner","flap_outer"]:surfaces[kind+"_"+id].rotation.x=deg_to_rad(35)*state.flap
	gear_axes.nose.rotation.x=deg_to_rad(-95)*(1.0-state.gear);gear_axes.nose.visible=state.gear>0.001
	for node: Node3D in gear_covers:node.visible=state.gear<0.035
	if snapshot.get("payload_mode",state.payload_mode) in ["bombs_6x500","empty"]:state.payload_mode=snapshot.get("payload_mode",state.payload_mode)
	var mask: Variant=snapshot.get("bomb_visible",null)
	for i: int in range(bomb_visuals.size()):
		if mask is Array and i<mask.size() and mask[i] is bool:bomb_visuals[i].set_meta("inventory_visible",mask[i])
		bomb_visuals[i].visible=state.payload_mode=="bombs_6x500" and bool(bomb_visuals[i].get_meta("inventory_visible",true))
	for key: String in ["aileron_left","aileron_right","elevator_left","elevator_right","rudder_left","rudder_right"]:
		var angle: float=_number(snapshot,key+"_rad",float(state.get(key+"_rad",0.0)),-0.35,0.35);state[key+"_rad"]=angle
		if key.begins_with("rudder"):surfaces[key].rotation.y=angle
		else:surfaces[key].rotation.x=angle
	var aims: Dictionary=snapshot.get("guns",{}) if snapshot.get("guns",{}) is Dictionary else {}
	for id: String in guns:
		var old: Dictionary=state.get("gun_"+id,{"yaw_rad":0.0,"elevation_rad":deg_to_rad(12 if id=="dorsal" else 0)})
		var aim: Dictionary=aims.get(id,{}) if aims.get(id,{}) is Dictionary else {}
		var lim: Vector4=guns[id].limits_deg
		var yaw: float=_number(aim,"yaw_rad",old.yaw_rad,deg_to_rad(lim.x),deg_to_rad(lim.y))
		var elevation: float=_number(aim,"elevation_rad",old.elevation_rad,deg_to_rad(lim.z),deg_to_rad(lim.w))
		state["gun_"+id]={"yaw_rad":yaw,"elevation_rad":elevation};guns[id].yaw.rotation.y=yaw;guns[id].elevation.rotation.x=elevation

func apply_damage_state(attached: Dictionary) -> void:
	for id: String in damage_modules:
		if attached.get(id,null) is bool:damage_modules[id].visible=attached[id]

func set_flight_configuration() -> void:apply_visual_state({"gear":0.0,"flap":0.0})
func set_landing_gear_deployed(deployed: bool) -> void:apply_visual_state({"gear":1.0 if deployed else 0.0})

func get_parked_transform() -> Transform3D:
	# Solve wheel-circle centres/radii; main wheels are symmetric. No scale/gear stretching.
	var dy: float=NOSE_WHEEL_CENTER_M.y-MAIN_WHEEL_CENTER_M.y
	var dz: float=NOSE_WHEEL_CENTER_M.z-MAIN_WHEEL_CENTER_M.z
	var pitch: float=asin((NOSE_WHEEL_RADIUS_M-MAIN_WHEEL_RADIUS_M)/Vector2(dy,dz).length())-atan2(dy,-dz)
	var basis: Basis=Basis(Vector3.RIGHT,pitch)
	return Transform3D(basis,Vector3(0,MAIN_WHEEL_RADIUS_M-(basis*MAIN_WHEEL_CENTER_M).y,0))
