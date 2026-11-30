extends Node
## Runs only in the archive scene. Inherits the ship silhouette and existing
## seats, and substitutes gallery meshes without modifying the battle scene.
const FIT := preload("res://scripts/presentation/models/fitted_archive_exterior.gd")
const MAIN := preload("res://assets/naval/weapons/armory/jp_type3_127mm_c_twin_rebuilt.tscn")
const LIGHT := preload("res://assets/naval/weapons/armory/jp_type96_25mm_twin_rebuilt.tscn")


func _ready() -> void:
	get_parent().ready.connect(_fit_archive_art, CONNECT_ONE_SHOT)


func _fit_archive_art() -> void:
	var ship: Node3D = get_parent() as Node3D
	for id: String in ["main_a", "main_x", "main_y", "aa_25_port", "aa_25_starboard"]:
		var station: Dictionary = ship.mount_visuals.get(id, {})
		if station.is_empty():
			push_error("Missing Yukikaze archive art seat: " + id)
			continue
		var legacy: Node3D = station.weapon
		var seat: Node3D = station.seat
		var old_train: Node3D = legacy.train_axis
		var direction: Vector3 = ship.global_basis.inverse() * -old_train.global_basis.z
		var light := id.begins_with("aa_")
		# Fit simplified artwork to the stock game model, not real dimensions.
		var art_scale := Vector3(1.65, 1.75, 1.7) if light else Vector3(2.55, 2.85, 2.85)
		var rig: Node3D = FIT.put(ship, id, ship.to_local(seat.global_position), direction,
			LIGHT if light else MAIN, art_scale, 1.0, "dedicated_aa" if light else "main")
		if rig == null:
			continue
		# Restrict the exhibit to a small, readable visual preview.
		rig.yaw_limit_rad = deg_to_rad(30.0)
		rig.pitch_min_rad = 0.0
		rig.pitch_max_rad = deg_to_rad(25.0)
		var art: Node3D = rig.get_node("Traverse/RebuiltExterior")
		# These materials are created by each art instance, not shared resources.
		# Integrate with the existing ship gray without flattening its recesses.
		art.light.albedo_color = Color("52606b")
		art.steel.albedo_color = Color("48545d")
		legacy.hide()
