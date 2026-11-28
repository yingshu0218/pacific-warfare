extends RefCounted
## Fictional display bands for an isolated game trial. Not historical performance.
const ROLES := ["heavy_bomber","deck_aircraft","fighter","fighter"]
const LEVELS := {"heavy_bomber":182.0,"deck_aircraft":74.0,"fighter":139.0}
const NAMES := {"heavy_bomber":"大型轰炸机","deck_aircraft":"舰载机","fighter":"战斗机","ship":"水面舰"}

static func air_role(slot: int) -> String:
	return ROLES[posmod(slot,ROLES.size())]

static func apply(cmd: Dictionary, body: Dictionary, origin_y: float, returning: bool) -> Dictionary:
	var order := cmd.duplicate()
	var kind: String = body.role
	var current: Vector3 = body.position
	var goal: Vector3 = order.goal
	var station: Vector3 = order.get("slot_goal",goal)
	var h: float = float(LEVELS[kind])
	if body.slot==3: h += 11.0
	if returning:
		h = h*.45+26.0
	var phase: String = str(body.profile_phase)
	if kind=="fighter" and not returning:
		if phase=="descending":
			h -= 43.0
			if current.y > origin_y+h+5.0:
				order.speed = minf(float(body.max_speed),float(order.speed)+3.8)
			else:
				body.profile_phase = "recovering"
		elif phase=="recovering" and absf(current.y-origin_y-h)<6.0:
			body.profile_phase = "cruise_band"
	goal.y = origin_y+h
	station.y = goal.y
	order.goal = goal
	order.slot_goal = station
	return order
