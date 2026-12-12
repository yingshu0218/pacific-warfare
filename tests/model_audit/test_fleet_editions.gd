extends SceneTree
const PALETTE := preload("res://scripts/presentation/models/national_paint.gd")
## Independently check the chosen model editions. These are geometry and
## inventory checks, not a claim that the historical reconstruction is exact.
const DATA := preload("res://showcase/static_fleet/fleet_catalog.gd")
const LEDGER := "res://docs/references/fleet/exterior-review.json"
const LIMITS := {"us":54,"jp":51,"de":24}
const TOTAL := 129
# Guard against a catalogue rebuild silently restoring earlier source dates.
const EXPECTED_PERIODS := {
	"us01":"1945-05-20", "us03":"1945-03", "us04":"1942-05-26", "us06":"1945-03-02",
	"us07":"1944-05", "us08":"1944-08", "us11":"1944-07", "us12":"1944-04",
	"us13":"1945-05-15", "us15":"1942-05-26", "us16":"1942-06", "us17":"1942-05",
	"us18":"1942-08", "us21":"1944-10", "us22":"1944", "us23":"1942",
	"jp03":"1945-04", "jp04":"1941", "jp05":"1944-10", "jp07":"1944-10",
	"jp08":"1938-10", "jp10":"1942-06", "jp12":"1942", "jp16":"1939", "jp17":"1944-09",
	"jp30":"1941-04-20", "jp48":"1938-07", "jp49":"1940-10",
	"de13":"1940-04-09", "de14":"1939-09", "de15":"1942-02", "de16":"1942-06-11",
	"de17":"1940-04-08", "de18":"1941 年夏末", "de19":"1940-04 · 卑尔根",
	"de20":"1940-04 · 改装后", "de21":"1939 年", "de22":"1937 年",
	"de23":"1945-09-12 · 移交后", "de24":"1934 年",
}
var failed := 0
var checks := 0
var signatures := {}
var studies := 0
var deck_cranes := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FLEET_PROBLEM ",why)

func _run() -> void:
	var selected := {}
	var files := {}
	var hulls := {}
	var country_counts := {"us":0,"jp":0,"de":0}
	var records: Array = JSON.parse_string(FileAccess.get_file_as_string(LEDGER))
	for entry: Dictionary in DATA.ships():
		var key: String = entry.get("fleet_key","")
		check(not key.is_empty(),str(entry.id)+" unplanned ship in archive")
		# Labels include hull numbers so that successive namesakes remain distinct.
		var hull := str(entry.label).split(" · ")[0].strip_edges()
		check(not hulls.has(hull),hull+" repeated in the archive")
		hulls[hull] = key
		if EXPECTED_PERIODS.has(key):
			check(str(entry.date).trim_prefix("约 ").begins_with(EXPECTED_PERIODS[key]),key+" obsolete period")
		check(not selected.has(key) and not files.has(entry.scene),key+" duplicate exhibit")
		check(key.left(2)==entry.display_country and entry.display_type!="other",key+" classification")
		selected[key]=entry
		files[entry.scene]=key
	check(records.size()==TOTAL and selected.size()==TOTAL,"Catalogue entries and review notes")
	var subset: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/visual_catalogs/us_expansion.json"))
	for entry: Dictionary in subset:
		if entry.kind=="ship":
			check(selected.get(entry.get("fleet_key",""))!=null and selected[entry.fleet_key].scene==entry.scene and selected[entry.fleet_key].date==entry.date,entry.id+" US gallery edition drift")
	var seen := {}
	for record: Dictionary in records:
		var key: String = record.fleet_key
		check(selected.has(key) and not seen.has(key),key+" missing or repeated key")
		if not selected.has(key): continue
		seen[key]=true
		var item: Dictionary = selected[key]
		check(record.asset_id==item.id and record.scene_period==item.date,key+" edition drift")
		check(record.evidence in ["A","B","C","D"] and not record.review.is_empty(),key+" evidence boundary")
		if key in ["us23","jp10","jp30","jp48","jp49","de20"]:
			check(record.evidence in ["A","B"] and record.get("rechecked",false),key+" dated evidence lost")
		check(not record.sources.is_empty() and record.chronology.begins_with("https://"),key+" sources")
		for source: Dictionary in record.sources:
			check(source.url.begins_with("https://") and not source.title.is_empty(),key+" source link")
		country_counts[item.display_country] += 1
		var scene := load(item.scene) as PackedScene
		check(scene!=null,key+" missing resource")
		if scene==null: continue
		var exhibit := scene.instantiate() as Node3D
		exhibit.process_mode=Node.PROCESS_MODE_DISABLED
		root.add_child(exhibit)
		await process_frame
		check(exhibit.find_children("*","MeshInstance3D",true,false).size()>4,key+" empty geometry")
		if str(item.scene).contains("/fleet_studies/models/"):
			studies += 1
			_check_study(exhibit,item)
		elif key.begins_with("de"):
			check(exhibit.has_node("HistoricTrim/Weather deck/Boot stripe and capping"),key+" missing trim")
		exhibit.free()
	for prefix: String in LIMITS:
		check(country_counts[prefix]==LIMITS[prefix],prefix+" incomplete")
		for i: int in range(1,LIMITS[prefix]+1):
			var key := "%s%02d"%[prefix,i]
			check(seen.has(key),key+" unrepresented")
	var gallery := (load("res://showcase/static_fleet/editions.tscn") as PackedScene).instantiate()
	root.add_child(gallery)
	await process_frame
	check(gallery.picker.item_count==TOTAL,"Selection must contain one exhibit per ship")
	check(gallery.catalog[0].fleet_key=="us01" and gallery.catalog[54].fleet_key=="jp01" and gallery.catalog[105].fleet_key=="de01","Gallery ordering")
	check(gallery.catalog.back().fleet_key=="de24","The German extension must follow the original list")
	for i: int in [34,70,111,116,117,122,128]:
		check(gallery.select_model(i),"Cannot select model "+str(i))
		await process_frame
		check(gallery.caption.text.contains(gallery.catalog[i].date),"Wrong gallery period")
		check(gallery.model.process_mode==Node.PROCESS_MODE_DISABLED,"Gallery should be static")
	gallery.free()
	check(deck_cranes==12,"Expected twelve carrier deck cranes")
	print("FLEET_EDITIONS checks=",checks," keys=",seen.size()," studies=",studies," deck_cranes=",deck_cranes," counts=",country_counts," errors=",failed)
	quit(1 if failed>0 else 0)

func _check_study(model: Node3D, item: Dictionary) -> void:
	var key: String = item.fleet_key
	var main := model.get_node_or_null("Hull/ContinuousHull") as MeshInstance3D
	check(main!=null,key+" missing shell")
	if main==null: return
	var scheme: Dictionary = PALETTE.BY_COUNTRY[key.left(2)]
	check(model.shell==scheme.hull and model.steel==scheme.steel and model.deck==scheme.deck,key+" paint")
	for field: String in ["finish","pattern","livery","fields","deck_scheme","paint_fields","port_fields","mottled_hull"]:
		check(not model.design.has(field),key+" unexpected livery override "+field)
	var box := main.get_aabb()
	check(absf(box.size.z-float(item.expected_length_m))<.003,key+" length")
	check(absf(box.size.x-float(model.design.beam))<.003,key+" beam")
	check(box.end.y>1. and box.position.y< -1.,key+" waterline")
	check(model.find_children("*","CollisionObject3D",true,false).is_empty(),key+" interactive display")
	check(model.has_node("FlightDeck") if item.display_type=="carrier" else model.has_node("Superstructure/Bridge"),key+" upper silhouette")
	match key:
		"us23":
			check(not model.has_node("Hull/Broken colour fields") and model.has_node("Hull/Painted bow number"),"Sims hull and number")
		"jp10":
			var cowl := model.get_node_or_null("Island/Curved funnel") as MeshInstance3D
			check(cowl!=null and cowl.get_aabb().size.z>12. and cowl.get_aabb().position.x>0.,"Kaga starboard profile")
		"jp30":
			check(model.design.pagoda_offsets.size()==model.design.tiers,"Incomplete Fusō tower")
		"jp48":
			check(model.design.get("fore_funnel_bands",false),"Shigure funnel bands missing")
		"jp49":
			check(absf(box.size.z-118.)<.003 and absf(box.size.x-10.386)<.003,"Kasumi overall dimensions")
			check(absf(_waterline_length(main.mesh.get_faces())-115.)<.003,"Kasumi waterline")
		"de20":
			var funnels: Array = model.design.funnels
			check(funnels[0][3]>funnels[1][3] and absf(box.size.x-16.6)<.003,"Karlsruhe refit profile")
	if item.display_type=="carrier" and model.design.family in ["essex","york","lexington","wasp"]:
		_deck_crane(model,key)
	if key.begins_with("de"):
		for path: String in ["Shell finish/Seams and waterline","Superstructure/Funnels",
				"Superstructure/Signal yards","DeckDetails/Boat decks and davits"]:
			check(model.has_node(path),key+" missing "+path)
		check(not model.has_node("Shell finish/Oslofjord paint"),key+" unexpected camouflage")
		var paint := {"de22":"White numerals","de24":"Ship initials"}
		if paint.has(key):
			check(model.has_node("Shell finish/"+paint[key]),key+" missing identifying paint")
	var fingerprint := HashingContext.new()
	fingerprint.start(HashingContext.HASH_SHA256)
	for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var arrays := mesh.mesh.surface_get_arrays(0)
		var pts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ns: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		check(pts.size()>0 and pts.size()%3==0 and pts.size()==ns.size(),key+" invalid geometry "+str(mesh.name))
		var valid := true
		for i: int in pts.size():
			if not pts[i].is_finite() or not ns[i].is_normalized():
				valid=false
				break
		check(valid,key+" invalid vertex or normal "+str(mesh.name))
		fingerprint.update(pts.to_byte_array())
		if mesh==main: _shell(pts,key)
	var digest := fingerprint.finish().hex_encode()
	check(not signatures.has(digest),key+" duplicate geometry "+str(signatures.get(digest,"")))
	signatures[digest]=key

func _deck_crane(model: Node3D,key: String) -> void:
	var crane := model.get_node_or_null("Island/Deck crane") as MeshInstance3D
	var deck := model.get_node_or_null("FlightDeck/Cambered apron") as MeshInstance3D
	check(crane!=null and deck!=null,key+" missing deck or crane")
	if not crane or not deck: return
	deck_cranes+=1
	# All perimeter vertices at the foot must be inside the actual deck slab.
	# This tests the translated deck mesh, including ships with a lateral offset.
	var faces := deck.global_transform*deck.mesh.get_faces()
	var floor_y := crane.get_aabb().position.y
	var foot := {}
	for point: Vector3 in crane.mesh.get_faces():
		if is_equal_approx(point.y,floor_y): foot[crane.global_transform*point]=true
	check(foot.size()>=16,key+" incomplete crane foot")
	for point: Vector3 in foot:
		var contact := false
		for i: int in range(0,faces.size(),3):
			var normal := (faces[i+2]-faces[i]).cross(faces[i+1]-faces[i]).normalized()
			if normal.y<.99: continue
			if Geometry3D.segment_intersects_triangle(point,point+Vector3.UP*.3,faces[i],faces[i+1],faces[i+2])!=null:
				contact=true
				break
		check(contact,key+" unsupported deck crane at "+str(point))

func _waterline_length(pts: PackedVector3Array) -> float:
	var bow := INF
	var stern := -INF
	for i: int in range(0,pts.size(),3):
		for j: int in 3:
			var a := pts[i+j]
			var b := pts[i+(j+1)%3]
			if (a.y<0.)==(b.y<0.): continue
			var z := lerpf(a.z,b.z,inverse_lerp(a.y,b.y,0.))
			bow = minf(bow,z)
			stern = maxf(stern,z)
	return stern-bow

func _shell(pts: PackedVector3Array, key: String) -> void:
	# Use vertex positions as keys. The mesh deliberately splits colour seams.
	var ids := {}
	var incidents := {}
	var orientation := {}
	for i: int in range(0,pts.size(),3):
		for j: int in range(3):
			var p := pts[i+j]
			var q := pts[i+(j+1)%3]
			if not ids.has(p): ids[p]=ids.size()
			if not ids.has(q): ids[q]=ids.size()
			var a: int = ids[p]
			var b: int = ids[q]
			var edge := Vector2i(mini(a,b),maxi(a,b))
			incidents[edge]=int(incidents.get(edge,0))+1
			orientation[edge]=int(orientation.get(edge,0))+(1 if a<b else -1)
	var open := 0
	var flipped := 0
	for edge: Vector2i in incidents:
		if incidents[edge]!=2: open+=1
		if orientation[edge]!=0: flipped+=1
	check(open==0,key+" open or non-manifold shell edges "+str(open))
	check(flipped==0,key+" inconsistent winding "+str(flipped))
