extends SceneTree
const FPS: int = 24
const SETUP: Script = preload("res://.local/airfilm_orders.gd")
var game: FirstPlayableGame
var cam: Camera3D
var live_episode: String = ""
var event_file: FileAccess
var frame_index: int = 0
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	root.msaa_3d = Viewport.MSAA_2X
	var plan: Array = JSON.parse_string(FileAccess.get_file_as_string("res://.local/airfilm_plan.json"))
	var preview: bool = OS.get_cmdline_user_args().has("preview")
	var folder: String = ".local/airfilm_frames" if not preview else ".local/airfilm_preview"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://"+folder))
	event_file=FileAccess.open(".local/airfilm_"+("preview" if preview else "main")+".jsonl",FileAccess.WRITE)
	var previous: int=0
	for shot: Array in plan:
		if live_episode != shot[3]:
			_boot(str(shot[3]))
			if not game.running: quit(1);return
		var n: int=(int(shot[0])-previous)*FPS
		for i: int in n:
			if preview and i != n/2: continue
			var u: float = float(i)/float(n)
			var time: float = lerpf(float(shot[1]),float(shot[2]),u)
			_advance(roundi(time*60.0))
			_camera(str(shot[4]),u)
			game.environment_view.update_observer(cam.position)
			await process_frame
			await RenderingServer.frame_post_draw
			var img: Image = root.get_texture().get_image()
			if img == null or img.is_empty() or img.save_jpg(folder+"/%06d.jpg"%frame_index,.91)!=OK:
				quit(2);return
			frame_index+=1
		previous=int(shot[0])
		print("AIRFILM ",shot[4]," frames=",frame_index," Time=",game.session.world.time_s())
	event_file.close()
	quit()
func _boot(episode: String) -> void:
	if game != null: game.free()
	live_episode=episode
	game=load("res://showcase/carrier_harbor.tscn").instantiate()
	game.scenario_path="res://.local/dogfight.json" if episode=="duel" else "res://data/scenarios/s14_intercept_g4m.json"
	root.add_child(game)
	game.set_process(false)
	if not game.running: return
	game.hud.root.hide()
	if episode=="duel": SETUP.open_duel(game.session)
	cam=game.camera
	cam.near=.18
	cam.far=52000
	var sun: DirectionalLight3D=game.environment_view.get_node("Sun")
	sun.light_color=Color("fff0d8")
	sun.light_energy=1.16
func _advance(target: int) -> void:
	while game.session.world.tick < target:
		game.session.world.step_ticks(mini(8,target-game.session.world.tick))
		var events: Array[BattleEvent]=game.session.consume_world()
		game.apply_presentation(events)
		for e: BattleEvent in events:
			if e.kind not in ["fired","hit","damage_phase"]: continue
			event_file.store_line(JSON.stringify({"scene":live_episode,"s":e.time_s,"kind":e.kind,"id":e.entity_id,"target":e.target_id,"phase":e.data.get("phase","")}))
func _camera(tag: String, u: float) -> void:
	cam.fov=46
	match tag:
		"us_pair":
			_pair("us_lead","us_wing",u,Vector3(-.9,.23,.58),.55)
		"jp_close":
			_air("jp_lead",Vector3(-18-u*4,4+u*7,-25+u*4),Vector3(1,0,0))
		"us_fire":
			_air("us_lead",Vector3(14+u*3,5+u*4,22+u*7),Vector3(-1,0,-4))
		"meet":
			_pair("us_lead","jp_lead",u,Vector3(.89,.35,.14),.53)
		"us_close":
			_air("us_lead",Vector3(-16-u*7,5+u*3,-16+u*9),Vector3(1,0,-1))
		"meet_late":
			_pair("us_lead","jp_lead",u,Vector3(-1,.32,.15),.58)
		"bomber_pair":
			_pair("bomber","wing",u,Vector3(-.22,.26,.97),.56)
		"fighter_close":
			_air("fighter",Vector3(17+u*3,4+u*3,-21+u*6),Vector3(0,0,0))
		"intercept_pair":
			_pair("fighter","bomber",u,Vector3(.46,-.17,.7),.54)
		"bomber_smoke":
			_air("bomber",Vector3(31+u*14,8+u*10,35+u*25),Vector3(-3,0,3))
		"bomber_away":
			_air("bomber",Vector3(-67-u*36,12+u*14,57+u*34),Vector3(2,2,6))
func _look(at: Vector3, aim: Vector3) -> void:
	cam.position=at
	cam.look_at(aim,Vector3.UP)
func _air(id: String, offset: Vector3, aim: Vector3) -> void:
	var model: Node3D = game.models[id]
	var where: Vector3=model.global_position
	var nose: Vector3=-model.global_basis.z
	nose.y=0
	if nose.length_squared()<.001: nose=Vector3.FORWARD
	nose=nose.normalized()
	var axes: Basis=Basis(nose.cross(Vector3.UP),Vector3.UP,-nose)
	_look(where+axes*offset,where+axes*aim)
func _pair(a: String,b: String,u: float,wing_angle: Vector3,range_scale: float) -> void:
	var p: Vector3 = (game.models[a] as Node3D).global_position
	var q: Vector3 = (game.models[b] as Node3D).global_position
	var center: Vector3=(p+q)*.5
	var d: float = maxf(34,p.distance_to(q)*range_scale+24)
	cam.fov=58
	_look(center+wing_angle.normalized()*d+Vector3(0,u*d*.12,0),center)
	if not cam.is_position_in_frustum(p) or not cam.is_position_in_frustum(q):
		_look(center+(cam.position-center)*1.32,center)
