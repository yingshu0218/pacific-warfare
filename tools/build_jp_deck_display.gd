extends SceneTree
## Rebuild the original, inert game exhibit meshes with Godot --headless --script.
## Coordinates describe stylized display proportions, not historical dimensions.
const OUT := "res://assets/naval/weapons/deck_display/"
const STATIC := preload("res://assets/naval/weapons/armory/articulation.gd")
const PALETTE := {
	"hull": Color("#627480"), "light": Color("#80939e"), "edge": Color("#4b5c67"),
	"steel": Color("#3c4a52"), "dark": Color("#28363d"), "bronze": Color("#817457"),
}
var materials: Dictionary = {}
var exhibit: Node3D

func _initialize() -> void:
	for key: String in PALETTE:
		var paint := StandardMaterial3D.new()
		paint.resource_name = key
		paint.albedo_color = PALETTE[key]
		paint.metallic = 0.18 if key in ["steel", "dark"] else 0.07
		paint.roughness = 0.64 if key in ["steel", "dark"] else 0.8
		materials[key] = paint
	var failed := 0
	for id: String in ["jp_display_deck_quad_cover", "jp_display_deck_triple_cover",
		"jp_display_stern_drum", "jp_display_stern_rack", "jp_display_light_single",
		"jp_display_zuiho_rack"]:
		exhibit = Node3D.new()
		exhibit.name = id.to_pascal_case()
		exhibit.set_script(STATIC)
		exhibit.set_meta("weapon_exterior_id", id)
		exhibit.set_meta("display_only", true)
		match id:
			"jp_display_deck_quad_cover": _cover(4)
			"jp_display_deck_triple_cover": _cover(3)
			"jp_display_stern_drum": _drum()
			"jp_display_stern_rack": _stern_rack()
			"jp_display_light_single": _single()
			"jp_display_zuiho_rack": _side_rack()
		var packed := PackedScene.new()
		var code := packed.pack(exhibit)
		if code == OK:
			code = ResourceSaver.save(packed, OUT + id + ".tscn")
		if code != OK:
			printerr(id, ": ", error_string(code))
			failed += 1
		exhibit.free()
	quit(1 if failed else 0)

func part(name_: String, mesh: Mesh, at: Vector3, color: String, turn: Vector3 = Vector3.ZERO) -> void:
	var node := MeshInstance3D.new()
	node.name = name_
	node.mesh = mesh
	node.position = at
	node.rotation_degrees = turn
	node.material_override = materials[color]
	exhibit.add_child(node, true)
	node.owner = exhibit

func block(name_: String, at: Vector3, size: Vector3, color: String, trim: float = 0.08, turn: Vector3 = Vector3.ZERO) -> void:
	# Chamfered plan with square lands. Godot front faces are clockwise.
	var x: float = size.x / 2
	var z: float = size.z / 2
	var h: float = size.y / 2
	var c: float = minf(x, z) * trim
	var bevel: float = minf(h * .15, minf(x,z) * .06)
	var face_scale := Vector2((x-bevel)/x, (z-bevel)/z)
	var outline := PackedVector2Array([Vector2(-x+c,-z),Vector2(x-c,-z),Vector2(x,-z+c),Vector2(x,z-c),
		Vector2(x-c,z),Vector2(-x+c,z),Vector2(-x,z-c),Vector2(-x,-z+c)])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(outline.size()):
		var a: Vector2 = outline[i]
		var b: Vector2 = outline[(i+1)%outline.size()]
		var ale := a * face_scale
		var ble := b * face_scale
		var tl := Vector3(ale.x,h,ale.y)
		var tr := Vector3(ble.x,h,ble.y)
		var bl := Vector3(ale.x,-h,ale.y)
		var br := Vector3(ble.x,-h,ble.y)
		var ul := Vector3(a.x,h-bevel,a.y)
		var ur := Vector3(b.x,h-bevel,b.y)
		var ll := Vector3(a.x,-h+bevel,a.y)
		var lr := Vector3(b.x,-h+bevel,b.y)
		var side := Vector3(b.y-a.y,0,-(b.x-a.x)).normalized()
		_tri(st,Vector3.UP,Vector3(0,h,0),tl,tr)
		_tri(st,Vector3.DOWN,Vector3(0,-h,0),br,bl)
		_quad(st,(side+Vector3.UP).normalized(),tl,ul,ur,tr)
		_quad(st,side,ul,ll,lr,ur)
		_quad(st,(side+Vector3.DOWN).normalized(),ll,bl,br,lr)
	st.index()
	part(name_,st.commit(),at,color,turn)

func _quad(st: SurfaceTool, normal: Vector3, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(st,normal,a,b,c)
	_tri(st,normal,a,c,d)

func _tri(st: SurfaceTool, normal: Vector3, a: Vector3, b: Vector3, c: Vector3) -> void:
	# One winding check for each face; explicit normals keep the plate edges crisp.
	if (b-a).cross(c-a).dot(normal) > 0:
		var swap := b
		b = c
		c = swap
	for vert: Vector3 in [a,b,c]:
		st.set_normal(normal)
		st.add_vertex(vert)

func solid(name_: String, at: Vector3, height: float, bottom: float, top: float, color: String, turn: Vector3 = Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 24
	mesh.rings = 1
	part(name_,mesh,at,color,turn)

func _cover(count: int) -> void:
	var width := 3.16 if count == 4 else 2.43
	var length := 3.18 if count == 4 else 2.72
	block("DeckShoe",Vector3(0,.10,.06),Vector3(width*.68,.20,length*.76),"edge",.23)
	solid("LowPlinth",Vector3(0,.26,.08),.22,width*.27,width*.30,"steel")
	block("UnderFrame",Vector3(0,.43,.02),Vector3(width*.96,.23,length*.86),"hull",.22)
	block("SideSkirt",Vector3(0,.70,.28),Vector3(width,.38,length*.82),"hull",.35)
	block("Crown",Vector3(0,.93,.32),Vector3(width*.94,.18,length*.78),"light",.6)
	if count == 4:
		block("RoofPlate",Vector3(0,1.035,.46),Vector3(width*.64,.036,length*.42),"hull",.45)
	else:
		block("RaisedCover",Vector3(0,1.105,.41),Vector3(width*.66,.194,length*.47),"hull",.52)
		block("TopPlate",Vector3(0,1.21,.45),Vector3(width*.57,.028,length*.32),"light",.52)
	for side: float in [-1.0,1.0]:
		block("WindowBand",Vector3(side*width*.49,.77,.35),Vector3(.052,.13,length*.42),"edge",.22)
	for i: int in range(count):
		var x := (i-(count-1)*.5)*width*.224
		solid("SealedPod",Vector3(x,.67,-length*.40),length*.44,.225,.225,"steel",Vector3(90,0,0))
		solid("EndCap",Vector3(x,.67,-length*.62),.105,.245,.23,"hull",Vector3(90,0,0))
		solid("EndCapFace",Vector3(x,.67,-length*.639),.074,.172,.172,"edge",Vector3(90,0,0))

func _drum() -> void:
	solid("ClosedCanister",Vector3(0,.52,0),1.14,.48,.48,"hull",Vector3(90,0,0))
	for end_: float in [-1.0,1.0]:
		solid("EndFlange",Vector3(0,.52,end_*.56),.13,.52,.52,"edge",Vector3(90,0,0))
		solid("EndFace",Vector3(0,.52,end_*.623),.03,.422,.422,"steel",Vector3(90,0,0))
	solid("CenterBand",Vector3(0,.52,0),.085,.493,.493,"steel",Vector3(90,0,0))

func _stern_rack() -> void:
	for side: float in [-1.0,1.0]:
		block("Foot",Vector3(side*.62,.08,0),Vector3(.22,.16,1.64),"edge",.33)
		block("Rim",Vector3(side*.62,.53,0),Vector3(.12,.13,1.66),"light",.33)
		for end_: float in [-1.0,1.0]:
			block("Cheek",Vector3(side*.62,.33,end_*.56),Vector3(.16,.39,.23),"hull",.25)
	for end_: float in [-1.0,1.0]:
		block("CrossPiece",Vector3(0,.18,end_*.39),Vector3(1.34,.20,.27),"steel",.15)
	for end_: float in [-1.0,1.0]:
		block("DisplaySaddle",Vector3(0,.25,end_*.22),Vector3(1.20,.14,.18),"edge",.26)
	solid("FixedDisplayDrum",Vector3(0,.61,0),1.16,.386,.386,"hull",Vector3(0,0,90))
	for end_: float in [-1.0,1.0]:
		solid("SideBand",Vector3(end_*.53,.61,0),.11,.40,.40,"edge",Vector3(0,0,90))

func _single() -> void:
	solid("Foot",Vector3(0,.06,0),.12,.49,.47,"edge")
	solid("Stanchion",Vector3(0,.33,0),.46,.33,.15,"hull")
	solid("Collar",Vector3(0,.56,0),.13,.17,.20,"steel")
	for side: float in [-1.0,1.0]:
		block("Cheek",Vector3(side*.18,.69,0),Vector3(.12,.32,.40),"hull",.41)
	block("UpperBody",Vector3(0,.78,-.02),Vector3(.27,.22,.70),"edge",.37,Vector3(-8,0,0))
	block("RectangularSidePlate",Vector3(.15,.83,-.05),Vector3(.072,.114,.31),"steel",.32)
	solid("ClosedRod",Vector3(0,.84,-.58),.61,.071,.056,"steel",Vector3(82,0,0))
	solid("ShoulderBand",Vector3(0,.82,-.37),.32,.097,.087,"edge",Vector3(82,0,0))
	block("RearGrip",Vector3(0,.73,.35),Vector3(.18,.16,.18),"dark",.52)

func _side_rack() -> void:
	block("Foot",Vector3(0,.08,0),Vector3(1.38,.16,1.32),"edge",.34)
	for side: float in [-1.0,1.0]:
		block("SideCheek",Vector3(side*.49,.35,.26),Vector3(.16,.52,.49),"hull",.45,Vector3(-14,0,0))
	block("TiltedCradle",Vector3(0,.61,0),Vector3(1.33,.23,1.01),"hull",.30,Vector3(21,0,0))
	for bank: float in [-1.0,1.0]:
		block("PodBank",Vector3(bank*.35,.78,0),Vector3(.58,.23,1.06),"edge",.37,Vector3(21,0,0))
		for lobe: float in [-1.0,1.0]:
			var x := bank*.35+lobe*.113
			solid("ClosedPod",Vector3(x,.93,-.07),.96,.096,.096,"hull",Vector3(111,0,0))
			solid("ClosedNose",Vector3(x,1.086,-.52),.084,.104,.104,"light",Vector3(111,0,0))
	block("UpperBrace",Vector3(0,.88,.205),Vector3(1.25,.075,.16),"light",.23,Vector3(21,0,0))
