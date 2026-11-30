extends PanelContainer
## Standalone gallery control, never installed into a battle scene.
const RIG := preload("res://scripts/presentation/models/archive_gun_rig.gd")
const VISUAL_FX := preload("res://scripts/presentation/models/archive_gun_fx.gd")
const UI_FONT := preload("res://assets/fonts/NotoSansCJKsc-Regular.otf")
const LABELS := {"main":"主炮","secondary":"副炮","dual_purpose":"两用炮","dedicated_aa":"防空炮"}
var model: Node3D
var rows: Array[Dictionary] = []
var selection: OptionButton
var yaw: HSlider
var pitch: HSlider
var details: Label
var status: Label
var reset_button: Button
var yaw_value: Label
var pitch_value: Label
var selection_index: int = -1
var fire_button: Button
var focus_button: Button
var animate_button: CheckButton
var fx: Node3D
var demo_t: float = 0.
var last_mount_count: int = 0
var last_flash_count: int = 0
signal inspection_focus(world_position: Vector3, close_up: bool)
var close_up: bool = false

func _ready() -> void:
	position = Vector2(22, 132)
	var panel_theme := Theme.new()
	panel_theme.default_font = UI_FONT
	panel_theme.default_font_size = 15
	theme = panel_theme
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color("202e3bef")
	skin.border_color = Color("708396")
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(5)
	skin.set_content_margin_all(12)
	add_theme_stylebox_override("panel", skin)
	var columns := VBoxContainer.new()
	columns.add_theme_constant_override("separation", 7)
	columns.custom_minimum_size.x = 295
	add_child(columns)
	var title := Label.new()
	title.text = "舰上炮位检视"
	title.add_theme_font_size_override("font_size", 20)
	columns.add_child(title)
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.x = 295
	columns.add_child(status)
	selection = OptionButton.new()
	selection.get_popup().max_size = Vector2i(0, 370)
	selection.item_selected.connect(_select)
	columns.add_child(selection)
	yaw_value = Label.new()
	columns.add_child(yaw_value)
	yaw = _slider(columns)
	pitch_value = Label.new()
	columns.add_child(pitch_value)
	pitch = _slider(columns)
	details = Label.new()
	details.add_theme_font_size_override("font_size", 14)
	columns.add_child(details)
	fire_button = Button.new()
	fire_button.text = "全部同步开火 · F"
	fire_button.pressed.connect(fire_all)
	columns.add_child(fire_button)
	animate_button = CheckButton.new()
	animate_button.text = "全部炮位摆动"
	animate_button.toggled.connect(_sweep)
	columns.add_child(animate_button)
	focus_button = Button.new()
	focus_button.text = "近看选中炮位"
	focus_button.pressed.connect(_toggle_focus)
	columns.add_child(focus_button)
	reset_button = Button.new()
	reset_button.text = "复位当前炮位"
	columns.add_child(reset_button)
	reset_button.pressed.connect(func() -> void:
		animate_button.button_pressed = false
		yaw.set_value_no_signal(0)
		pitch.set_value_no_signal(0)
		_apply(0)
	)
	fx = VISUAL_FX.new()
	add_child(fx)
	set_process(false)
	hide()

func _slider(parent: Control) -> HSlider:
	var result := HSlider.new()
	result.step = 1
	result.value_changed.connect(_apply)
	result.custom_minimum_size.x = 253
	parent.add_child(result)
	return result

func set_model(new_model: Node3D, ship: bool) -> void:
	model = new_model
	fx.wipe()
	last_mount_count = 0
	last_flash_count = 0
	set_process(false)
	animate_button.set_pressed_no_signal(false)
	close_up = false
	focus_button.text = "近看选中炮位"
	selection.clear()
	rows.clear()
	selection_index = -1
	if not ship:
		fire_button.hide()
		hide()
		return
	var container := model.get_node_or_null("ArchiveGunPivots")
	if container != null:
		for gun: Node3D in container.get_children():
			_add(str(gun.mount_id), str(gun.role), gun, Vector2(-gun.yaw_limit_rad,gun.yaw_limit_rad),
				Vector2(gun.pitch_min_rad,gun.pitch_max_rad), gun.display_muzzles().size())
	elif model.has_method("mount_sockets"):
		for entry: Dictionary in model.mount_sockets():
			var role: String = str(entry.get("role", ""))
			if role == "main_dual_purpose":
				role = "dual_purpose"
			elif role in ["light_aa", "machine_gun"]:
				role = "dedicated_aa"
			if not LABELS.has(role):
				continue
			var barrels: int = (entry.get("muzzle_positions_m",[]) as Array).size()
			if barrels == 0 or not model.has_method("muzzle_transform_global"):
				continue
			# A bounded animated posing range, not the ship's historical limits.
			var pose_yaw := Vector2(deg_to_rad(-35),deg_to_rad(35))
			var pose_pitch := Vector2(0.,deg_to_rad(25))
			if "mount_visuals" in model:
				var axes: Dictionary = model.mount_visuals.get(str(entry.id),{})
				var y: Vector2 = axes.get("train_limits_rad",pose_yaw)
				var p: Vector2 = axes.get("elevation_limits_rad",pose_pitch)
				pose_yaw = Vector2(maxf(y.x,pose_yaw.x),minf(y.y,pose_yaw.y))
				pose_pitch = Vector2(maxf(p.x,pose_pitch.x),minf(p.y,pose_pitch.y))
			_add(str(entry.id),role,null,pose_yaw,pose_pitch,barrels)
	visible = true
	var enabled: bool = not rows.is_empty()
	if enabled:
		var groups := {"main":0,"secondary":0,"dual_purpose":0,"dedicated_aa":0}
		var barrel_count: int = 0
		for row: Dictionary in rows:
			groups[row.role] += 1
			barrel_count += int(row.barrels)
		status.text = "%d 个已绑定炮位 · %d 个炮口\n主炮 %d   副炮 %d   防空炮 %d" % [rows.size(),barrel_count,groups.main,groups.secondary,groups.dedicated_aa]
		if groups.dual_purpose>0:
			status.text += "   两用炮 %d" % groups.dual_purpose
	else:
		status.text = "本展品仅有静态外观，未绑定活动炮位。"
	for control: Control in [selection,yaw_value,yaw,pitch_value,pitch,details,reset_button,fire_button,focus_button,animate_button]:
		control.visible = enabled
	if enabled:
		_select(0)

func _add(id: String, role: String, rig: Node3D, axes: Vector2, incline: Vector2, barrels: int) -> void:
	if barrels < 1:
		return
	rows.append({"id":id,"role":role,"rig":rig,"yaw":axes,"pitch":incline,"barrels":barrels,"pose":Vector2.ZERO})
	selection.add_item("%s  ·  %s  ·  %d 管" % [str(LABELS.get(role,role)), id, barrels])

func _select(index: int) -> void:
	if index < 0 or index >= rows.size():
		return
	selection_index = index
	selection.select(index)
	var row: Dictionary = rows[index]
	_set_bounds(yaw,row.yaw,row.pose.x)
	_set_bounds(pitch,row.pitch,row.pose.y)
	details.text = "演示角度｜不是实舰射界\n水平  %d°～%d°  /  俯仰 %d°～%d°" % [ roundi(rad_to_deg(row.yaw.x)), roundi(rad_to_deg(row.yaw.y)),
		roundi(rad_to_deg(row.pitch.x)), roundi(rad_to_deg(row.pitch.y))]
	_readout()
	if close_up: _focus()

func _set_bounds(slider: HSlider, window: Vector2, value: float) -> void:
	slider.set_block_signals(true)
	slider.min_value = -180
	slider.max_value = 180
	slider.min_value = rad_to_deg(window.x)
	slider.max_value = rad_to_deg(window.y)
	slider.set_value_no_signal(rad_to_deg(value))
	slider.set_block_signals(false)

func _apply(_value: float) -> void:
	if selection_index < 0 or not is_instance_valid(model):
		return
	var row: Dictionary = rows[selection_index]
	var angles := Vector2(deg_to_rad(yaw.value), deg_to_rad(pitch.value))
	if animate_button.button_pressed:
		animate_button.button_pressed = false
	_drive(row,angles)
	_readout()

func _drive(row: Dictionary, angles: Vector2) -> void:
	var rig: Node3D = row.rig
	var pose := {"train_rad":angles.x, "elevation_rad":angles.y}
	if is_instance_valid(rig):
		rig.pose(angles.x,angles.y)
	elif model.has_method("apply_weapon_state"):
		model.apply_weapon_state(row.id,pose)
	elif model.has_method("apply_state"):
		var by_id := {}
		by_id[row.id] = pose
		model.apply_state({"position_m":model.position,"rotation_rad":model.rotation,"weapons":by_id})
	row.pose = angles

func _muzzles(row: Dictionary) -> Array[Transform3D]:
	var rig: Node3D = row.rig
	if is_instance_valid(rig):
		return rig.display_muzzles()
	var points: Array[Transform3D] = []
	for i: int in int(row.barrels):
		var pose: Transform3D = model.muzzle_transform_global(str(row.id),i)
		if pose.is_finite() and not pose.is_equal_approx(Transform3D.IDENTITY):
			points.append(pose)
	return points

func fire_all() -> void:
	if not is_instance_valid(model) or rows.is_empty():
		return
	# View existing poses in one tick. No ammo, damage, or live projectiles exist here.
	var entries: Array[Dictionary] = []
	last_mount_count = 0
	for row: Dictionary in rows:
		var points: Array[Transform3D] = _muzzles(row)
		if not points.is_empty():
			last_mount_count += 1
		for muzzle: Transform3D in points:
			entries.append({"pose":muzzle,"role":row.role})
	last_flash_count = entries.size()
	fx.burst(entries)

func _sweep(animate: bool) -> void:
	demo_t = 0.
	set_process(animate)

func _process(delta: float) -> void:
	if not is_instance_valid(model): return
	demo_t += delta
	var phase: float = sin(demo_t*1.08)*.5+.5
	var nod: float = cos(demo_t*1.34)*.5+.5
	for row: Dictionary in rows:
		var y: Vector2 = row.yaw
		var p: Vector2 = row.pitch
		_drive(row,Vector2(lerpf(y.x,y.y,.20+.60*phase),lerpf(p.x,p.y,.12+.73*nod)))
	if selection_index >= 0:
		var angles: Vector2 = rows[selection_index].pose
		yaw.set_value_no_signal(rad_to_deg(angles.x))
		pitch.set_value_no_signal(rad_to_deg(angles.y))
		_readout()

func _toggle_focus() -> void:
	close_up = not close_up
	focus_button.text = "返回全舰视图" if close_up else "近看选中炮位"
	_focus()

func _focus() -> void:
	if selection_index < 0 or not is_instance_valid(model):
		return
	var row: Dictionary = rows[selection_index]
	var rig: Node3D = row.rig
	if is_instance_valid(rig):
		inspection_focus.emit(rig.global_position,close_up)
		return
	var points: Array[Transform3D] = _muzzles(row)
	if not points.is_empty():
		inspection_focus.emit(points[0].origin,close_up)

func _readout() -> void:
	yaw_value.text = "水平  %d°" % roundi(yaw.value)
	pitch_value.text = "俯仰  %d°" % roundi(pitch.value)
