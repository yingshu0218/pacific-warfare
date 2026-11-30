@tool
extends "res://assets/naval/weapons/armory/stylized_mount.gd"
## Original low-poly archive art. All lengths are arbitrary game-art units.
## No functional nodes, hardware internals, or manufacturing geometry.

func _ready() -> void:
	super._ready()
	match variant:
		"jp_kongo_356mm_rebuilt":
			_kongo_exterior()
		"jp_type3_127mm_c_twin_rebuilt":
			_destroyer_exterior()
		"jp_destroyer_deck_shield_rebuilt":
			_deck_shield_exterior()

func _outline(w: float, fore: float, aft: float, front_cut: float, rear_cut: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-w+front_cut,fore), Vector2(w-front_cut,fore),
		Vector2(w,fore+front_cut), Vector2(w,aft-rear_cut),
		Vector2(w-rear_cut,aft), Vector2(-w+rear_cut,aft),
		Vector2(-w,aft-rear_cut), Vector2(-w,fore+front_cut)])

func _silhouette(node: Node3D, rings: Array[PackedVector2Array], heights: Array[float]) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var interior := Vector3(0,lerpf(heights[0],heights[-1],.5),0)
	for level: int in range(rings.size()-1):
		for i: int in range(8):
			var j: int = (i+1)%8
			var a := _point(rings[level][i],heights[level])
			var b := _point(rings[level][j],heights[level])
			var c := _point(rings[level+1][i],heights[level+1])
			var d := _point(rings[level+1][j],heights[level+1])
			var n := (c-a).cross(b-a)+(c-b).cross(d-b)
			var reverse: bool = n.dot((a+b+c+d)*.25-interior)<0.0
			n = (-n if reverse else n).normalized()
			for v: Vector3 in ([a,c,b,b,c,d] if reverse else [a,b,c,b,d,c]):
				surface.set_normal(n)
				surface.add_vertex(v)
	for level: int in [0,rings.size()-1]:
		for i: int in range(8):
			var j: int = (i+1)%8
			_triangle(surface,Vector3(0,heights[level],0),
					_point(rings[level][i],heights[level]),
					_point(rings[level][j],heights[level]),interior)
	_part(node,surface.commit(),Vector3.ZERO,light).name = "ExteriorShell"

func _kongo_exterior() -> void:
	# Late-appearance hobby-model silhouette: low, wide and flat-crowned.
	_round(self,Vector3(0,.075,.12),1.26,.15,steel)
	_silhouette(train_axis,[
		_outline(1.55,-1.26,1.38,.36,.38),
		_outline(1.63,-1.36,1.46,.33,.43),
		_outline(1.39,-.83,1.29,.29,.34)
	], [.15,.65,.99])
	for side: float in [-1.,1.]:
		_box(train_axis,Vector3(side*1.526,.64,.88),Vector3(.16,.18,.32),steel)
		_box(train_axis,Vector3(side*.64,.54,1.41),Vector3(.35,.26,.11),steel)
	elevation_axis.position = Vector3(0,.64,-1.20)
	var canvas := light.duplicate() as StandardMaterial3D
	canvas.albedo_color = Color("92928c")
	for x: float in [-.46,.46]:
		var pouch := SphereMesh.new()
		pouch.radius = .19
		pouch.height = .38
		_part(elevation_axis,pouch,Vector3(x,0,-.16),canvas).scale = Vector3(1.1,.88,1.48)
		_rod(elevation_axis,Vector3(x,0,-.19),Vector3(x,0,-1.14),.145,steel,.79)
		_rod(elevation_axis,Vector3(x,0,-1.14),Vector3(x,0,-3.25),.116,light,.69)
		_tip(Vector3(x,0,-3.25))

func _destroyer_exterior() -> void:
	# Low enclosed rectangular weather shield. Seams are surface accents only.
	_round(self,Vector3(0,.045,0),.74,.09,steel)
	_silhouette(train_axis,[
		_outline(.81,-.71,.79,.19,.13),
		_outline(.80,-.73,.78,.17,.13),
		_outline(.68,-.48,.66,.12,.11)
	], [.09,.52,.80])
	for side: float in [-1.,1.]:
		_box(train_axis,Vector3(side*.793,.38,.25),Vector3(.03,.31,.32),steel)
		_box(train_axis,Vector3(side*.362,.32,.783),Vector3(.24,.36,.058),steel)
		_box(train_axis,Vector3(side*.55,.735,.38),Vector3(.19,.10,.22),steel)
	elevation_axis.position = Vector3(0,.46,-.70)
	for x: float in [-.255,.255]:
		var surround := BoxMesh.new()
		surround.size = Vector3(.20,.27,.052)
		_part(train_axis,surround,Vector3(x,.526,-.718),dark).rotation.x = .34
		_rod(elevation_axis,Vector3(x,0,.03),Vector3(x,0,-.33),.086,steel,.79)
		_rod(elevation_axis,Vector3(x,0,-.33),Vector3(x,0,-1.71),.067,light,.68)
		_tip(Vector3(x,0,-1.71))

func _deck_shield_exterior() -> void:
	# Fictional weatherproof deck dressing. Solid silhouette and cosmetic
	# seams only: not a weapon, and not associated with a host station.
	_box(self, Vector3(0., .058, 0.), Vector3(1.29, .116, 1.82), steel)
	_silhouette(self, [
		_outline(.62, -.90, .90, .13, .13),
		_outline(.70, -.96, .96, .19, .19),
		_outline(.63, -.89, .89, .20, .20),
		_outline(.39, -.69, .69, .18, .18)
	], [.093, .29, .43, .66])
	for z: float in [-.40, .40]:
		_box(self, Vector3(0., .668, z), Vector3(.69, .025, .058), steel)
		for side: float in [-1., 1.]:
			var tab := BoxMesh.new()
			tab.size = Vector3(.29, .032, .06)
			var strap := _part(self, tab, Vector3(side * .472, .585, z), steel)
			strap.rotation.z = -side * .77
	for side: float in [-1., 1.]:
		_box(self, Vector3(side * .694, .284, 0.), Vector3(.036, .115, .25), steel)
	# A scenery prop doesn't expose the armory pose controls.
	remove_child(train_axis)
	train_axis.free()
