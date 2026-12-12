extends SceneTree
const PALETTE := preload("res://scripts/presentation/models/national_paint.gd")
const FINISH = preload("res://scripts/presentation/models/archive_finish.gd")
const CATALOG := "res://data/visual_catalogs/all_exteriors.json"

var errors: int = 0
var counts := {"ship": 0, "aircraft": 0}
var current_count := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var items: Array = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	var seen: Dictionary = {}
	for item: Dictionary in items:
		var kind: String = str(item.kind)
		_check(counts.has(kind), "Unknown category " + kind)
		counts[kind] += 1
		_check(not seen.has(item.id), "Duplicate model " + str(item.id))
		seen[item.id] = true
		if not item.has("superseded_by"): current_count+=1
		await _audit(item)
	_check(counts.ship == 129 and counts.aircraft == 34, "Expected one model per ship and 34 aircraft")
	await _check_gallery_controls()
	print("ARCHIVE_FINISH_RESULT ", counts, " failures=", errors)
	quit(0 if errors == 0 else 1)

func _audit(item: Dictionary) -> void:
	var scene: PackedScene = load(str(item.scene)) as PackedScene
	if scene == null:
		_check(false, "No model scene: " + str(item.scene))
		return
	var model: Node3D = scene.instantiate() as Node3D
	root.add_child(model)
	# Model builders run _ready immediately. The scene hook runs after builders and batching.
	var comparisons: Array[Dictionary] = []
	for child: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node: MeshInstance3D = child as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		for surface: int in range(mesh_node.mesh.get_surface_count()):
			var material: Material = mesh_node.get_active_material(surface)
			comparisons.append({
				"part": mesh_node, "mesh": mesh_node.mesh, "surface": surface, "material": material,
				"albedo": material.albedo_color if material is StandardMaterial3D else Color.WHITE,
				"texture": material.albedo_texture if material is StandardMaterial3D else null,
				"roughness": material.roughness if material is StandardMaterial3D else -1.0,
			})
	await process_frame
	var styled: int = 0
	var preserved: int = 0
	for row: Dictionary in comparisons:
		var part: MeshInstance3D = row.part
		if not is_instance_valid(part):
			_check(false, str(item.id) + " lost mesh node")
			continue
		_check(part.mesh == row.mesh, str(item.id) + " mesh changed")
		var source: Material = row.material
		var result: Material = part.get_active_material(int(row.surface))
		if not FINISH.can_style(source, str(part.name)):
			_check(source == result, str(item.id) + " special material changed")
			preserved += 1
			continue
		_check(result != source and result.has_meta(FINISH.STYLED_META), str(item.id) + " paint not normalized")
		if result is StandardMaterial3D:
			_check(result.albedo_color == row.albedo and result.albedo_texture == row.texture, str(item.id) + " original livery changed")
			_check(source.roughness == row.roughness, str(item.id) + " modified shared source material")
		styled += 1
	_check_paint(item, comparisons)
	_check(styled > 0, str(item.id) + " no paint surfaces styled")
	_check(FINISH.apply(model, str(item.kind)) == 0, str(item.id) + " non-idempotent archive finish")
	print("ARCHIVE ", item.id, " styled=", styled, " special=", preserved)
	model.free()

# Test the rendered mesh inputs, including the old material-based models.
# A second sRGB conversion here would make some aircraft nearly black.
func _check_paint(item: Dictionary, surfaces: Array[Dictionary]) -> void:
	var ship: bool = item.kind == "ship"
	var key: String = item.fleet_key if ship else item.air_key
	var palette: Dictionary = PALETTE.BY_COUNTRY[key.left(2).to_lower()]
	var required: Array[Color] = []
	if ship:
		required.append(palette.hull)
		# Study decks include baked plank shading, checked at source in test_fleet_editions.
		if not "/fleet_studies/" in item.scene:
			required.append(palette.deck)
	else:
		required.append(palette.top)
		required.append(palette.underside)
		if key.begins_with("DE"):
			required.append(palette.shade)
	for row: Dictionary in surfaces:
		if required.is_empty():
			return
		var material := row.material as StandardMaterial3D
		if not material or material.albedo_texture:
			continue
		if not material.vertex_color_use_as_albedo:
			required.erase(material.albedo_color)
			continue
		if ship and row.part.name != &"ContinuousHull":
			continue
		var arrays: Array = row.mesh.surface_get_arrays(row.surface)
		if arrays[Mesh.ARRAY_COLOR] == null:
			continue
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for target: Color in required.duplicate():
			# Allow byte quantization and slight baked variations on cloth and metal.
			for tint: Color in colours:
				var delta: Color = (tint * material.albedo_color) - target
				if maxf(absf(delta.r), maxf(absf(delta.g), absf(delta.b))) <= .019:
					required.erase(target)
					break
	_check(required.is_empty(), "%s missing national colours %s" % [key, required])

func _check_gallery_controls() -> void:
	var scene: PackedScene = load("res://showcase/archive_gallery/viewer.tscn") as PackedScene
	var gallery: Node3D = scene.instantiate() as Node3D
	root.add_child(gallery)
	await process_frame
	_check(current_count==162 and gallery.picker.item_count==current_count, "Incorrect public selection")
	for entry: Dictionary in gallery.catalog:
		_check(not entry.has("superseded_by"),"Retired entry in selector")
	var model: Node3D = gallery.model
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_C
	gallery._unhandled_key_input(key)
	_check(gallery.model == model and not gallery.caption.text.contains("原版"), "Gallery must not offer a finish switch")
	var current_view: int = gallery.view
	key.keycode = KEY_V
	gallery._unhandled_key_input(key)
	_check(gallery.view != current_view, "Camera angle switch stopped working")
	key.keycode = KEY_PAGEDOWN
	gallery._unhandled_key_input(key)
	_check(gallery.selected == 1, "Model selection shortcut stopped working")
	gallery.free()

func _check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)
