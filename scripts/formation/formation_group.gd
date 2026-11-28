extends RefCounted
## Friendly movement model for the isolated navigation trial. No battle state writes.
const SEA := preload("res://scripts/formation/sea_motion.gd")
const ROLES := preload("res://scripts/formation/role_navigation.gd")
const AIR := preload("res://scripts/formation/air_motion.gd")

var airborne: bool
var bodies: Array[Dictionary] = []
var layout: String = "column"
var phase: String = "assembly"
var leader_slot: int = -1
var anchor: Vector3
var heading: Vector3 = Vector3.FORWARD
var origin: Vector3
var distance: float = 0.0
var radius: float
var cruise: float
var min_spacing: float = INF
var tick_count: int = 0
var arrived_count: int = 0
var last_command: String = "assembly"
var use_role_bands: bool = false
var auto_open_water: bool = false
var auto_spread_done: bool = false
var auto_height_shift: bool = false
var auto_profile_done: bool = false
var delayed_slot: int = -1
var delay_left: float = 0.0

func _init(is_air: bool, center: Vector3, with_roles: bool = false) -> void:
	airborne = is_air
	use_role_bands = is_air and with_roles
	origin = center
	cruise = 42.0 if airborne else 15.0
	radius = 610.0 if airborne else 365.0
	anchor = _course(0.0)
	for i: int in range(4):
		var p := anchor + Vector3((i-1)*35.0,0.0,float(i)*62.0)
		if airborne:
			p = anchor + Vector3(0.0,-68.0,105.0)
		bodies.append({"slot":i, "position":p, "heading":Vector3.FORWARD, "speed":29.0 if airborne else 7.0,
			"min_speed":24.0 if airborne else 0.0, "max_speed":57.0 if airborne else 24.0,
			"active":not airborne, "queued":airborne, "finished":false, "state":"queued" if airborne else "joining",
			"pitch":0.0, "bank":0.0, "goal":p, "error":0.0, "drift_ticks":0,
			"vertical_speed":0.0, "descent_reserve":0.0,
			"role":ROLES.air_role(i) if airborne else "ship", "profile_phase":"cruise_band"})
	_select_lead()

func set_layout(value: String) -> bool:
	if value not in ["column","line","wedge"] or phase in ["return","released"] or value==layout:
		return false
	layout = value
	phase = "assembly"
	last_command = value
	return true

func send_home() -> bool:
	if phase in ["return","released"]: return false
	if auto_open_water: layout = "column"
	for b: Dictionary in bodies:
		if b.queued:
			b.queued = false
			b.finished = true
			b.state = "cancelled"
	phase = "return"
	last_command = "return"
	return true

func remove_lead() -> bool:
	if leader_slot < 0: return false
	for b: Dictionary in bodies:
		if b.slot == leader_slot:
			b.active = false
			b.finished = true
			b.state = "detached"
			last_command = "handover"
			break
	_select_lead()
	return true

func set_auto_open_water() -> bool:
	if airborne or phase in ["return","released"]: return false
	auto_open_water = not auto_open_water
	auto_spread_done = false
	last_command = "auto_open_water" if auto_open_water else "manual_layout"
	return true

func demonstrate_height_change() -> bool:
	if not use_role_bands or phase!="cruise": return false
	for b: Dictionary in bodies:
		if b.active and b.role=="fighter" and b.profile_phase=="cruise_band":
			b.profile_phase = "descending"
			last_command = "height_change"
			return true
	return false

func delay_tail() -> bool:
	if phase not in ["assembly","cruise"] or delay_left>0.0:
		return false
	for i: int in range(bodies.size()-1,-1,-1):
		var b: Dictionary = bodies[i]
		if b.active and b.slot!=leader_slot:
			delayed_slot = b.slot
			delay_left = 13.0 if airborne else 11.0
			last_command = "catch_up"
			return true
	return false

func active_count() -> int:
	var count := 0
	for b: Dictionary in bodies:
		if b.active: count += 1
	return count

func queued_count() -> int:
	var count := 0
	for b: Dictionary in bodies:
		if b.queued: count += 1
	return count

func _select_lead() -> void:
	leader_slot = -1
	for b: Dictionary in bodies:
		if b.active:
			leader_slot = b.slot
			return

func _course(u: float) -> Vector3:
	# A gently bending proof route, not a map navigation planner. Return gate lies beyond its exit.
	return origin + Vector3(radius*(1.0-cos(u)),110.0 if airborne else 0.0,-radius*sin(u))

func _launch_next() -> void:
	if not airborne or phase=="return": return
	var start := _course(0.0)+Vector3(0.0,-68.0,105.0)
	for current: Dictionary in bodies:
		if current.active and (current.position as Vector3).distance_to(start)<99.0:
			return
	for b: Dictionary in bodies:
		if not b.queued: continue
		b.queued = false
		b.active = true
		b.state = "climb"
		# State begins already airborne at the departure gate. Actual deck/runway physics owned elsewhere.
		_select_lead()
		return

func step(dt: float) -> void:
	if dt<=0.0 or phase=="released": return
	tick_count += 1
	_launch_next()
	var active: Array[Dictionary] = []
	for b: Dictionary in bodies:
		if b.active: active.append(b)
	if phase=="return" and active.is_empty():
		for b: Dictionary in bodies:
			if b.queued:
				b.queued = false
				b.finished = true
				b.state = "cancelled"
		phase = "released"
		return
	if active.is_empty(): return
	if auto_height_shift and not auto_profile_done and phase=="cruise" and distance/radius>=1.05:
		auto_profile_done = demonstrate_height_change()
	if auto_open_water and not auto_spread_done and phase=="cruise" and distance/radius>=1.18:
		auto_spread_done = true
		if set_layout("line"):
			last_command = "route_open_water"
	if phase!="return" and distance/radius>=3.06:
		send_home()
	var base_speed: float = cruise
	if phase=="assembly":
		base_speed = cruise*(0.80 if airborne else 0.72)
	# During departure the route keeps moving, but at a lower speed; no waiting midair.
	if phase=="return":
		base_speed = cruise*.92
	distance += base_speed*dt
	var angle: float = minf(distance/radius,3.22)
	anchor = _course(angle)
	heading = Vector3(sin(angle),0.0,-cos(angle))
	if phase=="return":
		anchor += heading*maxf(0.0,distance-radius*3.22)
	var inputs: Array[Dictionary] = []
	for b: Dictionary in active:
		var input := b.duplicate()
		if b.slot == leader_slot: input.slot = 0
		if b.slot == delayed_slot and delay_left>0.0:
			input.max_speed = 24.0 if airborne else 5.0
		inputs.append(input)
	delay_left = maxf(0.0,delay_left-dt)
	var guide: Array[Dictionary] = AIR.commands(inputs,anchor,heading,base_speed,layout) if airborne else SEA.commands(inputs,anchor,heading,base_speed,layout)
	var ready_count := 0
	var regroup := false
	var next_release_slot: int = leader_slot
	for i: int in range(active.size()):
		var b := active[i]
		var cmd := guide[i]
		if use_role_bands:
			cmd = ROLES.apply(cmd,b,origin.y,phase=="return")
		var slot_goal: Vector3 = cmd.get("slot_goal",cmd.get("station",cmd.goal))
		var pos: Vector3 = b.position
		b.goal = slot_goal
		b.error = pos.distance_to(slot_goal)
		if float(b.error)<(40.0 if airborne else 28.0):
			ready_count += 1
			b.drift_ticks = 0
		elif phase=="cruise" and float(b.error)>(96.0 if airborne else 65.0):
			b.drift_ticks += 1
			regroup = regroup or int(b.drift_ticks)>90
		else:
			b.drift_ticks = 0
		b.state = "return" if phase=="return" else ("on_station" if float(b.error)<(40.0 if airborne else 28.0) else ("climb" if airborne and pos.y<origin.y+83.0 else "joining"))
		_move(b,cmd,dt)
		if phase=="return" and b.slot==next_release_slot:
			var gate_point: Vector3 = _course(3.22) + Vector3(sin(3.22),0.0,-cos(3.22))*(275.0 if airborne else 155.0)
			var relative: Vector3 = (b.position as Vector3)-gate_point
			if relative.dot(Vector3(sin(3.22),0.0,-cos(3.22)))>=float(b.slot)*(31.0 if airborne else 18.0):
				b.active = false
				b.finished = true
				b.state = "released"
				arrived_count += 1
	if phase=="cruise" and regroup:
		phase = "assembly"
	elif phase=="assembly" and ready_count==active.size() and queued_count()==0 and delay_left<=0.0:
		phase = "cruise"
	_measure_spacing(active)
	_select_lead()

func _move(body: Dictionary, cmd: Dictionary, dt: float) -> void:
	var p: Vector3 = body.position
	var goal: Vector3 = cmd.goal
	var previous: Vector3 = body.heading
	var delta: Vector3 = goal-p
	var wanted := Vector3(delta.x,0.0,delta.z)
	var yaw: float = previous.signed_angle_to(wanted.normalized(),Vector3.UP) if wanted.length_squared()>0.04 else 0.0
	var tune: Dictionary = ROLES.handling(body,use_role_bands) if airborne else {}
	var naval_lead: bool = not airborne and body.slot==0
	var yaw_rate: float = float(tune.yaw) if airborne else (.113 if naval_lead else .152)
	var limit: float = yaw_rate*dt
	var change: float = clampf(yaw,-limit,limit)
	var direction := previous.rotated(Vector3.UP,change)
	var accel: float = float(tune.accel) if airborne else (1.45 if naval_lead else 2.5)
	var speed: float = move_toward(float(body.speed),clampf(float(cmd.speed),float(body.min_speed),float(body.max_speed)),dt*accel)
	var climb: float = 0.0
	if airborne:
		var wanted_rate: float = clampf(delta.y*.47,-float(tune.descent),float(tune.climb))
		climb = move_toward(float(body.vertical_speed),wanted_rate,dt*float(tune.vertical_accel))
		body.vertical_speed = climb
		var reserve: float = float(body.descent_reserve)
		if use_role_bands and body.role=="fighter" and body.profile_phase=="descending" and phase!="return":
			reserve += maxf(0.0,-climb)*dt*.105
		reserve = clampf(reserve-dt*(.28+maxf(climb,0.)*.14),0.0,3.8)
		body.descent_reserve = reserve
	body.speed = speed
	body.heading = direction
	body.position = p+(direction*speed+Vector3.UP*climb)*dt
	body.pitch = move_toward(float(body.pitch),atan2(climb,maxf(1.0,speed)),dt*.51)
	var bank_target: float = clampf(change/dt*1.5,-float(tune.bank_limit),float(tune.bank_limit)) if airborne else clampf(change/dt*.19,-.035,.035)
	body.bank = move_toward(float(body.bank),bank_target,dt*.50)

func _measure_spacing(list: Array[Dictionary]) -> void:
	for i: int in range(list.size()):
		for j: int in range(i+1,list.size()):
			if list[i].active and list[j].active:
				min_spacing = minf(min_spacing,(list[i].position as Vector3).distance_to(list[j].position))
