extends "res://scenes/ships/visual_study/archival_cruiser_art.gd"
## Common approximation for the visible 3-D gallery silhouettes of two sister ships.
## Dated photo references inform shape; this is not a shipyard body plan.

# Normalized artistic hull loft: along the ship, deck breadth, sheer, waterline breadth.
const PROFILE := [
	Vector4(-1.,.009,11.10,.003),Vector4(-.998,.045,11.088,.012),
	Vector4(-.994,.080,11.057,.027),Vector4(-.987,.112,10.995,.047),
	Vector4(-.975,.150,10.87,.074),Vector4(-.958,.197,10.67,.110),
	Vector4(-.938,.243,10.43,.145),Vector4(-.916,.273,10.17,.178),
	Vector4(-.886,.308,9.87,.226),Vector4(-.850,.369,9.55,.285),
	Vector4(-.812,.433,9.26,.369),Vector4(-.777,.507,9.03,.451),
	Vector4(-.745,.573,8.87,.529),
	Vector4(-.636,.766,8.86,.732),Vector4(-.505,.901,9.09,.863),Vector4(-.32,.982,9.91,.973),
	Vector4(-.16,1.,10.31,1.),Vector4(.07,1.,10.38,1.),Vector4(.27,.981,10.28,.971),
	Vector4(.42,.936,10.13,.923),Vector4(.52,.882,9.68,.861),Vector4(.56,.858,7.28,.827),
	Vector4(.67,.767,6.68,.73),Vector4(.78,.643,6.24,.588),Vector4(.87,.515,6.26,.463),
	Vector4(.943,.387,6.53,.328),Vector4(.98,.251,6.70,.198),Vector4(1.,.083,6.81,.047)]
# Shared artistic placement on the dry display deck, not plan dimensions.
const FIRST_FORE_EXHIBIT_Z := -45.0
const SECOND_FORE_EXHIBIT_Z := -25.1
const FORE_STEEL_EDGE_Z := -86.0

var stations: Array[Vector4] = []

func _half_length() -> float: return 131.5
func _draft() -> float: return 10.2
func _stations() -> Array[Vector4]:
	if stations.is_empty():
		for v: Vector4 in PROFILE:
			stations.append(Vector4(v.x*_half_length(),v.y*19.45,v.z,v.w*19.45))
	return stations
func _section(row: Vector4,side: float) -> PackedVector3Array:
	var points := _draw_section(row,side,9.65,6.05)
	# Only the visible forward skin is adjusted; no hydrodynamic or internal model.
	var blend: float = 1.0-smoothstep(-129.0,-94.5,row.x)
	var tip: float = 1.0-smoothstep(-131.5,-115.,row.x)
	var water: Vector3 = points[3]
	water.z += 2.11*tip
	water.x *= 1.0-.17*blend
	points[3]=water
	var join: Vector3 = points[2]
	join.z += 2.11*tip
	join.x *= 1.0-.17*blend
	points[2]=join
	var shoulder: Vector3 = points[4]
	shoulder.x=side*lerpf(absf(shoulder.x),lerpf(absf(water.x),row.y,.31),blend)
	shoulder.z -= .39*tip
	points[4]=shoulder
	var lower: Vector3 = water.lerp(shoulder,.48)
	var upper: Vector3 = shoulder.lerp(points[5],.55)
	lower.x -= side*.36*blend*clampf(row.y/5.0,0.,1.)
	lower.z += .47*tip
	upper.x += side*.44*blend*clampf(row.y/5.0,0.,1.)
	upper.z -= .39*tip
	# Resample the exposed stem curve to avoid breaking the highlight at the rings.
	var control := PackedVector3Array([water,lower,shoulder,upper,points[5]])
	var skin := PackedVector3Array([points[0],points[1],points[2],water])
	for i: int in range(control.size()-1):
		var a: Vector3 = control[i]
		var b: Vector3 = control[i+1]
		var prev: Vector3 = control[i-1] if i>0 else a+(a-b)
		var next: Vector3 = control[i+2] if i+2<control.size() else b+(b-a)
		for j: int in range(1,5):
			var t: float = float(j)*.25
			var q: Vector3 = a.lerp(b,t).lerp(a.cubic_interpolate(b,prev,next,t),blend*.86)
			q.z = maxf(row.x,q.z) if blend>0. else q.z
			skin.append(q)
	return skin

func _beam_at(z: float) -> float:
	var rows := _stations()
	for i: int in range(1,rows.size()):
		if z<=rows[i].x:
			return lerpf(rows[i-1].y,rows[i].y,inverse_lerp(rows[i-1].x,rows[i].x,z))
	return rows[-1].y

func draw_reference(shell_paint: Color,deck_paint: Color) -> void:
	_hull_side = _paint(shell_paint.to_html(false))
	_dark = _paint("313940")
	_underbody = _paint("633d40")
	_deck = _paint(deck_paint.to_html(false))
	_group = _layer("Common Yamato-class shell")
	_hull()


func _hull() -> void:
	super._hull()
	_forecastle_finish()

func _forecastle_finish() -> void:
	# Paint inset panels over the existing identical mesh, so palette does not alter the hull.
	var fore := SurfaceTool.new()
	fore.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := _stations()
	for i: int in range(rows.size()-1):
		var a := rows[i]
		var b := rows[i+1]
		if a.x >= FORE_STEEL_EDGE_Z:
			break
		if b.x > FORE_STEEL_EDGE_Z:
			b = a.lerp(b,inverse_lerp(a.x,b.x,FORE_STEEL_EDGE_Z))
		var wa := maxf(.01,a.y-.055)
		var wb := maxf(.01,b.y-.055)
		_quad(fore,Vector3(-wa,a.z+.032,a.x),Vector3(wa,a.z+.032,a.x),
			Vector3(wb,b.z+.032,b.x),Vector3(-wb,b.z+.032,b.x),Vector3.UP)
	_commit("Inset steel forecastle finish",fore,_paint("636c71"))


func _aft_steel_finish(name_: String, start_z: float, edge_gap: float, lift: float, paint: Material) -> void:
	# The overlay follows the common class shell. Each refit chooses its own
	# apron boundary, material, and small offset from the weather deck.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := _stations()
	for i: int in range(rows.size()-1):
		var a: Vector4 = rows[i]
		var b: Vector4 = rows[i+1]
		if b.x <= start_z:
			continue
		if a.x < start_z:
			a = a.lerp(b, inverse_lerp(a.x, b.x, start_z))
		var wa: float = maxf(.01, a.y-edge_gap)
		var wb: float = maxf(.01, b.y-edge_gap)
		_quad(surface,Vector3(-wa,a.z+lift,a.x),Vector3(wa,a.z+lift,a.x),
			Vector3(wb,b.z+lift,b.x),Vector3(-wb,b.z+lift,b.x),Vector3.UP)
	_commit(name_,surface,paint)
