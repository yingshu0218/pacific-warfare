extends RefCounted
## Fictional display bands for an isolated game trial. Not historical performance.
const ROLES := ["heavy_bomber","deck_aircraft","fighter","fighter"]
const LEVELS := {"heavy_bomber":182.0,"deck_aircraft":74.0,"fighter":139.0}
const NAMES := {"heavy_bomber":"大型轰炸机","deck_aircraft":"舰载机","fighter":"战斗机","ship":"水面舰"}

# Game handling limits: chosen for readability in this compressed scene, not copied from aircraft manuals.
const HANDLING := {
	"heavy_bomber": {"yaw":.145,"accel":3.45,"climb":5.55,"descent":5.15,"vertical_accel":2.6,"bank_limit":.32},
	"deck_aircraft": {"yaw":.212,"accel":4.60,"climb":6.45,"descent":5.8,"vertical_accel":3.5,"bank_limit":.41},
	"fighter": {"yaw":.29,"accel":5.7,"climb":8.2,"descent":7.0,"vertical_accel":4.2,"bank_limit":.49},
}
const GENERIC := {"yaw":.27,"accel":5.2,"climb":8.0,"descent":7.0,"vertical_accel":4.0,"bank_limit":.46}

static func handling(body: Dictionary, roles_enabled: bool) -> Dictionary:
	return HANDLING[body.role] if roles_enabled else GENERIC

static func state_label(body: Dictionary) -> String:
	match str(body.profile_phase):
		"descending": return "下降换层"
		"recovering": return "爬升复位"
		_: return ""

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
			if current.y <= origin_y+h+4.0:
				body.profile_phase = "recovering"
		elif phase=="recovering" and absf(current.y-origin_y-h)<4.0 and absf(float(body.vertical_speed))<2.0:
			body.profile_phase = "cruise_band"
	# This reserve is only a readout of the game's realized movement. It never
	# overrides the geometry guard's speed cap while separating.
	if kind=="fighter" and not returning and order.state!="separating":
		var gain: float = float(body.descent_reserve)
		var forward: Vector3 = body.heading
		var margin: float = maxf(0.0,(station-current).dot(forward)+6.0)
		order.speed = minf(float(body.max_speed),float(order.speed)+minf(gain,margin*.13))
	goal.y = origin_y+h
	station.y = goal.y
	order.goal = goal
	order.slot_goal = station
	return order
