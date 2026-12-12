extends SceneTree

const ENTRY: PackedScene = preload("res://showcase/north_sea.tscn")
const VIEW: Script = preload("res://scripts/exercises/north_sea.gd")
const HUD: Script = preload("res://scripts/exercises/north_sea_hud.gd")
var scene: VIEW
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	scene = ENTRY.instantiate() as VIEW
	root.add_child(scene)
	scene.set_process(false)
	await process_frame
	await process_frame
	_check(scene.models.size() == 6 and scene.wakes.size() == 4, "Four ships and one aircraft pair")
	if scene.models.size() == 6:
		_controls()
		await _models()
		_framing()
		_relief()
	scene.queue_free()
	await process_frame
	print("North Sea view: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _controls() -> void:
	var w: SimulationWorld = scene.exercise.world
	var hud: HUD = scene.hud
	_check(hud.ship_menu.item_count == 24 and hud.air_menu.item_count == 12 and hud.mode_menu.item_count == 3, "All menus populated")
	_check(hud.chart.positions.size() == 6 and hud.chart.trail.air_1.size() == 1, "Initial chart state")
	_check(hud.progress.text.contains("德方") and hud.heading.text.contains("俾斯麦"), "Observer uses the selected country and model")
	_check(hud.rows.ship_1.get_global_rect().end.y < hud.heading.get_global_rect().position.y and hud.clock.get_global_rect().end.x < 1280, "Control layout at 720p")
	hud._toggle_history()
	_check(hud.messages.text.contains("德方舰队指挥官") and hud.messages.text.contains("岸基双机"), "Real order history")
	hud._toggle_history()
	hud.chart.selected.emit("air_1")
	scene._present(0.2)
	_check(scene.focused == "air_1" and hud.recall_button.text == "本机返航", "Select from chart")
	hud.view_button.pressed.emit()
	scene._present(0.2)
	_check(scene.overview and hud.chart.focused == "air_1", "Wide view keeps selection")
	for id: String in scene.models:
		var point: Vector2 = scene.camera.unproject_position(w.get_unit(id).position_m)
		_check(Rect2(256, 82, 776, 514).has_point(point), "Overview keeps " + id + " clear of the HUD")
	hud.rows.air_1.pressed.emit()
	_check(not scene.overview, "Roster returns to follow camera")
	hud.rate_button.pressed.emit()
	_check(w.time_scale == 2.0, "Playback rate changes the world clock")
	var before: Transform3D = scene.props.air_1[0].transform
	hud.pause_button.pressed.emit()
	hud.recall_button.pressed.emit()
	scene._process(0.25)
	_check(w.paused and w.tick == 2 and scene.props.air_1[0].transform == before, "Recall during pause preserves time and pose")
	_check(not hud.pending_id.is_empty() and hud.recall_button.disabled and hud.actions.text.contains("排队"), "Queued receipt prevents duplicates")
	hud.pause_button.pressed.emit()
	scene._process(0.25)
	_check(w.tick == 17 and scene.props.air_1[0].transform != before, "Propeller follows the resumed simulation")
	_check(hud.pending_id.is_empty() and hud.recall_button.disabled and hud.progress.text.contains("人工指令"), "Recall dispatched once")
	_check(w.get_unit("air_2").task.aircraft.flight_leader_id == "air_2", "Second aircraft leads after recall")
	hud._toggle_history()
	_check(hud.messages.text.contains("德方人工指令"), "Human instruction visible in history")
	w.step_ticks(125 * w.tick_hz)
	scene._present(0.25)
	_check(not scene.models.air_1.visible and hud.rows.air_1.disabled and not hud.chart.positions.has("air_1"), "Exited plane leaves chart and model")
	_check(scene.focused == "air_2" and w.get_unit(scene.focused).active, "Follow the other pilot on handoff")

func _models() -> void:
	var hud: HUD = scene.hud
	var definitions: Dictionary = {}
	# These flagships cover each of the six presets and each airframe.
	var flags: Array[int] = [0, 1, 2, 3, 4, 12, 5, 6, 8, 22, 23, 13]
	for i: int in flags.size():
		var previous: Node3D = scene.models.ship_1
		hud.ship_menu.select(flags[i])
		hud.air_menu.select(i)
		hud.mode_menu.select(i % 3)
		hud.air_menu.item_selected.emit(i)
		_check(hud.restart_button.text == "应用编组", "Pending selection")
		hud.restart_button.pressed.emit()
		await process_frame
		var world: SimulationWorld = scene.exercise.world
		_check(not is_instance_valid(previous) and scene.models.size() == 6, "Previous instances released")
		_check(scene.focused == ["ship_1", "ship_3", "air_1"][i % 3] and world.tick == 2 and world.time_scale == 1.0, "New session focuses on the relevant unit")
		_check(not hud.history.visible and not "\n".join(hud.log_entries).contains("人工指令") and hud.chart.trail.air_1.size() == 1, "Clear old orders and traces")
		_check(hud.names.ship_1 == hud.ship_menu.get_item_text(flags[i]) and hud.mode.text.contains(hud.mode_menu.get_item_text(i % 3)), "Applied flag and mode")
		for id: String in scene.models:
			var unit: UnitState = world.get_unit(id)
			var model: Node3D = scene.models[id].get_child(0)
			definitions[unit.definition_id] = true
			_check(model.scene_file_path == scene.exercise.entries[unit.definition_id].scene and scene.models[id].transform.is_equal_approx(unit.world_transform()), "Model and pose " + unit.definition_id)
			if id.begins_with("air_"):
				var number: String = "01" if id == "air_1" else "02"
				_check(model.get_meta("airframe_number", "") == number, "Instance number " + id)
				_check(scene.props[id].is_empty() == (unit.definition_id == "de_air_me262"), "Propeller grouping " + unit.definition_id)
	_check(definitions.size() == 36, "All 36 model scenes loaded")

func _framing() -> void:
	scene.hud.ship_menu.select(0)
	scene.hud.air_menu.select(0)
	scene.hud.mode_menu.select(0)
	scene.restart()
	scene.select("air_1")
	var plane: UnitState = scene.exercise.world.get_unit("air_1")
	var half_span: float = scene.exercise.catalog.unit(plane.definition_id).dimensions_m.x * 0.5
	var clear: bool = true
	var banked: bool = false
	for _sample: int in 100:
		scene.exercise.world.step_ticks(7)
		scene._present(7.0 / 30.0)
		var wing: Vector3 = plane.world_transform().basis.x
		banked = banked or absf(wing.y) > 0.45
		for side: int in [-1, 1]:
			var tip: Vector2 = scene.camera.unproject_position(plane.position_m + wing * half_span * side)
			clear = clear and Rect2(256, 82, 776, 514).has_point(tip)
	_check(banked and clear, "Banked wings stay visible above the readout")

func _relief() -> void:
	scene.hud.mode_menu.select(1)
	scene.restart()
	var world: SimulationWorld = scene.exercise.world
	_check(scene.focused == "ship_3" and world.get_unit(scene.focused).task.ship.phase == "withdraw", "Open on the departing ship")
	world.step_ticks(250 * world.tick_hz)
	scene._present(0.25)
	_check(scene.focused == "ship_4" and not scene.models.ship_3.visible, "Follow the returning escort after withdrawal")
