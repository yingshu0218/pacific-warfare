extends "res://scripts/ship_geometry.gd"
## The shared shell and weather deck are picked only by the Yamato archive scene.
const OUTLINE := preload("res://scenes/ships/yamato_class_archive/shared_outline.gd")
var exterior := OUTLINE.new()
var original_profile: Node3D = preload("res://scripts/ship_geometry.gd").new()

func _exit_tree() -> void:
	if is_instance_valid(original_profile):
		original_profile.free()

func hull_width(z: float) -> float:
	return exterior._beam_at(z)

func deck_height(z: float) -> float:
	return exterior._deck_height(z)

func deck_surface_height(z: float) -> float:
	return exterior._deck_height(z)

func hull() -> void:
	exterior.name = "SharedArchiveHull"
	add_child(exterior)
	exterior.draw_reference(Color("5a6269"),deck.albedo_color)

func mount(pos: Vector3, heading: float, small: bool, count: int, secondary: bool = false,
		shield_variant: String = "enclosed", profile_override: String = "", host_deck_y: float = -1.0,
		station_id: String = "", follows_hull_deck: bool = false) -> void:
	if follows_hull_deck:
		# Carry each gallery assembly with the visual deck, preserving its seat.
		pos.y += deck_surface_height(pos.z)-original_profile.deck_surface_height(pos.z)
	super.mount(pos,heading,small,count,secondary,shield_variant,profile_override,
		host_deck_y,station_id,follows_hull_deck)

func underwater_appendages() -> void:
	# Archive uses the sister shell, not the incompatible legacy display props.
	# Omit isolated pieces rather than presenting the placeholder underwater art.
	pass

func _group_new_parts(first_index: int, module_name: String) -> Node3D:
	if module_name == "Hull":
		# Remove the old separate bow sphere before the legacy hull is batched.
		for node: Node in get_children().slice(first_index):
			var part := node as MeshInstance3D
			if part != null and part.mesh is SphereMesh and part.position.is_equal_approx(Vector3(0,-5.5,-126)):
				part.free()
				break
	return super._group_new_parts(first_index,module_name)

func _fore_main_display_positions() -> Dictionary:
	return {"main_01":OUTLINE.FIRST_FORE_EXHIBIT_Z,"main_02":OUTLINE.SECOND_FORE_EXHIBIT_Z}

func build_ship() -> Node3D:
	var model := super.build_ship()
	# Adjust only the two inert gallery silhouettes and their display seats.
	# The original builder, source layout and runtime model are not modified.
	var display_z := _fore_main_display_positions()
	for assembly: Dictionary in weapons:
		var id: String = str(assembly.station_id)
		if not display_z.has(id):
			continue
		var station: Node3D = assembly.station
		var p: Vector3 = model.to_local(station.global_position)
		var next_z: float = display_z[id]
		p.y += exterior._deck_height(next_z)-exterior._deck_height(p.z)
		p.z = next_z
		station.global_position = model.to_global(p)
	return model

func bow_anchor(side: int) -> void:
	var first: int = get_child_count()
	super.bow_anchor(side)
	var z: float = -119.
	var profile: Array[Vector4] = exterior._stations()
	for i: int in range(1,profile.size()):
		if z>profile[i].x: continue
		var a: PackedVector3Array = exterior._section(profile[i-1],float(side))
		var b: PackedVector3Array = exterior._section(profile[i],float(side))
		var f: float = inverse_lerp(profile[i-1].x,profile[i].x,z)
		var inset: Vector3 = a[11].lerp(b[11],f)
		var delta := Vector3(inset.x+side*.16-side*(hull_width(z)+.15),inset.y-4.6,inset.z-z)
		shift_new_parts(first,delta)
		return
