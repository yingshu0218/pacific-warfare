extends Node3D
const EXTERIOR := preload("res://scripts/qingjia/qj04_props/scenic_aa_tableau.gd")

func build(chart: Dictionary, records: Array) -> void:
	for row: Dictionary in records:
		var p := SimData.vec3(row.position_m)
		var basis := Basis(Vector3.UP, float(row.yaw_rad))
		var range_y := height_range(chart, p, basis)
		var art := EXTERIOR.new()
		art.name = str(row.id)
		art.finish_style = str(row.finish)
		art.outer_green = str(row.district) == "outskirts"
		art.shoe_depth = range_y.y-range_y.x+.27
		art.position = Vector3(p.x, range_y.y + .035, p.z)
		art.rotation.y = float(row.yaw_rad)
		add_child(art)

static func height_range(chart: Dictionary, point: Vector3, basis: Basis) -> Vector2:
	var lo := INF
	var hi := -INF
	for x: float in [-9.4, 0., 9.4]:
		for z: float in [-6.3, 0., 6.3]:
			var y := TerrainQueries.height_data(chart, point+basis*Vector3(x,0.,z))
			lo = minf(lo,y)
			hi = maxf(hi,y)
	return Vector2(lo,hi)
