extends Node3D
## Schematic motion for the airport review camera. Not connected to unit AI,
## aircraft physics, takeoff procedures, or the campaign.
const DURATIONS := [6.0, 9.0, 6.0]
const ROUTE_RESOURCES := [["main_north", "crossing"], ["main_south"], ["gravel_north", "crossing"]]
const CYCLE_SECONDS := 14.0
const COLORS := [Color("73c8f3"), Color("88dbb0"), Color("ffd17c")]
var elapsed := 0.0
var schedule: Array[Vector2]
var paths: Array[Array] = []
var markers: Array[Node3D] = []
var labels: Array[Label3D] = []
var readout: Label

func configure(features: Dictionary, status: Label) -> void:
	readout = status
	schedule = build_schedule()
	for row: Dictionary in [features.runway, features.secondary_runway, features.cross_runways[0]]:
		var center := SimData.vec3(row.position_m) + Vector3.UP * 2.4
		var axis := Basis(Vector3.UP, -deg_to_rad(float(row.heading_deg))) * Vector3.RIGHT
		var half := float(row.size_m[0]) * .5 - 19.0
		paths.append([center-axis*half, center+axis*half])
		_make_marker(paths.size()-1, axis)
	set_active(false)

func set_active(active: bool) -> void:
	visible = active
	readout.visible = active
	elapsed = 0.0
	if active:
		advance(0.0)

func advance(delta: float) -> void:
	if not visible:
		return
	elapsed = fposmod(elapsed + delta, CYCLE_SECONDS)
	var frame := sample(elapsed, schedule)
	for i: int in markers.size():
		markers[i].position = paths[i][0].lerp(paths[i][1], frame.progress[i])
		labels[i].text = ["A", "B", "C"][i] + " · " + frame.states[i]
	readout.text = "跑道占用演示（示意）\nA %s   B %s   C %s" % frame.states

# The three markers request a turn at the same instant. Only A and C
# share the crossing resource. Each slot stores its start and finish.
static func build_schedule() -> Array[Vector2]:
	var busy_until := {}
	var slots: Array[Vector2] = []
	for i: int in ROUTE_RESOURCES.size():
		var start := 0.0
		for resource: String in ROUTE_RESOURCES[i]:
			start = maxf(start, busy_until.get(resource, 0.0))
		var finish: float = start + DURATIONS[i]
		for resource: String in ROUTE_RESOURCES[i]:
			busy_until[resource] = finish
		slots.append(Vector2(start, finish))
	return slots

static func sample(t: float, slots: Array[Vector2]) -> Dictionary:
	var states: Array[String] = []
	var progress: Array[float] = []
	for slot: Vector2 in slots:
		states.append("等交叉口" if t < slot.x else ("滑行" if t < slot.y else "已清空"))
		progress.append(clampf(inverse_lerp(slot.x, slot.y, t), 0.0, 1.0))
	return {"states": states, "progress": progress}

func _make_marker(i: int, axis: Vector3) -> void:
	var marker := Node3D.new()
	add_child(marker)
	marker.rotation.y = atan2(-axis.z, axis.x)
	markers.append(marker)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = COLORS[i]
	for dims: Vector3 in [Vector3(22,2,5), Vector3(5,2,26)]:
		var body := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = dims
		body.mesh = mesh
		body.material_override = material
		marker.add_child(body)
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 21.0
	label.font = preload("res://assets/fonts/NotoSansCJKsc-Regular.otf")
	label.font_size = 38
	label.outline_size = 10
	label.pixel_size = .9
	label.no_depth_test = true
	label.modulate = COLORS[i]
	marker.add_child(label)
	labels.append(label)
