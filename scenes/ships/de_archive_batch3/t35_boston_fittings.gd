extends "res://scenes/ships/de_archive_batch3/german_cruiser_escort_display.gd"
## Post-transfer U.S. trial exterior, retaining its original hull.

func _build_t35() -> void:
	super._build_t35()
	var funnels := get_node("Funnels")
	for part: Node3D in funnels.get_children():
		if str(part.name).begins_with("Forward raked funnel"):
			part.position.z -= 3.5
	var mast_group := get_node("Masts")
	var aft_house := get_node("Deckhouses/After funnel deckhouse") as MeshInstance3D
	var cabin := get_node("Deckhouses/Low after cabin") as MeshInstance3D
	var roof := aft_house.position.y + aft_house.get_aabb().size.y*.5
	var cabin_y := cabin.position.y + cabin.get_aabb().size.y*.5
	for part: Node3D in mast_group.get_children():
		if str(part.name).begins_with("Short pole abaft after funnel"):
			part.position += Vector3(0.,roof-cabin_y,-8.32)
	_group = _layer("BostonTrialVisibleFittings")
	var foot := Vector3(0.,roof,14.68)
	_octagon("Aft pole platform",foot+Vector3.UP*.14,3.01,.31,3.34,.52,_upper)
	_mast_braces(foot+Vector3.UP*.24,3.13,.91,.34,.113)
	var cap := funnels.get_node("Forward raked funnel cap") as MeshInstance3D
	var lip := _pipe("Visible raked cap brow",cap.position+Vector3(0.,.54,-.07),
		.66,1.49,1.31,1.27,_dark)
	lip.rotation.x = .27
