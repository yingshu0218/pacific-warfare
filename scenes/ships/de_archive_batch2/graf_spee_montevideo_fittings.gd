extends "res://scenes/ships/de_archive_batch2/german_exhibition_hulls.gd"
## Montevideo-era exterior, without operational equipment.

const ANCHOR_ART := preload("res://assets/naval/deck_fittings/stowed_anchor.tscn")
const DISPLAY_ART := preload("res://assets/naval/weapons/shared_exterior/de/triple_centerline_silhouette.tscn")

func _ready() -> void:
	super._ready()
	_build_anchor_exteriors()
	_build_forward_display()
	_build_aft_display()
	_build_port_shield_art()
	_build_starboard_shield_art()

func _build_graf_spee() -> void:
	super._build_graf_spee()
	_group = _layer("MontevideoTowerWalkways")
	var tower := get_node("Bridge/Tall tapering forward tower") as MeshInstance3D
	var roof := tower.position.y - 8.31
	var y := roof + 10.61
	# Wider cantilevered middle walk with a dark underside in NH 59659.
	var p := Vector3(0., y, -16.6)
	_octagon("Projecting mid gallery deck", p, 13.2, .47, 10.3, 1.65, _upper)
	_octagon("Gallery underside", p - Vector3.UP * .44, 11.6, .48, 9.0,
		1.42, _dark, 1.08)
	_bridge_rails(p, 13.2, 10.3)
	for side: float in [-1., 1.]:
		_spar("Gallery knee", Vector3(side * 4.24, y - 2.45, -15.85),
			Vector3(side * 6.05, y - .12, -16.75), .31, _steel)
		_spar("External top walkway brace", Vector3(side * 5.1, y + 3.68, -14.2),
			Vector3(side * 7.24, y + 5.74, -14.0), .22, _trim)

func _build_anchor_exteriors() -> void:
	var layer := _layer("MontevideoBowAnchors")
	for side: float in [-1., 1.]:
		var a := _section(GRAF_SPEE_HULL[2], side)
		var b := _section(GRAF_SPEE_HULL[3], side)
		# Each side is visible in an archival view; use separate visual estimates.
		var p := a[4] * (.26 if side > 0 else .19) + a[5] * .18 + b[5] * (.56 if side > 0 else .63)
		var along := (b[5] - a[5]).normalized()
		var outward := (a[5] - a[4]).cross(along).normalized()
		if outward.x * side < 0.:
			outward = -outward
		var up := along.cross(outward).normalized() * side
		var art := ANCHOR_ART.instantiate() as Node3D
		art.name = "PortAnchor" if side < 0. else "StarboardAnchor"
		art.transform = Transform3D(Basis(up.cross(outward), up, outward).scaled(Vector3.ONE * .71), p)
		layer.add_child(art)

func _build_forward_display() -> void:
	_group = _layer("MontevideoForwardExterior")
	# Low, solid art silhouette visible ahead of the tower in NH 59658.
	var z := -33.8
	var y := _deck_height(z)
	var seat := _pipe("Forward display seat", Vector3(0., y + .02, z),
		.48, 3.48, 3.5, 1., _steel)
	var art := DISPLAY_ART.instantiate() as Node3D
	art.name = "ForwardStaticSilhouette"
	art.position = seat.position + Vector3.UP * .24
	art.scale = Vector3(.89, .93, .93)
	_group.add_child(art)
	var deck_fittings := get_node("WeatherFittings")
	for child: Node in deck_fittings.get_children():
		if child is MeshInstance3D and absf(child.position.x) < .05 and absf(child.position.z - z) < 10.2:
			if str(child.name).begins_with("Flush hatch"):
				deck_fittings.remove_child(child)
				child.queue_free()

func _build_aft_display() -> void:
	_group = _layer("MontevideoAftExterior")
	# NH 59656 confirms the aft silhouette. Reuse the same solid art used forward.
	var z := 63.0
	var y := _deck_height(z)
	var seat := _pipe("Aft display seat", Vector3(0., y + .02, z),
		.48, 3.48, 3.5, 1., _steel)
	var art := DISPLAY_ART.instantiate() as Node3D
	art.name = "AftStaticSilhouette"
	art.position = seat.position + Vector3.UP * .24
	art.scale = Vector3(.89, .93, .93)
	art.rotation.y = PI
	_group.add_child(art)
	var deck_fittings := get_node("WeatherFittings")
	for child: Node in deck_fittings.get_children():
		if child is MeshInstance3D and absf(child.position.x) < .05 and absf(child.position.z - z) < 4.1:
			if str(child.name).begins_with("Flush hatch"):
				deck_fittings.remove_child(child)
				child.queue_free()

func _build_port_shield_art() -> void:
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/small_shielded_deck_display.tscn")
	_group = _layer("MontevideoPortShieldDisplays")
	# NH 59661 shows two neighboring shield shapes; these are visually estimated
	# points on this game model, not an actual vessel's measured dimensions.
	for z: float in [10.6, 26.4]:
		var place := Vector3(-8.98, _deck_height(z) -.03, z)
		var art := scene.instantiate() as Node3D
		art.position = place
		_group.add_child(art)

func _build_starboard_shield_art() -> void:
	var scene := preload("res://assets/naval/weapons/shared_exterior/de/small_shielded_deck_display.tscn")
	_group = _layer("MontevideoStarboardShieldDisplays")
	# NH 59659 records two separately visible angular shields by the tower;
	# NH 59662 corroborates the near side and deck level. Staging points
	# below are estimates in the exhibit mesh, not archival measurements.
	for z: float in [-21.8, -12.9]:
		var art := scene.instantiate() as Node3D
		art.name = "ForwardShieldAppearance" if z < -20 else "SecondShieldAppearance"
		art.position = Vector3(8.99, _deck_height(z) -.03, z)
		art.rotation.y = -.34
		_group.add_child(art)
