extends "res://scenes/ships/yamato_class_archive/shared_outline.gd"
## A small adjustment to the forward display skin, not a new hull or a body plan.

func _section(row: Vector4, side: float) -> PackedVector3Array:
	var skin: PackedVector3Array = super._section(row, side)
	var blend: float = (1.0 - smoothstep(-130.0, -103.0, row.x)) * smoothstep(-131.5, -125.0, row.x)
	for index: int in range(4, skin.size() - 1):
		var height: float = inverse_lerp(skin[3].y, row.z, skin[index].y)
		skin[index].x = lerpf(skin[index].x, side * row.y, blend * sin(PI * height) * 0.22)
	return skin

func _hull() -> void:
	super._hull()
	# The aft aviation working surface is steel, not a continuation of the wood deck.
	const AFT_FINISH_START: float = 79.0
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[Vector4] = _stations()
	for i: int in range(rows.size() - 1):
		var a: Vector4 = rows[i]
		var b: Vector4 = rows[i + 1]
		if b.x <= AFT_FINISH_START:
			continue
		if a.x < AFT_FINISH_START:
			a = a.lerp(b, inverse_lerp(a.x, b.x, AFT_FINISH_START))
		var wa: float = maxf(0.01, a.y - 0.04)
		var wb: float = maxf(0.01, b.y - 0.04)
		_quad(surface, Vector3(-wa, a.z + 0.03, a.x), Vector3(wa, a.z + 0.03, a.x),
			Vector3(wb, b.z + 0.03, b.x), Vector3(-wb, b.z + 0.03, b.x), Vector3.UP)
	_commit("Steel aviation deck finish", surface, _paint("646b6e"))
