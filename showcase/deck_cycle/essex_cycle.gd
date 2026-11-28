extends Node3D
const FLOW := preload("res://showcase/deck_cycle/transfer.gd")
const SHIP := preload("res://naval/essex_cv9_1944_04_15/essex.tscn")
const AIR := preload("res://aircraft/scenes/f6f5.tscn")
const MESH := preload("res://scripts/naval/destroyers/mesh_tools.gd")
const ENV := preload("res://scripts/presentation/environment/cloud_sea_environment.gd")
const COPY := {
	"overview":["埃塞克斯号 · 甲板作业","F6F 单机转运演示  /  从机库到甲板，再回机库"],
	"hangar_board":["01  机库登梯","飞机低速移上平台，位置对齐后停稳"],
	"raise":["02  升至飞行甲板","平台和飞机一起升起；井口未齐平时不能通行"],
	"wait_clear":["03  警戒暂停","平台已经齐平，飞机等候通行许可"],
	"park":["04  滑入停放位","警戒解除，飞机离开升降机"],
	"parked":["04  甲板停放","停放位占用；甲板转运完成"],
	"return":["05  回收后归位","从甲板滑回平台；本段不演示着舰"],
	"lower":["06  降回机库","飞机停稳后与平台一同下降"],
	"store":["07  清空平台","滑回机库停放位，释放升降机"],
	"done":["07  机库停放完成","同一架 F6F 返回机库  /  完成一次转运循环"]}
var carrier: Node3D
var aircraft: Node3D
var sea: CloudSeaEnvironment
var view: Camera3D
var state: RefCounted
var title: Label
var subtitle: Label
var badge: Label
var pulse: OmniLight3D
var film_time := 0.0
var paused := false
var manual_hold := false
var manual_busy := false
var last_phase := ""

func _ready() -> void:
	sea = ENV.new(); add_child(sea)
	carrier = SHIP.instantiate(); add_child(carrier)
	_hangar_dressing()
	aircraft = AIR.instantiate()
	aircraft.set("flight_simplified",true)
	carrier.add_child(aircraft)
	view = Camera3D.new()
	view.fov = 52.0; view.near = .16; view.far = 6000.
	add_child(view); view.current = true
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0,13,55); lamp.omni_range = 40; lamp.light_energy = 1.18
	lamp.light_color = Color("a9c9ea"); carrier.add_child(lamp)
	pulse = OmniLight3D.new()
	pulse.position = Vector3(4,17.1,45.); pulse.omni_range = 24.; pulse.light_color = Color("ff8d40")
	carrier.add_child(pulse)
	_make_hud()
	_reset()
	_frame()

func _hangar_dressing() -> void:
	# Interior faces only, without closing either inboard lift well.
	var steel: StandardMaterial3D = MESH.material(Color("617382"))
	var lamp_glass: StandardMaterial3D = MESH.material(Color("bdcfd3"))
	lamp_glass.emission_enabled = true
	lamp_glass.emission = Color("ddf7ff")
	for span: Vector2 in [Vector2(-81.62,37.64),Vector2(52.36,103.)]:
		MESH.box(carrier,"Hangar ceiling",Vector3(22.6,.15,span.y-span.x),Vector3(0,15.62,(span.x+span.y)*.5),steel)
	for x: float in [-9.0,9.0]:
		MESH.box(carrier,"Aft well ceiling shoulder",Vector3(4.5,.15,14.73),Vector3(x,15.62,45.),steel)
	for at: float in [57.,67.,77.,87.]:
		MESH.box(carrier,"Hangar light strip",Vector3(5.8,.15,.28),Vector3(0,15.46,at),lamp_glass)

func _reset() -> void:
	for lift: Dictionary in carrier.call("deck_definition").elevators:
		if lift.id == FLOW.LIFT_ID:
			state = FLOW.new(lift)
	film_time = 0.; manual_hold = false; manual_busy = false
	last_phase = ""

func _process(dt: float) -> void:
	if not paused:
		var alert: bool = state.phase == "wait_clear" and state.phase_s < 2.9
		state.gate_external = manual_hold or alert
		state.spot_occupied = manual_busy
		state.step(dt)
		film_time += dt
	_frame()

func _frame() -> void:
	carrier.call("apply_equipment_state",FLOW.LIFT_ID,{"height_m":state.lift_y})
	var rest: Transform3D = aircraft.call("get_parked_transform")
	rest.origin += state.airplane
	aircraft.transform = rest
	var z: float = state.airplane.z
	var y: float = state.airplane.y
	var target := Vector3(0,17,52)
	var eye := Vector3(-36,46,90)
	var cutting := false
	match state.phase:
		"overview":
			target = Vector3(0,10,0)
			eye = Vector3(-174,131,222) + Vector3(10.,-8.,-21.)*smoothstep(0.,3.6,film_time)
		"hangar_board","store":
			target = Vector3(0,y+2.0,z)
			eye = Vector3(-9.,12.65,z+14.5)
		"raise","lower":
			target = Vector3(0,14.1,45.0)
			eye = Vector3(-21.,37.,57.)
		"wait_clear":
			target = Vector3(0,16.4,45.)
			eye = Vector3(-14.5,27.5,57.)
		"park","parked","return":
			target = Vector3(0,16,z)
			eye = Vector3(-27.0,40.5,z+20.5)
		"done":
			cutting = true
			target = Vector3(0,16.2,44)
			eye = Vector3(-58,56,101)
	view.position = eye
	view.look_at(target)
	sea.advance(film_time); sea.update_observer(eye)
	var amber: bool = state.phase == "wait_clear" and (state.gate_external or state.spot_occupied)
	pulse.light_energy = (1.1 + .85*sin(film_time*9.0)) if amber else 0.0
	var prior := last_phase
	if prior != str(state.phase):
		last_phase = state.phase
		print("DECK_CYCLE %s @ %.3fs" % [last_phase,film_time])
	title.text = COPY[state.phase][0]
	subtitle.text = COPY[state.phase][1] if not state.spot_occupied else "停车位占用：飞机保持原位，等候空位"
	if cutting: subtitle.text = COPY[state.phase][1]
	badge.text = "等待放行" if amber else ("平台齐平" if is_equal_approx(state.lift_y,state.deck_y) else ("机库层" if is_equal_approx(state.lift_y,state.hangar_y) else "平台移动中"))
	badge.modulate = Color("ffd077") if amber else Color("9de8d7")

func _make_hud() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	var font := SystemFont.new(); font.font_names = ["Noto Sans CJK SC","PingFang SC","Microsoft YaHei"]
	var bar := ColorRect.new()
	bar.color = Color(.024,.047,.068,.89)
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -139
	layer.add_child(bar)
	var accent := ColorRect.new(); accent.color = Color("6ee0cc"); accent.position = Vector2(44,26); accent.size = Vector2(4,80); bar.add_child(accent)
	title = _label(bar,font,Vector2(62,14),39,Color("f1f6f7"))
	subtitle = _label(bar,font,Vector2(64,76),24,Color("c4d8e1"))
	badge = _label(bar,font,Vector2(1200,42),26,Color.WHITE)
	var caption := _label(layer,font,Vector2(38,28),22,Color("e8f4f7"))
	caption.text = "PACIFIC WARFARE   /   USS ESSEX CV-9"
	caption.add_theme_color_override("font_shadow_color",Color("1a2b3b"))
	caption.add_theme_constant_override("shadow_offset_x",2)
	caption.add_theme_constant_override("shadow_offset_y",2)

func _label(host: Node, font: Font, at: Vector2, points: int, color: Color) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_override("font",font)
	label.add_theme_font_size_override("font_size",points)
	label.add_theme_color_override("font_color",color)
	host.add_child(label)
	return label

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_R: _reset()
		KEY_SPACE: paused = not paused
		KEY_H: manual_hold = not manual_hold
		KEY_P: manual_busy = not manual_busy
