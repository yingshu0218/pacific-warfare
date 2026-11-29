extends "res://tests/fixtures/combat_test.gd"

const SURFACES: Array[String] = ["sea","ship","aircraft","ground","building"]

func run_test() -> void:
	var fx := CombatEffects.new()
	fx.sound_enabled = false
	fx.sound_capacity = 0
	root.add_child(fx)
	for s: String in SURFACES:
		var samples: Array[Dictionary] = []
		for caliber: float in [.012,.04,.35]:
			fx.clear(20)
			fx.consume([contact(s,caliber,1)],20)
			fx.advance(.11)
			var first_kind: String = "water" if s=="sea" else "blast_sparks" if s in ["ship","aircraft"] else "impact_dust" if caliber>.075 else "dust"
			var sample := first(fx,first_kind)
			expect(not sample.is_empty(),"Expected %s feedback for %s / %f" % [first_kind,s,caliber])
			if sample.is_empty():continue
			samples.append(sample.duplicate())
		if samples.size()==3:
			expect(samples[0].size < samples[1].size and samples[1].size < samples[2].size,"Presentation tiers grow monotonically for "+s)
	fx.clear(20)
	fx.consume([contact("ground",.04,1),contact("building",.04,2)],20)
	fx.advance(.30)
	var soil: Array[Dictionary] = []
	for slot: Dictionary in fx.slots:
		if slot.active and slot.kind=="dust":soil.append(slot)
	expect(soil.size()==4,"Two separate land contacts keep their cores and accents")
	if soil.size()==4:
		var soil_tint: Color=(soil[0].material as ShaderMaterial).get_shader_parameter("tint")
		var masonry_tint: Color=(soil[2].material as ShaderMaterial).get_shader_parameter("tint")
		var soil_scale: Vector3=(soil[0].mesh as MeshInstance3D).scale
		var masonry_scale: Vector3=(soil[2].mesh as MeshInstance3D).scale
		expect(soil_tint.r>soil_tint.g and masonry_tint.r==masonry_tint.g,"Warm soil and neutral masonry preserve different shader colors")
		expect(soil_scale.x>soil_scale.y and masonry_scale.y>masonry_scale.x,"Soil spreads low while masonry lifts into a different silhouette")
	fx.clear(20)
	fx.consume([contact("sea",.012,1)],20)
	expect(fx.statistics().active==2,"Small water contact uses two pool entries, no heavy plume")
	fx.advance(.7)
	expect(first(fx,"water").is_empty() and not first(fx,"foam").is_empty(),"Water fleck disappears before its residual ripple")
	fx.clear(20)
	fx.effect_capacity=16
	var stress: Array[BattleEvent] = []
	for i:int in 200:
		stress.append(contact(SURFACES[i%SURFACES.size()],.012 if i%2==0 else .35,i+1))
	fx.consume(stress,20)
	expect(fx.statistics().render_instances<=16 and fx.statistics().active<=16 and fx.dropped_visuals>0,"Mixed impacts obey the same actual instance cap under pressure")
	fx.advance(50.)
	expect(fx.statistics().active==0,"All impact profiles eventually release their slots")
	fx.free()
	finish("HitFX material and presentation profiles")

func first(fx: CombatEffects, kind: String) -> Dictionary:
	for slot: Dictionary in fx.slots:
		if slot.active and slot.kind==kind:return slot
	return {}

func contact(surface: String, caliber: float, sequence_number: int) -> BattleEvent:
	var event := BattleEvent.new()
	event.kind = "hit" if surface in ["ship","aircraft"] else "surface_impact"
	event.sequence = sequence_number
	event.data = {"surface":surface,"caliber_m":caliber,"normal":Vector3(0.,1.,.22),"projectile_id":"impact_%d" % sequence_number}
	return event
