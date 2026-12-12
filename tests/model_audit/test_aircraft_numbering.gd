extends SceneTree
const NUMBER := preload("res://scripts/presentation/models/aircraft_numbering.gd")
const BASE_VISUALS := {
	"f4u1a": "res://aircraft/us_archive/f4u1a.tscn",
	"jp_a6m5a_1944": "res://scenes/units/aircraft/a6m5a_flight.tscn",
	"us_f6f5_1944": "res://scenes/units/aircraft/f6f5_flight.tscn",
	"jp_d4y2_model12_1944_10": "res://scenes/units/aircraft/jp_d4y2_model12_1944_10.tscn",
	"jp_g4m1_1942_07": "res://scenes/units/aircraft/jp_g4m1_1942_07.tscn",
	"us_sb2c4_1944": "res://scenes/units/aircraft/sb2c4_flight.tscn",
	"us_b25j_1944_07": "res://scenes/units/aircraft/us_b25j_1944_07.tscn",
}
var checks: int
var failures: int

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var allocator := NUMBER.new()
	var values := {}
	for i: int in 250:
		var id: String = "unit-%d" % i
		var code: String = allocator.allocate(id)
		_check(not values.has(code), "allocated a duplicate: " + code)
		values[code] = id
		_check(allocator.allocate(id) == code, "identity changed number")
	_check(allocator.allocate("unit-0") == "01", "earliest reservation was recycled")
	var visuals: Dictionary = BASE_VISUALS.duplicate()
	for item: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/visual_catalogs/all_exteriors.json")):
		if item.kind == "aircraft": visuals[item.id] = item.scene
	_check(visuals.size() == 34, "airframe inventory coverage changed")
	for id: String in visuals:
		var first: Node3D = load(visuals[id]).instantiate()
		var second: Node3D = load(visuals[id]).instantiate()
		root.add_child(first)
		root.add_child(second)
		_check(first.find_children("*VF17Number*", "MeshInstance3D", true, false).is_empty(), id + " has baked numbering")
		_check(NUMBER.apply(first,id,"08") and NUMBER.apply(second,id,"703"), id + " failed to project digits")
		_check(first.find_children("DynamicAirframeNumber*", "MeshInstance3D", true, false).size() == 2, id + " missing a side")
		_check(second.find_children("DynamicAirframeNumber*", "MeshInstance3D", true, false).size() == 2, id + " missing a side with 3 digits")
		_check(first.get_meta("airframe_number") == "08" and second.get_meta("airframe_number") == "703", id + " shared paint state")
		var port: MeshInstance3D = first.find_child("DynamicAirframeNumberPort",true,false)
		_check(port != null and port.mesh.get_faces().size() > 0, id + " had an empty number")
		_check(NUMBER.apply(first,id,"08") and first.find_child("DynamicAirframeNumberPort",true,false) == port, id + " idempotence failed")
		_check(NUMBER.apply(first,id,"") and first.find_children("DynamicAirframeNumber*", "MeshInstance3D", true, false).is_empty(), id + " did not clear")
		_check(second.get_meta("airframe_number") == "703", id + " clearing affected another model")
		first.free()
		second.free()
	print("AIRCRAFT_NUMBERS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
