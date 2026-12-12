extends SceneTree
const FPS: int = 20
# [film out, sim in, sim out, visual only]. Every take follows the identical simulation.
const PLAN: Array = [
	[7,0.0,6.5,"harbor"],
	[16,6.5,10.9,"formation"],
	[24,10.9,19.5,"ridge"],
	[34,19.5,39.5,"escort"],
	[43,39.5,51.0,"japanese"],
	[52,51.0,62.8,"tail"],
	[63,62.8,73.0,"bay"],
	[72,73.0,78.0,"fall"],
	[81,78.0,86.5,"field"],
	[91,86.5,94.0,"impact"],
	[103,103.0,116.0,"second"],
	[111,116.0,139.0,"smoke"],
	[120,149.0,171.0,"leave"]]
var game: FirstPlayableGame
var cam: Camera3D
var events: FileAccess
var last_hz: int = -1
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	game=load("res://showcase/carrier_harbor.tscn").instantiate()
	game.scenario_path="res://data/scenarios/s14_expansion_airfield_raid.json"
	root.add_child(game)
	game.set_process(false)
	if not game.running: quit(1);return
	game.hud.root.hide()
	root.msaa_3d=Viewport.MSAA_2X
	cam=game.camera
	cam.far=56000
	var sun: DirectionalLight3D=game.environment_view.get_node("Sun")
	sun.light_color=Color("ffdfb1")
	sun.light_energy=1.17
	events=FileAccess.open(".local/movie_events.jsonl",FileAccess.WRITE)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.local/movie_frames"))
	var preview: bool = OS.get_cmdline_user_args().has("--preview")
	var early: int = 0
	var out: int = 0
	for shot: Array in PLAN:
		var n: int=(int(shot[0])-early)*FPS
		for i: int in n:
			if preview and i != n/2: continue
			var blend: float = float(i)/float(n)
			var t: float = lerpf(float(shot[1]),float(shot[2]),blend)
			var target: int = roundi(t*60)
			while game.session.world.tick < target:
				game.session.world.step_ticks(mini(8,target-game.session.world.tick))
				var batch: Array[BattleEvent]=game.session.consume_world()
				game.apply_presentation(batch)
				for event: BattleEvent in batch:
					if event.kind in ["fired","bomb_released","bomb_explosion","damage_phase","hit"]:
						events.store_line(JSON.stringify({"s":event.time_s,"kind":event.kind,"id":event.entity_id,"target":event.target_id}))
			_camera(str(shot[3]),blend)
			game.environment_view.update_observer(cam.position)
			await process_frame
			await RenderingServer.frame_post_draw
			var frame: Image=root.get_texture().get_image()
			if frame == null or frame.is_empty(): quit(2); return
			var err: Error=frame.save_jpg(".local/movie_frames/%06d.jpg"%out,.87)
			if err!=OK: quit(3); return
			out+=1
		early=int(shot[0])
		print("FILM ",shot[3]," ",out," time=",game.session.world.time_s())
	events.close()
	quit()
func _camera(mode: String, u: float) -> void:
	cam.near=.15
	cam.fov=48
	match mode:
		"harbor":
			_look(Vector3(3830-u*680,490-u*65,-4220-u*415),Vector3(2820,108,-4680))
			cam.fov=58
		"formation":
			if u < .40:
				_overview_air("us_b25_1","us_b25_2",u)
			else:
				_air("us_b25_1",Vector3(31-u*11,10+u*2,43-u*6),Vector3(-8,0,-5))
		"ridge":
			_ground("jp_harbor_aa_ridge",u,true)
		"escort":
			_air("us_escort_1",Vector3(21+u*3,4+u*5,-23+u*12),Vector3(-2,0,0))
		"japanese":
			_air("jp_intercept_1",Vector3(-18-u*5,3+u*5,-20),Vector3(4,0,0))
		"tail":
			_air("us_b25_1",Vector3(-16-u*8,5,18+u*12),Vector3(2,0,1))
		"bay":
			_air("us_b25_1",Vector3(15+u*3,-5.3-u*3,11+u*8),Vector3(0,-1,0))
		"fall":
			_bomb(u)
		"field":
			_ground("jp_airfield_aa",u,false)
		"impact":
			cam.fov=52
			_look(Vector3(7070-u*63,44+u*64,-2610+u*26),Vector3(6880,11,-2360))
		"second":
			_air("jp_intercept_2",Vector3(19-u*5,4+u*4,25),Vector3(-3,0,-14))
		"smoke":
			_air("jp_intercept_2",Vector3(-48-u*8,10+u*9,48+u*17),Vector3(1,1,0))
		"leave":
			_air("us_b25_1",Vector3(48+u*95,6+u*27,52+u*47),Vector3(-8,-2,0))
func _look(at: Vector3, aim: Vector3) -> void:
	cam.position=at
	cam.position.y=maxf(cam.position.y,TerrainQueries.height_m(game.session.world,at)+.45)
	cam.look_at(aim,Vector3.UP)
func _air(id: String, offset: Vector3, aim: Vector3) -> void:
	var model: Node3D = game.models[id]
	var pos: Vector3=model.global_position
	var nose: Vector3=-model.global_basis.z
	nose.y=0
	if nose.length_squared()<.001: nose=Vector3.FORWARD
	nose=nose.normalized()
	var axes: Basis=Basis(nose.cross(Vector3.UP),Vector3.UP,-nose)
	_look(pos+axes*offset,pos+axes*aim)
func _ground(id: String, u: float, navy: bool) -> void:
	var model: GroundUnitModel=game.models[id]
	var pivot: Node3D=model.parts.train
	var nose: Vector3=-pivot.global_basis.z
	var offset: Vector3=(Vector3(5-u*2,2.3,4+u*1.8) if navy else Vector3(4.8-u*2,1.95,5.3+u*.6))
	_look(model.position+offset,model.position+Vector3(0,.92,0)+nose*.34)
func _overview_air(a: String, b: String, u: float) -> void:
	var p: Vector3 = (game.models[a] as Node3D).position
	var q: Vector3 = (game.models[b] as Node3D).position
	var center: Vector3 = (p+q)*.5
	_look(center+Vector3(-110,87+u*32,180),center)
	cam.fov=58
func _bomb(u: float) -> void:
	var b: Dictionary=game.session.presentation_bombs
	if b.is_empty():
		_air("us_b25_1",Vector3(18,-12,25),Vector3(0,-3,0))
		return
	var p: Dictionary=b[b.keys()[0]]
	var where: Vector3=p.position_m
	var delta: Vector3=Vector3(11+u*8,4+u*4,-9)
	_look(where+delta,where+Vector3(0,-3-u*2,0))
	cam.fov=49
