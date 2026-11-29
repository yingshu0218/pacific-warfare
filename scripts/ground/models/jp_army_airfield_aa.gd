extends RefCounted
## Stylized in-game exterior. No working internals or historical firing data.
const P: Script = preload("res://scripts/ground/models/parts.gd")
const M: Script = preload("res://scripts/naval/destroyers/mesh_tools.gd")
const FONT: Font = preload("res://assets/fonts/NotoSansCJKsc-Regular.otf")

static func build(root: Node3D, spec: Dictionary) -> Dictionary:
	var paint: Material = M.material(Color("626445"))
	var dark: Material = M.material(Color("343832"))
	var olive_edge: Material = M.material(Color("747458"))
	var seat_pad: Material = M.material(Color("777457"))
	var earth: Material = M.material(Color("80674a"))
	var sacks: Material = M.material(Color("a18e69"))
	var timber: Material = M.material(Color("654b35"))
	var foundation: Node3D = P.node(root,"ArmyFieldEarthwork")
	M.cylinder(foundation,"CompactedEarth",2.35,.19,Vector3(0,.015,0),earth,13,2.13)
	for side: float in [-1.0,1.0]:
		for i: int in 5:
			var bag: MeshInstance3D = M.box(foundation,"Hessian",Vector3(.47,.18,.32),
				Vector3(side*(1.53+.08*i),.12,-.84+.34*i),sacks)
			bag.rotation.y = side*(.18+.03*i)
		M.box(foundation,"FieldCrate",Vector3(.6,.38,.47),Vector3(side*1.36,.19,1.1),timber)
	# Detached transport wheels set against the rear rack are visual props only.
	var rack: Node3D = P.node(foundation,"TransportWheelRack",Vector3(-1.11,.37,1.49))
	for x: float in [-.29,.29]:
		var wheel: Node3D = P.node(rack,"SpokedWheel",Vector3(x,0,0))
		var rim: MeshInstance3D = M.cylinder(wheel,"IronRim",.31,.12,Vector3.ZERO,dark,20)
		rim.rotation.z = PI*.5
		var face: MeshInstance3D = M.cylinder(wheel,"WoodFace",.271,.126,Vector3.ZERO,timber,20)
		face.rotation.z = PI*.5
		for i: int in 6:
			var angle: float = TAU*i/6.0
			M.rod(wheel,"RaisedSpoke",Vector3(.07,0,0),Vector3(.07,sin(angle)*.23,cos(angle)*.23),.015,paint)
	var sign: Node3D = P.node(foundation,"ArmyAirfieldSign",Vector3(1.34,.47,1.52))
	for x: float in [-.34,.34]:
		M.box(sign,"Stake",Vector3(.06,.93,.09),Vector3(x,0,0),timber)
	M.box(sign,"Board",Vector3(.96,.29,.08),Vector3(0,.21,0),timber)
	var label: Label3D = Label3D.new()
	label.font = FONT
	label.font_size = 48
	label.pixel_size = .003
	label.outline_size = 0
	label.modulate = Color("e8d9af")
	label.text = "陸軍飛行場"
	label.position = Vector3(0,.213,.043)
	sign.add_child(label)
	# Option A is an exterior art direction, not a reconstruction of hardware.
	var stand: Node3D = P.node(root,"FieldCarriage")
	M.cylinder(stand,"FacetedPlatform",.45,.115,Vector3(0,.168,0),paint,8)
	for i: int in 4:
		var support: Node3D = P.node(stand,"DisplayOutrigger%d"%i)
		support.rotation.y = PI*.25+TAU*i/4.0
		var arm_profile: Array[Vector2] = [
			Vector2(.22,.138),Vector2(1.18,.140),Vector2(1.18,.202),Vector2(.33,.24)]
		P.side_plate(support,"TaperedArm",arm_profile,0,.21,paint)
		M.box(support,"RoundedPadBlock",Vector3(.26,.067,.28),Vector3(0,.181,1.15),paint)
		M.cylinder(support,"RoundFoot",.188,.055,Vector3(0,.138,1.16),dark,16)
		M.box(support,"OuterPadCap",Vector3(.15,.032,.155),Vector3(0,.220,1.15),olive_edge)
	var pedestal_profile: Array[Vector2] = [
		Vector2(-.33,.18),Vector2(.31,.18),Vector2(.175,.45),Vector2(-.17,.45)]
	P.side_plate(stand,"AngledPedestalShell",pedestal_profile,0,.33,paint)
	M.cylinder(stand,"TurntableLowerBand",.272,.062,Vector3(0,.441,0),dark,20)
	M.cylinder(stand,"Turntable",.247,.054,Vector3(0,.49,0),paint,20)
	var train: Node3D = P.node(root,"TrainPivot",SimData.vec3(spec.mount.position_m))
	M.box(train,"CradleBase",Vector3(.56,.14,.52),Vector3(0,.043,.025),paint)
	for side: float in [-1.0,1.0]:
		var at: float = side*.225
		var cheek_profile: Array[Vector2] = [
			Vector2(-.27,.07),Vector2(.28,.07),Vector2(.25,.22),Vector2(.09,.41),Vector2(-.10,.40),Vector2(-.19,.26)]
		P.side_plate(train,"AngledSideCheek",cheek_profile,at,.106,paint)
		var cover: MeshInstance3D = M.cylinder(train,"RoundSideCover",.107,.048,Vector3(at+side*.054,.268,.027),olive_edge,20)
		cover.rotation.z=PI*.5
	# Open seat frame is a silhouette accent and avoids the bulky old wooden seat.
	var seat_frame: Node3D = P.node(train,"OpenSideSeat",Vector3(.46,.14,.58))
	M.rod(seat_frame,"SeatBrace",Vector3(-.17,-.075,-.35),Vector3(0,.14,.07),.028,paint)
	M.rod(seat_frame,"SeatUnderframe",Vector3(-.17,-.075,-.35),Vector3(0,-.035,-.07),.025,dark)
	M.box(seat_frame,"SeatCushion",Vector3(.27,.058,.31),Vector3(0,.15,.035),seat_pad)
	for x: float in [-.117,.117]:
		M.rod(seat_frame,"BackrestPost",Vector3(x,.15,.154),Vector3(x,.44,.225),.021,paint)
	var back: MeshInstance3D = M.box(seat_frame,"BackrestPad",Vector3(.265,.165,.054),Vector3(0,.418,.218),seat_pad)
	back.rotation.x=.19
	M.box(train,"OpaqueCradleBridge",Vector3(.45,.15,.20),Vector3(0,.283,.04),dark)
	var elevation: Node3D = P.node(train,"ElevationPivot",SimData.vec3(spec.mount.elevation_pivot_m))
	var recoil: Node3D = P.node(elevation,"Type98Exterior")
	M.box(recoil,"ReceiverSilhouette",Vector3(.24,.224,.59),Vector3(0,.021,.122),dark)
	M.box(recoil,"RaisedUpperCover",Vector3(.224,.058,.32),Vector3(0,.153,.18),paint)
	M.box(recoil,"ForwardCollarCover",Vector3(.202,.168,.29),Vector3(0,-.004,-.245),paint)
	P.tube(recoil,"BarrelSilhouette",-1.56,-.13,.023,.041,0,dark)
	P.tube(recoil,"BarrelShoulder",-.656,-.212,.042,.052,0,paint)
	P.tube(recoil,"MuzzleExterior",-1.56,-1.447,.036,.027,0,dark)
	var muzzle: Marker3D = Marker3D.new()
	muzzle.name = "Muzzle_0"
	muzzle.position = SimData.vec3(spec.mount.muzzle_positions_m[0])
	elevation.add_child(muzzle)
	var seat: Marker3D = Marker3D.new()
	seat.name = "WeaponSeat"
	seat.position = train.position
	stand.add_child(seat)
	return {"train":train,"elevation":elevation,"recoil":recoil,"muzzle":muzzle,
		"foundation":foundation,"contacts":[Vector3.ZERO],"seat":seat}
