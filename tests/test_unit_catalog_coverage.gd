extends SceneTree

## Compare the active exhibit catalog with the game's typed definitions.
## No world is advanced. A data match does not certify historical accuracy.
const DRILL: Script = preload("res://scripts/exercises/north_sea_exercise.gd")
const TASK_TABLE: String = "res://data/bombing/parameters.json"
# Each pair represents the same ship at two different dates. Never count the
# older game definition as a match for the current exhibit.
const EARLIER: Dictionary = {
	"us_essex_cv9_1945_study": "us_essex_cv9_1944_04_15",
	"us_iowa_bb61_1945_study": "us_iowa_bb61_1944_12_28",
	"jp_yamato_1945_04": "jp_yamato_1944_04",
	"jp_yukikaze_1945_study": "jp_yukikaze_1942_06",
}
const COUNTRIES: Dictionary = {"us": "美国", "jp": "日本", "de": "德国"}
const STATUS: Dictionary = {"match": "同版对局定义", "earlier": "仅有早期对局定义", "drill": "仅演练", "gallery": "仅展厅"}
const WARMUP: int = 10
const SAMPLES: int = 200

var units: Array[String] = FirstPlayableSession._json_files("res://data/units")
var dependencies: Array[String] = FirstPlayableSession._json_files("res://data/ammunition")
var shared: Array[String] = FirstPlayableSession._json_files("res://data/units/weapons")
var catalog: DefinitionCatalog = DefinitionCatalog.new()
var exercise: DRILL = DRILL.new()
var definitions: Dictionary = {}
var task_records: Dictionary = {}
var counts: Dictionary = {"match": 0, "earlier": 0, "drill": 0, "gallery": 0}
var rows: Array[PackedStringArray] = []
var issues: PackedStringArray = []
var packed: bool = FileAccess.file_exists("res://project.binary")

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	if not ok:
		issues.append(message)

func _read(path: String) -> Variant:
	var parser: JSON = JSON.new()
	if not FileAccess.file_exists(path) or parser.parse(FileAccess.get_file_as_string(path)) != OK:
		issues.append("Cannot read " + path)
		return null
	return parser.data

func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	# --main-pack can fall back to loose files under --path. Do not let
	# a source checkout silently supply scenes missing from a release.
	if packed and FileAccess.file_exists("res://tools/showcase_runtime.json"):
		push_error("Run the pack check in an isolated project directory")
		quit(1)
		return
	var errors: PackedStringArray = catalog.load_files(units, dependencies, shared)
	_check(errors.is_empty(), "Game catalog rejected %d records or references" % errors.size())
	_check(exercise.load_roster().is_empty(), "Exercise roster was rejected")
	var task_data: Variant = _read(TASK_TABLE)
	if task_data is Dictionary and task_data.get("aircraft") is Dictionary:
		task_records = task_data.aircraft
	else:
		issues.append("Invalid task registry")
	if issues.is_empty():
		_index_definitions()
		_scenarios()
		_gallery()
	if issues.is_empty() and args.has("--benchmark"):
		_benchmark()
	if issues.is_empty():
		for arg: String in args:
			if arg.begins_with("--csv="):
				_write_csv(arg.trim_prefix("--csv="))
	if not issues.is_empty():
		for issue: String in issues:
			push_error(issue)
		quit(1)
		return
	var missing: int = rows.size() - counts.match
	print("CATALOG_INTEGRITY PASS sources=", units.size(), " sea_air=", definitions.size(), " packaged=", packed)
	print("EXHIBIT_COVERAGE total=", rows.size(), " counts=", counts, " unmatched=", missing)
	if args.has("--require-match") and missing > 0:
		print("INCOMPLETE: ", missing, " exhibits have no same-version game definition")
		quit(2)
		return
	quit(0)

func _index_definitions() -> void:
	var provisional: int = 0
	var task_only: int = 0
	for path: String in units:
		var record: Dictionary = _read(path)
		var unit: UnitDefinition = catalog.unit(record.id)
		if unit == null or unit.domain == "ground":
			_check(unit != null, "Typed record missing: " + path)
			continue
		_check(ResourceLoader.exists(unit.model_scene, "PackedScene"), "Missing game scene: " + unit.id)
		_check(not definitions.has(unit.id), "Duplicate definition: " + unit.id)
		definitions[unit.id] = unit
		if unit.source.get("status") == "provisional":
			provisional += 1
		if unit.mounts.is_empty():
			task_only += 1
			_check(_has_task(unit.id), "No game data source for " + unit.id)
	_check(not definitions.is_empty(), "Empty game catalog")
	for id: String in task_records:
		_check(_has_task(id) and catalog.unit_domain(id) == "aircraft", "Unlinked task record: " + id)
	print("GAME_RECORDS provisional=", provisional, " separate_task_table_only=", task_only)

func _has_task(id: String) -> bool:
	var record: Variant = task_records.get(id)
	return record is Dictionary and not record.is_empty()

func _scenarios() -> void:
	var files: Array[String] = FirstPlayableSession._json_files("res://data/scenarios")
	var used: Dictionary = {}
	var references: int = 0
	_check(not files.is_empty(), "No scenarios to test")
	for path: String in files:
		var data: Variant = _read(path)
		# Match FirstPlayableSession's setup order. Groups can reference units
		# created from the scenario's separate ground_deployments section.
		if not data is Dictionary or not GroundDeployments.expand(data, catalog).is_empty() or not catalog.validate_scenario(data).is_empty():
			issues.append("Invalid scenario: " + path)
			continue
		for spawn: Dictionary in data.spawns:
			var id: String = spawn.unit_definition_id
			if definitions.has(id):
				used[id] = true
				references += 1
	for id: String in definitions:
		_check(used.has(id), "No scenario uses " + id)
	print("SCENARIO_INDEX files=", files.size(), " sea_air_refs=", references, " distinct=", used.size())

func _gallery() -> void:
	var entries: Variant = _read(DRILL.EXTERIORS)
	if not entries is Array:
		issues.append("Missing exhibit list")
		return
	var by_id: Dictionary = {}
	var keys: Dictionary = {}
	var mapped: Dictionary = {}
	var totals: Dictionary = {"ship": 0, "aircraft": 0}
	var included: int = 0
	for entry: Dictionary in entries:
		var id: String = entry.id
		var key: String = str(entry.get("fleet_key", entry.get("air_key", ""))).to_upper()
		_check(not id.is_empty() and not by_id.has(id), "Repeated or empty exhibit id: " + id)
		_check(not key.is_empty() and not keys.has(key), "Repeated or empty exhibit key: " + key)
		keys[key] = true
		by_id[id] = entry
	for entry: Dictionary in entries:
		if entry.has("superseded_by"):
			var successor: Dictionary = by_id.get(entry.superseded_by, {})
			_check(not successor.has("superseded_by") and successor.get("kind") == entry.kind, "Invalid replacement for " + str(entry.id))
			continue
		if not totals.has(entry.kind):
			issues.append("Unknown category: " + str(entry.id))
			continue
		totals[entry.kind] += 1
		var status: String = _classify(entry, mapped)
		if ResourceLoader.exists(entry.scene, "PackedScene"):
			included += 1
		elif not packed or status in ["match", "drill"]:
			issues.append("Missing exhibit scene: " + str(entry.id))
	for id: String in definitions:
		_check(mapped.has(id), "Game record is not linked to the gallery: " + id)
	for id: String in exercise.entries:
		_check(by_id.has(id) and not by_id[id].has("superseded_by"), "Exercise entry is not current: " + id)
	_check(totals.ship >= 129 and totals.aircraft >= 33, "Active roster fell below the reviewed baseline")
	print("GALLERY_INDEX active=", rows.size(), " available_scenes=", included, " superseded=", entries.size() - rows.size())

func _classify(entry: Dictionary, mapped: Dictionary) -> String:
	var id: String = entry.id
	var key: String = entry.get("fleet_key", entry.get("air_key", ""))
	var country: String = key.left(2).to_lower()
	var status: String = "gallery"
	var source: String = ""
	var game_date: String = ""
	var registration: String = ""
	var unit: UnitDefinition = definitions.get(id)
	if unit == null and EARLIER.has(id):
		unit = definitions.get(EARLIER[id])
		_check(unit != null, "Missing earlier definition linked to " + id)
	if unit != null:
		_check(not mapped.has(unit.id), "Game record counted twice: " + unit.id)
		mapped[unit.id] = true
		_check(unit.country_id == country and unit.domain == entry.kind, "Country or domain mismatch: " + key)
		game_date = unit.configuration_date
		if unit.id == id:
			status = "match"
			_check(game_date == entry.date and unit.model_scene == entry.scene, "Date or scene mismatch: " + key)
		else:
			status = "earlier"
			_check(game_date < entry.date.get_slice(" · ", 0), "Recheck the earlier edition link: " + key)
		source = unit.source.status
		registration = "主表" if not unit.mounts.is_empty() else ""
		if _has_task(unit.id):
			registration = "独立任务表" if registration.is_empty() else "主表及独立任务表"
	elif exercise.entries.has(id):
		status = "drill"
		var drill_unit: UnitDefinition = exercise.catalog.unit(id)
		_check(drill_unit != null and drill_unit.model_scene == entry.scene and drill_unit.domain == entry.kind and drill_unit.country_id == country, "Exercise catalog mismatch: " + key)
	_check(COUNTRIES.has(country), "Invalid exhibit country: " + key)
	counts[status] += 1
	rows.append(PackedStringArray([key.to_upper(), COUNTRIES.get(country, ""), "军舰" if entry.kind == "ship" else "飞机",
		entry.label, entry.date, STATUS[status], game_date, source, registration]))
	return status

func _write_csv(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		issues.append("Cannot write report: " + path)
		return
	file.store_string("\uFEFF")
	file.store_csv_line(["编号", "国家", "类别", "展品", "展品时期", "与对局目录的关系", "对局版本", "对局资料状态", "对局数据登记位置"])
	for row: PackedStringArray in rows:
		file.store_csv_line(row)
	file.flush()
	_check(file.get_error() == OK, "Could not finish report: " + path)
	file.close()

func _benchmark() -> void:
	# Measure only software overhead. File lists are fixed before sampling.
	var loads: Array[int] = []
	var reads: Array[int] = []
	for i: int in WARMUP + SAMPLES:
		var start: int = Time.get_ticks_usec()
		var fresh: DefinitionCatalog = DefinitionCatalog.new()
		if not fresh.load_files(units, dependencies, shared).is_empty():
			issues.append("Repeated catalog load failed")
			return
		var loaded: int = Time.get_ticks_usec()
		for id: String in definitions:
			var unit: UnitDefinition = fresh.unit(id)
			if unit == null or unit.id != id:
				issues.append("Repeated catalog read failed")
				return
		var end: int = Time.get_ticks_usec()
		if i >= WARMUP:
			loads.append(loaded - start)
			reads.append(end - loaded)
	_timing("catalog_load", loads)
	_timing("read_all_sea_air", reads)

func _timing(label: String, times: Array[int]) -> void:
	times.sort()
	print("BENCH ", label, " n=", times.size(), " p50_us=", times[ceili(times.size() * 0.50) - 1],
		" p95_us=", times[ceili(times.size() * 0.95) - 1])
