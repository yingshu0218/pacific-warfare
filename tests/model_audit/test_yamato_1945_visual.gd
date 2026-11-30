extends "res://tests/fixtures/combat_test.gd"

const CATALOGUE := "res://data/visual_catalogs/all_exteriors.json"
const SCENE_1944 := preload("res://scenes/ships/yamato_class_archive/yamato_gallery_1944.tscn")
const SCENE_1945 := preload("res://scenes/ships/yamato_class_archive/yamato_gallery_1945.tscn")

func run_test() -> void:
	var earlier := SCENE_1944.instantiate() as CapitalShipAdapter
	var final_fit := SCENE_1945.instantiate() as CapitalShipAdapter
	root.add_child(earlier)
	root.add_child(final_fit)
	var hull := final_fit.model_root.get_node_or_null("Hull") as Node3D
	expect(hull != null, "The late fit retains a distinct full hull")
	expect(final_fit.model_root.get_meta("configuration_date") == "1945-04", "1945 scene carries a matching configuration")
	expect(not earlier.model_root.has_meta("configuration_date"), "1944 study retains the original scene")
	expect(earlier.mount_sockets().size() == 39 and final_fit.mount_sockets().size() == 31, "Early single mounts remain only in the old scene; the final scene uses separate decorative art")
	var n: int = 0
	for section: Node in hull.get_children():
		if not str(section.name).begins_with("FinalDeckCups"):
			continue
		for item: Node3D in section.get_children():
			expect(absf(item.position.y - final_fit._builder.deck_surface_height(item.position.z)) < 0.001, "%s seats on its deck section" % item.name)
			expect(absf(item.position.x) < final_fit._builder.hull_width(item.position.z), "%s has an inboard attachment" % item.name)
			n += 1
	expect(n == 22, "Both sides and afterdeck have the late visual treatment")
	for id: String in ["main_02", "main_03"]:
		var turret: Node3D = final_fit.mount_visuals[id].train_axis
		var fitting: Node3D = turret.get_node_or_null("FinalRoofFittings") as Node3D
		expect(fitting != null and fitting.get_child_count() == 2, "%s has a roof pair" % id)
		var start: Vector3 = (fitting.get_child(0) as Node3D).global_position
		expect(final_fit.apply_weapon_state(id, {"train_rad":0.18,"elevation_rad":0.12}), "%s keeps its inherited visual rig" % id)
		expect(not start.is_equal_approx((fitting.get_child(0) as Node3D).global_position), "%s detail follows the turret art, not the base or elevation pivot" % id)
	var final_open: Array[Node] = final_fit.find_children("OpenTripleExterior", "Node3D", true, false)
	var final_shielded: Array[Node] = final_fit.find_children("ShieldedTripleExterior", "Node3D", true, false)
	expect(final_open.size() == 16 and final_shielded.size() == 10, "Every new late-fit light exterior is independently grouped for visual review")
	for group: Node in final_open + final_shielded:
		expect(not group.find_children("*", "MeshInstance3D", true, false).is_empty(), "A light exterior is not an empty emplacement")
		expect(group.find_children("*", "Marker3D", true, false).is_empty(), "No new gameplay marker is added by a light exterior")
	for id: String in ["secondary_01", "secondary_02"]:
		var pivot: Node3D = final_fit.mount_visuals[id].train_axis
		expect(pivot.has_node("FinalSecondaryHousing") and not pivot.has_node("HousingAndControls"), "The two secondary turrets have the revised housing")
	expect(final_fit.find_children("EnclosedTwinRelief", "Node3D", true, false).size() == 6, "Both sides have enclosed lower-tier exterior relief")
	expect(final_fit.find_children("OpenTwinRelief", "Node3D", true, false).size() == 6, "Both sides have open upper-tier exterior relief")
	expect(earlier.find_children("FinalSecondaryHousing", "Node3D", true, false).is_empty(), "The old build is not changed by the new exterior pass")
	# A clipping guard must never pass a forced raised default off as level.
	for id: String in ["secondary_01", "secondary_02"]:
		var record: Dictionary = final_fit.mount_visuals[id]
		var axis: Node3D = record.elevation_axes[0]
		expect(is_zero_approx(axis.rotation.x), "%s loads with the barrels level" % id)
		expect(final_fit.secondary_exterior_clear(id), "Level %s barrel envelope clears neighboring meshes" % id)
		expect(final_fit.apply_weapon_state(id, {"train_rad":0.0,"elevation_rad":0.0})
			and is_zero_approx(axis.rotation.x), "%s genuinely accepts and holds level" % id)
		for heading: float in [-90.0, 90.0]:
			expect(final_fit.apply_weapon_state(id, {"train_rad":deg_to_rad(heading),"elevation_rad":0.0})
				and is_zero_approx(axis.rotation.x) and final_fit.secondary_exterior_clear(id),
				"%s accepts a horizontal side pose without raising the barrel" % id)
		for pose: Vector2 in [Vector2(0,-8), Vector2(0,18), Vector2(-30,0), Vector2(30,0), Vector2(150,0)]:
			var last_pitch: float = axis.rotation.x
			var accepted: bool = final_fit.apply_weapon_state(id, {"train_rad":deg_to_rad(pose.x), "elevation_rad":deg_to_rad(pose.y)})
			expect(final_fit.secondary_exterior_clear(id), "Requested display pose %s %s cannot leave a clipped shaft" % [id, pose])
			expect(is_equal_approx(axis.rotation.x, deg_to_rad(pose.y) if accepted else last_pitch),
				"%s uses the requested pitch or leaves the last pose untouched" % id)
		expect(final_fit.apply_weapon_state(id, {"train_rad":0.0,"elevation_rad":0.0}),
			"%s returns from animation to the unclipped level pose" % id)
	for id: String in ["main_01", "main_02", "secondary_02"]:
		var pivot: Node3D = final_fit.mount_visuals[id].train_axis
		var foundation: Node3D = pivot.get_parent().get_parent()
		var seat: Node3D = foundation.get_node("weapon_seat")
		expect(pivot.global_position.is_equal_approx(seat.global_position), "%s pivot and seat moved together" % id)
		expect(absf(pivot.global_position.z - float({"main_01":-49.6,"main_02":-28.9,"secondary_02":47.4}[id])) < 0.01,
			"%s returns to the reference's approximate horizontal placement" % id)
	var catalogue: Array = JSON.parse_string(FileAccess.get_file_as_string(CATALOGUE))
	var final_rows: Array = catalogue.filter(func(row: Dictionary) -> bool: return row.label == "大和号")
	expect(final_rows.size() == 1 and final_rows[0].scene == SCENE_1945.resource_path and ConfigurationLabel.format_year(final_rows[0].date) == "配置年份：1945 年", "Archive scene and label switch together")
	expect(final_fit.find_children("*", "CollisionObject3D", true, false).is_empty(), "The exhibit does not add physical colliders")
	final_fit.free()
	earlier.free()
	finish("Yamato 1945 exterior")
