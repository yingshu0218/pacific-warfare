extends Control

## North-up mini chart. Each point and trail sample comes from a simulation step.
signal selected(id: String)

var positions: Dictionary = {}
var focused: String = ""
var markers: Dictionary = {}
var trail: Dictionary = {}
var last_sample: int = -1
var center: Vector2
var pixels_per_m: float

func clear() -> void:
	positions.clear()
	markers.clear()
	trail.clear()
	last_sample = -1
	queue_redraw()

func refresh(world: SimulationWorld, focus_id: String) -> void:
	focused = focus_id
	positions.clear()
	var extent: Rect2
	var sample: int = floori(world.time_s() / 2.0)
	for id: String in world.unit_ids():
		var unit: UnitState = world.get_unit(id)
		if not unit.active:
			continue
		var point: Vector2 = Vector2(unit.position_m.x, unit.position_m.z)
		extent = Rect2(point, Vector2.ZERO) if positions.is_empty() else extent.expand(point)
		var heading: Vector2 = Vector2(unit.velocity_mps.x, unit.velocity_mps.z).normalized()
		positions[id] = {"point": point, "air": unit.module_data.has("aircraft_motion"), "heading": heading}
		if not trail.has(id):
			trail[id] = []
		if last_sample != sample:
			trail[id].append(point)
			if trail[id].size() > 25:
				trail[id].pop_front()
	last_sample = sample
	center = extent.get_center()
	pixels_per_m = (minf(size.x, size.y) - 36.0) / maxf(2100.0, maxf(extent.size.x, extent.size.y))
	queue_redraw()

func _at(point: Vector2) -> Vector2:
	return (point - center) * pixels_per_m + size * 0.5

func _draw() -> void:
	markers.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Color("0d283b"))
	for i: int in range(1, 6):
		var xy: Vector2 = size * float(i) / 6.0
		draw_line(Vector2(xy.x, 0), Vector2(xy.x, size.y), Color("214258"))
		draw_line(Vector2(0, xy.y), Vector2(size.x, xy.y), Color("214258"))
	for id: String in positions:
		var record: Dictionary = positions[id]
		var point: Vector2 = _at(record.point)
		var color: Color = Color("ffc471") if record.air else Color("75e0ce")
		markers[id] = point
		var points: PackedVector2Array = []
		for v: Vector2 in trail[id]:
			points.append(_at(v))
		points.append(point)
		if points.size() > 1:
			draw_polyline(points, Color(color, 0.46), 1.6, true)
		if id == focused:
			draw_arc(point, 11, 0, TAU, 28, Color.WHITE, 1.5, true)
		var dir: Vector2 = record.heading if record.heading != Vector2.ZERO else Vector2.UP
		var side: Vector2 = dir.orthogonal() * (5.0 if record.air else 3.2)
		draw_colored_polygon(PackedVector2Array([point + dir * 7.0, point - dir * 5.0 + side,
			point - dir * 2.0, point - dir * 5.0 - side]), color)
	draw_string(get_theme_default_font(), Vector2(8, 17), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("b4d2de"))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var nearest: String = ""
		var distance: float = 15.0
		for id: String in markers:
			var gap: float = event.position.distance_to(markers[id])
			if gap < distance:
				distance = gap
				nearest = id
		if not nearest.is_empty():
			selected.emit(nearest)
			accept_event()
