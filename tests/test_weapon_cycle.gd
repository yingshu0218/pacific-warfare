extends "res://tests/fixtures/combat_test.gd"

func gun_world(c: CombatConfig = null) -> Dictionary:
	if c == null: c=FIX.config()
	# Durable witness isolates inventory/cadence from the separately tested damage chain.
	c.data.unit_profiles.us_iowa_bb61_1944_12_28.structure=1000000.
	c.data.unit_profiles.us_iowa_bb61_1944_12_28.part_durability=1000000.
	var a: Dictionary=FIX.arena([FIX.spawn("shooter","jp",Vector3.ZERO,"jp_yamato_1944_04"),FIX.spawn("enemy","us",Vector3(4000,0,0),"us_iowa_bb61_1944_12_28")],c)
	var world: SimulationWorld=a.world
	var unit: UnitState=world.get_unit("shooter")
	unit.module_data.combat_intent={"fire":true,"allow_aa":false}
	FIX.target(world,"shooter","enemy")
	for mount: MountSocket in (a.frame.definitions.shooter as UnitDefinition).mounts:
		if mount.role=="main":
			var state: WeaponState=unit.weapons[mount.id]
			state.train_rad=wrapf(-PI*.5-mount.base_yaw_rad,-PI,PI)
	unit.weapons.main_01.remaining_rounds.assign([2,1,0])
	unit.weapons.main_02.remaining_rounds.assign([2,2,2])
	unit.weapons.main_02.cycle_remaining_s=12.
	unit.weapons.main_03.enabled=false
	return a

func fixed_axis_case() -> void:
	var drift: Vector3 = Vector3(8,0,-95)
	var a: Dictionary=FIX.arena([FIX.spawn("shooter","us",Vector3(0,100,0),"us_f6f5_1944",drift),
		FIX.spawn("enemy","jp",Vector3(0,100,-560),"jp_a6m5a_1944",drift)])
	var world: SimulationWorld=a.world
	var shooter: UnitState=world.get_unit("shooter")
	shooter.module_data.combat_intent={"fire":true,"burst_until_tick":60}
	FIX.target(world,"shooter","enemy")
	var sockets: Dictionary={}
	for mount: MountSocket in (a.frame.definitions.shooter as UnitDefinition).mounts:
		sockets[mount.id]=mount
	world.step_ticks(16)
	var observed: int=0
	var exact: bool=true
	for event: BattleEvent in world.drain_events():
		if event.kind!="fired" or event.entity_id!="shooter":continue
		observed+=1
		var mount: MountSocket=sockets[event.weapon_id.get_slice("/",1)]
		var axis: Vector3=-(shooter.world_transform()*mount.local_muzzle_transform(int(event.data.barrel_index),0,0)).basis.z.normalized()
		var relative: Vector3=(event.data.velocity_mps as Vector3)-drift
		exact=exact and axis.distance_to(event.data.muzzle_direction)<.00001 and axis.distance_to(relative.normalized())<.00001
	expect(observed>1 and exact,"Fixed aircraft rounds leave each muzzle strictly along its barrel, before adding platform motion")
	world.reset()
	shooter=world.get_unit("shooter")
	world.get_unit("enemy").position_m += Vector3(230,0,0)
	shooter.module_data.combat_intent={"fire":true,"burst_until_tick":60}
	FIX.target(world,"shooter","enemy")
	world.step_ticks(16)
	expect(not world.drain_events().any(func(event: BattleEvent)->bool: return event.kind=="fired" and event.entity_id=="shooter"),"Side target does not fire the fixed guns by itself")

func independent_cadences() -> void:
	var config: CombatConfig=FIX.config()
	var original: Dictionary=config.data.duplicate(true)
	const YAMATO := "jp_yamato_1944_04"
	var test_data: Dictionary=original.duplicate(true)
	# Synthetic timings selected for this game test only.
	test_data.unit_profiles[YAMATO]["mount_cadence_s"]={"main_01":0.4,"main_02":0.7}
	expect(config.load_data(test_data).is_empty(),"Two different fictional cadences configure on mounts of the same weapon type")
	var invalid: Dictionary=test_data.duplicate(true)
	invalid.unit_profiles[YAMATO].mount_cadence_s.main_01=0
	expect(not config.load_data(invalid).is_empty(),"Zero duration is rejected without replacing the existing config")
	var a: Dictionary=gun_world(config)
	var world: SimulationWorld=a.world
	var shooter: UnitState=world.get_unit("shooter")
	var one: WeaponState=shooter.weapons.main_01
	var two: WeaponState=shooter.weapons.main_02
	expect(one.definition_id==two.definition_id,"Both mount clocks use the exact same shared weapon definition")
	var def: WeaponDefinition=a.frame.guns[one.definition_id]
	expect(is_equal_approx(config.mount_cycle_s(YAMATO,"main_03",def),float(original.weapon_profiles[def.id].get("cycle_s",def.cycle_s))),"Unconfigured mount retains its default cycle")
	var unknown_config := CombatConfig.new()
	invalid=test_data.duplicate(true)
	invalid.unit_profiles[YAMATO].mount_cadence_s["ghost"]=0.7
	expect(unknown_config.load_data(invalid).is_empty() and unknown_config.validate_world(world).has("unknown_mount_cadence:"+YAMATO+":ghost"),"Unknown mount cadence key is flagged against active definitions")
	for id: String in shooter.weapons:
		if id not in ["main_01","main_02"]:
			shooter.weapons[id].enabled=false
	one.remaining_rounds.assign([3,0,0])
	two.remaining_rounds.assign([3,0,0])
	two.cycle_remaining_s=1.4
	world.step_ticks(210)
	var stamps := {"shooter/main_01": [],"shooter/main_02":[]}
	for event: BattleEvent in world.drain_events():
		if event.kind=="fired" and stamps.has(event.weapon_id):
			stamps[event.weapon_id].append(event.tick)
	var a_ticks: Array = stamps["shooter/main_01"]
	var b_ticks: Array = stamps["shooter/main_02"]
	expect(a_ticks.size()==3 and b_ticks.size()==3,"Both distinct clocks sustain all three synthetic events: "+str(stamps))
	if a_ticks.size()==3 and b_ticks.size()==3:
		expect(a_ticks[0]<b_ticks[0] and a_ticks[1]<b_ticks[1],"A mount’s initial cooldown does not stall the other mount: "+str(stamps))
		expect(a_ticks[1]-a_ticks[0]==24 and a_ticks[2]-a_ticks[1]==24,"First mount repeats on its own 24-tick cadence")
		expect(b_ticks[1]-b_ticks[0]==42 and b_ticks[2]-b_ticks[1]==42,"Second mount repeats on its own 42-tick cadence")

func production_cadences() -> void:
	for overlay_name: String in ["s14_expansion","s14_bombing"]:
		var config: CombatConfig=FIX.config()
		var overlay: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/"+overlay_name+".json"))
		var combined: Dictionary=config.data.duplicate(true)
		for section: String in ["unit_profiles","weapon_profiles","ammo_profiles"]:
			combined[section].merge(overlay.get(section,{}),false)
		expect(config.load_data(combined).is_empty(),"Production combat config accepts the "+overlay_name+" overlay")
		_verify_production_cadences(config,overlay_name)

func _verify_production_cadences(config: CombatConfig,overlay_name: String) -> void:
	var catalog: DefinitionCatalog=FIX.catalog()
	var all_explicit := true
	var all_defaults_preserved := true
	var ship_count := 0
	var mount_count := 0
	for file: String in DirAccess.get_files_at("res://data/units"):
		if not file.ends_with(".json"):
			continue
		var id := file.get_basename()
		var unit: UnitDefinition=catalog.unit(id)
		if unit.domain!="ship":
			continue
		ship_count += 1
		var assigned: Dictionary=config.unit_profile(id).get("mount_cadence_s",{})
		all_explicit=all_explicit and assigned.size()==unit.mounts.size()
		for mount: MountSocket in unit.mounts:
			mount_count += 1
			all_explicit=all_explicit and assigned.has(mount.id)
			var gun: WeaponDefinition=catalog.weapon(mount.weapon_definition_id)
			var base := float(config.weapon_profile(gun.id).get("cycle_s",gun.cycle_s))
			all_defaults_preserved=all_defaults_preserved and is_equal_approx(base,config.mount_cycle_s(id,mount.id,gun))
	expect(ship_count==6 and mount_count==151 and all_explicit,"All 151 gun mounts across six registered ships are set in "+overlay_name)
	expect(all_defaults_preserved,"All existing game defaults are preserved in "+overlay_name)

func run_test() -> void:
	var a: Dictionary=gun_world()
	var world: SimulationWorld=a.world
	world.step_ticks(3000)
	var events: Array[BattleEvent]=world.drain_events()
	var shots: Array[BattleEvent]=[]
	var salvos: Array[BattleEvent]=[]
	for event: BattleEvent in events:
		if event.kind=="fired" and "/main_" in event.weapon_id:shots.append(event)
		if event.kind=="salvo":salvos.append(event)
	expect(shots.size()==9,"Actual Yamato ready barrels fire exactly their 9 allocated rounds, disabled aft mount excluded")
	if shots.size()!=9: print(world.get_unit("shooter").module_data.combat_runtime)
	for event: BattleEvent in shots:
		var mount_id: String=event.weapon_id.get_slice("/",1)
		var mount: MountSocket
		for socket: MountSocket in (a.frame.definitions.shooter as UnitDefinition).mounts:
			if socket.id==mount_id:mount=socket
		expect(mount!=null and int(event.data.barrel_index)<mount.muzzle_positions_m.size(),"Fired event names real barrel socket")
		var expected_muzzle: Vector3=world.get_unit("shooter").world_transform()*mount.local_muzzle_transform(int(event.data.barrel_index),float(event.data.train_rad),float(event.data.elevation_rad)).origin
		expect(event.position_m.distance_to(expected_muzzle)<.0003,"Every event starts at exact typed socket muzzle under actual train/elevation")
	expect(world.get_unit("shooter").weapons.main_01.remaining_rounds==[0,0,0] and world.get_unit("shooter").weapons.main_02.remaining_rounds==[0,0,0],"Per-barrel inventory reaches exactly zero without borrowing")
	expect(not salvos.is_empty() and salvos[0].data.mount_ids==["main_01"] and salvos[0].data.rounds==2,"Salvo contains only ready guns and charged barrels")
	var times: Array[int]=[]
	for event: BattleEvent in shots:
		if event.weapon_id=="shooter/main_01" and int(event.data.barrel_index)==0:times.append(event.tick)
	expect(times.size()==2 and times[1]-times[0]>=2100,"35-second Yamato cycle enforced at 60 Hz")
	var fast: Dictionary=gun_world()
	var slow: Dictionary=gun_world()
	for index: int in range(120):
		fast.world.advance(.1)
		fast.world.drain_events()
	for index: int in range(288):slow.world.advance(1./24.)
	expect(fast.world.snapshot()==slow.world.snapshot(),"Different render frame steps and event drain frequencies produce identical inventory, projectiles and damage")
	var c: CombatConfig=FIX.config()
	c.data.limits.projectiles=1
	var limited: Dictionary=FIX.arena([FIX.spawn("shooter","us",Vector3(0,100,0)),FIX.spawn("enemy","jp",Vector3(0,100,-600))],c)
	limited.world.get_unit("shooter").module_data.combat_intent={"fire":true,"burst_until_tick":60}
	FIX.target(limited.world,"shooter","enemy")
	limited.world.step_ticks(12)
	var total: int=0
	for event: BattleEvent in limited.world.drain_events():
		if event.kind=="fired": total+=1
	var remaining: int=0
	for weapon: WeaponState in limited.world.get_unit("shooter").weapons.values():
		remaining+=weapon.remaining_rounds[0]
	expect(total==1 and remaining==2399 and limited.projectiles.capacity_rejections>0,"Physical projectile capacity is observable; refused shots do not consume ammunition")
	fixed_axis_case()
	independent_cadences()
	production_cadences()
	finish("weapon cycle")
