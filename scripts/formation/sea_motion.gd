extends RefCounted
## Visual-only follow-the-leader guidance for a Godot formation demo.
## Inputs describe moving props in abstract world units, not real vessel handling.

const COLUMN_GAP: float = 68.0
const LINE_GAP: float = 50.0
const WEDGE_ROW_GAP: float = 55.0
const WEDGE_SIDE_GAP: float = 43.0
const FORE_BUFFER: float = 52.0
const SIDE_BUFFER: float = 25.0

static func commands(bodies: Array[Dictionary], anchor: Vector3, track: Vector3, anchor_speed: float, layout: String) -> Array[Dictionary]:
	var direction: Vector3 = _flat_unit(track,Vector3.FORWARD)
	var right: Vector3 = direction.cross(Vector3.UP)
	var cruise: float = maxf(anchor_speed,0.0) if is_finite(anchor_speed) else 0.0
	var lead: float = clampf(cruise*1.4,11.0,31.0)
	var states: Array[Dictionary] = []
	for index: int in bodies.size():
		var body: Dictionary = bodies[index]
		var pos: Vector3 = body.get("position",anchor)
		if not pos.is_finite():
			pos = anchor
		var vel_min: float = _speed_value(body.get("min_speed",0.0),0.0)
		var vel_max: float = maxf(vel_min,_speed_value(body.get("max_speed",cruise+12.0),cruise+12.0))
		var speed: float = clampf(_speed_value(body.get("speed",cruise),cruise),0.0,vel_max)
		var heading: Vector3 = _flat_unit(body.get("heading",direction),direction)
		var slot: int = maxi(0,int(body.get("slot",index)))
		var marker: Vector3 = slot_position(anchor,direction,slot,layout)
		var offset: Vector3 = _horizontal(marker-pos)
		states.append({"position":pos,"heading":heading,"speed":speed,"min_speed":vel_min,
			"max_speed":vel_max,"slot":slot,"marker":marker,"error":offset})
	var results: Array[Dictionary] = []
	for index: int in states.size():
		var state: Dictionary = states[index]
		var pos: Vector3 = state.position
		var error: Vector3 = state.error
		var fore: float = error.dot(direction)
		var cross: float = error.dot(right)
		# Lead the moving slot to keep tracking stable when the ship gets there.
		# Do not turn around merely because it has slightly overrun its marker.
		var target_step: Vector3 = direction*maxf(lead*.60,lead+fore) + right*cross*.83
		var velocity: float = cruise + clampf(fore*.24,-cruise,14.0)
		# Distant displaced props can return diagonally without chasing the anchor.
		velocity += minf(maxf(absf(cross)-12.0,0.0)*.085,cruise*.45+2.0)
		var gap: Dictionary = _spacing(index,states,direction)
		target_step += right*clampf(float(gap.shift),-32.0,32.0)
		var steer: Vector3 = _flat_unit(target_step,direction)
		if error.length_squared()>81.0 or gap.active:
			var agreement: float = (state.heading as Vector3).dot(steer)
			velocity *= lerpf(.61,1.0,smoothstep(-.25,.72,agreement))
		if gap.active:
			velocity = minf(velocity,float(gap.cap))
		# With the formation stopped, stop at its slot rather than circulating.
		if cruise < 0.05 and not gap.active:
			target_step = error
			velocity = minf(error.length()*.30,8.0)
			if error.length_squared() < .36:
				velocity = 0.0
		var goal: Vector3 = pos+target_step
		goal.y = anchor.y
		results.append({
			"goal":goal,"speed":clampf(velocity,float(state.min_speed),float(state.max_speed)),
			"station":state.marker,"slot_goal":state.marker,"station_error":error.length(),
			"state":"spacing" if gap.active else ("rejoining" if error.length_squared() > 1089.0 else "following"),
		})
	return results

static func slot_position(anchor: Vector3, track: Vector3, slot: int, layout: String) -> Vector3:
	var dir: Vector3 = _flat_unit(track,Vector3.FORWARD)
	var right: Vector3 = dir.cross(Vector3.UP)
	if slot <= 0: return anchor
	var rank: float = ceilf(float(slot)*.5)
	var side: float = -1.0 if slot%2 == 1 else 1.0
	match layout:
		"line":
			return anchor+right*LINE_GAP*rank*side
		"wedge":
			return anchor-dir*WEDGE_ROW_GAP*rank+right*WEDGE_SIDE_GAP*rank*side
		_:
			return anchor-dir*COLUMN_GAP*float(slot)

static func _spacing(index: int, states: Array[Dictionary], direction: Vector3) -> Dictionary:
	var us: Dictionary = states[index]
	var right: Vector3 = direction.cross(Vector3.UP)
	var heading: Vector3 = us.heading
	var position: Vector3 = us.position
	var speed: float = us.speed
	var shift: float = 0.0
	var brake: float = INF
	var active: bool = false
	for other_index: int in states.size():
		if index == other_index: continue
		var them: Dictionary = states[other_index]
		var at: Vector3 = _horizontal((them.position as Vector3)-position)
		if at.length_squared()>10404.0: continue
		var their_heading: Vector3 = them.heading
		var delta_v: Vector3 = their_heading*float(them.speed)-heading*speed
		# Closest plausible approach over a short game-world time horizon.
		var axis_delta: Vector2 = Vector2(at.dot(right)/SIDE_BUFFER,at.dot(direction)/FORE_BUFFER)
		var axis_velocity: Vector2 = Vector2(delta_v.dot(right)/SIDE_BUFFER,delta_v.dot(direction)/FORE_BUFFER)
		var closest_time: float = 0.0
		if axis_velocity.length_squared()>0.00001:
			closest_time = clampf(-axis_delta.dot(axis_velocity)/axis_velocity.length_squared(),0.0,1.8)
		var closest: Vector2 = axis_delta+axis_velocity*closest_time
		var level: float = 1.0-smoothstep(.30,1.03,closest.length())
		if level < .015:
			continue
		active = true
		var now: float = at.dot(right)
		var fore: float = at.dot(heading)
		# Separate gently across lanes; exact ties resolve deterministically even
		# when two units spawn at one point. Missing slots never get reassigned.
		var our_slot: int = us.slot
		var their_slot: int = them.slot
		var away: float = 1.0 if our_slot > their_slot or (our_slot == their_slot and index > other_index) else -1.0
		if absf(now) > 1.4:
			away = -signf(now)
		var desired_cross: float = ((them.marker as Vector3)-(us.marker as Vector3)).dot(right)
		var swapped: bool = absf(desired_cross) > SIDE_BUFFER and desired_cross*now < 0.0
		if swapped and absf(axis_delta.y) < 0.94:
			# Crossing two swapped slots by mutual sideways repulsion would
			# stall indefinitely. One follower yields by speed, then rejoins
			# behind; the earlier slot has forward separation priority.
			var yielding: bool = our_slot > their_slot or (our_slot == their_slot and index > other_index)
			shift += away*level*(21.0 if yielding else 5.5)
			if yielding:
				brake = minf(brake,maxf(0.0,float(them.speed)-maxf(3.5,8.2*level)))
			continue
		var mostly_along: bool = absf(axis_delta.x) < .28 and absf(axis_delta.y) > .54
		shift += away*level*(8.0 if mostly_along else 25.0)
		if fore > -4.0 and absf(at.dot(heading.cross(Vector3.UP))) < SIDE_BUFFER:
			var matching: float = maxf(0.0,their_heading.dot(heading))*float(them.speed)
			var next_speed: float = maxf(0.0,matching + clampf((fore-26.0)*.16,-7.0,3.0))
			brake = minf(brake,lerpf(speed+4.0,next_speed,level))
		elif absf(fore) < 18.0:
			brake = minf(brake,lerpf(speed+4.0,speed*.63,level))
	return {"shift":shift,"cap":brake,"active":active}

static func _speed_value(value: Variant, fallback: float) -> float:
	var result: float = float(value)
	return maxf(0.0,result) if is_finite(result) else fallback

static func _horizontal(vector: Vector3) -> Vector3:
	return Vector3(vector.x,0.0,vector.z)

static func _flat_unit(vector: Vector3, fallback: Vector3) -> Vector3:
	var value: Vector3 = _horizontal(vector)
	if not value.is_finite() or value.length_squared() < .0001: return fallback
	return value.normalized()
