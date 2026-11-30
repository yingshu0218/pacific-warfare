extends "res://tests/fixtures/combat_test.gd"

const EXHIBITS := "res://data/naval/armory_exhibits.json"
const SHIPS := "res://data/visual_catalogs/all_exteriors.json"
const GALLERY := preload("res://showcase/naval_armory/armory.tscn")

func run_test() -> void:
	var shelf: Node3D = GALLERY.instantiate()
	root.add_child(shelf)
	var keys: Dictionary = {}
	var paths: Dictionary = {}
	var novel: int = 0
	_verify_quality_gate(shelf)
	_verify_jp_coverage(shelf)
	_verify_kaga_rebuild(shelf)
	_verify_kongo_exterior(shelf)
	_verify_jp_display_choices(shelf)
	_verify_new_deck_displays(shelf)
	for i: int in range(shelf.catalog.size()):
		var row: Dictionary = shelf.catalog[i]
		var id: String = row.id
		expect(not keys.has(id) and not paths.has(row.scene), "Distinct canonical asset " + id)
		keys[id] = true
		paths[row.scene] = true
		novel += int(row.mode != "native")
		shelf.reference_view.button_pressed = not shelf.is_rebuilt(row)
		var opened: bool = shelf.select_asset(i)
		expect(opened, "Browse and instantiate standalone: " + id)
		if not opened:
			continue
		var current: Node3D = shelf.current
		expect(current.get_meta("weapon_exterior_id","") == id, "Stable art identifier")
		var meshes: Array[Node] = current.find_children("*","MeshInstance3D",true,false)
		expect(not meshes.is_empty() and current.find_children("*","CollisionObject3D",true,false).is_empty(),
			"Only presentation meshes, no battle objects: " + id)
		var rect: AABB = shelf._bounds(current)
		expect(rect.size.is_finite() and rect.position.is_finite() and rect.size.length() > .5
			and absf(rect.position.y) <= .05, "Correct deck registration: " + id)
		var count: int = current.visible_tips.size()
		expect(count == int(row.tips), "Expected number of display barrels: " + id)
		for tip: Marker3D in current.visible_tips:
			var at: Vector3 = current.to_local(tip.global_position)
			expect(at.is_finite() and at.z < -.10, "Art points face forward: " + id)
		var duplicate: Node3D = load(row.scene).instantiate()
		root.add_child(duplicate)
		var train: Node3D = duplicate.get_node_or_null("Traverse") as Node3D
		if train != null:
			var before: Transform3D = train.transform
			shelf.yaw.value = 12
			expect(is_equal_approx(current.train_axis.rotation.y,deg_to_rad(12.)), "Preview turns one instance")
			expect(train.transform.is_equal_approx(before), "First instance cannot move another")
		if count > 0:
			var point: Marker3D = current.visible_tips[0]
			var start: Vector3 = point.global_position
			shelf.pitch.value = 14
			expect(not point.global_position.is_equal_approx(start), "Preview pitches the visible end")
		expect(not current.has_method("fire") and not current.has_method("launch"), "No simulation or operation")
		if row.mode != "native":
			var dependencies: PackedStringArray = ResourceLoader.get_dependencies(row.scene)
			expect(dependencies.size() == 1 and dependencies[0].ends_with("articulation.gd"),
				"Extracted asset is entirely independent of its source hull: " + id)
		duplicate.free()

	shelf.reference_view.button_pressed = true
	shelf.search.text = "Mk 24"
	shelf._filter(shelf.search.text)
	expect(shelf.list.item_count == 1, "Search by exact model")
	shelf._filter("甲板武装")
	expect(shelf.list.item_count >= 3, "Search by equipment category")
	expect(keys.size() >= 43 and novel >= 31, "First fleet-wide wave has distinct standalone variants")
	_verify_exhibit_index(shelf)
	shelf.free()
	finish("Reusable naval armory")

func _verify_exhibit_index(shelf: Node3D) -> void:
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string(SHIPS))
	var catalog: Dictionary = {}
	for row: Dictionary in rows:
		catalog[row.id] = row
	var assets: Dictionary = {}
	for row: Dictionary in shelf.catalog:
		assets[row.id] = row
	var exhibits: Array = JSON.parse_string(FileAccess.get_file_as_string(EXHIBITS))
	for exhibit: Dictionary in exhibits:
		var scene: PackedScene = load(catalog[exhibit.id].scene)
		var model: Node3D = scene.instantiate()
		root.add_child(model)
		var observed: Dictionary = {}
		for part: Node in model.find_children("*","Node3D",true,false):
			if str(part.scene_file_path).begins_with("res://assets/naval/weapons/shared_exterior/") \
					or str(part.scene_file_path).begins_with("res://assets/naval/weapons/armory/"):
				observed[part.scene_file_path.get_file().get_basename()] = true
		var expected_native: int = 0
		for id: String in exhibit.mounted:
			var art: Dictionary = assets[id]
			expect(art.status != "study", "No study is counted as installed: " + id)
			if art.mode == "native":
				expected_native += 1
				expect(observed.has(id), "Real exhibit uses the independent scene: " + id)
			elif art.mode == "socket":
				var visual: Node3D = model.visual
				expect(visual.scene_file_path == art.source and visual.mount_visuals.has(art.station),
					"Exhibit source has the verified station: " + id)
			else:
				var path := NodePath("ArchiveGunPivots/" + str(art.station))
				expect(model.scene_file_path == art.source and model.has_node(path),
					"Exhibit source has the verified station: " + id)
		expect(observed.size() == expected_native, "All actually placed shared scenes indexed")
		for alias: String in exhibit.aliases:
			for reference: bool in [false, true]:
				shelf.reference_view.button_pressed = reference
				shelf.search.text = alias
				shelf.search.text_changed.emit(alias)
				var found: Array[String] = []
				for i: int in shelf.results:
					found.append(shelf.catalog[i].id)
				var expected: Array[String] = []
				for id: String in exhibit.mounted:
					if shelf.is_rebuilt(assets[id]) != reference:
						expected.append(id)
				expect(found.size() == expected.size(), "Ship alias respects quality gate: " + alias)
				for id: String in expected:
					expect(id in found, "Ship alias lists the scoped variant: " + alias + " " + id)
				expect(not "jp_type96_25mm_twin_open" in found, "Do not surface a study as installed")
		model.free()

	shelf.search.text_changed.emit("武藏研究版")
	expect(shelf.results.size() == 1 and shelf.catalog[shelf.results[0]].status == "study",
		"Study is still available through general asset search")
	shelf.search.text_changed.emit("no_compatible_asset_xyz")
	expect(shelf.current == null and shelf.results.is_empty(), "Empty result clears stale model")

func _verify_quality_gate(shelf: Node3D) -> void:
	expect(not shelf.reference_view.button_pressed, "Opens in rebuilt-only mode")
	var all_seen: Dictionary = {}
	for reference: bool in [false, true]:
		shelf.reference_view.button_pressed = reference
		shelf.search.text = ""
		shelf.search.text_changed.emit("")
		for i: int in shelf.results:
			var row: Dictionary = shelf.catalog[i]
			var correct: bool = (row.mode == "native" and row.status == "ready") != reference
			expect(correct and not all_seen.has(i), "Reference and rebuilt listings are disjoint")
			all_seen[i] = true
	expect(all_seen.size() == shelf.catalog.size(), "No records lost during partition")
	shelf.reference_view.button_pressed = false
	shelf.search.text_changed.emit("Mk 24")
	expect(shelf.results.is_empty() and shelf.current == null, "Old model cannot be found in rebuilt view")
	for i: int in range(shelf.catalog.size()):
		var row: Dictionary = shelf.catalog[i]
		if row.mode != "native":
			expect(row.status == "archive_art" and not shelf.select_asset(i),
				"Old model has reference status and cannot preview through the rebuilt view")
	shelf.search.text_changed.emit("")



func _verify_kaga_rebuild(shelf: Node3D) -> void:
	shelf.search.text_changed.emit("jp_kaga_203mm_rebuilt")
	expect(shelf.results.size() == 1 and shelf.current != null, "Kaga rebuilt art opens in rebuilt view")
	if shelf.current != null:
		expect(shelf.current.has_node("RecessedFascia") and shelf.current.has_node("DarkRecess"),
			"Kaga has separate exterior surround and shaded recess")
		expect(shelf.current.get_node("RecessedFascia").mesh is ArrayMesh, "Kaga fascia is independent mesh")
	shelf.search.text_changed.emit("jp_kaga_203mm_casemate")
	expect(shelf.results.is_empty() and shelf.current == null, "Kaga original remains reference-only")
	shelf.search.text_changed.emit("")

func _verify_jp_coverage(shelf: Node3D) -> void:
	var registry: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/naval/jp_armory_coverage.json"))
	var jp: Dictionary = {}
	var archive: Dictionary = {}
	for row: Dictionary in shelf.catalog:
		if row.country == "jp":
			jp[row.id] = row
			if row.status == "archive_art":
				archive[row.id] = true
	for entry: Dictionary in registry.archive_review:
		expect(archive.erase(entry.reference), "Unique record refers to a Japanese reference archive row")
		expect(entry.review in ["standalone_available", "candidate_only", "unresolved"], "Clear coverage status")
		if entry.review != "unresolved":
			var candidate: Dictionary = jp.get(entry.asset,{})
			expect(not candidate.is_empty() and shelf.is_rebuilt(candidate), "Coverage target is independently built")
			if entry.review == "standalone_available" and not candidate.is_empty():
				expect(jp[entry.reference].tips == candidate.tips, "Confirmed shape has same display tip count")
		if entry.get("reuse_scope","") == "appearance_family_only":
			expect(entry.review == "standalone_available" and str(entry.get("source","")).begins_with("https://"),
				"Art family reuse carries its source")
			expect(not entry.has("station") and not entry.has("mounted"),
				"Art family reuse cannot assert host placement")
		if entry.review != "standalone_available":
			expect(not entry.note.is_empty(), "Uncertain mapping is distinguished from available art")
	expect(archive.is_empty(), "Every archived Japanese reference is accounted for")


func _verify_kongo_exterior(shelf: Node3D) -> void:
	var id := "jp_kongo_152mm_casemate"
	shelf.search.text_changed.emit(id)
	expect(shelf.results.size() == 1 and shelf.current != null,
		"Kongo secondary has its own exhibit in the default collection")
	if shelf.current != null:
		expect(shelf.current.has_node("Traverse/RoundedUpperShield")
			and shelf.current.has_node("Traverse/Elevation/CanvasOuterSilhouette"),
			"Kongo display uses its own low shield and cloth silhouette")
	var actual: Array = JSON.parse_string(FileAccess.get_file_as_string(EXHIBITS))
	for ship: Dictionary in actual:
		expect(not id in ship.mounted, "New standalone art does not change host configuration")
	shelf.search.text_changed.emit("")


func _verify_jp_display_choices(shelf: Node3D) -> void:
	var registry: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/naval/jp_armory_coverage.json"))
	var original: Dictionary = {}
	for row: Dictionary in registry.archive_review:
		if row.review != "standalone_available":
			original[row.reference] = row.asset
	shelf.search.text = "not a model"
	shelf._filter(shelf.search.text)
	shelf.jp_review_view.button_pressed = true
	expect(shelf.search.text.is_empty() and shelf.results.size() == 4 and shelf.list.item_count == 4,
		"Review switch opens the four game choices without inheriting stale search")
	var seen: Dictionary = {}
	for index: int in shelf.results:
		var art: Dictionary = shelf.catalog[index]
		var choice: Dictionary = shelf.jp_review.get(art.id, {})
		expect(not choice.is_empty() and shelf.is_rebuilt(art), "Only original standalone art enters the game review")
		expect(original.get(choice.reference) == art.id and not seen.has(choice.reference),
			"Each unresolved historical record has one explicit game choice")
		expect(not choice.has("mounted") and not choice.has("station"), "Review choice cannot assert mounting")
		seen[choice.reference] = true
		expect(shelf.select_asset(index) and shelf.status.text.contains(choice.note),
			"User can select the game model and read the exact status")
		if choice.use == "scenery_only":
			expect(not shelf.yaw.editable and not shelf.pitch.editable and shelf.current.visible_tips.is_empty(),
				"Decorative case has no weapon axes or visual tips")
	expect(seen.size() == original.size(), "No missing or silently promoted historical records")
	shelf._filter("翔鹤")
	expect(shelf.results.size() == 1 and shelf.catalog[shelf.results[0]].id == "jp_type96_carrier_low_smoke_shield",
		"Review search matches the case label")
	shelf.reference_view.button_pressed = true
	expect(not shelf.jp_review_view.button_pressed, "Legacy reference view and game review are exclusive")
	shelf.reference_view.button_pressed = false
	shelf._filter("")


func _verify_new_deck_displays(shelf: Node3D) -> void:
	shelf.reference_view.button_pressed = false
	shelf.jp_review_view.button_pressed = false
	shelf.search.text_changed.emit("静态展件")
	expect(shelf.results.size() == 6, "All six static deck displays are discoverable")
	var exhibit_rows: Array = JSON.parse_string(FileAccess.get_file_as_string(EXHIBITS))
	for index: int in shelf.results:
		var row: Dictionary = shelf.catalog[index]
		expect(row.get("display_only") == true and shelf.select_asset(index), "Independent deck display opens")
		if shelf.current == null:
			continue
		var model: Node3D = shelf.current
		expect(model.get_meta("display_only",false) == true and not shelf.yaw.editable
			and not shelf.pitch.editable and not model.has_node("Traverse")
			and not model.has_method("fire") and not model.has_method("launch"), "Static model only: " + row.id)
		expect(absf(shelf._bounds(model).position.y) < .001 and shelf._bounds(model).size.y > .5,
			"Deck display meets the gallery floor: " + row.id)
		for ship: Dictionary in exhibit_rows:
			expect(row.id not in ship.mounted, "Static display does not change ship loadout: " + row.id)
	shelf.search.text_changed.emit("")
