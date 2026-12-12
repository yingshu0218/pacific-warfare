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

func _ready() -> void:
	super._ready()
	_place_1945_trial_silhouettes()

func _place_1945_trial_silhouettes() -> void:
	# Two shapes visible in the Boston trial photo. The scale is only for the exhibit.
	_group = _layer("BostonTrialDeckDisplays")
	var cabin := get_node("Deckhouses/Low after cabin") as MeshInstance3D
	var roof := cabin.position.y + cabin.get_aabb().size.y*.5
	var slots: Array[Vector3] = [Vector3(0.,_deck_height(-33.7),-33.7), Vector3(0.,roof,28.8)]
	var hatches := get_node("WeatherFittings")
	for i: int in range(slots.size()):
		var p := slots[i]
		var piece := Node3D.new()
		piece.name = "TrialStaticShape%d" % i
		piece.position = p
		piece.rotation.y = 0. if i == 0 else PI
		_group.add_child(piece)
		var parent := _group
		_group = piece
		_pipe("Static deck contact",Vector3(0.,.03,0.),.18,.79,.74,1.,_dark)
		_octagon("Closed low shield silhouette",Vector3(0.,.59,.07),
			1.94,1.15,1.76,.36,_steel,.82)
		_octagon("Rounding at the shoulder",Vector3(0.,1.15,.12),
			1.63,.19,1.50,.28,_upper,.93)
		# Only the forward protruding silhouette is unambiguous in the photograph.
		if i == 0:
			var solid := _pipe("Solid exterior detail",Vector3(0.,.77,-1.47),1.63,.13,.16,1.,_steel)
			solid.rotation.x = PI * .5
		_group = parent
		if i == 0:
			for c: Node in hatches.get_children():
				if c is MeshInstance3D and str(c.name).to_lower().contains("hatch") and absf(c.position.z-p.z)<2.7:
					hatches.remove_child(c)
					c.queue_free()
