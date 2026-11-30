extends "res://tests/fixtures/combat_test.gd"

const MOUNTS := preload("res://assets/naval/weapons/shared_exterior/mount_catalog.gd")
const HULL := preload("res://scenes/ships/yamato_class_archive/shared_outline.gd")

func run_test() -> void:
	var source: Dictionary = {}
	for scene: PackedScene in [MOUNTS.MAIN, MOUNTS.SECONDARY, MOUNTS.TWIN_SHIELDED,
			MOUNTS.TWIN_OPEN, MOUNTS.LIGHT_HOODED, MOUNTS.LIGHT_OPEN,
			MOUNTS.LIGHT_SINGLE, MOUNTS.LIGHT_TWIN_CANDIDATE, MOUNTS.BRIDGE_TWIN, MOUNTS.LIGHT_FACETED]:
		var art: Node3D = scene.instantiate()
		var sibling: Node3D = scene.instantiate()
		root.add_child(art)
		root.add_child(sibling)
		source[art.variant] = scene.resource_path
		expect(art.get_meta("weapon_exterior_id") == art.variant, "Standalone variant identifies its source")
		expect(art.position == Vector3.ZERO and art.elevation_axis.get_parent() == art.train_axis,
			"Component owns its axes and uses local deck seat")
		expect(art.visible_tips.size() == int(art.PROFILES[art.variant][0]), "Visual barrel count")
		var before: Vector3 = art.visible_tips[0].global_position
		var sibling_before: Vector3 = sibling.visible_tips[0].global_position
		art.train_axis.rotation.y = 0.3
		art.elevation_axis.rotation.x = 0.2
		expect(not art.visible_tips[0].global_position.is_equal_approx(before), "Barrel follows both joints")
		expect(sibling.visible_tips[0].global_position.is_equal_approx(sibling_before), "Same asset has independent motion per instance")
		expect(art.find_children("*","CollisionObject3D",true,false).is_empty(), "Asset is game art only")
		art.free()
		sibling.free()

	var yamato: CapitalShipAdapter = load("res://scenes/ships/yamato_class_archive/yamato_gallery_1945.tscn").instantiate()
	var musashi: Node3D = load("res://scenes/ships/jp_musashi_1944/musashi_visual.tscn").instantiate()
	root.add_child(yamato)
	root.add_child(musashi)
	expect(musashi is HULL and yamato._builder.exterior is HULL, "Ship-specific shell art derives from one class outline")
	var yamato_set := _component_sources(yamato,source)
	var musashi_set := _component_sources(musashi,source)
	expect(musashi_set.size() == 6 and yamato_set.size() == 8, "Expected variants for each host")
	for key: String in musashi_set:
		expect(yamato_set.has(key), "Both ships use the same asset for " + key)
	expect(not musashi_set.has("jp_type89_127mm_twin_open"), "Reuse does not copy Yamato's extra open twin stations to Musashi")
	expect(musashi_set.get("jp_type93_13mm_twin_open") == 2 and yamato_set.get("jp_type93_13mm_twin_open") == 2, "Each bridge pair uses the common asset")
	expect(not musashi_set.has("jp_type96_25mm_twin_open") and not yamato_set.has("jp_type96_25mm_twin_open"), "Study variants are not silently assigned to either ship")
	expect(musashi.get_meta("configuration_date") != yamato.model_root.get_meta("configuration_date"), "Separate per-ship fits")
	yamato.free()
	musashi.free()
	finish("Shared ship mount exteriors")

func _component_sources(ship: Node3D, source: Dictionary) -> Dictionary:
	var tally: Dictionary = {}
	for node: Node in ship.find_children("*","Node3D",true,false):
		if not node.has_meta("weapon_exterior_id"):
			continue
		var key: String = node.get_meta("weapon_exterior_id")
		expect(source.has(key) and source.get(key) == node.scene_file_path, "Uses the canonical PackedScene: " + key)
		tally[key] = int(tally.get(key,0)) + 1
	return tally
