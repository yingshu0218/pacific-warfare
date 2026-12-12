extends RefCounted
static func open_duel(sess: FirstPlayableSession) -> void:
	for side: String in ["us","jp"]:
		var other: String="jp" if side=="us" else "us"
		var order: Dictionary={"order_id":"film_duel_"+side,"issuer_id":"movie_initial_"+side,"source":"human",
			"faction_id":side,"recipient_ids":[side+"_lead",side+"_wing"],"order_type":"engage",
			"target_id":other+"_lead","intent":"cinematic_fictional_duel"}
		print("DUEL ORDER ",sess.world.submit_order(BattleOrder.from_data(order)))
