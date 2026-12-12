extends SceneTree

## Exercise the two presentation paths without advancing a game world.
## A gallery caption only describes the UI. It is not a simulation result.
const COVERAGE: Script = preload("res://tests/test_unit_catalog_coverage.gd")
const GALLERY: Script = preload("res://showcase/us_model_gallery/viewer.gd")
const ARCHIVE: PackedScene = preload("res://showcase/archive_gallery/viewer.tscn")
const GAME: PackedScene = preload("res://showcase/first_playable.tscn")
# Together these scenes cover every current sea and air definition. Avoid
# rebuilding the same terrain dozens of times during a routine smoke test.
const SAMPLE: Array[String] = [
	"res://data/scenarios/s14_expansion_harbor.json",
	"res://data/scenarios/s14_attack_d4y.json",
]

var exhibits: Dictionary = {}
var instances: Dictionary = {}
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	var scenarios: Array[String] = SAMPLE
	if OS.get_cmdline_user_args().has("--all-scenarios"):
		scenarios = FirstPlayableSession._json_files("res://data/scenarios")
	_check(not scenarios.is_empty(), "No scenarios found")
	var catalog: DefinitionCatalog
	for path: String in scenarios:
		var game: FirstPlayableGame = GAME.instantiate()
		game.scenario_path = path
		game.process_mode = Node.PROCESS_MODE_DISABLED
		root.add_child(game)
		_check(game.running, "Cannot load " + path)
		if game.running:
			game.session.world.set_paused(true)
			await process_frame
			_check(game.session.world.paused and game.session.world.tick == 0, "Unexpected simulation step in " + path)
			catalog = game.session.catalog
			_record_instances(game)
		game.free()
		await process_frame
		if failures:
			quit(1)
			return
		print("SCENE_OK ", path.get_file())
	if catalog == null:
		quit(1)
		return
	for file: String in FirstPlayableSession._json_files("res://data/units"):
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
		if catalog.unit_domain(data.id) in ["ship", "aircraft"]:
			_check(instances.has(data.id), "No runtime instance for " + str(data.id))
	var total: int = 0
	for entry: Dictionary in instances.values():
		total += entry.count
	print("SCENE_LOAD scenarios=", scenarios.size(), " instances=", total, " distinct=", instances.size())
	await _inspect_archive()
	_compare()
	print("SCENE_BINDINGS failures=", failures)
	quit(1 if failures else 0)

func _record_instances(game: FirstPlayableGame) -> void:
	var seen: Dictionary = {}
	for spawn: Dictionary in game.session.scenario.spawns:
		var id: String = spawn.id
		var definition: UnitDefinition = game.session.catalog.unit(spawn.unit_definition_id)
		if definition.domain not in ["ship", "aircraft"]:
			continue
		var key: String = game.scenario_path.get_file() + "/" + id
		var unit: UnitState = game.session.world.get_unit(id)
		_check(unit != null and unit.definition_id == definition.id, key + " wrong simulation identity")
		_check(game.session.presentation_units.get(id, {}).get("definition_id") == definition.id, key + " wrong presentation identity")
		var model: Node3D = game.models.get(id)
		if not is_instance_valid(model):
			_check(false, key + " missing scene instance")
			continue
		_check(model.get_parent() == game and not seen.has(model), key + " invalid instance ownership")
		seen[model] = true
		_check(game.metadata.get(id, {}).get("definition_id") == definition.id, key + " wrong UI identity")
		_check(model.scene_file_path == definition.model_scene, key + " wrong scene")
		_check(not model.find_children("*", "MeshInstance3D", true, false).is_empty(), key + " missing geometry")
		if not instances.has(definition.id):
			instances[definition.id] = {"scene": model.scene_file_path, "date": definition.configuration_date,
				"kind": definition.domain, "count": 0}
		var record: Dictionary = instances[definition.id]
		_check(record.scene == model.scene_file_path and record.date == definition.configuration_date, key + " version drift")
		record.count += 1

func _inspect_archive() -> void:
	var gallery: GALLERY = ARCHIVE.instantiate()
	root.add_child(gallery)
	await process_frame
	_check(gallery.picker.item_count == gallery.catalog.size(), "Selector count differs from archive")
	var modes: Dictionary = {"ship": [0, 0], "aircraft": [0, 0]}
	for index: int in gallery.catalog.size():
		var entry: Dictionary = gallery.catalog[index]
		var id: String = entry.id
		var previous: Node3D = gallery.model
		gallery.picker.item_selected.emit(index)
		await process_frame
		_check(not is_instance_valid(previous) and gallery.selected == index and gallery.picker.selected == index, id + " stale selection")
		_check(not exhibits.has(id) and not entry.has("superseded_by"), id + " duplicate or retired exhibit")
		_check(gallery.model.scene_file_path == entry.scene, id + " wrong archive scene")
		_check(gallery.visual_triangles > 0 and gallery.bounds.is_finite(), id + " invalid visual")
		var caption: String = gallery.caption.text
		var demo: bool = caption.contains("同步演示")
		_check(caption.begins_with(entry.label) and demo != caption.contains("静态外观对照"), id + " inconsistent caption")
		modes[entry.kind][int(demo)] += 1
		exhibits[id] = {"scene": gallery.model.scene_file_path, "kind": entry.kind, "date": entry.date, "demo": demo}
	gallery.free()
	_check(exhibits.size() >= 162, "Incomplete archive")
	print("ARCHIVE_LABELS total=", exhibits.size(), " [static,demo]=", modes)

func _compare() -> void:
	var matches: int = 0
	var earlier: int = 0
	var demo_matches: int = 0
	var matched_instances: int = 0
	var earlier_instances: int = 0
	for id: String in instances:
		var record: Dictionary = instances[id]
		print("SCENE_MODEL ", id, " count=", record.count)
		if exhibits.has(id):
			var entry: Dictionary = exhibits[id]
			_check(entry.kind == record.kind and entry.date == record.date and entry.scene == record.scene, id + " archive and game disagree")
			matches += 1
			matched_instances += record.count
			demo_matches += int(entry.demo)
		else:
			var current: Variant = COVERAGE.EARLIER.find_key(id)
			if current == null or not exhibits.has(current):
				_check(false, id + " has no corresponding exhibit")
				continue
			var revised: Dictionary = exhibits[current]
			_check(revised.kind == record.kind and revised.scene != record.scene
				and record.date < str(revised.date).get_slice(" · ", 0), id + " invalid earlier edition")
			earlier += 1
			earlier_instances += record.count
	_check(matches + earlier == instances.size() and not instances.is_empty(), "Incomplete version comparison")
	print("SCENE_VERSIONS current=", matches, " earlier=", earlier, " current_instances=", matched_instances,
		" earlier_instances=", earlier_instances, " current_with_demo_label=", demo_matches)
