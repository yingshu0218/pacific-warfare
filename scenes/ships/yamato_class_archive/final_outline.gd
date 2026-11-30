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
	_aft_steel_finish("Steel aviation deck finish",79.0,.04,.03,_paint("646b6e"))
