extends RefCounted
## Visual library. Keep identity at the mount/hood-variant level, not the host ship.
const MAIN := preload("res://assets/naval/weapons/shared_exterior/jp_type94_46cm_triple.tscn")
const SECONDARY := preload("res://assets/naval/weapons/shared_exterior/jp_type3_155mm_triple.tscn")
const TWIN_SHIELDED := preload("res://assets/naval/weapons/shared_exterior/jp_type89_127mm_twin_shielded.tscn")
const TWIN_OPEN := preload("res://assets/naval/weapons/shared_exterior/jp_type89_127mm_twin_open.tscn")
const LIGHT_HOODED := preload("res://assets/naval/weapons/shared_exterior/jp_type96_25mm_triple_hooded.tscn")
const LIGHT_OPEN := preload("res://assets/naval/weapons/shared_exterior/jp_type96_25mm_triple_open.tscn")

const LIGHT_SINGLE := preload("res://assets/naval/weapons/shared_exterior/jp_type96_25mm_single_open.tscn")
const LIGHT_TWIN_CANDIDATE := preload("res://assets/naval/weapons/shared_exterior/jp_type96_25mm_twin_open.tscn")
const BRIDGE_TWIN := preload("res://assets/naval/weapons/shared_exterior/jp_type93_13mm_twin_open.tscn")
const LIGHT_FACETED := preload("res://assets/naval/weapons/shared_exterior/jp_type96_25mm_triple_faceted.tscn")

## Standalone scenes include two visual joints. Existing archive viewers can
## bind them to host animation joints instead without recreating the meshes.
static func bind(scene: PackedScene, label: String, traverse: Node3D, elevation: Node3D) -> Node3D:
	var art: Node3D = scene.instantiate()
	art.name = label
	traverse.add_child(art, true)
	art.build_exterior()
	elevation.position = art.elevation_axis.position
	for part: Node in art.elevation_axis.get_children():
		if part is Marker3D:
			part.free()
		else:
			part.reparent(elevation, false)
	# The linked instance is driven solely by the host joints.
	art.elevation_axis.free()
	art.elevation_axis = null
	art.visible_tips.clear()
	return art
