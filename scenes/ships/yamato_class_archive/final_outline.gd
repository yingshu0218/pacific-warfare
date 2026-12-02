extends "res://scenes/ships/yamato_class_archive/shared_outline.gd"
## Waterline exterior of the 1945 archive display.

var _review_stations: Array[Vector4] = []

func _stations() -> Array[Vector4]:
	if _review_stations.is_empty():
		for row: Vector4 in super._stations():
			var p: float = row.x / _half_length()
			var shoulder := smoothstep(-0.997, -0.93, p) * (1.0 - smoothstep(-0.89, -0.60, p))
			row.y *= 1.0 + 0.11 * shoulder
			row.w *= 1.0 + 0.035 * shoulder
			row.z += 0.52 * smoothstep(-1.0, -0.94, p) * (1.0 - smoothstep(-0.82, -0.68, p))
			var aft_floor := smoothstep(0.52, 0.67, p) * (1.0 - smoothstep(0.963, 1.0, p))
			row.z = lerpf(row.z, 6.37, 0.82 * aft_floor)
			_review_stations.append(row)
	return _review_stations

func _section(row: Vector4, side: float) -> PackedVector3Array:
	var skin: PackedVector3Array = super._section(row, side)
	var blend: float = (1.0 - smoothstep(-130.0, -103.0, row.x)) * smoothstep(-131.5, -125.0, row.x)
	for index: int in range(4, skin.size() - 1):
		var height: float = inverse_lerp(skin[3].y, row.z, skin[index].y)
		skin[index].x = lerpf(skin[index].x, side * row.y, blend * sin(PI * height) * 0.22)
	var stem_blend := 1.0 - smoothstep(-_half_length(), -0.84 * _half_length(), row.x)
	for index: int in range(2, skin.size() - 1):
		var point: Vector3 = skin[index]
		var low_blend: float = (1.0 - clampf(point.y / row.z, 0.0, 1.0)) * stem_blend
		point.z = lerpf(point.z, row.x, 0.16 * low_blend)
		skin[index] = point
	return skin

func _hull() -> void:
	super._hull()
	# The aft aviation working surface is steel, not a continuation of the wood deck.
	_aft_steel_finish("Steel aviation deck finish", 79.0, 0.0, 0.03, _paint("646b6e"))
