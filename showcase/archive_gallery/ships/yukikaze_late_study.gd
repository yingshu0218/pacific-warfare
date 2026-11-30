extends Node
## This is a separate non-interactive museum scene, never a unit definition.
## Existing in-game deck geometry supplies all fitting bounds, not real hardware specs.
const DECK_MODULE := preload("res://assets/naval/weapons/deck_display/jp_display_deck_quad_cover.tscn")
const STERN_RACK := preload("res://assets/naval/weapons/deck_display/jp_display_stern_rack.tscn")
const SMALL_PEDESTAL := preload("res://assets/naval/weapons/deck_display/jp_display_light_single.tscn")
const G := preload("res://scripts/naval/destroyers/mesh_tools.gd")
var deck_art: Node3D

func _ready() -> void:
	get_parent().ready.connect(_install_display, CONNECT_ONE_SHOT)

func _install_display() -> void:
	var ship: Node3D = get_parent() as Node3D
	ship.set_meta("archive_static_visual", true)
	deck_art = Node3D.new()
	deck_art.name = "LateDisplayArt"
	ship.add_child(deck_art)
	var earlier: Dictionary = ship.mount_visuals["main_x"]
	var raised_deck: Vector3 = ship.to_local((earlier.attachment as Node3D).global_position)
	(earlier.foundation as Node3D).hide()
	# Hide the earlier art on this exhibit alone. The late silhouette has two bulky turrets.
	var old_rig := ship.get_node_or_null("ArchiveGunPivots/main_x") as Node3D
	if old_rig != null:
		old_rig.hide()
	var palette: Dictionary = G.palette(false)
	_add_platform(raised_deck, palette)
	_add_mast_trim(ship, palette)
	for id: String in ["torpedo_01", "torpedo_02"]:
		var old_cover: Node3D = ship.equipment.get_node(id)
		_fit_sealed_cover(ship, old_cover, id)
	for id: String in ["depth_rack_port", "depth_rack_starboard"]:
		_fit_stern_cradle(ship, ship.equipment.get_node(id), id)

func _add_platform(at: Vector3, palette: Dictionary) -> void:
	var platform := Node3D.new()
	platform.name = "LowAftPlatform"
	deck_art.add_child(platform)
	platform.position = at
	G.prism(platform, "PlatformShoe", G.beveled_rect(3.2, 3.0), 0.0, 0.28, palette.gray, .94)
	for side: float in [-1.0, 1.0]:
		G.prism(platform, "SideScreen", G.beveled_rect(.13, 2.0), .19, .66, palette.steel, .93).position.x = side * 1.36
	var prop := _mount_display(platform, SMALL_PEDESTAL, "SmallPedestal", Vector3(0,.28,-.06),
		Vector3.ONE * .88)
	prop.rotation.y = PI
	G.prism(platform, "LowDeckLocker", G.beveled_rect(1.4,.47), .28,.60,palette.gray,.9).position.z = .99
	G.box(platform, "LockerTop", Vector3(1.4,.07,.5), Vector3(0,.63,.99), palette.steel)
	# Railings belong to the exhibit shell, not to the small equipment.
	for side: float in [-1.0,1.0]:
		for z: float in [-1.08,.0,1.08]:
			G.rod(platform, "RailingPost", Vector3(side*1.36,.55,z),Vector3(side*1.36,.91,z),.026,palette.steel)
		G.rod(platform, "RailingTop", Vector3(side*1.36,.91,-1.08),Vector3(side*1.36,.91,1.08),.027,palette.steel)

func _add_mast_trim(ship: Node3D, palette: Dictionary) -> void:
	var mast: Node3D = ship.equipment.get_node("foremast")
	var m := Node3D.new()
	m.name = "ForemastOutline"
	deck_art.add_child(m)
	m.position = ship.to_local(mast.global_position) + Vector3(0,17.2,.42)
	G.rod(m, "MastLink", Vector3(0,-.64,0),Vector3(0,.58,0),.06,palette.gray)
	G.rod(m, "Crosspiece", Vector3(-1.18,.46,0),Vector3(1.18,.46,0),.052,palette.steel)
	for x: float in [-1.12,-.56,0.0,.56,1.12]:
		G.rod(m, "OutlineUpright", Vector3(x,.06,0),Vector3(x,.82,0),.025,palette.steel)

func _fit_sealed_cover(ship: Node3D, old: Node3D, id: String) -> void:
	var prop := _mount_display(deck_art, DECK_MODULE, "DeckDisplay_" + id,
		ship.to_local(old.global_position), Vector3(1.01,1.31,1.78))
	prop.rotation = old.rotation
	old.hide()

func _fit_stern_cradle(ship: Node3D, old: Node3D, id: String) -> void:
	var prop := _mount_display(deck_art, STERN_RACK, "DeckDisplay_" + id,
		ship.to_local(old.global_position), Vector3(.88,.82,1.76))
	prop.rotation = old.rotation
	old.hide()

func _mount_display(parent: Node3D, packed: PackedScene, label: String, at: Vector3,
		art_scale: Vector3) -> Node3D:
	var prop: Node3D = packed.instantiate()
	prop.name = label
	parent.add_child(prop)
	prop.position = at
	prop.scale = art_scale
	# Tint per instance; the same standalone asset keeps its own finish in the armory.
	for mesh: Node in prop.find_children("*","MeshInstance3D", true, false):
		var inst := mesh as MeshInstance3D
		var paint := inst.material_override.duplicate() as StandardMaterial3D
		paint.albedo_color = paint.albedo_color.darkened(.18).lerp(Color("#59656d"),.26)
		inst.material_override = paint
	return prop
