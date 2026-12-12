extends SceneTree

const DRILL: Script = preload("res://scripts/exercises/north_sea_exercise.gd")
var exercise: DRILL = DRILL.new()
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	var errors: PackedStringArray = exercise.load_roster()
	_check(errors.is_empty(), str(errors))
	if errors.is_empty():
		_roster()
		_handoff()
		_relief()
		_recall()
		_reset()
	print("North Sea: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _start(flag: String = "de01", plane: String = "DE-A01", mode: int = 0) -> SimulationWorld:
	var errors: PackedStringArray = exercise.start(flag, plane, mode)
	_check(errors.is_empty(), str(errors))
	return exercise.world

func _advance(w: SimulationWorld, seconds: int) -> void:
	for _second: int in seconds:
		w.step_ticks(w.tick_hz)
		w.drain_events()

func _roster() -> void:
	_check(exercise.ships.size() == 24 and exercise.planes.size() == 12, "All German exhibits registered")
	_check(not exercise.start("de00").is_empty(), "Reject an invalid flag selection")
	for i: int in exercise.ships.size():
		var flag: String = exercise.ships[i]
		var plane: String = exercise.planes[i % exercise.planes.size()]
		var w: SimulationWorld = _start(flag, plane)
		var core: UnitState = w.get_unit("ship_1")
		var lead: UnitState = w.get_unit("air_1")
		var wing: UnitState = w.get_unit("air_2")
		var initial: Vector3 = core.position_m
		_check(core.definition_id == exercise.identifiers[flag] and lead.definition_id == exercise.identifiers[plane], flag + " / " + plane)
		_check(core.task.ship.leader_id == core.id and core.task.ship.phase == "cruise", "Chosen flagship is actually leading " + flag)
		var slots: Array = []
		for id: String in ["ship_2", "ship_3", "ship_4"]:
			var task: Dictionary = w.get_unit(id).task.ship
			_check(task.leader_id == core.id and not slots.has(task.slot), "Independent station " + id)
			slots.append(task.slot)
		_check(wing.task.aircraft.pair_leader_id == lead.id and lead.task.aircraft.phase == "guard", "Flight receives own task " + plane)
		for order: Dictionary in w.orders_snapshot():
			_check(order.faction_id == "de" and order.order_type in ["patrol", "escort"] and order.source == "ai", "No automatic empty-inventory retreat")
		var closest: float = INF
		var safe: bool = true
		for _s: int in (120 if i < 12 else 3):
			_advance(w, 1)
			closest = minf(closest, lead.position_m.distance_to(wing.position_m))
			for member: UnitState in [lead, wing]:
				safe = safe and member.position_m.is_finite() and member.position_m.y > 150.0 and member.active and not member.module_data.aircraft_motion.get("surface_contact", false)
		_check(safe and closest > 25.0, "%s safe separation %.1f" % [plane, closest])
		_check(core.position_m.distance_to(initial) > 10.0 and lead.module_data.aircraft_motion.distance_m > 100.0, "Integrated movement " + flag)
		_check(w.orders_snapshot().size() == 3, "Stable commander orders " + flag)
		if i < 12:
			print(plane, "   minimum sampled gap ", snappedf(closest, 0.1), " m")

func _handoff() -> void:
	var w: SimulationWorld = _start("de01", "DE-A01", 2)
	var pilot: UnitState = w.get_unit("air_1")
	var wing: UnitState = w.get_unit("air_2")
	_check(pilot.task.aircraft.phase == "withdraw" and wing.task.aircraft.flight_leader_id == wing.id, "Low fuel removes the lead from the pair")
	_advance(w, 125)
	_check(not pilot.active and pilot.module_data.aircraft_motion.exited and wing.active and wing.task.aircraft.phase == "guard", "The remaining aircraft stays on station after its leader exits")

func _relief() -> void:
	var w: SimulationWorld = _start("de01", "DE-A01", 1)
	var ward: UnitState = w.get_unit("ship_3")
	var helper: UnitState = w.get_unit("ship_4")
	var order_id: String = helper.active_order_id
	_check(ward.task.ship.phase == "withdraw" and helper.task.ship.leader_id == ward.id, "Companion selected for the damaged ship")
	var minimum: float = INF
	for second: int in 600:
		_advance(w, 1)
		for id: String in ["ship_1", "ship_2", "ship_3"]:
			var peer: UnitState = w.get_unit(id)
			if peer.active:
				minimum = minf(minimum, peer.position_m.distance_to(helper.position_m))
		if second % 60 == 59:
			print("t=", second + 1, " helper ", helper.task.get("ship", {}).get("reason", "-"), " error ", snappedf(helper.module_data.get("fleet_formation", {}).get("station_error_m", -1.0), 0.1))
	_check(minimum > 180.0, "Returning escort clears other ships")
	_check(not ward.active and ward.module_data.ship_motion.exited, "Damaged ship reaches the departure area")
	_check(w.order_snapshot(order_id, "de").execution.ship_4.reason == "withdrawal_escorted", "Escort completes with the correct reason")
	_check(helper.task.ship.leader_id == "ship_1" and helper.module_data.fleet_formation.station_error_m < 150.0, "Escort clears the old avoidance heading and closes on the moving station")

func _recall() -> void:
	var w: SimulationWorld = _start()
	_check(not exercise.recall("missing").accepted, "Invalid recipient rejected")
	_check(exercise.recall("air_1").accepted, "Observer can recall just one aircraft")
	w.step_ticks(1)
	_check(w.get_unit("air_2").task.aircraft.flight_leader_id == "air_2", "Pilot takes over on dispatch")
	_check(not exercise.recall("air_1").accepted, "No repeated withdrawal")
	_check(exercise.recall("ship_1").accepted, "Observer can withdraw the flagship")
	_advance(w, 8)
	var new_leader: String = w.get_unit("ship_4").task.ship.leader_id
	_check(new_leader != "ship_1" and w.get_unit(new_leader).task.ship.phase == "cruise", "Commander resolves succession")
	_check(w.order_snapshot(w.get_unit("ship_1").active_order_id, "de").source == "human", "Commander respects human ownership")

func _reset() -> void:
	var w: SimulationWorld = _start()
	w.set_paused(true)
	_check(w.advance(3.0) == 0 and w.tick == 2, "Pause preserves commander time")
	w.set_paused(false)
	w.set_time_scale(4.0)
	w.advance(1.0)
	var other: SimulationWorld = _start()
	_advance(other, 4)
	_check(w.tick == other.tick and w.get_unit("air_1").snapshot() == other.get_unit("air_1").snapshot(), "Grouped updates agree with a clean restart")
