extends SceneTree
## Run from a fresh, imported Godot project containing only the exported GLBs.
## Pass the expected number of models after -- to catch missing exports.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or int(args[0])<1:
		printerr("Expected a positive model count")
		quit(2)
		return
	var models := 0
	var surfaces := 0
	var invalid := 0
	for file: String in DirAccess.get_files_at("res://"):
		if not file.ends_with(".glb"): continue
		var scene := load("res://"+file) as PackedScene
		if scene==null:
			printerr("Cannot import ",file)
			invalid+=1
			continue
		var art := scene.instantiate()
		var before := surfaces
		for mesh: MeshInstance3D in art.find_children("*","MeshInstance3D",true,false):
			for i: int in mesh.mesh.get_surface_count():
				var finish := mesh.get_active_material(i) as BaseMaterial3D
				if not finish or not finish.albedo_texture or finish.albedo_texture.get_size()!=Vector2(32.,32.):
					printerr("Missing palette in ",file," ",mesh.name," ",i)
					invalid+=1
				surfaces+=1
		art.free()
		if surfaces==before:
			printerr("Empty import ",file)
			invalid+=1
		models+=1
		print("IMPORTED ",file," surfaces=",surfaces-before)
	print("PALETTE_IMPORT models=",models," surfaces=",surfaces," errors=",invalid)
	quit(0 if models==int(args[0]) and invalid==0 else 1)
