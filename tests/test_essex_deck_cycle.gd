extends SceneTree
const FLOW := preload("res://showcase/deck_cycle/transfer.gd")
const ESSEX := preload("res://naval/essex_cv9_1944_04_15/essex.tscn")
const AIR := preload("res://aircraft/scenes/f6f5.tscn")
var errors := PackedStringArray()
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func require(value: bool, label: String) -> void:
	checks += 1
	if not value: errors.append(label)

func _run() -> void:
	var ship: Node3D = ESSEX.instantiate()
	root.add_child(ship)
	var plane: Node3D = AIR.instantiate()
	plane.set("flight_simplified",true)
	root.add_child(plane)
	plane.transform = plane.call("get_parked_transform")
	var points := _bounds(plane)
	var span := Vector2(points.size.x,points.size.z)
	var lift: Dictionary = ship.call("deck_definition").elevators[1]
	var state := FLOW.new(lift,span)
	require(state.fits,"actual F6F envelope does not fit: "+str(span))
	require(not FLOW.new(lift,Vector2(20,15)).fits,"oversized plane admitted")
	require(absf(points.position.x+points.size.x*.5)<.11,"airframe not laterally centered")
	require(maxf(absf(points.position.z),absf(points.end.z))+.09 < float(lift.size_xz_m[1])*.5,"nose or tail extends beyond aft lift")
	var entered: Dictionary = {}
	var last: Vector3 = state.airplane
	for i: int in range(2400):
		state.gate_external = state.phase == "wait_clear" and not entered.has("manually_released")
		state.spot_occupied = state.phase == "wait_clear" and not entered.has("spot_released")
		if i == 900: entered["manually_released"] = true
		if i == 1050: entered["spot_released"] = true
		state.step(1./60.)
		entered[state.phase] = true
		ship.call("apply_equipment_state",FLOW.LIFT_ID,{"height_m":state.lift_y})
		var surface: Dictionary = ship.call("deck_surface_at",state.lift_xz)
		require(is_equal_approx(float(surface.height_m),state.lift_y),"visible platform height not reflected in deck support")
		if state.phase in ["raise","wait_clear","lower"]:
			require(Vector2(state.airplane.x,state.airplane.z).distance_to(state.lift_xz)<.001 and is_equal_approx(state.airplane.y,state.lift_y),"airframe slipped off platform")
		if i in [920,1040]: require(state.phase=="wait_clear","occupied space did not hold")
		require(state.airplane.distance_to(last)<.18,"position discontinuity")
		last = state.airplane
	for phase: String in FLOW.STATES:
		require(entered.has(phase),"missing phase "+phase)
	require(state.phase=="done","did not complete and store after release")
	print("DECK TEST: ",checks," assertions, ",errors.size()," failures; F6F bound ",points)
	if not errors.is_empty(): print(errors.slice(0,10))
	quit(0 if errors.is_empty() else 1)

func _bounds(plane: Node3D) -> AABB:
	var measured := AABB()
	var started := false
	for node: Node in plane.find_children("*","MeshInstance3D",true,false):
		var mesh := node as MeshInstance3D
		if mesh.mesh == null or not mesh.is_visible_in_tree(): continue
		var box := mesh.global_transform*mesh.get_aabb()
		measured = measured.merge(box) if started else box
		started = true
	return measured
