extends SceneTree

var failures: PackedStringArray = []
var checks: Array[Dictionary] = []
var fixture_path: String

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label_value: String) -> void:
	checks.append({"check": label_value, "passed": ok})
	if not ok: failures.append(label_value)

func run() -> void:
	var game: FirstPlayableGame = (load("res://showcase/island_harbor.tscn") as PackedScene).instantiate() as FirstPlayableGame
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(game.scenario_path))
	fixture.presentation.visual_wind_xz = [-10, 0]
	fixture_path = "user://visual_wind_fixture_%d.json" % OS.get_process_id()
	var file := FileAccess.open(fixture_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(fixture))
	file.close()
	game.scenario_path = fixture_path
	root.add_child(game)
	game.set_process(false)
	check(game.running, "actual Showcase loads with cloud/sea component")
	if not game.running:
		finish(game)
		return
	var view: CloudSeaEnvironment = game.environment_view
	var initial: Dictionary = game.session.world.snapshot()
	var cloud_wind: Vector2 = view.sky_material.get_shader_parameter("wind_direction")
	check(game.effects.smoke_wind_direction==Vector2.LEFT and view.visual_wind_direction==Vector2.LEFT,
		"normal scenario startup reads the authored visual wind vector")
	game.set_visual_wind(Vector2(0,-10.))
	check(view.water_material.get_shader_parameter("wind_direction")==Vector2.UP and game.effects.smoke_wind_direction==Vector2.UP,
		"shared normalized direction reaches wave shader and smoke")
	check(view.sky_material.get_shader_parameter("wind_direction")==cloud_wind and game.session.world.snapshot()==initial,
		"wind change does not touch clouds, weather or simulation")
	game._action("visual_wind", null)
	check(game.effects.smoke_wind_direction==Vector2.RIGHT and game.hud.wind_button.text=="烟浪 → 东",
		"observer wind control updates the smoke and the displayed direction")
	game.set_visual_wind(Vector2.ZERO)
	check(game.effects.smoke_wind_direction.is_equal_approx(CloudSeaEnvironment.WIND.normalized()),
		"zero direction returns to the default, never a zero shader vector")
	check(view.world_clouds != null and view.world_clouds.mesh is BoxMesh and not view.sky_material.get_shader_parameter("clouds_enabled"),
		"the stock playable entry uses a world volume, never a second set of skydome clouds")
	var volume: MeshInstance3D = view.world_clouds
	check(volume.mesh.get_aabb().size.y>1000. and volume.position.y>1000., "cloud mesh has a world-space height and thickness")
	var volume_wind: Vector2 = volume.cloud_material.get_shader_parameter("wind_mps")
	game.set_visual_wind(Vector2.LEFT)
	check(volume.cloud_material.get_shader_parameter("wind_mps")==volume_wind,
		"previous visual-wind option stays scoped to smoke and wave direction")
	var resources: Dictionary = view.snapshot()
	for iteration: int in 10:
		view.advance(float(iteration) * 37.0)
		view.update_observer(Vector3(iteration * 1000, iteration * 700, -4000))
		view.set_clouds_enabled(iteration % 2 == 0)
		check(volume.visible==view.clouds_enabled, "cloud toggle changes the mesh visibility")
	check(game.session.world.snapshot() == initial, "environment time, wind appearance and camera cannot mutate simulation")
	view.set_clouds_enabled(true)
	game.apply_presentation([])
	game.session.world.set_paused(true)
	for frame: int in 30:
		game.apply_presentation(game.session.advance(1.0 / 60.0))
	check(view.presentation_time_s == 0.0 and view.snapshot().sky_time_s == 0.0 and view.snapshot().water_time_s == 0.0 and view.snapshot().volume_time_s == 0.0, "pause freezes both absolute material clocks")
	game.session.world.set_paused(false)
	game.session.world.set_time_scale(1.0)
	for frame: int in 30: game.apply_presentation(game.session.advance(1.0 / 60.0))
	check(absf(view.presentation_time_s-0.5)<=game.session.world.fixed_delta_s()+.00001 and view.presentation_time_s==game.session.presentation_time_s,
		"1x advances the shared interpolated clock by half a second within one tick")
	game.session.world.set_time_scale(4.0)
	for frame: int in 30: game.apply_presentation(game.session.advance(1.0 / 60.0))
	check(absf(game.session.world.time_s()-2.5)<.0001 and absf(view.presentation_time_s-2.5)<=game.session.world.fixed_delta_s()*4.+.00001
		and view.presentation_time_s==game.session.presentation_time_s,
		"4x advances world by the expected interval and both materials follow the interpolated clock within one frame")
	check(view.snapshot().sky_time_s == view.snapshot().water_time_s and view.snapshot().volume_time_s == view.snapshot().sky_time_s, "cloud volume, sky and ocean share exact same time")
	var children: int = game.get_child_count()
	for iteration: int in 3:
		game._action("restart", null)
		check(view.presentation_time_s == 0.0, "restart returns visual phase to zero " + str(iteration))
		check(game.get_child_count() == children and view.get_child_count() == 4, "restart retains one environment " + str(iteration))
		check(view.snapshot().sky_id == resources.sky_id and view.snapshot().water_id == resources.water_id and view.snapshot().volume_id == resources.volume_id, "restart reuses material resources " + str(iteration))
	var sea: AABB = view.water.mesh.get_aabb()
	check(sea.size.x >= game.camera.far*2. and sea.size.z >= game.camera.far*2.
		and absf(sea.size.y)<.001 and view.water.position.y == 0.0,
		"sea stays at simulation y=0 and covers camera far range including chart-clipped water")
	check(not "TIME" in FileAccess.get_file_as_string("res://scripts/presentation/ocean.gdshader").split("void vertex")[1], "ocean does not depend on engine wall clock")
	var clone: FirstPlayableSession = FirstPlayableSession.new()
	check(clone.load_battle(game.scenario_path).is_empty(), "control simulation installs without environment")
	for tick: int in 90:
		game.session.world.step_ticks(1)
		clone.world.step_ticks(1)
		game.apply_presentation(game.session.consume_world())
		clone.consume_world()
	check(game.session.world.snapshot().units == clone.world.snapshot().units, "same seed and inputs give identical actual unit state with and without environment")
	finish(game)

func finish(game: FirstPlayableGame) -> void:
	var path: String = "res://docs/showcase/evidence/S13/environment_checks.json"
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks": checks, "failures": failures}, "\t"))
	file.close()
	for failure: String in failures: push_error("S13 environment: " + failure)
	print("S13 environment checks: ", "PASS" if failures.is_empty() else failures)
	game.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fixture_path))
	quit(0 if failures.is_empty() else 1)
