extends SceneTree
## Art-only destruction reel. Authored visual cues; no battle, projectiles or hit model.
const MODEL: PackedScene = preload("res://assets/naval/models/us_iowa_1944/scenes/iowa_bb61.tscn")
const FPS: int = 24
const OUT: String = "res://.local/iowa-damage"
var ship: IowaShip
var camera: Camera3D
var world: CloudSeaEnvironment
var fx: CombatEffects
var modules: Array[Dictionary] = []
var stroke: Shader
var observed: int = 0
var outcomes: Array[Dictionary] = []
var is_check: bool = false
var untouched: Dictionary = {}

func _initialize() -> void:
	root.size = Vector2i(1152,720)
	call_deferred("_run")

func _run() -> void:
	is_check = OS.get_cmdline_user_args().has("check")
	if not is_check:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT+"/frames"))
	world = CloudSeaEnvironment.new()
	world.use_external_cloud_layer = true
	root.add_child(world)
	var sun: DirectionalLight3D = world.get_node("Sun")
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-31,37,0)
	ship = MODEL.instantiate() as IowaShip
	ship.viewer_motion_enabled = false
	root.add_child(ship)
	fx = CombatEffects.new()
	fx.sound_enabled = false
	root.add_child(fx)
	camera = Camera3D.new()
	camera.near = .4
	camera.fov = 42.
	camera.far = 52000.
	root.add_child(camera)
	camera.make_current()
	await process_frame
	_define_parts()
	if modules.size()!=9: push_error("Incomplete damage preview catalog");quit(2);return
	for row: Dictionary in modules:
		if (row.node as Node3D) == null:
			push_error("Missing module: "+str(row.id)); quit(2); return
	var hull: MeshInstance3D = ship.hull_root.find_children("*","MeshInstance3D",true,false)[0]
	var healthy_hull: Mesh = hull.mesh
	for row: Dictionary in modules:
		for part: MeshInstance3D in (row.node as Node3D).find_children("*","MeshInstance3D",true,false):
			untouched[part]=part.mesh
	var steps: int = 25*FPS
	for i: int in steps:
		var t: float = float(i)/FPS
		_pose(t)
		if i>0: fx.advance(1./FPS)
		_preset_effects(i)
		_camera(t)
		world.advance(t)
		world.update_observer(camera.position)
		var save: bool = not is_check and (not OS.get_cmdline_user_args().has("sample") or i in [70,120,202,276,345,417,490,570])
		if save:
			await process_frame
			await RenderingServer.frame_post_draw
			var im: Image = root.get_texture().get_image()
			if im.save_jpg("%s/frames/%04d.jpg"%[ProjectSettings.globalize_path(OUT),i],.92)!=OK:
				quit(3);return
	if hull.mesh != healthy_hull or observed != modules.size():
		push_error("Hull or module isolation validation failed");quit(4);return
	for row: Dictionary in modules:
		for edit: Dictionary in row.edits:
			if (edit.part as MeshInstance3D).mesh != edit.damaged:
				push_error("Invalid final module mesh: "+str(row.id));quit(5);return
	for part: MeshInstance3D in untouched:
		if part.mesh != untouched[part]:
			push_error("Unedited sibling mesh changed");quit(6);return
	if not is_check:
		var manifest: FileAccess = FileAccess.open(OUT+"/outcomes.json",FileAccess.WRITE)
		manifest.store_string(JSON.stringify(outcomes,"  "))
	print("Iowa damage reel: ",observed," unique modules verified; intact hull and unedited sibling meshes preserved")
	quit()

func _define_parts() -> void:
	var first: IowaWeaponMount = ship.mount_index["main_01"]
	var secondary: IowaWeaponMount = ship.mount_index["secondary_03_port"]
	var aa: IowaWeaponMount = ship.mount_index["oerlikon_01"]
	var stack: Node3D = ship.funnel_root.get_node("ForwardFunnel")
	var mast: Node3D = ship.mast_root.get_node("ForwardRadarMast")
	var crane: Node3D = _equipment("AircraftCranes","aircraft_crane_stern")
	var catapult: Node3D = _equipment("AircraftCatapults","aircraft_catapult_starboard")
	_add("main",first.housing_root, first.global_position+Vector3(-3,4,-1),6.0,Vector3(1.8,-2.8,.3),4.7)
	_add("secondary",secondary.housing_root,secondary.global_position+Vector3(-1,1.8,.5),3.4,Vector3(1.2,-1.9,1.),7.7)
	_add("aa",aa.housing_root,aa.global_position+Vector3(0,1.,0),2.1,Vector3(1.25,-1.35,.5),8.9)
	_add("bridge",ship.bridge_root,Vector3(-2.8,20.,-12.),7.5,Vector3(2.6,-2.2,2.1),10.7)
	_add("mast",mast,Vector3(0,39.7,-3.1),8.,Vector3(6.,-2.1,1.3),11.6)
	_add("funnel",stack,Vector3(-1.,24.,6.),7.3,Vector3(1.9,-4.4,-2.4),13.8)
	_add("aft",ship.aft_tower_root,Vector3(-1.,21.1,48.3),6.1,Vector3(3.2,-2.5,-1.),16.8)
	_add("crane",crane,crane.global_position+Vector3(-.6,7.3,1.),9.5,Vector3(-4.8,-4.8,-1.9),19.7)
	_add("catapult",catapult,catapult.global_position+Vector3(.6,2.3,-.4),7.8,Vector3(2.3,-2.8,2.4),20.6)

func _equipment(path: String, id: String) -> Node3D:
	for child: Node in ship.equipment_root.get_node(path).get_children():
		if child.get_meta("station_id","") == id: return child as Node3D
	return null

func _add(id: String, node: Node3D, center: Vector3, radius: float, offset: Vector3, t: float) -> void:
	modules.append({"id":id,"node":node,"center":center,"radius":radius,"offset":offset,"time":t,"edits":[],"done":false})

func _pose(t: float) -> void:
	# Play different editorial motions on unchanged mounts; frozen mount transform preserves the selected pose.
	for id: String in ["main_01","main_02","main_03","secondary_03_port","secondary_04_port","oerlikon_01"]:
		var mount: IowaWeaponMount = ship.mount_index[id]
		var stop: float = 4.7 if id=="main_01" else 7.7 if id=="secondary_03_port" else 8.9 if id=="oerlikon_01" else t
		var at: float = minf(t,stop)
		mount.train_axis.rotation.y = mount.base_heading+.14*sin(at*.88+float(id.hash()%9))-.22
		for gun: Node3D in mount.elevation_axes: gun.rotation.x = .08+.06*sin(at*.87)

func _preset_effects(i: int) -> void:
	if i in [16,25,36,44,57,62,78,89,327,465,541,555,567]:
		var side: float = -1. if i%3!=0 else 1.
		var trail_z: float = -150.+float(posmod(i*43,310))
		var splash: Vector3 = Vector3((34.+float(i%15))*side,0,trail_z)
		_fx_seed(i)
		fx._splash(splash,10. if i%2==0 else 7.)
	for row: Dictionary in modules:
		var onset: int = roundi(float(row.time)*FPS)
		if i==onset:
			_fx_seed(i)
			var mark: Vector3 = row.center
			_damage(row)
			fx._contact_blast(mark,"ship",clampf(float(row.radius)*.73,2.6,6.6),Vector3.LEFT)
		if i>onset+22 and i<onset+175 and (i-onset)%17==0:
			_fx_seed(i)
			var shift: Vector3 = Vector3(-.25,1.,1.2+sin(i)*1.5)
			fx._emit("smoke",row.center+shift,Vector3.UP*2.0,float(row.radius)*.38,4.3)

func _fx_seed(i: int) -> void:
	fx.emission_time_s=fx.elapsed_s
	fx.emission_seed=fposmod(float(i)*.773,1.)
	fx.component_index=0

func _damage(row: Dictionary) -> void:
	if row.done: return
	var count: int = 0
	var transform_before: Transform3D = (row.node as Node3D).transform
	var mark: Vector3 = row.center
	for child: Node in (row.node as Node3D).find_children("*","MeshInstance3D",true,false):
		var part: MeshInstance3D = child
		if part.mesh == null: continue
		var m: ArrayMesh = ArrayMesh.new()
		var t: Transform3D = part.global_transform
		var inv: Transform3D = t.affine_inverse()
		var affected: bool = false
		for index: int in part.mesh.get_surface_count():
			var arrays: Array = part.mesh.surface_get_arrays(index)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for v: int in vertices.size():
				var p: Vector3 = t*vertices[v]
				var d: float = p.distance_to(mark)/float(row.radius)
				if d>1.32: continue
				var strength: float = 1.-smoothstep(.13,1.32,d)
				var r: float = sin(p.x*1.57+p.y*2.26+p.z*1.66)*.27
				p+=(row.offset as Vector3)*strength*(1.+r)
				vertices[v]=inv*p
				affected=true
			arrays[Mesh.ARRAY_VERTEX] = vertices
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			m.surface_set_material(index,part.mesh.surface_get_material(index))
		if not affected: continue
		row.edits.append({"part":part,"original":part.mesh,"damaged":m})
		untouched.erase(part)
		part.mesh=m
		if not is_check: part.material_overlay=_marked_material(mark,float(row.radius))
		count+=1
	if count==0 or (row.node as Node3D).transform!=transform_before:
		push_error("No independently damaged surface for "+str(row.id));return
	row.done=true
	observed+=1
	outcomes.append({"part":row.id,"surfaces":count,"time":row.time})

func _marked_material(at: Vector3, radius: float) -> ShaderMaterial:
	if stroke==null:
		stroke=Shader.new()
		stroke.code="""shader_type spatial;
render_mode unshaded, depth_draw_never, cull_back;
uniform vec3 source;
uniform float extent;
varying vec3 contact;
void vertex(){contact=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec3 q=(contact-source)/extent;
 float speck=sin(q.x*45.0+q.y*22.0)*sin(q.z*45.0-q.y*31.0);
 float r=length(q)+speck*.115;
 float charred=(1.0-smoothstep(.25,1.2,r));
 ALBEDO=mix(vec3(.19,.13,.09),vec3(.055,.061,.063),smoothstep(.2,.8,charred));
 ALPHA=charred*.92;
}"""
	var mat: ShaderMaterial=ShaderMaterial.new()
	mat.shader=stroke
	mat.set_shader_parameter("source",at)
	mat.set_shader_parameter("extent",radius)
	return mat

func _camera(t: float) -> void:
	var target: Vector3 = Vector3(0,13,-4)
	var arm: Vector3 = Vector3(-255,112,-83)
	var nod: float = sin(t*.44)
	if t>=4. and t<22.:
		var sub: int = mini(5,int((t-4.)/3.))
		var index: int = [0,1,3,5,6,7][sub]
		target=modules[index].center
		match sub:
			0: arm=Vector3(-38,18,-14)
			1:
				arm=Vector3(-27,16,-15)
				if t>=8.55:
					target=modules[2].center
					arm=Vector3(-14,10,-9)
			2: target+=Vector3(1.,7.,2.);arm=Vector3(-55,18,-12)
			3: arm=Vector3(-34,14,-12)
			4: arm=Vector3(-33,13,-7)
			5: target=Vector3(0,13,103);arm=Vector3(-52,35,23)
	elif t>=22.:
		arm=Vector3(-253,139,111)
	camera.position=target+arm+Vector3(0,nod,nod*2.)
	camera.look_at(target,Vector3.UP)
