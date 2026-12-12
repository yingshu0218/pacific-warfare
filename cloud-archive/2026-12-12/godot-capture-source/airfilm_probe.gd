extends SceneTree
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	for path: String in ["res://.local/dogfight.json","res://data/scenarios/s14_intercept_g4m.json"]:
		var sess: FirstPlayableSession = FirstPlayableSession.new()
		var errors: PackedStringArray=sess.load_battle(path)
		print("LOAD ",path," ",errors)
		if not errors.is_empty(): quit(1);return
		if path.contains("dogfight"): load("res://.local/airfilm_orders.gd").open_duel(sess)
		var counts: Dictionary={}
		for i: int in 45:
			sess.world.step_ticks(60)
			for e: BattleEvent in sess.consume_world():
				if e.kind not in ["fired","hit","damage_phase"]:continue
				var key: String=e.entity_id+":"+e.kind
				counts[key]=int(counts.get(key,0))+1
				if counts[key]<2 or e.kind=="damage_phase":
					print("EVENT ",e.time_s," ",key," ",e.target_id," ",e.data.get("phase","")," ",e.position_m)
			if i==0 and path.contains("dogfight"): print("ORDERS ",sess.world.orders_snapshot())
			if i%2==0:
				var ids: Array=["us_lead","jp_lead","us_wing","jp_wing"] if path.contains("dogfight") else ["fighter","wing","bomber"]
				var positions: Array=[]
				for id: String in ids:
					var u: UnitState=sess.world.get_unit(id)
					positions.append([id,u.position_m,u.task.get("aircraft",{}).get("phase","")])
				print("POSE ",i+1," ",positions)
		print("COUNT ",counts)
	quit()
