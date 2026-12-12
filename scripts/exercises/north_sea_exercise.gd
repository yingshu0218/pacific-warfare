extends RefCounted

## Independent scenario. Only the catalog and the flight and ship profiles
## differ from the regular simulation. No render node owns a unit transform.
const CONFIG: String = "res://data/exercises/north_sea.json"
const EXTERIORS: String = "res://data/visual_catalogs/all_exteriors.json"
const SHIPS: Array[String] = ["ship_1", "ship_2", "ship_3", "ship_4"]
const AIR: Array[String] = ["air_1", "air_2"]
const MODES: Array[String] = ["编队巡航", "伴随撤离", "低油接替"]
const GROUPS: Array = [
	["de01", "de07", "de10", "de22"], ["de02", "de08", "de11", "de23"],
	["de03", "de06", "de09", "de12"], ["de04", "de17", "de21", "de24"],
	["de05", "de15", "de16", "de18"], ["de13", "de14", "de19", "de20"]]
const POSITIONS: Array[Vector3] = [Vector3.ZERO, Vector3(-620, 0, -279), Vector3(620, 0, -279), Vector3(620, 0, 279)]

var world: SimulationWorld
var catalog: DefinitionCatalog = DefinitionCatalog.new()
var fleet: FleetConfig = FleetConfig.new()
var flight: AircraftPerformance = AircraftPerformance.new()
var ships: Array[String] = []
var planes: Array[String] = []
var entries: Dictionary = {}
var identifiers: Dictionary = {}
var serial: int = 0

func load_roster() -> PackedStringArray:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
	var gallery: Variant = JSON.parse_string(FileAccess.get_file_as_string(EXTERIORS))
	if not data is Dictionary or not gallery is Array:
		return ["north_sea_data_unavailable"]
	var errors: PackedStringArray = fleet.load_file()
	if not errors.is_empty():
		return errors
	var config: Dictionary = fleet.data.duplicate(true)
	config.commanders = {"de": data.commander}
	config.profiles = {}
	flight.records = {}
	ships.clear()
	planes.clear()
	entries.clear()
	identifiers.clear()
	var units: Array[Dictionary] = []
	for entry: Dictionary in gallery:
		var id: String = entry.id
		if not id.begins_with("de_"):
			continue
		var ship: bool = entry.kind == "ship"
		var key: String = entry.fleet_key if ship else entry.air_key
		if not data.roster.has(id) or entries.has(id) or identifiers.has(key) or not ResourceLoader.exists(entry.scene):
			errors.append("north_sea_missing_or_duplicate:" + id)
			continue
		var spec: Dictionary = data.roster[id]
		var presets: Dictionary = data.ship_motion if ship else data.air_motion
		if not presets.has(spec.motion):
			errors.append("north_sea_unknown_motion:" + id)
			continue
		var profile: Dictionary = presets[spec.motion].duplicate(true)
		profile["navigation_only"] = true
		if ship:
			profile["exercise_max_knots"] = spec.exercise_max_knots
			config.profiles[id] = profile
			ships.append(key)
		else:
			if not _air_profile(profile, spec, data.flight_limits):
				errors.append("north_sea_invalid_flight:" + id)
				continue
			flight.records[id] = profile
			planes.append(key)
		entries[id] = entry
		identifiers[key] = id
		units.append({"id": id, "display_name": entry.label, "domain": entry.kind, "country_id": "de",
			"service_entry_year": spec.service_entry_year, "configuration_date": entry.date.get_slice(" · ", 0),
			"dimensions_m": spec.dimensions_m, "model_scene": entry.scene, "source": data.source,
			"mounts": [], "weapon_definitions": [], "historical_fixed_armament": [],
			"dedicated_aa_historical": [], "dedicated_aa_game": []})
	var grouped: Array[String] = []
	for group: Array in GROUPS:
		grouped.append_array(group)
	grouped.sort()
	ships.sort()
	planes.sort()
	if grouped != ships or planes.size() != 12 or entries.size() != data.roster.size():
		errors.append("north_sea_incomplete_roster")
	if errors.is_empty():
		errors.append_array(catalog.load_data(units, []))
		errors.append_array(fleet.load_data(config))
	return errors

func _air_profile(p: Dictionary, spec: Dictionary, limits: Dictionary) -> bool:
	for field: String in ["stall_mps", "cruise_mps", "max_level_mps", "reference_mass_kg"]:
		if not SimData.finite_number(spec.get(field)) or float(spec[field]) <= 0.0:
			return false
		p[field] = spec[field]
	if p.stall_mps * 1.4 >= p.cruise_mps or p.cruise_mps >= p.max_level_mps * 0.90:
		return false
	p["role"] = "navigation"
	p["optimum_altitude_m"] = p.ceiling_m * 0.55
	p["sea_level_max_mps"] = p.max_level_mps * 0.92
	p["combat_mps"] = p.max_level_mps * 0.88 # upper bound used for catching up
	p["reserve_s"] = 450.0
	p["spatial"] = limits.duplicate(true)
	p.spatial["wing_span_m"] = spec.dimensions_m[0]
	return true

func start(flag: String = "de01", airframe: String = "DE-A01", mode: int = 0) -> PackedStringArray:
	if not ships.has(flag) or not planes.has(airframe) or mode < 0 or mode >= MODES.size():
		return ["north_sea_invalid_selection"]
	var group: Array[String] = []
	for preset: Array in GROUPS:
		if preset.has(flag):
			group.assign(preset)
			break
	group.erase(flag)
	group.push_front(flag)
	var spawns: Array[Dictionary] = []
	var pace: float = minf(8.0, fleet.profile(identifiers[flag]).cruise_mps)
	for i: int in SHIPS.size():
		var initial: Dictionary = {}
		if i == 0:
			initial["ship_initial"] = {"flagship_priority": 200.0}
		if mode == 1 and i == 2:
			initial["damage"] = {"propulsion_factor": 0.35, "control_factor": 1.0}
		var position: Vector3 = Vector3(1130, 0, -670) if mode == 1 and i == 3 else POSITIONS[i]
		spawns.append(_spawn(SHIPS[i], group[i], position, pace, initial))
	var p: Dictionary = flight.profile(identifiers[airframe])
	for i: int in AIR.size():
		var initial: Dictionary = {"withdrawal_center_m": fleet.data.commanders.de.air_retreat_center_m, "withdrawal_radius_m": 800.0}
		if mode == 2 and i == 0:
			initial["fuel_kg"] = p.cruise_burn_kgps * 300.0
		var position: Vector3 = Vector3(-420, 720, -380) + Vector3(90, 120, 180) * i
		spawns.append(_spawn(AIR[i], airframe, position, p.cruise_mps, {"aircraft_initial": initial}))
	var next: SimulationWorld = SimulationWorld.new()
	var errors: PackedStringArray = next.configure(catalog, {"id": "north_sea", "seed": 12036, "tick_hz": 30,
		"factions": ["de"], "spawns": spawns, "groups": [{"id": "flight", "faction_id": "de", "member_ids": AIR.duplicate()}]})
	if errors.is_empty():
		errors.append_array(AircraftSuite.install(next, flight))
	if errors.is_empty():
		errors.append_array(FleetSuite.install(next, fleet, true, flight))
	if not errors.is_empty():
		return errors
	world = next
	serial = 0
	# Dispatch the first commander decision before the observer reads orders.
	world.step_ticks(2)
	return []

func _spawn(id: String, key: String, position: Vector3, speed: float, initial: Dictionary) -> Dictionary:
	return {"id": id, "unit_definition_id": identifiers[key], "faction_id": "de", "position_m": SimData.array3(position),
		"velocity_mps": [0.0, 0.0, -speed], "rotation_rad": [0.0, 0.0, 0.0], "module_data": initial}

func recall(id: String) -> Dictionary:
	if world == null or (not AIR.has(id) and not SHIPS.has(id)) or not world.get_unit(id).active:
		return {"accepted": false, "reason": "recipient_inactive"}
	var unit: UnitState = world.get_unit(id)
	if not unit.active_order_id.is_empty() and world.order_snapshot(unit.active_order_id, "de").get("order_type", "") == "retreat":
		return {"accepted": false, "reason": "ordered_retreat"}
	var order: BattleOrder = BattleOrder.new()
	serial += 1
	order.order_id = "north_sea_recall_%d" % serial
	order.faction_id = "de"
	order.source = "human"
	order.issuer_id = "observer"
	order.recipient_ids = [id]
	order.order_type = "retreat"
	order.intent = "ordered_retreat"
	var base: Dictionary = fleet.data.commanders.de
	order.area = {"center_m": base.air_retreat_center_m if AIR.has(id) else base.retreat_center_m, "radius_m": 800.0}
	return world.submit_order(order)
