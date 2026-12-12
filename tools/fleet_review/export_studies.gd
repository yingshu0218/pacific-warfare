extends SceneTree
## Export only static vertex-painted studies. Exported files contain visible
## exterior geometry and materials, with no scripts, motion or physics.
const CATALOG := preload("res://showcase/static_fleet/fleet_catalog.gd")

func _initialize() -> void:
	call_deferred("_export")

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	# Keep vertex-colour exports available to existing tooling. For a pack
	# intended to be opened in Godot, bake flat ship colours like aircraft.
	var palette := args.has("--palette")
	if palette: args.remove_at(args.find("--palette"))
	if args.is_empty():
		printerr("Supply an output directory, optionally followed by --palette and fleet or DE-A keys.")
		quit(2)
		return
	var folder := ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	var total := 0
	var items: Array = CATALOG.ships()
	# Keep the original default export ship-only.
	if args.size()>1:
		for item: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(CATALOG.CATALOG)):
			if item.scene.begins_with("res://aircraft/de_archive/") and item.has("air_key"):
				items.append(item)
	for entry: Dictionary in items:
		var key: String = entry.get("air_key",entry.get("fleet_key",""))
		if not entry.scene.contains("/fleet_studies/models/") and not key.begins_with("DE-A"): continue
		if args.size()>1 and not args.has(key): continue
		var scene := (load(entry.scene) as PackedScene).instantiate() as Node3D
		scene.process_mode = Node.PROCESS_MODE_DISABLED
		root.add_child(scene)
		await process_frame
		await process_frame
		var path := folder.path_join(key+"-"+entry.id.trim_suffix("_study")+".glb")
		var result := _write_study(scene,path,palette or key.begins_with("DE-A"))
		scene.free()
		if result!=OK:
			printerr("Could not export ",key," ",error_string(result))
			quit(1)
			return
		print("EXPORTED ",path)
		total += 1
	print("FLEET_GLB ",total)
	quit(0 if total>0 and (args.size()==1 or total==args.size()-1) else 1)

func _write_study(source: Node3D,path: String,bake_palette: bool=false) -> Error:
	var art := Node3D.new()
	art.name = source.name
	var atlas := Image.create_empty(32,32,false,Image.FORMAT_RGBA8) if bake_palette else null
	var swatches: Dictionary = {}
	var finishes: Array[StandardMaterial3D] = []
	for part: MeshInstance3D in source.find_children("*","MeshInstance3D",true,false):
		if not part.is_visible_in_tree() or part.mesh==null: continue
		var copy := MeshInstance3D.new()
		copy.name = str(part.get_parent().name)+" - "+str(part.name)
		copy.transform = part.global_transform
		var mesh := ArrayMesh.new()
		for i: int in part.mesh.get_surface_count():
			var arrays := part.mesh.surface_get_arrays(i)
			var material := part.get_active_material(i) as StandardMaterial3D
			if bake_palette:
				if not _palette_uv(arrays,atlas,swatches):
					copy.free()
					art.free()
					return ERR_INVALID_DATA
			elif material.vertex_color_is_srgb and arrays[Mesh.ARRAY_COLOR]!=null:
				# glTF stores linear vertex colour, while the study palette uses sRGB.
				var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
				for j: int in colors.size():
					colors[j]=colors[j].srgb_to_linear()
				arrays[Mesh.ARRAY_COLOR]=colors
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			var finish := material.duplicate() as StandardMaterial3D
			finish.vertex_color_is_srgb=false
			if bake_palette: finishes.append(finish)
			mesh.surface_set_material(i,finish)
		copy.mesh=mesh
		art.add_child(copy,true)
	if bake_palette:
		var texture := ImageTexture.create_from_image(atlas)
		for finish: StandardMaterial3D in finishes:
			finish.vertex_color_use_as_albedo=false
			finish.albedo_texture=texture
			finish.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var result := doc.append_from_scene(art,state)
	if result==OK:
		result=doc.write_to_filesystem(state,path)
	art.free()
	return result

# Godot 4.7.2 can import a one-primitive GLB with the COLOR_0 data present
# but the material flag unset. Give each flat-colour triangle a texel centre
# in a shared sRGB palette so readers need no special material flags.
func _palette_uv(arrays: Array,atlas: Image,swatches: Dictionary) -> bool:
	var colors: PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var uv := PackedVector2Array()
	uv.resize(colors.size())
	if colors.is_empty() or colors.size()%3!=0 or arrays[Mesh.ARRAY_INDEX]!=null: return false
	for i: int in range(0,colors.size(),3):
		var c:=colors[i]
		if c!=colors[i+1] or c!=colors[i+2]: return false
		if not swatches.has(c):
			var index:=swatches.size()
			if index>=1024: return false
			var x:=index%32
			var y:=index>>5
			atlas.set_pixel(x,y,c)
			swatches[c]=Vector2(x+.5,y+.5)/32.
		uv[i]=swatches[c]
		uv[i+1]=uv[i]
		uv[i+2]=uv[i]
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_COLOR]=null
	return true
