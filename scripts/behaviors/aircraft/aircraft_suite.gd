class_name AircraftSuite
extends RefCounted

static func install(world: SimulationWorld, performance: AircraftPerformance = null) -> PackedStringArray:
	if world.tick != 0:
		return ["aircraft_install_before_first_tick"]
	var tasks: AircraftTasks = AircraftTasks.new()
	var motion: AircraftMotion = AircraftMotion.new()
	if performance != null:
		tasks.performance = performance
		motion.performance = performance
	for module: SimulationModule in [tasks, motion]:
		var result: Dictionary = world.register_module(module)
		if not result.accepted:
			return ["aircraft_install:" + str(result.reason)]
	return []
