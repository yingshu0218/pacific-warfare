class_name FleetFormations
extends RefCounted

static func elect(world: SimulationWorld, owned: Array[String], config: FleetConfig, incumbent: String = "") -> String:
	if owned.has(incumbent):
		return incumbent
	var leader: String = ""
	var rank: float = -INF
	for id: String in owned:
		var unit: UnitState = world.get_unit(id) # friendly current ownership only
		var score: float = float(unit.module_data.get("ship_initial", {}).get("flagship_priority", config.profile(unit.definition_id).flag_rank))
		if score > rank:
			rank = score
			leader = id
	return leader

static func station(leader: UnitState, index: int, kind: String, spacing: float) -> Vector3:
	var offset: Vector3
	if kind == "engage":
		offset = Vector3(0, 0, spacing * float(index + 1)) # line ahead exposes one broadside
	elif kind in ["escort", "air_defence_cover", "withdrawal_escort"]:
		# Use both flanks, alternating rows ahead and astern. Changing posture
		# moves the station, never the hull, and keeps each ship on its side.
		var row: int = index / 2
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var fore: float = -1.0 if row % 2 == 0 else 1.0
		var lateral: float = 1.25 if kind == "air_defence_cover" else 1.0
		var depth: float = 0.45 + float(row / 2)
		if kind == "withdrawal_escort":
			depth += 0.25
			lateral = 0.8
		offset = Vector3(side * lateral, 0.0, fore * depth) * spacing
	else:
		offset = Vector3(spacing * (0.55 if index % 2 == 0 else -0.55), 0, spacing * float(index + 1))
	return leader.position_m + Basis(Vector3.UP, leader.rotation_rad.y) * offset

## All orders protecting the same friendly unit share one set of stations.
## Do not renumber survivors when a ship leaves, or reshuffle on every turn.
static func escort_slots(world: SimulationWorld, core: UnitState, members: Array, previous: Dictionary) -> Dictionary:
	var slots: Dictionary = {}
	var used: Dictionary = {}
	var joining: Array[String] = []
	for id: String in members:
		if previous.has(id):
			slots[id] = previous[id]
			used[previous[id]] = true
		else:
			joining.append(id)
	joining.sort()
	var right: Vector3 = Basis(Vector3.UP, core.rotation_rad.y).x
	var first_free: int = 0
	for id: String in joining:
		while used.has(first_free):
			first_free += 1
		var slot: int = first_free
		var offset: Vector3 = world.get_unit(id).position_m - core.position_m
		if slot % 2 == 0 and not used.has(slot + 1) and offset.dot(right) > 0.0:
			slot += 1
		slots[id] = slot
		used[slot] = true
	return slots

## Longitudinal error is signed. A member ahead of a moving station must ease
## off even if its distance from the station is increasing.
static func follow(unit: UnitState, leader: UnitState, point: Vector3, profile: Dictionary) -> Dictionary:
	var frame: Basis = Basis(Vector3.UP, leader.rotation_rad.y)
	var delta: Vector3 = point - unit.position_m
	delta.y = 0.0
	var forward: float = delta.dot(-frame.z)
	var lateral: float = absf(delta.dot(frame.x))
	var pace: float = leader.velocity_mps.length()
	var speed: float = pace + forward * 0.016 + lateral * 0.009
	var goal: Vector3 = point + leader.velocity_mps * 12.0
	if pace < 1.0:
		# Close on a stopped ship from either direction and brake at the station.
		speed = sqrt(2.0 * float(profile.braking_mps2) * maxf(0.0, delta.length() - 12.0))
		goal = point
	elif forward < 0.0:
		# Wait for the station to catch up without trying a U-turn across it.
		goal += frame.z * forward
	return {"goal_m": goal, "speed_mps": clampf(speed, 0.0, float(profile.max_mps)), "error_m": delta.length()}

static func speed_limit(world: SimulationWorld, owned: Array[String], config: FleetConfig) -> float:
	var result: float = INF
	for id: String in owned:
		var unit: UnitState = world.get_unit(id)
		var p: Dictionary = config.profile(unit.definition_id)
		var propulsion: float = float(unit.module_data.get("damage", {}).get("propulsion_factor", 1.0))
		result = minf(result, minf(float(p.cruise_mps), float(p.max_mps) * propulsion * 0.90))
	return result
