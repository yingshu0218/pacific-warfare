extends SceneTree

var failures: int

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	for definition_id: String in ["us_f6f5_1944", "jp_a6m5a_1944"]:
		var world: SimulationWorld = AircraftFixture.world([AircraftFixture.spawn("plane", ("us" if definition_id.begins_with("us") else "jp"), Vector3(0, 2200, 0), definition_id, 0, 110)])
		var unit: UnitState = world.get_unit("plane")
		var model := AircraftAdapter.new()
		model.model_id = definition_id
		root.add_child(model)
		# Neutral model, then an actual controller command that combines a left bank with a pull.
		var state := {"module_data": unit.module_data}
		model.apply_state(state)
		var controls: Dictionary = {}
		for panel: Node3D in model.model_root.animated_surfaces:
			controls[str(panel.name).to_lower()] = panel
		var port: Node3D = controls["port aileron"]
		var starboard: Node3D = controls["starboard aileron"]
		var elevator: Node3D = controls["port elevator"]
		var elevator_right: Node3D = controls["starboard elevator"]
		_check(port.basis.is_equal_approx(Basis.IDENTITY), "neutral aileron")
		var forward: Vector3 = unit.velocity_mps.normalized()
		var requested_up: Vector3 = Vector3.UP.rotated(forward, deg_to_rad(-35))
		unit.module_data["aircraft_control"] = {"lift_plane_normal": forward.cross(requested_up), "load_factor_g": 2.0, "speed_mps": 110.0}
		world.step_ticks(1)
		model.apply_state(state)
		var first: Dictionary = unit.module_data.aircraft_motion
		var first_bank: float = float(first.bank_rad)
		_check((port.basis * Vector3.BACK).y > 0.10, "left-bank input lifts port aileron")
		_check((starboard.basis * Vector3.BACK).y < -0.10, "left-bank input lowers starboard aileron")
		_check((elevator.basis * Vector3.BACK).y > 0.10 and (elevator_right.basis * Vector3.BACK).y > 0.10, "pull-up raises both elevators")
		_check(absf(first_bank) < deg_to_rad(1.0), "large surface input precedes appreciable bank")
		_check(absf(unit.position_m.y - 2200.0) < 0.01 and absf(unit.velocity_mps.x) < 0.02, "first tick has almost no translation response")
		var axis: Vector3 = port.get_meta("hinge_axis")
		_check(port.basis * axis == axis or (port.basis * axis).is_equal_approx(axis), "port hinge line stationary")
		var first_velocity := unit.velocity_mps
		world.step_ticks(35)
		var later: Dictionary = unit.module_data.aircraft_motion
		_check(float(later.bank_rad) < deg_to_rad(-5) and unit.velocity_mps.x < first_velocity.x, "left banking results in later leftward path curvature")
		_check(unit.position_m.y > 2200.1, "held pull results in later climb")
		print(definition_id, " bank at first tick ", rad_to_deg(first_bank), "°, at 36th tick ", rad_to_deg(later.bank_rad), "°")
		model.free()
	print("Surface follow-through failures=", failures)
	quit(0 if failures == 0 else 1)
