extends SceneTree
const GALLERY := preload("res://showcase/archive_gallery/viewer.tscn")
const STOCK_YUKIKAZE := preload("res://scenes/ships/yukikaze/yukikaze.tscn")
const EMPTY: Array[String] = ["enterprise","independence","casablanca","akagi","zuiho","taiyo",
	"jp_yukikaze_1945_study","saratoga","hornet","usfleet_yorktown","usfleet_lexington","usfleet_wasp"]
var errors: int = 0
var checks: int = 0

func _initialize() -> void: call_deferred("_run")

func _run() -> void:
	var gallery := GALLERY.instantiate()
	root.add_child(gallery)
	var ready_ships := 0
	var archive_guns := 0
	var total_mounts := 0
	var total_barrels := 0
	var static_ships := 0
	for index: int in range(gallery.catalog.size()):
		var entry: Dictionary = gallery.catalog[index]
		if entry.kind != "ship":
			continue
		_check(gallery.select_model(index), str(entry.id) + " renders in the gallery")
		var panel: PanelContainer = gallery.gun_controls
		var rows: Array[Dictionary] = panel.rows
		# Newly selected static editions may reuse an ID from a retired exhibit.
		# Classify by scene first so tests for previous gallery assets cannot run on them.
		if str(entry.scene).contains("/fleet_studies/") or str(entry.fleet_key).begins_with("de"):
			_check(gallery.model.get_meta("archive_static_visual",false) and rows.is_empty(),
				str(entry.id)+" must stay a static exhibit")
			_check(not panel.fire_button.visible and panel.fx.particles.is_empty(), "Static gallery state")
			static_ships += 1
			continue
		if entry.id in ["takao","jpnew_akizuki"]:
			var expected_id: String = "jp_takao_203mm_rebuilt" if entry.id == "takao" else "jp_type98_100mm_twin_enclosed"
			var count: int = 0
			for part: Dictionary in rows:
				var rig: Node3D = part.rig
				if part.role != "main":
					_check(not rig.has_meta("rebuilt_exterior"), "No lighter art converted")
					continue
				count += 1
				var art := rig.get_node_or_null("Traverse/RebuiltExterior") as Node3D
				_check(art != null and art.scene_file_path.get_file().get_basename() == expected_id,
					"Exhibit uses the matching independent mesh")
				_check(rig.train.get_child_count() == 2 and int(part.barrels) == 2,
					"No duplicated legacy shell; two display profiles")
			_check(count == (5 if entry.id == "takao" else 4), "All original exhibit slots retained")
		if entry.id == "jp_yukikaze_1942_06":
			_check_yukikaze(gallery.model, rows)
		if entry.id == "jp_yukikaze_1945_study":
			_check_late_display(gallery.model)
		if entry.id == "jpnew_musashi":
			_check(rows.size()==29, "Musashi October art exposes every modeled display station")
		_check(rows.is_empty() == (str(entry.id) in EMPTY), str(entry.id) + " correct gun availability")
		if rows.is_empty():
			static_ships += 1
			_check(not panel.fire_button.visible and panel.fx.particles.is_empty(), "Static models have no fake preview emitters")
			continue
		ready_ships += 1
		var ids := {}
		var expected_barrels: int = 0
		total_mounts += rows.size()
		for item: Dictionary in rows:
			expected_barrels += int(item.barrels)
		total_barrels += expected_barrels
		panel.fire_button.pressed.emit()
		_check(panel.last_mount_count==rows.size() and panel.last_flash_count==expected_barrels and panel.fx.age==0. and panel.fx.particles.size()==expected_barrels*2, str(entry.id)+" every indexed barrel flashes in the same presentation frame")
		panel.fire_all()
		_check(panel.fx.particles.size()==expected_barrels*2, "Repeated preview does not accumulate emitters")
		panel.fx._process(2.5)
		_check(panel.fx.particles.is_empty(), "Transient display effects expire")
		panel.animate_button.button_pressed = true
		panel._process(.6)
		_check((rows[0].pose as Vector2).length() > .02, "Sweep changes visible gun pose")
		panel.animate_button.button_pressed = false
		for item: Dictionary in rows: panel._drive(item,Vector2.ZERO)
		panel.focus_button.pressed.emit()
		_check(gallery.inspect_close, "Selected mount has close-up view")
		panel.focus_button.pressed.emit()
		_check(not gallery.inspect_close, "Close-up returns to full ship")
		for row: Dictionary in rows:
			_check(not ids.has(row.id) and int(row.barrels) > 0, str(entry.id) + " independent named gun and registered barrel")
			ids[row.id] = true
			if row.rig == null:
				continue
			archive_guns += 1
			var rig: Node3D = row.rig
			_check(rig.pitch.get_child_count() > 0, str(entry.id) + " no empty rig")
			var original: Transform3D = rig.train.transform
			var barrel := rig.pitch.get_child(0) as Node3D
			var barrel_before: Transform3D = barrel.global_transform
			var peers: Array = rig.get_parent().get_children()
			var other := (peers[1] if peers[0] == rig else peers[0]) as Node3D
			var other_before: Transform3D = other.train.global_transform
			_check(rig.pose(.18,.28) and not rig.train.transform.is_equal_approx(original), "Traverse moves the selected mount")
			_check(not barrel.global_transform.is_equal_approx(barrel_before) and other.train.global_transform.is_equal_approx(other_before), "Pitch moves its barrel without moving neighbors")
			rig.pose(100,100)
			_check(is_equal_approx(rig.pitch.rotation.x,rig.pitch_max_rad), "Excessive pitch is clamped to this station's limit")
			_check(not rig.pose(NAN,0), "Non-finite input is rejected")
			rig.pose(0,0)
			_check(barrel.global_transform.is_equal_approx(barrel_before) and rig.train.transform.is_equal_approx(original), "Neutral geometry is unchanged")
		panel.yaw.value = 7
		panel.pitch.value = 12
		var first_pose: Vector2 = rows[0].pose
		panel._select(1)
		_check(rows[1].pose == Vector2.ZERO and first_pose.length() > .001, "Gallery edit changes one selection")
		panel._select(0)
		_check((rows[0].pose as Vector2).is_equal_approx(first_pose) and is_equal_approx(deg_to_rad(panel.pitch.value),first_pose.y), "Gallery recalls the previous station pose")
	_check(ready_ships == 14 and static_ships == 115 and archive_guns == 124,
		"All 129 unique exhibits and retained gallery animations are represented")
	print("ARCHIVE_GUN_RIG checks=",checks," failures=",errors," ships=",ready_ships," static_ships=",static_ships," articulated_archive_stations=",archive_guns," total_mounts=",total_mounts," total_barrels=",total_barrels)
	gallery.free()
	await process_frame
	quit(0 if errors == 0 else 1)

func _check_yukikaze(exhibit: Node3D, rows: Array[Dictionary]) -> void:
	var stock: Node3D = STOCK_YUKIKAZE.instantiate()
	root.add_child(stock)
	_check(rows.size() == 5 and not stock.has_node("ArchiveGunPivots"),
		"Yukikaze has its own gallery scene with all five existing seats")
	_check(exhibit.equipment.scene_file_path == stock.equipment.scene_file_path,
		"Unrelated deck scenery stays on the original asset")
	for row: Dictionary in rows:
		var id: String = row.id
		var is_light := id.begins_with("aa_")
		var expected := "jp_type96_25mm_twin_rebuilt" if is_light else "jp_type3_127mm_c_twin_rebuilt"
		var rig: Node3D = row.rig
		var old_mount: Dictionary = exhibit.mount_visuals[id]
		var stock_mount: Dictionary = stock.mount_visuals[id]
		var art: Node3D = rig.get_node("Traverse/RebuiltExterior")
		_check(art.scene_file_path.get_file().get_basename() == expected
			and row.role == ("dedicated_aa" if is_light else "main") and row.barrels == 2,
			"Yukikaze has the correct independent artwork and display tips")
		_check(not old_mount.weapon.is_visible_in_tree() and stock_mount.weapon.is_visible_in_tree(),
			"Only the archive hides the original visual")
		_check(rig.global_position.is_equal_approx((stock_mount.seat as Node3D).global_position),
			"Original exhibition seat remains in the same place")
		_check(rig.yaw_limit_rad <= deg_to_rad(35.0) and rig.pitch_max_rad <= deg_to_rad(25.0),
			"Yukikaze travel is limited to the small visual preview")
	stock.free()


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(message)


func _check_late_display(model: Node3D) -> void:
	_check(model.get_meta("archive_static_visual",false), "Later exhibit explicitly excludes interactive preview")
	for id: String in ["main_a", "main_y"]:
		_check((model.get_node("ArchiveGunPivots/" + id) as Node3D).is_visible_in_tree(),
			"Two large silhouettes retained: " + id)
	_check(not (model.get_node("ArchiveGunPivots/main_x") as Node3D).is_visible_in_tree(),
		"No earlier elevated silhouette in late study")
	_check(model.has_node("LateDisplayArt/LowAftPlatform"), "Aft platform uses former roof position")
	for id: String in ["torpedo_01", "torpedo_02"]:
		var prop: Node3D = model.get_node_or_null("LateDisplayArt/DeckDisplay_"+id) as Node3D
		_check(prop != null and prop.get_meta("display_only",false)
			and prop.scene_file_path.get_file() == "jp_display_deck_quad_cover.tscn",
			"Same independent mesh reused as inert gallery artwork: " + id)
		_check(not (model.equipment.get_node(id) as Node3D).is_visible_in_tree(),
			"Underlying art is not drawn twice: " + id)
	var late := model.get_node("LateDisplayArt") as Node3D
	var platform := late.get_node("LowAftPlatform") as Node3D
	var prop := platform.get_node("SmallPedestal") as Node3D
	var pad := platform.get_node("PlatformShoe") as MeshInstance3D
	var detail := _display_bounds(prop)
	var pad_aabb: AABB = pad.global_transform * pad.mesh.get_aabb()
	_check(prop.get_meta("display_only",false) and not prop.has_method("fire"),
		"Small silhouette is inert exhibit art")
	_check(absf(detail.position.y-pad_aabb.end.y) < .02
		and detail.position.x > pad_aabb.position.x and detail.end.x < pad_aabb.end.x
		and detail.position.z > pad_aabb.position.z and detail.end.z < pad_aabb.end.z,
		"Small exhibit base contacts platform, within deck footprint")
	var locker := platform.get_node("LowDeckLocker") as MeshInstance3D
	var locker_bounds: AABB = locker.global_transform * locker.mesh.get_aabb()
	_check(not detail.intersects(locker_bounds), "Pedestal clears the behind-platform locker")
	var stern_bounds: Array[AABB] = []
	for id: String in ["depth_rack_port","depth_rack_starboard"]:
		var old := model.equipment.get_node(id) as Node3D
		var rack := late.get_node("DeckDisplay_" + id) as Node3D
		var footprint := _display_bounds(rack)
		stern_bounds.append(footprint)
		_check(not old.visible and rack.visible and rack.get_meta("display_only",false)
			and rack.scene_file_path.ends_with("/jp_display_stern_rack.tscn"),
			"Only new independent decorative rack is drawn: " + id)
		_check(absf(footprint.position.y-old.global_position.y) < .02,
			"Rack feet contact the old game deck level: " + id)
	_check(not stern_bounds[0].intersects(stern_bounds[1]), "Separate aft details do not overlap")

func _display_bounds(root_part: Node3D) -> AABB:
	var box := AABB()
	var started := false
	for node: Node in root_part.find_children("*", "MeshInstance3D", true, false):
		var m := node as MeshInstance3D
		if m.mesh == null:
			continue
		var shape: AABB = m.global_transform * m.mesh.get_aabb()
		box = box.merge(shape) if started else shape
		started = true
	return box
