class_name CombatEffects
extends Node3D

## Rendering-only bounded consumer. Caller supplies simulation-scaled elapsed time.
const GEOMETRY: Script = preload("res://scripts/presentation/effects/combat_effect_geometry.gd")
const SURFACE: Shader = preload("res://scripts/presentation/effects/effect_surface.gdshader")
const AUDIO_MIX: Script = preload("res://scripts/presentation/effects/observer_audio_mix.gd")
const AUDIO_CLIPS: Dictionary = {
	"main": preload("res://assets/audio/au03/naval_main.wav"),
	"secondary": preload("res://assets/audio/au03/naval_secondary.wav"),
	"aa": preload("res://assets/audio/au03/autocannon.wav"),
	"small": preload("res://assets/audio/au01/runtime/machinegun_event_shared_v01.wav"),
	"airburst": preload("res://assets/audio/au01/runtime/airburst_event_shared_v01.wav"),
	"water": preload("res://assets/audio/au01/runtime/impact_water_event_shared_v01.wav"),
	"metal": preload("res://assets/audio/au01/runtime/impact_metal_event_shared_v01.wav"),
	"land": preload("res://assets/audio/au01/runtime/impact_land_event_shared_v01.wav"),
	"plane": preload("res://assets/audio/au01/runtime/fighter_radial_power_cruise_shared_v01.wav"),
	"ship": preload("res://assets/audio/au01/runtime/ship_propulsion_run_shared_v01.wav"),
	"coast": preload("res://assets/audio/au01/runtime/ambient_coast_loop_shared_v01.ogg"),
	"wind": preload("res://assets/audio/au01/runtime/ambient_wind_loop_shared_v01.ogg"),
}
const AUDIO_TRIM: Dictionary = {"main":-6.,"secondary":-10.,"aa":-15.,"small":-17.,"airburst":-12.,"water":-12.,"metal":-10.,"land":-12.}
const EVENT_SMOKE: Array[String] = ["muzzle_smoke", "muzzle_wisp", "impact_smoke", "impact_dust", "burst", "self_destruct"]
const DIRECTIONAL_FLASH: Array[String] = ["muzzle_flash", "blast_flash"]
const SHELL_CALIBER_M: float = .075
# Visual affordances only, sized for compressed spectator footage.
const AIR_TRACER_TAIL_S: float = .033
const FIXED_TRACER_TAIL_S: float = .043
const FIXED_TRACER_FADE_S: float = .14
const FIXED_TRACER_MAX_RESIDUE: int = 12
const AIR_TRACER_WIDTH_PX: float = 3.8
const AIR_TRACER_MAX_WIDTH_M: float = 3.8
enum BudgetGroup { SHARED, MUZZLE, SHELL, TRACER }
const RESERVED_SHARE: Array[float] = [0., .18, .08, .12]
@export var effect_capacity: int = 144
@export var sound_capacity: int = 8
var smoke_wind_direction: Vector2 = CloudSeaEnvironment.WIND.normalized()
var effects_enabled: bool = true
var sound_enabled: bool = true:
	set(value):
		if value==sound_enabled: return
		sound_enabled=value
		if not value: _stop_audio()
		else: _update_ambient()
var audio_paused: bool = false
var audio_observer_position: Vector3 = Vector3.ZERO
var _audio_clock: float = 0.
var _audio_recent: Dictionary = {}
var _audio_requests: Dictionary = {}
var _ambient: Array[AudioStreamPlayer] = []
var _loop_slots: Array[String] = []
var _audio_step: float = 0.016
var audio_routes: Dictionary = {}
const LOOP_COUNT: int = 4
var generation: int = -1
var last_sequence: int = 0
var dropped_visuals: int = 0
var preempted_visuals: int = 0
var requested_by_kind: Dictionary = {}
var rejected_by_kind: Dictionary = {}
var evicted_by_kind: Dictionary = {}
var shown_events: int = 0
var peak_visible: int = 0
var slots: Array[Dictionary] = []
var active_tracer_residue: int = 0
var active_by_group: PackedInt32Array = PackedInt32Array([0,0,0,0])
var sounds: Array[AudioStreamPlayer3D] = []
var streams: Dictionary = {}
var meshes: Dictionary = {}
var unit_views: Dictionary = {}
var engine_sources: Array[AudioStreamPlayer3D] = []
var smoke_timer_s: float = 0.0
var elapsed_s: float = 0.0
var departed_units: Dictionary = {}
var sea_contacts: Dictionary = {}
var emitter_history: Dictionary = {}
var damage_anchors: Dictionary = {}
var unit_domains: Dictionary = {}
var emission_time_s: float = 0.0
var emission_seed: float = 0.0
var component_index: int = 0
var last_persistent_time_s: float = -INF

func _ready() -> void:
	_prepare()

func _prepare() -> void:
	if not meshes.is_empty(): return
	var parameters: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/showcase.json"))
	if parameters is Dictionary:
		for id: String in parameters.get("unit_profiles",{}):
			damage_anchors[id]=parameters.unit_profiles[id].get("damage_effects",{}).duplicate(true)
			var path: String = "res://data/units/"+id+".json"
			if FileAccess.file_exists(path):
				var definition: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
				if definition is Dictionary: unit_domains[id]=str(definition.get("domain",""))
	else:
		push_error("CombatEffects requires valid combat presentation profiles")
	meshes = GEOMETRY.meshes()
	streams = AUDIO_CLIPS.duplicate()
	var ui_chime: AudioStreamWAV = CombatAudioBank.synthesize("interface")
	streams["interface"] = ui_chime
	for key: String in ["plane","ship","coast","wind"]:
		var stream: AudioStream = streams[key].duplicate()
		if stream is AudioStreamWAV:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_end = maxi(1,roundi(stream.get_length()*stream.mix_rate))
		elif stream is AudioStreamOggVorbis:
			stream.loop = true
		streams[key] = stream

func consume(events: Array[BattleEvent], new_generation: int) -> void:
	_prepare()
	if generation != new_generation: clear(new_generation)
	# The simulation outbox is ordered by sequence. Age every effect against
	# the same clock, including when a late batch contains several ticks.
	var previous_time_s: float = elapsed_s
	for event: BattleEvent in events:
		if event.sequence > last_sequence:
			elapsed_s = maxf(elapsed_s,event.time_s)
	if elapsed_s > previous_time_s:
		var catch_up_s: float = elapsed_s-previous_time_s
		_update_slots(catch_up_s)
		smoke_timer_s -= catch_up_s
	for event: BattleEvent in events:
		if event.sequence <= last_sequence: continue
		last_sequence = event.sequence
		emission_time_s = event.time_s
		emission_seed = float(event.sequence)*.131
		component_index = 0
		_consume_event(event)
		shown_events += 1
	_flush_audio_requests()
	_update_peak()

func _consume_event(event: BattleEvent) -> void:
	match event.kind:
		"aircraft_exit", "ship_exit":
			departed_units[event.entity_id] = true
		"fired":
			_fired(event)
		"hit", "surface_impact", "airburst", "projectile_expired":
			_end_tracer(event)
			# An armed bomb sends both the ballistic terminal and the authoritative
			# detonation. BombingEffects consumes the latter once via this cursor.
			if event.data.get("release_mode") == "gravity_release" and bool(event.data.get("armed",false)):
				return
			_projectile_terminal(event)
		"disabled":
			# Persistent flames come from actual fire/DM state below.
			if event.data.get("phase", "") not in ["disabled", "sinking"] and bool(event.data.get("destroyed",true)):
				_emit("fire",event.position_m,Vector3.UP*2,5.,1.)
		"unit_impact":
			var size: float = clampf(float(event.data.get("size_m",10.))*.55,1,11)
			if event.data.surface == "sea":
				sea_contacts[event.entity_id] = true
				_splash(event.position_m,size)
			else:
				_emit("dust",event.position_m,Vector3(1,1,0),size,3.)
			_play(event.position_m,"water" if event.data.surface=="sea" else "land",0.)

func _fired(event: BattleEvent) -> void:
	var caliber: float = float(event.data.caliber_m)
	var ship_gun: bool = event.data.get("source_domain") == "ship"
	var main_shell: bool = caliber >= .3 or (ship_gun and event.data.get("mount_role") == "main")
	var point: Vector3 = event.position_m
	if caliber >= SHELL_CALIBER_M and event.data.get("source_domain") in ["ship", "ground"]:
		# The launch event reports the actual barrel tip and the world launch axis.
		# Round velocity also includes the ship velocity, so don't use it here.
		var axis: Vector3 = (event.data.get("muzzle_direction",Vector3.ZERO) as Vector3).normalized()
		var width: float = clampf(caliber*53.,4.,25.)
		var flash: Dictionary = _emit("muzzle_flash",point,axis*width*1.46,width,.105 if main_shell else .072)
		_set_axis(flash,axis)
		var scatter: float = (fposmod(emission_seed,1.)-.5)*.40
		var sideways: Vector3 = axis.cross(Vector3.UP)
		var smoke: Dictionary = _emit("muzzle_smoke",point,axis*width*1.25+sideways*width*scatter+Vector3.UP*(1.35 if main_shell else .89),width,7.5 if main_shell else 4.4,
			{"proportions":Vector3(1.+scatter*.6,1.-scatter*.45,1.), "profile":event.sequence%3, "muzzle_style":0 if main_shell else 2})
		if not smoke.is_empty(): smoke["muzzle_scale"] = 1. if main_shell else .55
		_set_axis(smoke,axis)
		if main_shell:
			# A second, slower lobe keeps the origin of each barrel's plume readable.
			var wake: Dictionary = _emit("muzzle_smoke",point,axis*width*.40-sideways*width*(.13+scatter)+Vector3.UP*1.96,width*.72,6.0,
				{"proportions":Vector3(1.73,.67,1.),"profile":(event.sequence+1)%3,"muzzle_style":1})
			_set_axis(wake,(axis+Vector3.UP*.25-sideways*scatter).normalized())
	else:
		_emit("flash",point,Vector3.ZERO,clampf(caliber*10,.12,4.),.065)
		# Small automatic deck pieces show a brief, separate wispy cloud;
		# do not add a billboard for every rapid event in a dense sequence.
		if ship_gun and event.data.get("mount_role")=="dedicated_aa" and event.sequence%3==1:
			var axis: Vector3=(event.data.get("muzzle_direction",Vector3.ZERO) as Vector3).normalized()
			var wisp: Dictionary=_emit("muzzle_wisp",point,axis*.78+Vector3.UP*.36,.72,1.02,{"muzzle_style":3,"profile":event.sequence%5})
			_set_axis(wisp,axis)
	# Main-shell marks and tracers follow the fired round's actual ballistic path.
	# The simulation already marks the tracer subset. A second event-sequence
	# filter can erase entire aircraft bursts; only retain it for non-airborne AA.
	var airborne: bool = event.data.get("source_domain") == "aircraft"
	var ground_aa: bool = not airborne and event.data.get("mount_role") == "dedicated_aa"
	var sparse_mark: bool = bool(event.data.tracer) and (not ground_aa or event.sequence % 3 == 1)
	var fixed_tracer: bool = airborne and event.data.get("mount_role") == "aircraft_fixed" and caliber < .03
	if main_shell or sparse_mark:
		var flight_life: float = float(event.data.get("lifetime_s",90.))
		var slot: Dictionary = _emit("shell" if main_shell else "tracer",point,event.data.velocity_mps,clampf(caliber*.7,.075,.32),flight_life)
		if not slot.is_empty():
			slot["projectile_id"] = event.data.projectile_id
			slot["gravity"] = float(event.data.gravity_mps2)
			if airborne and not main_shell:
				slot["air_tracer"] = true
				var material: ShaderMaterial = slot.material
				material.set_shader_parameter("air_tracer", true)
				material.set_shader_parameter("tint", Color(1.0, .60, .20, .96))
				if fixed_tracer:
					slot.fixed_tracer = true
					material.set_shader_parameter("fixed_tracer",true)
					material.set_shader_parameter("tint",Color(1.0,.51,.16,.99))
			_draw_slot(slot)
	_play(point,shot_audio_key(str(event.data.get("mount_role","")),caliber),0.)

static func shot_audio_key(role: String, caliber: float) -> String:
	if role=="main" or caliber>=.3: return "main"
	if role in ["secondary","dual_purpose"]: return "secondary"
	if role=="dedicated_aa" and caliber>=.02: return "aa"
	if caliber>=.075: return "secondary"
	return "small"

func _set_axis(slot: Dictionary, axis: Vector3) -> void:
	if slot.is_empty(): return
	slot["flash_axis"] = axis
	(slot.material as ShaderMaterial).set_shader_parameter("trail_axis",axis)
	if slot.kind=="muzzle_flash": _draw_slot(slot)

func _projectile_terminal(event: BattleEvent) -> void:
	var caliber: float = float(event.data.caliber_m)
	var point: Vector3 = event.position_m
	var surface: String = str(event.data.get("surface",""))
	match event.kind:
		"airburst":
			_airburst(point,caliber,str(event.data.get("reason","time_fuze")))
		"surface_impact", "hit":
			var normal: Vector3 = event.data.get("normal",Vector3.UP)
			_surface_contact(point,surface,caliber,normal,event.kind=="hit")
		_:
			return
	if event.kind=="airburst":
		_play(point,"airburst",-2.)
	else:
		_play(point,{"sea":"water","ship":"metal","aircraft":"metal","ground":"land","building":"land"}.get(surface,"metal"),-2.)

# Presentation bands consume existing event data; never affect damage or trajectory.
func _surface_contact(point: Vector3, surface: String, caliber: float, normal: Vector3, hit: bool) -> void:
	var size: float = clampf(caliber*26.,.48,12.)
	if surface == "sea":
		if caliber >= SHELL_CALIBER_M:
			_splash(point,clampf(caliber*25.,.7,13.))
		else:
			_water_contact(point,size,caliber>=.035)
		return
	if surface not in ["ship","aircraft","ground","building"]:
		_emit("spark" if hit else "dust",point,Vector3.UP,clampf(caliber*8.,.2,2.2),.18 if hit else 1.1)
		return
	if caliber >= SHELL_CALIBER_M:
		_contact_blast(point,surface,clampf(caliber*53.,4.,26.),normal)
		return
	var out: Vector3 = _surface_out(normal)
	var medium: bool = caliber >= .035
	if surface in ["ship","aircraft"]:
		_emit("blast_sparks",point,out*size*2.8,size*(2.9 if medium else 2.05),.34 if medium else .21,
			{"tint":Color(1.,.71,.30,1.),"proportions":Vector3(1.28,.82,1.)})
		_emit("dust",point+out*size*.28,out*size*.7,size*(1.4 if medium else .8),1.35 if medium else .65,
			{"tint":Color(.28,.32,.36,.83)})
	else:
		var masonry: bool = surface=="building"
		_emit("dust",point+out*size*.29,out*size*(1.25 if masonry else .66),size*(2.2 if medium else 1.35),
			1.55 if masonry else 1.25,{"tint":Color(.76,.76,.71,.92) if masonry else Color(.70,.48,.27,.94),
			"proportions":Vector3(.90,1.22,1.) if masonry else Vector3(1.62,.57,1.45)})
		if medium:
			_emit("dust",point+out*size*.36,out*size*1.55+Vector3.RIGHT*size*.45,size*.78,.82,
				{"tint":Color(.88,.83,.72,.84) if masonry else Color(.54,.36,.21,.85)})

static func _surface_out(normal: Vector3) -> Vector3:
	var n: Vector3 = normal.normalized() if normal.length_squared()>.0001 else Vector3.UP
	var out: Vector3 = n+Vector3.UP*.30
	return out.normalized()

func _water_contact(point: Vector3, size: float, medium: bool) -> void:
	_emit("water",point,Vector3.ZERO,size*(.85 if medium else .56),.80 if medium else .46)
	_emit("foam",point,Vector3.ZERO,size*(1.65 if medium else 1.08),2.4 if medium else 1.25)
	if medium:
		_emit("mist",point+Vector3.UP*size*.45,Vector3.UP*size*1.8,size*1.85,1.26)

func _contact_blast(point: Vector3, surface: String, width: float, normal: Vector3) -> void:
	var metal: bool = surface in ["ship","aircraft"]
	var masonry: bool = surface=="building"
	var out: Vector3 = _surface_out(normal)
	_emit("blast_flash",point,Vector3.ZERO,width*(.92 if metal else .68),.22)
	_emit("blast_sparks",point,out*width*1.10,width*(1.8 if metal else 1.15),.48,
		{"tint":Color(1.,.64,.24,1.) if metal else Color(1.,.52,.24,.60),"proportions":Vector3(1.25,.85,1.)})
	var primary: String = "impact_smoke" if metal else "impact_dust"
	var tint: Color = Color(.25,.29,.33,.96) if metal else Color(.68,.67,.61,.93) if masonry else Color(.66,.48,.28,.94)
	var silhouette: Vector3 = Vector3(1.08,1.02,1.0) if metal else Vector3(1.05,1.25,1.05) if masonry else Vector3(1.65,.61,1.54)
	_emit(primary,point,out*width*(.48 if metal or masonry else .30)+Vector3.UP*(2. if metal or masonry else .6),width,
		9. if metal else 7.,{"tint":tint,"proportions":silhouette})
	if width >= 10.:
		var secondary_size: float = width*(.63 if metal else .72)
		var core: Color = Color(.16,.19,.22,.9) if metal else Color(.41,.39,.33,.90) if masonry else Color(.46,.32,.22,.86)
		_emit("impact_smoke",point,Vector3.UP*(width*(.29 if metal or masonry else .15)+2.),secondary_size,9.,
			{"tint":core,"proportions":Vector3(.92,1.12,1.)})

func _splash(point: Vector3, size: float) -> void:
	# Profiled meshes grow and fall from the intersection; only mist is ballistic.
	var main: Dictionary = _emit("water",point,Vector3.ZERO,size,2.6+size*.025)
	if not main.is_empty(): main["jet"] = 0
	for side: int in [-1,1]:
		var jet: Dictionary = _emit("water",point+Vector3(float(side)*size*.18,0,0),Vector3.ZERO,size*.55,2.2+size*.025)
		if not jet.is_empty(): jet["jet"] = side
	for side: int in [-1,1]:
		_emit("mist",point+Vector3(float(side)*size*.3,size*.4,0),Vector3(float(side)*size*.45,size*.9,0),size*1.4,2.1)
	_emit("foam",point,Vector3.ZERO,size*1.5,6.)

func set_smoke_wind(direction: Vector2) -> void:
	smoke_wind_direction = CloudSeaEnvironment.normalized_wind(direction)

static func smoke_lifetime(kind: String, size: float, minimum_s: float) -> float:
	# Duration follows the rendered size, never damage or fuse configuration.
	match kind:
		"burst": return maxf(minimum_s, 7.0 + size*.98)
		"muzzle_smoke": return maxf(minimum_s, 5.2 + size*.72)
		"impact_smoke", "impact_dust": return maxf(minimum_s, 7.0 + size*.63)
		"smoke": return maxf(minimum_s, 3.5 + size*.72)
	return minimum_s

static func _wind_response(age: float) -> float:
	return age-.35*(1.-exp(-age/.35))

func _airburst(point: Vector3, caliber: float, reason: String) -> void:
	if reason == "tracer_self_destruct":
		var width: float = clampf(caliber*18.,.5,1.4)
		_emit("flash",point,Vector3.ZERO,width,.1)
		_emit("self_destruct",point,Vector3.UP*.45,width,1.45)
		return
	# Ordered event seed: replay-stable, but adjacent bursts need not share a form.
	var variation: float = fposmod(emission_seed*3.487+.13,1.)
	var width: float = clampf(caliber*76.,1.8,16.)*lerpf(.74,1.23,variation)
	var silhouette: int = posmod(floori(emission_seed*7.7),3)
	var rotation: float = fposmod(emission_seed*4.07,1.)*TAU
	var proportions: Vector3 = [Vector3(1.16,.83,1.1),Vector3(.83,1.15,1.),Vector3(1.03,1.,.94)][silhouette]
	_emit("blast_flash",point,Vector3.ZERO,width*.78,.19)
	for index: int in 3:
		var angle: float = rotation+float(index)*TAU/3. + .44*variation*index
		var spread: Vector3 = Vector3(cos(angle),sin(angle+.9)*.7,sin(angle))*proportions
		var weight: float = [1.10,.87,.67][index]
		if silhouette == 1 and index == 1: weight = 1.02
		if silhouette == 2 and index == 2: weight = .46
		var darkness: float = lerpf(.09,.16,fposmod(variation+float(index)*.19,1.))
		_emit("burst",point,spread*width*.76+Vector3.UP*.58,width*weight,0.,{
			"profile":silhouette, "proportions":proportions, "darkness":darkness, "reason":reason})

func _priority(kind: String) -> int:
	if kind in ["water","foam","burst","impact_smoke","impact_dust","blast_flash"]: return 3
	if kind in ["fire","dust","mist","muzzle_smoke","muzzle_flash","blast_sparks"]: return 2
	if kind in ["tracer", "shell"]: return 1
	return 0

func _budget_group(kind: String) -> int:
	match kind:
		"muzzle_flash", "muzzle_smoke": return BudgetGroup.MUZZLE
		"shell": return BudgetGroup.SHELL
		"tracer": return BudgetGroup.TRACER
	return BudgetGroup.SHARED

func _take_saturated_slot(kind: String, group: int) -> Dictionary:
	var slot: Dictionary = {}
	var reserve: int = int(effect_capacity*RESERVED_SHARE[group])
	var claiming_reserve: bool = active_by_group[group] < reserve
	var lowest: int = 4 if claiming_reserve else _priority(kind)
	for candidate: Dictionary in slots:
		var other: int = candidate.group
		if int(candidate.priority)>=lowest: continue
		if other!=BudgetGroup.SHARED and active_by_group[other]<=int(effect_capacity*RESERVED_SHARE[other]): continue
		slot = candidate
		lowest = int(candidate.priority)
	if not slot.is_empty(): return slot
	# Keep the latest damage trail and recycle thinning event smoke of the same kind.
	if kind=="smoke" or kind in EVENT_SMOKE:
		var oldest: float = INF
		for candidate: Dictionary in slots:
			if candidate.kind != kind or float(candidate.born_s) >= oldest: continue
			if kind != "smoke" and float(candidate.age) < float(candidate.life)*.58: continue
			slot = candidate
			oldest = float(candidate.born_s)
	return slot

func _hide_slot(slot: Dictionary) -> void:
	if float(slot.get("terminal_age",-1.)) >= 0.: active_tracer_residue -= 1
	active_by_group[int(slot.group)] -= 1
	slot.active = false
	(slot.mesh as MeshInstance3D).visible = false

func _emit(kind: String, point: Vector3, velocity: Vector3, size: float, life: float, style: Dictionary = {}) -> Dictionary:
	life = smoke_lifetime(kind,size,life)
	if not effects_enabled or elapsed_s-emission_time_s >= life: return {}
	requested_by_kind[kind] = int(requested_by_kind.get(kind,0))+1
	var group: int = _budget_group(kind)
	var slot: Dictionary = {}
	for candidate: Dictionary in slots:
		if not candidate.active:
			slot = candidate
			break
	if slot.is_empty():
		if slots.size() >= effect_capacity:
			dropped_visuals += 1
			slot = _take_saturated_slot(kind,group)
			if slot.is_empty():
				rejected_by_kind[kind] = int(rejected_by_kind.get(kind,0))+1
				return {}
			evicted_by_kind[slot.kind] = int(evicted_by_kind.get(slot.kind,0))+1
			preempted_visuals += 1
			_hide_slot(slot)
		else:
			var mesh: MeshInstance3D = MeshInstance3D.new()
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var material: ShaderMaterial = ShaderMaterial.new()
			material.shader = SURFACE
			mesh.material_override = material
			add_child(mesh)
			slot = {"mesh":mesh,"material":material}
			slots.append(slot)
	active_by_group[group] += 1
	slot.merge({"active":true,"kind":kind,"group":group,"position":point,"velocity":velocity,"size":maxf(size,.01),"age":maxf(0,elapsed_s-emission_time_s),"born_s":emission_time_s,"life":maxf(life,.01),"gravity":0.,"projectile_id":"","priority":_priority(kind),"jet":0,"seed":fposmod(emission_seed+component_index*.371,1.),"reason":"","emitter_id":"","part_id":"","owner_id":"","anchor_m":Vector3.ZERO},true)
	slot["flash_axis"] = Vector3.ZERO
	slot["muzzle_scale"] = 1.
	slot["muzzle_style"] = int(style.get("muzzle_style",0))
	slot["air_tracer"] = false
	slot["fixed_tracer"] = false
	slot["terminal_age"] = -1.
	slot["terminal_point"] = Vector3.ZERO
	slot["burst_proportions"] = style.get("proportions",Vector3(1.45,.76,1.45) if kind=="impact_dust" else Vector3.ONE)
	slot["reason"] = style.get("reason","")
	slot["wind_distance"] = smoke_wind_direction*_wind_response(float(slot.age))
	component_index += 1
	var mesh: MeshInstance3D = slot.mesh
	var geometry: String = "water" if kind=="water" else "foam" if kind=="foam" else "tracer" if kind in ["tracer", "shell"] else "flash_volume" if kind=="muzzle_flash" else "cloud"
	mesh.mesh = meshes[geometry]
	# Shader billboards may rotate or stretch beyond the flat quad's local bounds.
	mesh.custom_aabb = AABB(Vector3.ONE*-.92,Vector3.ONE*1.84) if geometry=="cloud" else AABB()
	var mode: int = 0
	var color: Color = Color(.15,.16,.17,.88)
	match kind:
		"water", "foam", "mist":
			mode = 1 if kind=="water" else 2 if kind=="foam" else 0
			color = Color(.78,.88,.91,.8)
		"tracer", "shell":
			mode = 3
			color = Color(1,.79,.55,.62) if kind=="tracer" else Color(1,.65,.25,.91)
		"fire":
			mode = 4
			color = Color(1,.23,.025,.9)
		"flash", "spark":
			mode = 5
			color = Color(1,.85,.28,1)
		"muzzle_smoke","muzzle_wisp":
			mode = 6
			var palette: Array[Color]=[Color(.38,.355,.313,.94),Color(.55,.52,.46,.62),Color(.48,.45,.41,.81),Color(.63,.61,.57,.65)]
			color = palette[clampi(int(slot.muzzle_style),0,3)]
		"burst":
			mode = 7
			var gray: float = float(style.get("darkness",.14))
			color = Color(gray,gray+.008,gray+.014,.97)
		"impact_smoke", "impact_dust":
			mode = 8
			color = Color(.22,.23,.25,.97) if kind=="impact_smoke" else Color(.59,.47,.33,.88)
		"blast_flash":
			mode = 9
			color = Color(1,.45,.075,1)
		"muzzle_flash":
			mode = 11
			color = Color(1,.42,.075,1)
		"blast_sparks":
			mode = 10
			color = Color(1,.57,.19,1)
		"self_destruct":
			color = Color(.28,.29,.30,.7)
		"dust":
			color = Color(.53,.42,.29,.68)
	var material: ShaderMaterial = slot.material
	material.render_priority = 2 if mode in [9,11] else 1 if mode==10 else 0
	material.set_shader_parameter("effect_mode",mode)
	material.set_shader_parameter("flash_volume",kind=="muzzle_flash")
	material.set_shader_parameter("air_tracer",false)
	material.set_shader_parameter("fixed_tracer",false)
	material.set_shader_parameter("tracer_residue",false)
	material.set_shader_parameter("tint",style.get("tint",color))
	material.set_shader_parameter("seed",slot.seed)
	material.set_shader_parameter("burst_profile", int(style.get("profile",0)))
	material.set_shader_parameter("muzzle_style", int(slot.muzzle_style))
	material.set_shader_parameter("flash_bleed",0.)
	material.set_shader_parameter("trail_axis",Vector3.ZERO)
	material.set_shader_parameter("trail_stretch",1.)
	material.set_shader_parameter("water_fade_m",2.5 if kind=="mist" else .75 if kind in EVENT_SMOKE or kind in ["smoke","dust"] else .25 if kind=="fire" else 0.)
	mesh.visible = true
	_draw_slot(slot)
	return slot

func _draw_slot(slot: Dictionary) -> void:
	var mesh: MeshInstance3D = slot.mesh
	var age: float = float(slot.age)
	var phase: float = clampf(age/float(slot.life),0,1)
	var size: float = float(slot.size)
	var point: Vector3 = slot.position+(slot.velocity as Vector3)*age+Vector3.DOWN*float(slot.gravity)*.5*age*age
	var fade: float = 1.-smoothstep(.5,1.,phase)
	mesh.basis = Basis.IDENTITY
	mesh.position = point
	if slot.kind in ["tracer", "shell"]:
		# Only the round's recent flight, ending at its true current position.
		# Air trails represent a short recent chord, never a full muzzle-to-hit line.
		var enhanced: bool = bool(slot.air_tracer)
		var fixed: bool = bool(slot.fixed_tracer)
		var terminal_age: float = float(slot.terminal_age)
		var flight_age: float = terminal_age if terminal_age >= 0. else age
		var span_s: float = minf(flight_age,FIXED_TRACER_TAIL_S if fixed else (AIR_TRACER_TAIL_S if enhanced else (.035 if slot.kind=="shell" else .012)))
		var previous_age: float = flight_age-span_s
		var previous: Vector3 = slot.position+(slot.velocity as Vector3)*previous_age+Vector3.DOWN*float(slot.gravity)*.5*previous_age*previous_age
		if terminal_age >= 0.:
			point = slot.terminal_point
			mesh.position = point
			# Intersections can precede the reported tick time. Anchor the
			# short residue to the exact observed endpoint; it never advances.
			var tangent: Vector3 = (slot.velocity as Vector3)+Vector3.DOWN*float(slot.gravity)*flight_age
			var direction: Vector3 = tangent.normalized()
			var distance: float = (point-(slot.position as Vector3)).dot(direction)
			previous = point-direction*clampf(distance,0.,tangent.length()*span_s)
		var direction: Vector3 = point-previous
		if direction.length_squared() > .001:
			mesh.basis = Basis.looking_at(direction.normalized(),Vector3.RIGHT if absf(direction.normalized().y)>.99 else Vector3.UP)
		var width: float = _observer_width(point,size,AIR_TRACER_WIDTH_PX if enhanced else (2.2 if slot.kind=="shell" else 1.05),
			AIR_TRACER_MAX_WIDTH_M if enhanced else (6.0 if slot.kind=="shell" else 1.25))
		mesh.scale = Vector3(width,width,maxf(.01,direction.length()))
		fade = .86*(1.-smoothstep(0.,FIXED_TRACER_FADE_S,age-terminal_age)) if terminal_age >= 0. else 1.
	elif slot.kind == "water":
		var rise_fall: float = pow(maxf(0,sin(PI*phase)),.85)
		var height: float = maxf(.02,size*3.3*rise_fall)
		mesh.rotation.z = float(slot.jet)*.18*rise_fall
		mesh.scale = Vector3(size*(.75+phase*.5),height,size*(.75+phase*.5))
		mesh.position = slot.position
		fade *= smoothstep(0,.08,phase)
	elif slot.kind == "foam":
		mesh.position = slot.position+Vector3.UP*.08
		mesh.scale = Vector3(size*(.6+phase*3.4),1,size*(.6+phase*3.4))
		fade *= smoothstep(0,.06,phase)
	elif slot.kind in EVENT_SMOKE:
		# Initial gas expansion decelerates. Wind remains world-aligned as the
		# observer moves, with less drag near the contact/flash.
		var muzzle: bool = slot.kind in ["muzzle_smoke","muzzle_wisp"]
		var layer: int=int(slot.muzzle_style)
		var spread: float = 1.-exp(-age*((5.30 if layer!=1 else 3.1) if muzzle else 4.7))
		var wind: Vector2 = (slot.wind_distance as Vector2)*(2.7 if slot.kind!="self_destruct" else 1.5)
		var velocity: Vector3 = slot.velocity
		mesh.position = slot.position+Vector3(velocity.x,0,velocity.z)*spread*.62
		mesh.position += Vector3(wind.x, velocity.y*(spread*.52+age*.43), wind.y)
		var growth: float = .34+spread*(1.0 if muzzle else 1.33)+phase*(.65 if muzzle else .85)
		if muzzle:
			var start: float=.25 if layer!=1 else .17
			growth=start+spread*(1.11 if layer==0 else 1.44 if layer==1 else .91)+phase*.78
		mesh.scale = (slot.burst_proportions as Vector3)*size*growth
		fade = smoothstep(0.,.065,age)*pow(1.-smoothstep(.09,1.,phase),1.35)*(1.-phase*.30)
		if muzzle:
			var material: ShaderMaterial = slot.material
			var soften: float = smoothstep(.095,1.85 if layer==0 else 1.15,age)
			var weight: float = float(slot.muzzle_scale)
			material.set_shader_parameter("trail_stretch",lerpf(1.49 if layer==0 else 1.26,1.03,soften))
			fade *= lerpf(.74,1.,weight)
			if layer==1:
				var drifting: Vector2=slot.wind_distance
				mesh.position += Vector3(drifting.x*.90,-size*.08*spread,drifting.y*.90)
				fade *= smoothstep(.02,.19,age)*.86
			if layer==3:
				fade *= .78*(1.-smoothstep(.12,1.,phase))
			material.set_shader_parameter("flash_bleed",1.-smoothstep(.015,.115,age) if layer==0 else 0.)
	elif slot.kind in DIRECTIONAL_FLASH:
		mesh.scale = Vector3.ONE*size*(.75+phase*.63)
		fade = 1.-smoothstep(.18,1.,phase)
		if slot.kind == "muzzle_flash":
			var axis: Vector3 = slot.flash_axis
			if axis.length_squared()>.001:
				mesh.basis=Basis.looking_at(axis,Vector3.RIGHT if absf(axis.y)>.98 else Vector3.UP)
			mesh.position=slot.position
			var spread: float=lerpf(.67,1.27,smoothstep(0.,.84,phase))
			mesh.scale=Vector3(spread,spread,.78+.62*phase)*size
			fade = 1.-smoothstep(.10,1.,phase)
	elif slot.kind=="blast_sparks":
		mesh.scale = (slot.burst_proportions as Vector3)*size*(.32+phase*.75)
		fade = 1.-smoothstep(.15,1.,phase)
	elif slot.kind in ["smoke","dust","mist"]:
		var growth: float = .65+(1.-exp(-age*3.))*1.0+phase*.7
		mesh.scale = (slot.burst_proportions as Vector3)*size*growth
		fade *= smoothstep(0,.003 if slot.kind=="smoke" else .05,phase)
		if slot.kind == "smoke":
			var drift: Vector2 = (slot.wind_distance as Vector2)*2.7
			mesh.position += Vector3(drift.x,0.,drift.y)
		if slot.kind == "mist":
			mesh.position.y = maxf(float(slot.position.y),point.y-age*age*size*.4)
	else:
		mesh.scale = Vector3.ONE*maxf(.01,size*(1.-phase))
	var material: ShaderMaterial = slot.material
	material.set_shader_parameter("fade",fade)
	material.set_shader_parameter("phase",phase)
	slot["opacity"] = fade

## Finite view-only compensation. Does not change collision caliber or position.
func _observer_width(point: Vector3, physical_width: float, pixels: float, maximum_m: float) -> float:
	var viewport: Viewport = get_viewport()
	if viewport == null: return physical_width
	var camera: Camera3D = viewport.get_camera_3d()
	if camera == null: return physical_width
	var height: float = maxf(1,viewport.get_visible_rect().size.y)
	var depth: float = -(camera.global_transform.affine_inverse()*to_global(point)).z
	if depth <= camera.near: return physical_width
	var metres_per_pixel: float = camera.size/height if camera.projection==Camera3D.PROJECTION_ORTHOGONAL else 2.*depth*tan(deg_to_rad(camera.fov)*.5)/height
	return clampf(metres_per_pixel*pixels,physical_width,maximum_m)

func advance(delta_s: float) -> void:
	_audio_clock+=_audio_step if not audio_paused else 0.
	_prepare()
	var dt: float = maxf(0,delta_s)
	elapsed_s += dt
	_update_slots(dt)
	smoke_timer_s -= dt
	_update_peak()

func _update_slots(dt: float) -> void:
	for slot: Dictionary in slots:
		if not slot.active: continue
		var old_age: float = float(slot.age)
		slot.age = maxf(0,elapsed_s-float(slot.born_s))
		if slot.kind in EVENT_SMOKE or slot.kind == "smoke":
			# Turning the wind bends paths from their current positions, not their origin.
			slot.wind_distance += smoke_wind_direction*(_wind_response(float(slot.age))-_wind_response(old_age))
		if not effects_enabled or float(slot.age)>=float(slot.life):
			_hide_slot(slot)
			continue
		if dt>0 or slot.kind in ["tracer", "shell"]: _draw_slot(slot)

func _persistent(id: String, unit: Dictionary, due: bool) -> void:
	var module_data: Dictionary = unit.get("module_data",{})
	if departed_units.has(id) or sea_contacts.has(id) or not CombatPresence.is_present(module_data): return
	var damage: Dictionary = module_data.get("damage",{})
	var pose: Transform3D = Transform3D(Basis.from_euler(unit.get("rotation_rad",Vector3.ZERO)),unit.position_m)
	emission_seed = float(absi(id.hash())%997)/997.
	component_index = 0
	if damage.has("effect_emitters"):
		var count: int = 0
		for emitter: Dictionary in damage.effect_emitters:
			count += 1
			if count>4: break
			var local_point: Variant = emitter.get("anchor_m")
			if not bool(emitter.get("enabled",true)): continue
			if local_point is Vector3:
				if not (local_point as Vector3).is_finite(): continue
			elif SimData.valid_vector(local_point): local_point=SimData.vec3(local_point)
			else: continue
			var kind: String = str(emitter.get("kind",""))
			var intensity: float = clampf(float(emitter.get("intensity",0.)),0,1)
			if kind not in ["smoke","fire"] or intensity<=.01: continue
			if kind=="fire" and not due:continue
			var slot: Dictionary
			var size: float = clampf(float(emitter.get("size_m",1.)),.2,8.)
			if kind=="smoke": slot=_smoke_trail(id+"/"+str(emitter.get("id",count)),pose*(local_point as Vector3),size,4.5,Color(.10,.11,.12,.4+intensity*.5))
			else: slot=_emit(kind,pose*(local_point as Vector3),Vector3.UP,size,.6)
			if not slot.is_empty():
				slot["emitter_id"] = str(emitter.get("id",""))
				slot["part_id"] = str(emitter.get("part_id",""))
				(slot.material as ShaderMaterial).set_shader_parameter("tint",Color(.10,.11,.12,.4+intensity*.5) if kind=="smoke" else Color(1,.23,.025,.4+intensity*.5))
				if kind=="fire":_attach_fire(slot,id,local_point)
		return
	var anchors: Dictionary = damage_anchors.get(str(unit.get("definition_id","")),{})
	var severity: float = float(damage.get("fire",0.))
	if severity > .01:
		if due:
			var local_point: Vector3=SimData.vec3(anchors.get("fire_anchor_m",[0,3,0]))
			var slot: Dictionary=_emit("fire",pose*local_point,Vector3.ZERO,1+severity*4,.5)
			if not slot.is_empty():_attach_fire(slot,id,local_point)
		_smoke_trail(id+"/legacy_fire",pose*SimData.vec3(anchors.get("smoke_anchor_m",[0,5,0])),2+severity*5,3.,Color(.15,.16,.17,.88))
	elif damage.get("phase","") == "crashing":
		_smoke_trail(id+"/legacy_crash",unit.position_m,2.5,3.,Color(.10,.11,.12,.88))

func _smoke_trail(key: String, point: Vector3, size: float, life: float, color: Color) -> Dictionary:
	var now: float = elapsed_s
	var previous: Dictionary = emitter_history.get(key,{})
	var count: int = 1
	var from: Vector3 = point
	var begin: float = now
	if not previous.is_empty() and now-float(previous.time_s)<.7:
		from=previous.point
		begin=float(previous.time_s)
		if from.distance_to(point)<maxf(1.,size*.8) and now-begin<.3:return {}
		count=clampi(ceili(from.distance_to(point)/maxf(1.,size*.8)),1,16)
	var result: Dictionary = {}
	for index: int in count:
		var fraction: float = float(index+1)/count
		emission_time_s=lerpf(begin,now,fraction)
		result=_emit("smoke",from.lerp(point,fraction),Vector3.UP*1.4,size,life)
		if not result.is_empty():
			var material: ShaderMaterial = result.material
			material.set_shader_parameter("tint",color)
			if from.distance_to(point)>size*.25:
				material.set_shader_parameter("trail_axis",(point-from).normalized())
				material.set_shader_parameter("trail_stretch",1.8)
	emission_time_s=now
	emitter_history[key]={"point":point,"time_s":now}
	return result

func _attach_fire(slot: Dictionary, id: String, anchor: Vector3) -> void:
	slot["owner_id"]=id
	slot["anchor_m"]=anchor
	slot["velocity"]=Vector3.ZERO

func _current_sources() -> void:
	# Host order is advance -> consume -> apply_snapshot. Emit from THIS pose,
	# never from the previous frame's body transform while aging old smoke.
	if last_persistent_time_s!=elapsed_s:
		var due: bool=smoke_timer_s<=0
		if due:smoke_timer_s=.3
		emission_time_s=elapsed_s
		for id: String in unit_views:_persistent(id,unit_views[id],due)
		last_persistent_time_s=elapsed_s
	for slot: Dictionary in slots:
		if not slot.active or str(slot.owner_id).is_empty():continue
		var id: String=slot.owner_id
		var view: Dictionary=unit_views.get(id,{})
		if view.is_empty() or departed_units.has(id) or sea_contacts.has(id) or not CombatPresence.is_present(view.get("module_data",{})):
			_hide_slot(slot)
			continue
		slot.position=Transform3D(Basis.from_euler(view.get("rotation_rad",Vector3.ZERO)),view.position_m)*(slot.anchor_m as Vector3)
		_draw_slot(slot)
	_update_peak()

func _update_peak() -> void:
	var count: int = 0
	for slot: Dictionary in slots:
		if slot.active: count+=1
	peak_visible = maxi(peak_visible,count)

func apply_snapshot(snapshot: Dictionary) -> void:
	apply_presentation_units(snapshot.get("units", {}).duplicate(true))

## Borrows an already detached frame. The producer replaces it instead of editing it.
func apply_presentation_units(frame_units: Dictionary) -> void:
	unit_views = frame_units
	_prepare()
	_current_sources()
	_update_loop_sources()
	_update_ambient()

func set_audio_paused(value: bool) -> void:
	if value==audio_paused: return
	audio_paused=value
	_audio_requests.clear()
	for player: AudioStreamPlayer3D in sounds: player.stream_paused=value
	for player: AudioStreamPlayer3D in engine_sources: player.stream_paused=value
	for player: AudioStreamPlayer in _ambient: player.stream_paused=value
	if not value: _update_ambient()

func set_audio_observer(point: Vector3, delta_s: float) -> void:
	audio_observer_position=point
	_audio_step=clampf(delta_s,0.,.1)

func _stop_audio() -> void:
	_audio_requests.clear()
	_audio_recent.clear()
	for player: AudioStreamPlayer3D in sounds: player.stop()
	for player: AudioStreamPlayer3D in engine_sources: player.stop()
	for player: AudioStreamPlayer in _ambient: player.stop()
	var interface: AudioStreamPlayer=get_node_or_null("InterfaceAudio") as AudioStreamPlayer
	if interface!=null: interface.stop()

func _eligible_engine(id: String) -> bool:
	if not unit_views.has(id) or departed_units.has(id): return false
	var unit: Dictionary = unit_views[id]
	var data: Dictionary = unit.get("module_data",{})
	return bool(unit.get("active",false)) and CombatPresence.is_present(data) and not data.has("ground_initial") and unit_domains.get(str(unit.get("definition_id","")),"")!="ground" and float(data.get("damage",{}).get("propulsion_factor",1.))>.001

func _update_loop_sources() -> void:
	if not sound_enabled or audio_paused: return
	var candidates: Array[String] = []
	for id: String in unit_views:
		if _eligible_engine(id) and audio_observer_position.distance_to(unit_views[id].position_m)<4300.:
			candidates.append(id)
	candidates.sort_custom(func(a: String,b: String) -> bool:
		var da: float=audio_observer_position.distance_to(unit_views[a].position_m)-(145. if a in _loop_slots else 0.)
		var db: float=audio_observer_position.distance_to(unit_views[b].position_m)-(145. if b in _loop_slots else 0.)
		return a<b if is_equal_approx(da,db) else da<db)
	while candidates.size()>LOOP_COUNT: candidates.pop_back()
	for i: int in engine_sources.size():
		var id: String = _loop_slots[i]
		if id.is_empty(): continue
		var engine: AudioStreamPlayer3D = engine_sources[i]
		if not _eligible_engine(id):
			engine.stop()
			_loop_slots[i]=""
		elif id not in candidates:
			engine.volume_db=move_toward(engine.volume_db,-60.,_audio_step*150.)
			if engine.volume_db<=-59.:
				engine.stop()
				_loop_slots[i]=""
	for id: String in candidates:
		var index: int = _loop_slots.find(id)
		if index<0:
			index=_loop_slots.find("")
			if index<0:
				if engine_sources.size()>=LOOP_COUNT: continue
				index=engine_sources.size()
				var new_engine: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
				new_engine.bus=_audio_bus("Machinery")
				if OS.has_feature("web"): new_engine.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
				new_engine.unit_size=180.
				new_engine.max_distance=5000.
				add_child(new_engine)
				engine_sources.append(new_engine)
				_loop_slots.append("")
			_loop_slots[index]=id
			var new_source: AudioStreamPlayer3D = engine_sources[index]
			var unit: Dictionary=unit_views[id]
			var is_air: bool=unit_domains.get(str(unit.get("definition_id","")),"")=="aircraft" or unit.module_data.has("aircraft_motion")
			new_source.stream=streams["plane" if is_air else "ship"]
			new_source.volume_db=-60.
		var player: AudioStreamPlayer3D=engine_sources[index]
		var unit: Dictionary=unit_views[id]
		var speed: float=(unit.velocity_mps as Vector3).length()
		player.position=unit.position_m
		player.pitch_scale=.82+minf(speed/390.,.4)
		player.volume_db=move_toward(player.volume_db,-23.,_audio_step*105.)
		if not player.playing:
			player.stream_paused=false
			player.play()

func _update_ambient() -> void:
	if not is_inside_tree() or not sound_enabled or audio_paused or not _has_observer_bus(): return
	_prepare()
	if _ambient.is_empty():
		for key: String in ["coast","wind"]:
			var layer: AudioStreamPlayer = AudioStreamPlayer.new()
			layer.bus=_audio_bus("Environment")
			if OS.has_feature("web"): layer.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
			layer.stream=streams[key]
			layer.volume_db=-30.
			add_child(layer)
			_ambient.append(layer)
	var altitude: float=smoothstep(80.,1550.,maxf(0.,audio_observer_position.y))
	for i: int in _ambient.size():
		var target: float=lerpf(-24.,-41.,altitude) if i==0 else lerpf(-34.,-25.,altitude)
		var layer: AudioStreamPlayer=_ambient[i]
		layer.volume_db=move_toward(layer.volume_db,target,_audio_step*45.)
		if not layer.playing:
			layer.stream_paused=false
			layer.play()

func _has_observer_bus() -> bool:
	return AudioServer.get_bus_index(AUDIO_MIX.bus_name("Master"))>=0

func _audio_bus(key: String) -> StringName:
	return AUDIO_MIX.bus_name(key) if _has_observer_bus() else &"Master"

func play_interface() -> void:
	if not sound_enabled or not is_inside_tree(): return
	var interface: AudioStreamPlayer= get_node_or_null("InterfaceAudio") as AudioStreamPlayer
	if interface==null:
		interface=AudioStreamPlayer.new()
		interface.name="InterfaceAudio"
		interface.bus=_audio_bus("Interface")
		if OS.has_feature("web"): interface.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
		interface.stream=streams["interface"]
		interface.volume_db=-24.
		add_child(interface)
	interface.play()

func _play(point: Vector3, kind: String, volume_db: float) -> void:
	if not sound_enabled or audio_paused or elapsed_s-emission_time_s>.25: return
	if kind=="impact": kind="land"
	if not streams.has(kind): return
	var d: float = audio_observer_position.distance_to(point)
	var range_m: float = 950. if kind in ["aa","small"] else 3600. if kind in ["secondary","water","metal","airburst"] else 6500.
	if d>range_m: return
	var key: String=kind+":"+str(floori(emission_time_s*(12. if kind in ["aa","small"] else 9.)))
	var existing: Dictionary=_audio_requests.get(key,{})
	if existing.is_empty() or d<existing.distance:
		_audio_requests[key]={"kind":kind,"point":point,"distance":d,"gain":volume_db}

func _flush_audio_requests() -> void:
	if _audio_requests.is_empty(): return
	var requests: Array=_audio_requests.values()
	_audio_requests.clear()
	requests.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return float(a.distance)<float(b.distance))
	for row: Dictionary in requests.slice(0,6):
		var kind: String=row.kind
		var throttle: float=.095 if kind in ["aa","small"] else .11
		if _audio_clock-float(_audio_recent.get(kind,-10.))<throttle: continue
		var player: AudioStreamPlayer3D
		for candidate: AudioStreamPlayer3D in sounds:
			if not candidate.playing:
				player=candidate
				break
		if player==null:
			if sounds.size()>=sound_capacity: continue
			player=AudioStreamPlayer3D.new()
			player.bus=_audio_bus("Combat")
			if OS.has_feature("web"): player.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
			add_child(player)
			sounds.append(player)
		player.position=row.point
		player.stream=streams[kind]
		player.unit_size=270. if kind=="main" else 180. if kind in ["secondary","water","metal","land","airburst"] else 90.
		player.max_distance=6500. if kind=="main" else 3600.
		player.volume_db=float(row.gain)+float(AUDIO_TRIM.get(kind,-14.))
		# Very small, repeatable color changes for repeated cues; no playback timing changes.
		player.pitch_scale=1.
		if kind in ["main","secondary","aa"]:
			var variant: int=posmod(int(audio_routes.get(kind,0))*7+3,11)
			var pitch_span: float=.035 if kind=="aa" else .022
			player.pitch_scale=1.+(float(variant)*.2-1.)*pitch_span
		player.stream_paused=false
		player.play()
		_audio_recent[kind]=_audio_clock
		audio_routes[kind]=int(audio_routes.get(kind,0))+1

func _end_tracer(event: BattleEvent) -> void:
	var id: String = str(event.data.projectile_id)
	for slot: Dictionary in slots:
		if not slot.active or slot.projectile_id != id: continue
		if float(slot.terminal_age) >= 0.: continue
		var terminal_age: float = maxf(0.,event.time_s-float(slot.born_s))
		var limit: int = clampi(int(effect_capacity*.08),0,FIXED_TRACER_MAX_RESIDUE)
		if not bool(slot.fixed_tracer) or active_tracer_residue >= limit or float(slot.age) >= terminal_age+FIXED_TRACER_FADE_S:
			_hide_slot(slot)
			continue
		slot.terminal_age = terminal_age
		slot.terminal_point = event.position_m
		(slot.material as ShaderMaterial).set_shader_parameter("tracer_residue",true)
		slot.life = terminal_age+FIXED_TRACER_FADE_S
		# Residue never outranks a new live visual when the old pool fills.
		slot.priority = 0
		active_by_group[int(slot.group)] -= 1
		slot.group = BudgetGroup.SHARED
		active_by_group[BudgetGroup.SHARED] += 1
		active_tracer_residue += 1
		_draw_slot(slot)

func clear(new_generation: int = -1) -> void:
	generation = new_generation
	last_sequence = 0
	dropped_visuals = 0
	preempted_visuals = 0
	requested_by_kind.clear()
	rejected_by_kind.clear()
	evicted_by_kind.clear()
	peak_visible = 0
	shown_events = 0
	elapsed_s = 0.
	emission_time_s = 0.
	smoke_timer_s = 0.
	last_persistent_time_s = -INF
	unit_views = {}
	departed_units.clear()
	sea_contacts.clear()
	emitter_history.clear()
	active_tracer_residue = 0
	active_by_group.fill(0)
	for slot: Dictionary in slots:
		slot.active = false
		(slot.mesh as MeshInstance3D).visible = false
	_stop_audio()
	audio_routes.clear()
	_audio_clock=0.

func statistics() -> Dictionary:
	var active: int = 0
	var actual_visible: int = 0
	var active_by_kind: Dictionary = {}
	var observer: Dictionary = {}
	var viewport: Viewport = get_viewport()
	var camera: Camera3D = viewport.get_camera_3d() if viewport != null else null
	for slot: Dictionary in slots:
		if slot.active:
			active += 1
			active_by_kind[slot.kind] = int(active_by_kind.get(slot.kind,0))+1
			if camera != null and slot.kind in ["shell", "tracer"]:
				var point: Vector3 = (slot.mesh as MeshInstance3D).global_position
				var row: Dictionary = observer.get(slot.kind,{"active":0,"in_frustum":0,"min_distance_m":INF,"max_distance_m":0.0})
				row.active += 1
				if camera.is_position_in_frustum(point): row.in_frustum += 1
				row.min_distance_m = minf(float(row.min_distance_m),camera.global_position.distance_to(point))
				row.max_distance_m = maxf(float(row.max_distance_m),camera.global_position.distance_to(point))
				observer[slot.kind] = row
		if (slot.mesh as MeshInstance3D).visible: actual_visible+=1
	return {"allocated":slots.size(),"active":active,"active_tracer_residue":active_tracer_residue,"active_by_kind":active_by_kind,"observer":observer,
		"requested_by_kind":requested_by_kind.duplicate(),"rejected_by_kind":rejected_by_kind.duplicate(),"evicted_by_kind":evicted_by_kind.duplicate(),
		"render_instances":slots.size(),"visible_instances":actual_visible,"materials":slots.size(),"peak_visible":peak_visible,"dropped":dropped_visuals,"preempted":preempted_visuals,"last_sequence":last_sequence,"shown_events":shown_events,"sound_sources":sounds.size(),"engine_sources":engine_sources.size()}
