extends Node3D
## Non-interactive gallery light/smoke; no battle events, simulation, or hit data.
const SHAPES := preload("res://scripts/presentation/effects/combat_effect_geometry.gd")
const SURFACE := preload("res://scripts/presentation/effects/effect_surface.gdshader")
var particles: Array[Dictionary] = []
var flash_count: int = 0
var age: float = 0.
var quad := QuadMesh.new()
var flame: ArrayMesh = SHAPES.flash_volume()

func burst(entries: Array[Dictionary]) -> void:
	wipe()
	flash_count = entries.size()
	if entries.is_empty():
		return
	for index: int in entries.size():
		var row: Dictionary = entries[index]
		var transform_: Transform3D = row.pose
		var direction: Vector3 = -transform_.basis.z.normalized()
		var scale_: float = {"main":7.2, "secondary":3.4, "dedicated_aa":1.35}.get(row.role, 2.)
		_add(transform_.origin, direction, scale_, true, index)
		_add(transform_.origin, direction, scale_, false, index)
	set_process(true)

func _add(at: Vector3, direction: Vector3, size_: float, flash: bool, index: int) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = flame if flash else quad
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = SURFACE
	material.render_priority = 2 if flash else 0
	material.set_shader_parameter("effect_mode", 11 if flash else 6)
	material.set_shader_parameter("flash_volume",flash)
	material.set_shader_parameter("trail_axis", direction)
	material.set_shader_parameter("tint", Color(1,.5,.15,.95) if flash else Color(.48,.45,.41,.83))
	material.set_shader_parameter("seed", fposmod(float(index)*.419,1.))
	mesh.material_override = material
	add_child(mesh)
	var life: float = .145 if flash else (2.1 if size_>5. else 1.3 if size_>2. else .63)
	particles.append({"mesh":mesh,"material":material,"at":at,"dir":direction,"scale":size_,"life":life,"flash":flash})
	_paint(particles.back())

func _paint(row: Dictionary) -> void:
	var mesh: MeshInstance3D = row.mesh
	var material: ShaderMaterial = row.material
	var phase: float = clampf(age/float(row.life),0.,1.)
	var plume: float = 1.-exp(-age*4.2)
	mesh.global_position = row.at + row.dir*float(row.scale)*(.32 if row.flash else plume*.96)
	if not row.flash: mesh.global_position += Vector3.UP*float(row.scale)*phase*.44
	if row.flash:
		var axis: Vector3=row.dir
		if axis.length_squared()>.001:
			mesh.basis=Basis.looking_at(axis,Vector3.RIGHT if absf(axis.y)>.98 else Vector3.UP)
		mesh.global_position = row.at
		mesh.scale=Vector3(.82+.36*phase,.82+.36*phase,.86+.45*phase)*float(row.scale)
	else:
		mesh.scale = Vector3.ONE*float(row.scale)*(.34+plume*1.23)
	material.set_shader_parameter("phase",phase)
	material.set_shader_parameter("fade",(1.-phase) if row.flash else smoothstep(0.,.075,age)*pow(1.-phase,1.4))
	mesh.visible = phase<1.

func _process(delta: float) -> void:
	age += delta
	if age > 2.15:
		wipe()
		return
	for row: Dictionary in particles:
		_paint(row)

func wipe() -> void:
	for row: Dictionary in particles:
		var mesh: MeshInstance3D = row.mesh
		if is_instance_valid(mesh):
			mesh.free()
	particles.clear()
	age = 0.
	flash_count = 0
	set_process(false)
