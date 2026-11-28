extends SceneTree
const GROUP := preload("res://scripts/formation/formation_group.gd")
const TRIAL := preload("res://showcase/formation/formation_trial.tscn")
const DT := 1.0/60.0
var checks: int = 0
var failures: int = 0

func _initialize() -> void: call_deferred("_run")

func _run() -> void:
	for air: bool in [false,true]:
		for layout: String in ["column","line","wedge"]:
			var group := GROUP.new(air,Vector3.ZERO)
			if layout!="column":
				_check(group.set_layout(layout),"Accept "+layout)
			var assembled: bool = false
			var max_seen: int = 0
			var max_step: float = 0.0
			for tick: int in range(7800):
				var positions: Array[Vector3] = []
				var was_active: Array[bool] = []
				for unit: Dictionary in group.bodies:
					positions.append(unit.position)
					was_active.append(unit.active)
				group.step(DT)
				for i: int in range(group.bodies.size()):
					var unit: Dictionary = group.bodies[i]
					if was_active[i] and unit.active:
						max_step = maxf(max_step,(unit.position as Vector3).distance_to(positions[i]))
				max_seen = maxi(max_seen,group.active_count())
				assembled = assembled or group.phase=="cruise"
				if group.phase=="released": break
			var name := ("air" if air else "sea")+" / "+layout
			_check(max_seen==4 and assembled,name+" all four establish formation")
			_check(group.phase=="released" and group.arrived_count==4,name+" finishes by crossing the handoff gate")
			_check(max_step<=(1.0 if air else .42),name+" no teleporting")
			_check(group.min_spacing>(18.0 if air else 26.0),name+" no nearest-neighbor overlap at demo scale")
			_check(not group.set_layout("wedge") and not group.send_home(),name+" finished run is not restarted without reset")
			print("FORMATION ",name," min_spacing=",group.min_spacing," max_frame_step=",max_step)
		var handover := GROUP.new(air,Vector3.ZERO)
		for i: int in range(2300): handover.step(DT)
		_check(handover.active_count()==4 and handover.remove_lead() and handover.leader_slot==1,
			"Visible next rank takes lead")
		_check(handover.delay_tail(),"Can slow a follower without jumping its transform")
		for i: int in range(900): handover.step(DT)
		_check(handover.delay_left==0.0 and handover.leader_slot!=0,"Follower released from speed cap, previous lead stays absent")
		var reform := GROUP.new(air,Vector3.ZERO)
		for i: int in range(2100): reform.step(DT)
		_check(reform.phase=="cruise" and reform.set_layout("wedge") and reform.phase=="assembly",
			"Changing formation requests a real reform, not an instant relocation")
		for i: int in range(1500):
			reform.step(DT)
			if reform.phase=="cruise": break
		_check(reform.phase=="cruise" and reform.active_count()==4,"New layout settles before automatic return")
	var role_demo := GROUP.new(true,Vector3.ZERO,true)
	role_demo.auto_height_shift = true
	var saw_descent := false
	var saw_recovery := false
	var ranked := false
	var gained_reserve := false
	var reserve_before_descent := false
	var calm_before_return := false
	var peak_climb: Array[float] = [0.,0.,0.,0.]
	for step: int in range(2900):
		role_demo.step(DT)
		var section: String = role_demo.bodies[2].profile_phase
		var current: Dictionary = role_demo.bodies[2]
		if not saw_descent and section!="descending":
			reserve_before_descent = reserve_before_descent or float(current.descent_reserve)>.001
		if section=="descending":
			gained_reserve = gained_reserve or (float(current.descent_reserve)>.5 and float(current.vertical_speed)<-.5)
		if saw_recovery and section=="cruise_band" and absf(float(current.vertical_speed))<2.0:
			calm_before_return = calm_before_return or role_demo.phase=="cruise"
		for n: int in range(4):
			peak_climb[n] = maxf(peak_climb[n],float(role_demo.bodies[n].vertical_speed))
		saw_descent = saw_descent or section=="descending"
		saw_recovery = saw_recovery or section=="recovering"
		if role_demo.phase=="cruise":
			var h: float = role_demo.bodies[0].position.y
			var d: float = role_demo.bodies[1].position.y
			var f: float = role_demo.bodies[2].position.y
			ranked = ranked or (h>f+19.0 and f>d+19.0)
	_check(not reserve_before_descent and gained_reserve,"Display momentum only builds during measured descent")
	_check(calm_before_return,"Height recovery actually settles with a gentle vertical rate")
	_check(peak_climb[0]+.4<peak_climb[1] and peak_climb[1]+.4<peak_climb[2],"Bomber, deck plane, and fighter have different climb limits")
	_check(ranked,"Heavy, deck and fighter cruise bands separate")
	_check(saw_descent and saw_recovery and role_demo.bodies[2].profile_phase=="cruise_band","Fighter does a bounded height-change and returns to its cruise band")
	var sea_auto := GROUP.new(false,Vector3.ZERO)
	_check(sea_auto.set_auto_open_water(),"Fleet accepts navigation-only automatic layout")
	for step: int in range(3500): sea_auto.step(DT)
	_check(sea_auto.layout=="line" and sea_auto.phase=="cruise","Fleet gradually opens in the wide segment")
	_check(sea_auto.set_layout("column"),"Observer can override the automatic layout")
	for step: int in range(350): sea_auto.step(DT)
	_check(sea_auto.layout=="column","Open-water trigger does not reissue over a manual selection")
	_check(sea_auto.send_home() and sea_auto.layout=="column","Fleet heads for its navigation gate in column")
	var fresh := GROUP.new(true,Vector3.ZERO)
	_check(fresh.send_home(),"Can cancel a queued launch")
	fresh.step(DT)
	_check(fresh.queued_count()==0 and fresh.phase=="released","Queued flights do not leave after cancellation")
	var sample := TRIAL.instantiate()
	root.add_child(sample)
	sample.set_physics_process(false)
	await process_frame
	sample.advance_for_test(2200)
	_check(sample.sea_nodes.size()==4 and sample.air_nodes.size()==4 and sample.state_label.text.contains("水面"),
		"Godot entry point instantiates art and HUD")
	sample._switch(true)
	sample.advance_for_test(1)
	_check(sample.state_label.text.contains("飞行") and sample.camera.current,"View switch follows live air state")
	sample.free()
	print("FORMATION_TRIAL_RESULT checks=",checks," failures=",failures)
	quit(int(failures>0))

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
