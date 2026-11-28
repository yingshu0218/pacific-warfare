extends RefCounted
## Local steering for game formations. Guides motion without setting a transform.

const SLOT_SPACING: float = 28.0
const ROW_SPACING: float = 29.0
const SLOT_HEIGHT: float = 4.0
const SEPARATION_RANGE: float = 23.0
const LOOK_AHEAD_S: float = 2.0
const EPSILON: float = 0.0001


static func commands(
	bodies: Array[Dictionary], anchor: Vector3, track: Vector3, anchor_speed: float, layout: String
) -> Array[Dictionary]:
	var forward: Vector3 = _horizontal(track)
	forward = Vector3.FORWARD if forward.length_squared() < EPSILON else forward.normalized()
	var right: Vector3 = forward.cross(Vector3.UP)
	var result: Array[Dictionary] = []
	for i: int in bodies.size():
		var body: Dictionary = bodies[i]
		var slot: int = int(body.slot)
		var position: Vector3 = body.position
		var target: Vector3 = _slot_goal(anchor, forward, right, slot, layout)
		var error: Vector3 = target - position
		var along: float = error.dot(forward)
		var cross_track: float = error.dot(right)
		var speed: float = float(body.speed)
		var cruise: float = maxf(anchor_speed, 0.0)
		var min_speed: float = maxf(0.0, float(body.min_speed))
		var max_speed: float = maxf(min_speed, float(body.max_speed))
		var avoid: Vector2 = _separation(bodies, i, forward, right)

		# Use a point ahead of the aircraft, rather than commanding it to fly
		# backward toward a slot it overshot. Let speed and the moving anchor
		# resolve the along-track error while steering removes the lateral error.
		var lead: float = maxf(23.0, LOOK_AHEAD_S * maxf(cruise, speed))
		var correction: float = clampf(cross_track * 0.94, -lead * 1.35, lead * 1.35)
		var goal: Vector3 = position + forward * (lead + clampf(along * .18, -lead * .22, lead * .22))
		goal += right * (correction + avoid.x)
		goal.y = target.y
		var desired_speed: float = cruise + clampf(along * .26, -18.0, 18.0) + avoid.y
		var state: String = "rendezvous" if absf(along) > 19.0 or absf(cross_track) > 17.0 or absf(error.y) > 10.0 else "formation"
		if avoid.length_squared() > EPSILON:
			state = "separating"
		result.append({"goal": goal, "speed": clampf(desired_speed, min_speed, max_speed), "state": state, "slot_goal": target})
	return result


static func _slot_goal(anchor: Vector3, forward: Vector3, right: Vector3, slot: int, layout: String) -> Vector3:
	if slot <= 0:
		return anchor
	var row: int = (slot + 1) >> 1
	var side: float = -1.0 if slot % 2 == 1 else 1.0
	match layout:
		"column":
			return anchor - forward * ROW_SPACING * slot + Vector3.UP * SLOT_HEIGHT * float(slot % 2)
		"line":
			return anchor + right * SLOT_SPACING * row * side + Vector3.UP * SLOT_HEIGHT * side
		_:
			return anchor + right * SLOT_SPACING * row * side - forward * ROW_SPACING * row + Vector3.UP * SLOT_HEIGHT * side


static func _separation(bodies: Array[Dictionary], index: int, forward: Vector3, right: Vector3) -> Vector2:
	var body: Dictionary = bodies[index]
	var body_position: Vector3 = body.position
	var own_velocity: Vector3 = _horizontal(body.heading) * float(body.speed)
	var answer: Vector2 = Vector2.ZERO
	for j: int in bodies.size():
		if index == j:
			continue
		var other: Dictionary = bodies[j]
		var other_position: Vector3 = other.position
		var delta: Vector3 = body_position - other_position
		# Adjacent slots differ in altitude slightly but are still close enough
		# to need separation. Ignore bodies well above or below this flight.
		var height_weight: float = clampf(1.0 - (absf(delta.y) - 5.0) / 11.0, 0.0, 1.0)
		if height_weight < EPSILON:
			continue
		delta.y = 0.0
		var relative: Vector3 = own_velocity - _horizontal(other.heading) * float(other.speed)
		var check_time: float = 0.0
		if relative.length_squared() > EPSILON:
			check_time = clampf(-delta.dot(relative) / relative.length_squared(), 0.0, 1.1)
		var closest: Vector3 = delta + relative * check_time
		var weight: float = maxf(0.0, 1.0 - closest.length() / SEPARATION_RANGE) * height_weight
		if weight < EPSILON:
			continue
		var lateral: float = closest.dot(right)
		if absf(lateral) <= 0.25:
			lateral = delta.dot(right)
		if absf(lateral) <= 0.25:
			lateral = -1.0 if int(body.slot) < int(other.slot) else 1.0
		answer.x += signf(lateral) * 47.0 * weight * weight
		# Slow the body behind its neighbor instead of accelerating the leader.
		var trailing: float = clampf(-delta.dot(forward) / 7.0, 0.0, 1.0)
		answer.y -= 13.0 * weight * trailing
	return Vector2(clampf(answer.x, -39.0, 39.0), clampf(answer.y, -14.0, 0.0))


static func _horizontal(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)
