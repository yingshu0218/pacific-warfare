extends SceneTree
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var session: FirstPlayableSession=FirstPlayableSession.new()
	var errors: PackedStringArray=session.load_battle("res://data/scenarios/s14_expansion_airfield_raid.json")
	print("LOAD ",errors)
	if not errors.is_empty(): quit(1); return
	var mission: SimulationModule=load("res://scripts/showcase/expansion/airfield_raid_mission.gd").new("airfield_raid")
	print("MISSION ",session.world.register_module(mission)," ",mission.receipts)
	var interesting: Dictionary={}
	for t: int in 148:
		session.world.step_ticks(60)
		for e: BattleEvent in session.consume_world():
			if e.kind not in ["fired","bomb_released","bomb_contact","bomb_explosion","hit","damage_phase"]: continue
			var key: String=e.entity_id+":"+e.kind
			interesting[key]=int(interesting.get(key,0))+1
			if interesting[key]<=2:
				print("EVENT ",snappedf(e.time_s,.01)," ",key," ",e.target_id," at ",e.position_m)
		if t%5==0:
			for id:String in ["jp_airfield_aa","us_escort_1","us_escort_2","jp_intercept_1","jp_intercept_2"]:
				var u:UnitState=session.world.get_unit(id)
				print("STATE ",t," ",id," ",u.position_m," ",u.target_id," ",u.task," ",u.module_data.get("combat_runtime",{}).get("mount_status",{}))
		if t%15==0:
			var unit: UnitState=session.world.get_unit("us_b25_1")
			print("TRACK ",t," ",unit.position_m," ",unit.task.get("bombing",{}).get("phase","?"))
	for k: String in interesting: print("COUNT ",k," ",interesting[k])
	quit()
