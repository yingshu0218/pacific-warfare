extends "res://tests/fixtures/fleet_test.gd"

const LABELS: Script = preload("res://ui/observer_text.gd")
const CARRIER: Script = preload("res://tests/air_operations/fixture.gd")

func run_test() -> void:
	_screen()
	_patrol()
	_relief()
	_no_relief()
	_flight()
	_recall()
	_carrier_handoff()
	for code: String in ["waiting_wingman", "return_to_ward", "withdrawal_escort", "withdrawal_escorted", "cannot_escort_self"]:
		expect(LABELS.reason(code) != code and LABELS.reason(code) != LABELS.reason("unknown_code"), "Observer explains " + code)
	finish("unit_actions")

func _screen() -> void:
	var world: SimulationWorld = FLEET.world([
		FLEET.spawn("core", Vector3.ZERO, 7.0, 0.0, "jp_yamato_1944_04"),
		FLEET.spawn("a", Vector3(620, 0, -279), 7.0),
		FLEET.spawn("b", Vector3(-620, 0, -279), 7.0),
		FLEET.spawn("c", Vector3(1100, 0, 400), 7.0)])
	FLEET.order(world, "one", ["a"], "escort", "core")
	FLEET.order(world, "two", ["b"], "escort", "core")
	world.step_ticks(1)
	var a: UnitState = world.get_unit("a")
	var b: UnitState = world.get_unit("b")
	var core: UnitState = world.get_unit("core")
	expect(a.task.ship.slot == 1 and b.task.ship.slot == 0, "Separate orders form one screen without crossing sides")
	expect(a.task.ship.leader_id == "core" and b.task.ship.leader_id == "core", "Both escorts report their actual ward")
	expect(a.task.ship.goal_m.x > 0 and b.task.ship.goal_m.x < 0, "Station controls are distinct")
	expect(LABELS.formation(a.snapshot(), {"core": "旗舰"}).contains("右舷护航 · 旗舰"), "Selected ship shows its side and real ward")
	expect(is_equal_approx(a.module_data.ship_control.speed_mps, 7.0), "On-station ship matches the moving core")
	var point: Vector3 = FleetFormations.station(core, 1, "escort", 620.0)
	var profile: Dictionary = FLEET.config().profile(a.definition_id)
	var ahead: Dictionary = FleetFormations.follow(a, core, point + Vector3.BACK * 300, profile)
	var behind: Dictionary = FleetFormations.follow(a, core, point + Vector3.FORWARD * 300, profile)
	expect(ahead.speed_mps < 7 and behind.speed_mps > 7 and ahead.goal_m.z < a.position_m.z, "Signed error eases off ahead and closes from behind")
	FLEET.cancel(world, "one")
	world.step_ticks(1)
	FLEET.order(world, "three", ["c"], "escort", "core")
	world.step_ticks(1)
	expect(b.task.ship.slot == 0 and world.get_unit("c").task.ship.slot == 1, "Vacancy is reused without moving the survivor")
	FLEET.order(world, "cover", ["b"], "escort", "core", Vector3.ZERO, 2000, "human", "air_defence_cover")
	world.step_ticks(1)
	expect(b.task.ship.slot == 0 and b.task.ship.phase == "air_defence" and b.task.ship.goal_m.x < -620, "Reassignment changes posture on the same side")
	FLEET.order(world, "illegal", ["core"], "escort", "core")
	world.step_ticks(1)
	expect(FLEET.record(world, "illegal").reason == "cannot_escort_self", "A ship cannot follow itself")
	core.active = false
	world.step_ticks(1)
	expect(FLEET.record(world, "cover").execution.b.reason == "protected_unit_lost", "Loss remains distinct from successful withdrawal")
	expect(world.reset(), "The same world can restart")
	FLEET.order(world, "again", ["c"], "escort", "core")
	world.step_ticks(1)
	expect(world.get_unit("c").task.ship.slot == 1, "No stale slot reservations survive a reset")

func _route(world: SimulationWorld, ids: Array[String], start: Vector3) -> void:
	var order: BattleOrder = BattleOrder.new()
	order.order_id = "route"
	order.issuer_id = "test"
	order.faction_id = world.get_unit(ids[0]).faction_id
	order.recipient_ids = ids
	order.order_type = "patrol"
	order.waypoints_m = [SimData.array3(start), SimData.array3(start + Vector3.FORWARD * 20000)]
	expect(world.submit_order(order).accepted, "Patrol with multiple waypoints is accepted")

func _patrol() -> void:
	var spawns: Array = [FLEET.spawn("core", Vector3.ZERO, 9.0, 0.0, "us_iowa_bb61_1944_12_28", "us")]
	for i: int in 3:
		spawns.append(FLEET.spawn("s%d" % i, Vector3(341 if i % 2 == 0 else -341, 0, 620 * (i + 1)), 9.0, 0.0, "us_fletcher_dd445_1942_07_18", "us"))
	var world: SimulationWorld = FLEET.world(spawns)
	_route(world, ["core", "s0", "s1", "s2"], Vector3.ZERO)
	world.step_ticks(1)
	var core: UnitState = world.get_unit("core")
	var tail: UnitState = world.get_unit("s2")
	expect(core.task.ship.phase == "cruise", "An intact long column does not trigger a slow-down")
	for gap: int in [-1600, 1600, 1200, 700]:
		tail.position_m = FleetFormations.station(core, 2, "patrol", 620) + Vector3.BACK * gap
		world.step_ticks(1)
		expect(core.module_data.fleet_formation.reforming == (gap > 700), "Separate reform and release thresholds at %d" % gap)
	core.active = false
	world.step_ticks(1)
	var replacement: UnitState = world.get_unit("s0")
	expect(replacement.task.ship.leader_id == "s0" and replacement.task.ship.goal_m.z < -19000, "Flagship replacement continues the current leg")

func _relief() -> void:
	var settings: FleetConfig = FLEET.config()
	settings.data.commanders.jp.retreat_center_m = [0.0, 0.0, -960.0]
	var world: SimulationWorld = FLEET.world([
		FLEET.spawn("core", Vector3(1700, 0, 0), 6.0, 0.0, "jp_yamato_1944_04"),
		FLEET.spawn("ward", Vector3.ZERO, 5.0),
		FLEET.spawn("near", Vector3(-520, 0, -400), 5.0),
		FLEET.spawn("far", Vector3(1100, 0, -280), 6.0)], [], true, false, settings, 20)
	var ward: UnitState = world.get_unit("ward")
	var helper: UnitState = world.get_unit("near")
	ward.module_data.damage = {"propulsion_factor": 0.35, "control_factor": 1.0}
	world.step_ticks(3)
	var escort_id: String = helper.active_order_id
	var escort: Dictionary = FLEET.record(world, escort_id)
	expect(escort.intent == "withdrawal_escort" and escort.target_id == "ward", "Nearest available escort accompanies the damaged ship")
	expect(world.get_unit("far").task.ship.leader_id == "core", "The other guard stays with the main group")
	var track: Array[Dictionary] = []
	for sample: int in 85:
		FLEET.run(world, 2.0)
		track.append({"time_s": world.time_s(), "helper": helper.position_m, "ward": ward.position_m, "active": ward.active,
			"order": helper.active_order_id, "reason": helper.task.get("ship", {}).get("reason", "")})
		if not ward.active and helper.task.get("ship", {}).get("leader_id", "") == "core":
			break
	expect(not ward.active and ward.module_data.ship_motion.exited, "The ward actually reaches the exit")
	expect(FLEET.record(world, escort_id).execution.near.reason == "withdrawal_escorted", "Successful escort reports completion")
	expect(helper.active and helper.task.get("ship", {}).get("leader_id", "") == "core", "The released escort rejoins the core")
	var missions: int = 0
	for order: Dictionary in world.orders_snapshot():
		if order.intent == "withdrawal_escort":
			missions += 1
	expect(missions == 1, "No duplicate escort orders across commander updates")
	evidence["relief"] = track
	# Follow through the turn and any local avoidance. Assignment by itself
	# is not proof that the escort actually sailed back to a moving station.
	var arrival: Array[Dictionary] = []
	for sample: int in 35:
		FLEET.run(world, 30)
		var station: Dictionary = helper.module_data.get("fleet_formation", {})
		var error: float = station.get("station_error_m", INF)
		arrival.append({"time_s": world.time_s(), "helper": helper.position_m, "error_m": error,
			"goal": station.get("station_m", Vector3.ZERO), "reason": helper.task.get("ship", {}).get("reason", "")})
		if station.get("leader_id", "") == "core" and error < 150.0:
			break
	expect(arrival[-1].error_m < 150.0 and helper.task.ship.leader_id == "core", "Escort reaches the moving station after local avoidance")
	evidence["return"] = arrival

func _no_relief() -> void:
	for blocked: bool in [true, false]:
		var world: SimulationWorld = FLEET.world([
			FLEET.spawn("core", Vector3(1500, 0, 0), 6.0, 0.0, "jp_yamato_1944_04"),
			FLEET.spawn("ward", Vector3.ZERO), FLEET.spawn("helper", Vector3(-520, 0, -400))], [], true)
		world.get_unit("ward").module_data.damage = {"propulsion_factor": 0.0 if blocked else 0.32}
		if not blocked:
			FLEET.order(world, "human", ["helper"], "patrol", "", Vector3(0, 0, -3000), 600, "human")
		world.step_ticks(3)
		var helper: UnitState = world.get_unit("helper")
		if blocked:
			expect(helper.task.ship.leader_id == "core", "An immobile ward cannot tie up a withdrawal escort")
		else:
			expect(helper.active_order_id == "human", "Automatic relief never replaces a human assignment")

func _flight() -> void:
	var start: Vector3 = Vector3(0, 1500, 0)
	var world: SimulationWorld = AircraftFixture.world([
		AircraftFixture.spawn("a", "jp", start), AircraftFixture.spawn("b", "jp", Vector3(90, 1620, 1300)),
		AircraftFixture.spawn("c", "jp", Vector3(-350, 1800, 360)), AircraftFixture.spawn("d", "jp", Vector3(-260, 1920, 540)),
		AircraftFixture.spawn("e", "jp", Vector3(350, 1800, 360)), AircraftFixture.spawn("f", "jp", Vector3(440, 1920, 540))])
	_route(world, ["a", "b", "c", "d", "e", "f"], start)
	world.step_ticks(1)
	var lead: UnitState = world.get_unit("a")
	var wing: UnitState = world.get_unit("b")
	var other: UnitState = world.get_unit("c")
	var slow: float = lead.module_data.aircraft_control.speed_mps
	expect(lead.task.aircraft.reason == "waiting_wingman", "Lead deliberately waits when its wingman falls behind")
	var left: Vector3 = AirFormations.station(lead, other.module_data.air_formation, true)
	var right: Vector3 = AirFormations.station(lead, world.get_unit("e").module_data.air_formation, true)
	expect(left.distance_to(right) > 500, "Three pairs have distinct stations")
	var trace: Array[Dictionary] = []
	for sample: int in 60:
		world.step_ticks(60)
		world.drain_events()
		trace.append({"time_s": world.time_s(), "lead": lead.position_m, "wing": wing.position_m,
			"reason": lead.task.aircraft.reason, "speed": lead.velocity_mps.length(), "gap": lead.position_m.distance_to(wing.position_m)})
		if lead.task.aircraft.reason == "following_route":
			break
	expect(trace[-1].gap < 550 and lead.module_data.aircraft_control.speed_mps > slow, "Independent flight closes the gap and restores patrol speed")
	evidence["rejoin"] = trace
	lead.module_data.aircraft_motion.fuel_kg = 10.0
	world.step_ticks(1)
	expect(lead.task.aircraft.phase == "withdraw" and lead.active_order_id == "route", "Departing lead retains responsibility until exit")
	expect(wing.task.aircraft.flight_leader_id == "b" and wing.task.aircraft.phase == "patrol", "Wingman assumes leadership the same tick")
	expect(absf(wing.module_data.aircraft_control.heading_rad) < 0.1, "Successor does not double back to waypoint zero")
	expect(LABELS.formation(wing.snapshot(), {}) == "编队领机" and LABELS.formation(lead.snapshot(), {}).is_empty(), "Observer transfers the lead label")
	expect(other.task.aircraft.flight_leader_id == "b" and other.task.aircraft.pair_index == 1, "Other pairs follow the replacement without renumbering")
	wing.module_data.damage = {"propulsion_factor": 0.35}
	world.step_ticks(1)
	expect(other.task.aircraft.flight_leader_id == "c" and other.task.aircraft.phase == "patrol", "Next intact pair takes over after the first pair leaves")
	expect(world.get_unit("d").task.aircraft.pair_leader_id == "c", "Intact wingman keeps its own leader")

func _recall() -> void:
	var world: SimulationWorld = AircraftFixture.world([
		AircraftFixture.spawn("ward", "us", Vector3(0, 1200, 0), "us_f6f5_1944"),
		AircraftFixture.spawn("lead", "us", Vector3(500, 1400, 0), "us_f6f5_1944"),
		AircraftFixture.spawn("wing", "us", Vector3(1800, 1500, 0), "us_f6f5_1944")])
	AircraftFixture.order(world, "protect", ["lead", "wing"], "escort", "ward", Vector3(0, 0, 0), 1200.0)
	var wing: UnitState = world.get_unit("wing")
	var ward: UnitState = world.get_unit("ward")
	for gap: int in [1800, 1210, 850]:
		wing.position_m = ward.position_m + Vector3(gap, 300, 0)
		world.step_ticks(1)
		if gap > 1000:
			expect(wing.task.aircraft.reason == "return_to_ward" and wing.task.aircraft.phase == "guard", "Recall overrides a distant pair station until back inside")
		else:
			expect(wing.task.aircraft.phase == "formation", "Wingman resumes its station inside the release threshold")

func _carrier_handoff() -> void:
	var fixture: Dictionary = CARRIER.build(2)
	var world: SimulationWorld = fixture.world
	var first: UnitState = world.get_unit("hellcat_1")
	var second: UnitState = world.get_unit("hellcat_2")
	expect(CARRIER.sortie(world, [first.id, second.id]).accepted, "Carrier accepts the pair as one patrol")
	var departed: bool = false
	var paired: bool = false
	var transferred: bool = false
	for _sample: int in 230:
		world.step_ticks(60)
		world.drain_events()
		var a: Dictionary = first.module_data.get("air_formation", {})
		var b: Dictionary = second.module_data.get("air_formation", {})
		var flying_first: bool = first.module_data.carrier_ops.phase == "mission"
		var flying_second: bool = second.module_data.carrier_ops.phase == "mission"
		if flying_first and not flying_second and not paired:
			departed = a.get("wingman_id", "") == "" and first.task.get("aircraft", {}).get("reason", "") == "following_route"
		if flying_first and flying_second and b.get("pair_leader_id", "") == first.id:
			paired = a.get("wingman_id", "") == second.id
		if paired and not flying_first and flying_second and b.get("flight_leader_id", "") == second.id:
			transferred = second.task.get("aircraft", {}).get("phase", "") == "patrol"
			break
	expect(departed and paired, "A pilot starts patrol alone and forms up once the second aircraft joins")
	expect(transferred, "Carrier recovery releases the lead while the second pilot stays on patrol")
