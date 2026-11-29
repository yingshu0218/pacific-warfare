extends "res://scripts/qingjia/qj03_props/coastland_exterior.gd"
## Fictional, solid scenery silhouettes. No actor, collider, muzzle, mount rig,
## targeting parameters, or tactical simulation data.
var finish_style := "field"
var shoe_depth := 0.65
var outer_green := false

func _open_plinth() -> void:
	var is_quay := finish_style == "quay"
	var floor_color := "dark_cement" if is_quay else ("grass" if outer_green else "linen")
	if is_quay:
		_box(Vector3(0.0, 0.04-shoe_depth*.5, 0.0), Vector3(18.8, 0.16+shoe_depth, 12.6), floor_color)
	else:
		for side: float in [-1.0, 1.0]:
			var pad := Vector3(4.6*side, .1-shoe_depth*.5, -.86*side)
			_cylinder(pad, 3.65, 3.99, .25+shoe_depth, floor_color, 18)
		_box(Vector3(0., .05-shoe_depth*.5, 0.), Vector3(10.4, .14+shoe_depth, 2.2), floor_color)
	for side: float in [-1.0, 1.0]:
		_platform(Vector3(4.6*side, .12 if is_quay else .23, -.86*side))
	if not outer_green:
		var tone := "linen" if not is_quay else "dark_cement"
		_box(Vector3(0., .12-shoe_depth*.5, 3.67), Vector3(3.8,.24+shoe_depth,2.6), tone)
		_box(Vector3(0.0, .96, 3.45), Vector3(2.9, 1.45, 1.6), tone)
		_box(Vector3(0.0, 1.74, 3.45), Vector3(3.15, .18, 1.85), "linen_lite" if not is_quay else "edge")
		_crate(Vector3(1.9, .38, 3.40), .25)
	_crate(Vector3(-1.55, .38, 1.46), -.2)

func _platform(p: Vector3) -> void:
	_cylinder(p + Vector3.UP*.08, 3.52, 3.55, .16, "dark_cement" if not outer_green else "grass", 24)
	for row: int in range(2):
		for slot: int in range(23):
			# Break the decorative rim next to the shared foreground strip.
			if slot in [5, 6, 7]:
				continue
			var a := (float(slot)+.5*row)*TAU/23.0
			var b := Vector3(cos(a)*(3.25-.12*row), .30+.26*row, sin(a)*(3.25-.12*row))
			_bag(p+b, -a+PI*.5, slot+row*23)
	_cylinder(p + Vector3.UP*.31, .68, .9, .36, "dark_cement", 12)
	_body(p+Vector3(0.0,.63,.17), Vector3(1.34,.48,1.06))
	_box(p+Vector3(-.52, .89, .32), Vector3(.16, .44, .64), "metal_lite")
	# Stylised raised, capped sculpture edges; no separate working components.
	for side: float in [-1.0, 1.0]:
		_solid_boom(p+Vector3(side*.22,.73,-.16), p+Vector3(side*.22,1.67,-1.64), .09)
