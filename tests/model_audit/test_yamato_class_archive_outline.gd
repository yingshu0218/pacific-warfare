extends SceneTree
## Gallery-only hull parity and routing; no gameplay checks or changes.
const MUSASHI := preload("res://scenes/ships/jp_musashi_1944/musashi_visual.tscn")
const YAMATO_ART := preload("res://scenes/ships/yamato_class_archive/yamato_gallery_1944.tscn")
const YAMATO_BASE := preload("res://scenes/ships/yamato_1944_04.tscn")

var errors: int = 0
var checks: int = 0

func _initialize() -> void: call_deferred("_run")

func _run() -> void:
	var musashi := MUSASHI.instantiate()
	var yamato := YAMATO_ART.instantiate()
	var base := YAMATO_BASE.instantiate()
	var models: Array[Node] = [musashi,yamato,base]
	for model: Node in models:
		root.add_child(model)
	await process_frame
	_check(yamato.use_archive_sister_shell and not base.use_archive_sister_shell, "Gallery opt-in only")
	_check(base.find_child("Hull",true,false)!=null and base.find_child("SharedArchiveHull",true,false)==null,
		"Original runtime ship still has original visual shell")
	_check(yamato.find_child("HullShell",true,false)==null and yamato.find_child("SharedArchiveHull",true,false)!=null,
		"Do not show doubled gallery shell")
	_check(yamato.find_child("Bridge",true,false)!=null and musashi.find_child("Tall armored bridge and observation galleries",true,false)!=null,
		"Do not replace the separate 1944 tower treatments")
	var shared_deck_end: float = musashi._half_length() * 0.52
	for part_name: String in ["Hull plating","Continuous weather deck"]:
		var one := musashi.find_child(part_name,true,false) as MeshInstance3D
		var two := yamato.find_child(part_name,true,false) as MeshInstance3D
		_check(one!=null and two!=null,"Both have actual "+part_name)
		if one==null or two==null: continue
		var m: PackedVector3Array = one.mesh.get_faces()
		var y: PackedVector3Array = two.mesh.get_faces()
		_check(not m.is_empty() and m.size()==y.size(),"Equal "+part_name+" sampling")
		var run_is_shared: bool = m.size() == y.size()
		for i: int in range(mini(m.size(), y.size())):
			# Musashi's bow and lowered aft weather deck are distinct exterior passes.
			if y[i].z < -71.0:
				continue
			var actual: Vector3 = one.global_transform * m[i]
			var reference: Vector3 = two.global_transform * y[i]
			var shares_plan: bool = is_equal_approx(actual.x, reference.x) and is_equal_approx(actual.z, reference.z)
			var shares_middle: bool = y[i].z > shared_deck_end or is_equal_approx(actual.y, reference.y)
			if not shares_plan or not shares_middle:
				run_is_shared = false
				break
		_check(run_is_shared,"Shared "+part_name+" plan and unchanged midbody elevations")
	var gallery_hull := yamato.find_child("Hull",true,false)
	_check(gallery_hull!=null and _legacy_submerged_vertices(gallery_hull)==0,
		"No disconnected submerged legacy props in the gallery sister shell")
	var legacy_hull := base.find_child("Hull",true,false)
	_check(legacy_hull!=null and _legacy_submerged_vertices(legacy_hull)>0,
		"Gallery cleanup must leave the baseline exterior undisturbed")
	var fore_a := yamato.find_child("Station_main_01",true,false) as Node3D
	var fore_b := yamato.find_child("Station_main_02",true,false) as Node3D
	var prior := base.find_child("Station_main_01",true,false) as Node3D
	var m_fore_a := musashi.find_child("Main01",true,false) as Node3D
	var m_fore_b := musashi.find_child("Main02",true,false) as Node3D
	_check(fore_a!=null and fore_b!=null and prior!=null and m_fore_a!=null and m_fore_b!=null,
		"Forward gallery markers exist on both sisters")
	if fore_a!=null and fore_b!=null and prior!=null and m_fore_a!=null and m_fore_b!=null:
		_check(fore_a.global_position.z > prior.global_position.z+4., "More open forecastle on the Yamato gallery revision")
		_check(absf(m_fore_a.global_position.z + 51.05) < 0.001 and
			absf(m_fore_b.global_position.z + 30.2) < 0.001,
			"Musashi's individually referenced stations are not copied from Yamato")
		_check(fore_b.global_position.z-fore_a.global_position.z>17., "Read both display housings separately from overhead")
	for sister: Node3D in [yamato,musashi]:
		_check(sister.find_child("Inset steel forecastle finish",true,false)!=null,"Show steel / wood boundary at the bow")
	var yard: Node = yamato.find_child("SharedArchiveHull",true,false)
	if yard != null:
		for z: float in [-66.,-45.,0.,54.]:
			_check(is_equal_approx(yard._beam_at(z),musashi._beam_at(z)) and
				is_equal_approx(yard._deck_height(z),musashi._deck_height(z)),"Shared midbody outline")
		for z: float in [95.,129.]:
			_check(is_equal_approx(yard._beam_at(z),musashi._beam_at(z)),
				"Musashi's aft deck revision retains the shared plan breadth")
		_check(musashi._deck_height(95.) < musashi._deck_height(54.),
			"Musashi retains the lower aft working deck")
		_check(absf(musashi._deck_height(95.) - musashi._deck_height(115.)) <
			absf(yard._deck_height(95.) - yard._deck_height(115.)),
			"Musashi's aft working deck has the reviewed flatter run")
		_check(is_equal_approx(yard._half_length(),musashi._half_length()) and
			is_equal_approx(yard._draft(),musashi._draft()),"Class dimensions stay shared")
		_check(musashi._beam_at(-126.) > yard._beam_at(-126.) and
			musashi._deck_height(-120.) > yard._deck_height(-120.),"Local Musashi bow refinement is retained")
	_check(base.mount_sockets().size()==yamato.mount_sockets().size(),"Retain all of Yamato's individual display stations")
	for id: String in ["main_01","main_02","main_03"]:
		var existing := base.find_child("Foundation_"+id,true,false) as Node3D
		var revised := yamato.find_child("Foundation_"+id,true,false) as Node3D
		_check(existing!=null and revised!=null,"Original and revised gallery main seats exist")
		if existing!=null and revised!=null:
			_check(is_equal_approx(existing.get_node("weapon_seat").position.y,revised.get_node("weapon_seat").position.y),
				"Each gallery contact stays seated against the new deck: "+id)
	_check(musashi.get_node("ArchiveGunPivots").get_child_count()==29,"Retain Musashi's separate display stations")
	for model: Node in models:
		model.free()
	print("YAMATO_CLASS_GALLERY checks=",checks," failures=",errors)
	quit(1 if errors else 0)

func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:
		errors+=1
		push_error(label)


func _legacy_submerged_vertices(hull: Node) -> int:
	var count: int = 0
	for child: Node in hull.get_children():
		var part := child as MeshInstance3D
		if part==null or part.mesh==null: continue
		for point: Vector3 in part.mesh.get_faces():
			if (part.transform*point).y < -0.8:
				count += 1
	return count
